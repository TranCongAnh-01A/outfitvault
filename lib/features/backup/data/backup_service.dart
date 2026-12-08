import 'dart:async';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/snapshot.dart';
import '../../../core/platform/document_bridge.dart';
import '../../../core/storage/dataset_paths.dart';
import '../../../core/storage/gc_controller.dart';
import '../domain/backup_failure.dart';
import '../domain/backup_manifest.dart';
import 'backup_share_launcher.dart';
import 'export_marker.dart';
import 'operation_mutex.dart';

/// A finished, verified ZIP in app-private storage.
class BackupArtifact {
  const BackupArtifact({
    required this.zip,
    required this.fileName,
    required this.manifest,
  });

  final File zip;
  final String fileName;
  final BackupManifest manifest;

  /// Revision R of the snapshot inside the ZIP (not the live revision).
  int get revision => manifest.dataRevision;
}

/// Outcome of a successful export to a user-chosen destination.
class ExportResult {
  const ExportResult({
    required this.fileName,
    required this.revision,
    required this.bytes,
    required this.markerWritten,
  });

  final String fileName;
  final int revision;
  final int bytes;

  /// False when the file was written but the local marker could not be saved;
  /// the app then keeps saying "changes since last backup", which is safe.
  final bool markerWritten;
}

/// Numbers shown on the Backup screen.
class BackupOverview {
  const BackupOverview({
    required this.outfits,
    required this.products,
    required this.images,
    required this.mediaBytes,
    required this.revision,
    required this.status,
  });

  final int outfits;
  final int products;
  final int images;
  final int mediaBytes;
  final int revision;
  final BackupStatus status;
}

/// Creates backups (spec 9.2-9.4): snapshot, manifest, ZIP, export, marker.
///
/// Invariants:
/// * one operation at a time ([OperationMutex]); a second caller gets
///   [BackupFailure.busy];
/// * GC is paused from before the snapshot until the ZIP is verified and is
///   resumed in a `finally` on every path;
/// * the export marker is written only after the destination stream closed
///   successfully, and carries the snapshot revision R, never the live one;
/// * any failure leaves the live dataset untouched and removes temp files.
class BackupService {
  BackupService({
    required this.paths,
    required this.datasetId,
    required this.db,
    required this.gc,
    required this.bridge,
    this.shareLauncher,
    OperationMutex? mutex,
    ExportMarkerStore? markers,
    DateTime Function()? clock,
    this.appVersion = '1.0.0',
    this.minAppVersion = '1.0.0',
  }) : mutex = mutex ?? OperationMutex(),
       markers = markers ?? ExportMarkerStore(paths),
       _clock = clock ?? DateTime.now;

  final DatasetPaths paths;
  final String datasetId;
  final AppDatabase db;
  final GcController gc;
  final DocumentBridge bridge;
  final BackupShareLauncher? shareLauncher;
  final OperationMutex mutex;
  final ExportMarkerStore markers;
  final String appVersion;
  final String minAppVersion;
  final DateTime Function() _clock;

  static const _uuid = Uuid();

  /// Test hook: runs right after the snapshot exists, while GC is paused.
  @visibleForTesting
  Future<void> Function()? afterSnapshotHook;

  String? _copyOperationId;

  String get _shareDir => p.join(paths.exportTmpDir, 'share');

  // ---- overview -------------------------------------------------------------

  Future<BackupOverview> loadOverview() async {
    final row = await db
        .customSelect(
          'SELECT (SELECT count(*) FROM outfits) AS o, '
          '(SELECT count(*) FROM products) AS p, '
          '(SELECT count(*) FROM media_assets) AS m, '
          'COALESCE((SELECT SUM(byte_size) FROM media_assets), 0) AS b',
          readsFrom: {db.outfits, db.products, db.mediaAssets},
        )
        .getSingle();
    final revision = await db.currentRevision();
    final marker = await markers.read(datasetId);
    final origin = marker == null
        ? await readRestoreOrigin(paths, datasetId)
        : null;
    return BackupOverview(
      outfits: row.read<int>('o'),
      products: row.read<int>('p'),
      images: row.read<int>('m'),
      mediaBytes: row.read<int>('b'),
      revision: revision,
      status: BackupStatus.evaluate(
        marker: marker,
        currentRevision: revision,
        restoredFrom: origin,
      ),
    );
  }

  /// [loadOverview] now and again after every database write (UX2-01), so
  /// the counts and "changed since backup" status never show stale data.
  /// Only reads: the export marker is still written by [export] alone.
  /// Listens for writes before the first load, so a write that lands while
  /// the first overview is being read is never missed.
  Stream<BackupOverview> watchOverview() => Stream<void>.multi((c) {
    final sub = db.tableUpdates().listen(
      (_) => c.add(null),
      onError: c.addError,
    );
    c.onCancel = sub.cancel;
    c.add(null);
  }).asyncMap((_) => loadOverview());

  // ---- export to a user-chosen place ----------------------------------------

  /// Builds the ZIP, lets the user pick a destination and streams it there.
  ///
  /// Returns null when the user cancelled (picker closed or copy cancelled);
  /// nothing is marked as exported then. Throws [BackupException] otherwise.
  Future<ExportResult?> exportWithPicker() async {
    _acquire();
    BackupArtifact? artifact;
    try {
      artifact = await _build(forShare: false);
      final String? uri;
      try {
        uri = await bridge.pickCreateDocument(suggestedName: artifact.fileName);
      } on DocumentBridgeException catch (e) {
        throw _mapBridge(e);
      }
      if (uri == null) return null;

      final opId = _uuid.v4();
      _copyOperationId = opId;
      final int written;
      try {
        written = await bridge.copyFileToUri(
          sourcePath: artifact.zip.path,
          uri: uri,
          operationId: opId,
        );
      } on DocumentBridgeException catch (e) {
        if (e.failure == DocumentFailure.cancelled) return null;
        throw _mapBridge(e);
      } finally {
        _copyOperationId = null;
      }
      if (written != artifact.zip.lengthSync()) {
        throw const BackupException(
          BackupFailure.writeFailed,
          'destination byte count differs',
        );
      }

      // Only now is the destination known to be complete (spec 9.4 step 7).
      var markerWritten = true;
      try {
        await markers.write(
          datasetId,
          ExportMarker(
            revision: artifact.revision,
            exportedAt: _clock().toUtc(),
            filename: artifact.fileName,
          ),
        );
      } on FileSystemException {
        markerWritten = false;
      }
      return ExportResult(
        fileName: artifact.fileName,
        revision: artifact.revision,
        bytes: written,
        markerWritten: markerWritten,
      );
    } finally {
      _deleteQuietly(artifact?.zip);
      mutex.release();
    }
  }

  /// Asks a running destination copy to stop (it then ends as a cancel).
  Future<void> cancelExport() async {
    final id = _copyOperationId;
    if (id != null) await bridge.cancel(id);
  }

  // ---- share ------------------------------------------------------------------

  /// Builds the ZIP into the shareable folder and opens the Android share
  /// sheet. Never writes the marker: opening the sheet is not a delivery
  /// signal (spec 9.4 step 9).
  Future<BackupArtifact> shareBackup() async {
    final launcher = shareLauncher;
    if (launcher == null) {
      throw const BackupException(
        BackupFailure.shareUnavailable,
        'no launcher',
      );
    }
    _acquire();
    try {
      // PH-10: each share used to leave its own ZIP for 24 hours. A new
      // share means the earlier sheet is closed, so its file goes now.
      _clearShareFolder();
      final artifact = await _build(forShare: true);
      try {
        await launcher.shareFile(artifact.zip.path, 'application/zip');
      } on Object catch (e) {
        _deleteQuietly(artifact.zip);
        throw BackupException(BackupFailure.shareUnavailable, '$e');
      }
      return artifact;
    } finally {
      mutex.release();
    }
  }

  void _clearShareFolder() {
    final share = Directory(_shareDir);
    if (!share.existsSync()) return;
    for (final e in share.listSync()) {
      if (e is File) _deleteQuietly(e);
    }
  }

  // ---- building the archive ---------------------------------------------------

  /// Builds a verified ZIP and returns it. The caller owns [BackupArtifact.zip].
  /// Holds the operation mutex itself.
  Future<BackupArtifact> createArchive() async {
    _acquire();
    try {
      return await _build(forShare: false);
    } finally {
      mutex.release();
    }
  }

  void _acquire() {
    if (!mutex.tryAcquire()) {
      throw const BackupException(BackupFailure.busy);
    }
  }

  Future<BackupArtifact> _build({required bool forShare}) async {
    await paths.ensureBaseDirs();
    await cleanTemporaryFiles();
    final backupId = _uuid.v4();
    final fileName = _fileName(backupId);
    final outDir = forShare ? _shareDir : paths.exportTmpDir;
    await Directory(outDir).create(recursive: true);

    final snapshot = File(
      p.join(paths.exportTmpDir, 'snapshot_$backupId.sqlite'),
    );
    final partial = File(p.join(outDir, '$fileName.partial'));
    final finalZip = File(p.join(outDir, fileName));
    var succeeded = false;

    await gc.pause();
    try {
      // 1. Consistent copy of the database and its facts.
      final SnapshotInfo info;
      final List<_MediaRow> mediaRows;
      final BackupCounts counts;
      try {
        await db.snapshotTo(snapshot.path);
        info = inspectSnapshot(snapshot.path);
        final facts = _readSnapshotFacts(snapshot.path);
        mediaRows = facts.media;
        counts = facts.counts;
      } on Object catch (e) {
        throw BackupException(BackupFailure.snapshotFailed, '$e');
      }
      if (!info.integrityOk || !info.foreignKeysOk) {
        throw const BackupException(
          BackupFailure.snapshotFailed,
          'snapshot failed integrity checks',
        );
      }
      await afterSnapshotHook?.call();

      // 2. Hash every payload file; refuse the backup if media is missing or
      //    differs from what the database says.
      final entries = <BackupFileEntry>[];
      final sources = <String, File>{};
      entries.add(await _entryFor(BackupPaths.databasePath, snapshot));
      sources[BackupPaths.databasePath] = snapshot;
      for (final m in mediaRows) {
        if (!BackupPaths.isMedia(m.relativePath)) {
          throw BackupException(
            BackupFailure.missingMedia,
            'unsafe media path in database',
          );
        }
        final file = File(paths.resolveMedia(datasetId, m.relativePath));
        if (!file.existsSync()) {
          throw const BackupException(BackupFailure.missingMedia, 'file gone');
        }
        final entry = await _entryFor(m.relativePath, file);
        if (entry.bytes != m.bytes || entry.sha256 != m.sha256) {
          throw const BackupException(
            BackupFailure.missingMedia,
            'media differs from its database row',
          );
        }
        entries.add(entry);
        sources[m.relativePath] = file;
      }

      final manifest = BackupManifest(
        formatVersion: BackupManifest.currentFormatVersion,
        databaseSchemaVersion: info.schemaVersion,
        appVersion: appVersion,
        minAppVersion: minAppVersion,
        sourceDatasetId: datasetId,
        dataRevision: info.dataRevision,
        backupId: backupId,
        createdAtUtc: _clock().toUtc(),
        counts: counts,
        files: entries,
      );

      // 3. ZIP `.partial`: SQLite DEFLATE, media STORE.
      await _writeZip(partial, manifest, sources);

      // 4. Verify what is on disk, then rename.
      await _verifyZip(partial, manifest, backupId);
      partial.renameSync(finalZip.path);
      succeeded = true;
      return BackupArtifact(
        zip: finalZip,
        fileName: fileName,
        manifest: manifest,
      );
    } on BackupException {
      rethrow;
    } on FileSystemException catch (e) {
      throw BackupException(_diskFailure(e), '${e.runtimeType}');
    } on Object catch (e) {
      throw BackupException(BackupFailure.unknown, '${e.runtimeType}');
    } finally {
      gc.resume(); // every path, success or not
      _deleteQuietly(snapshot);
      if (!succeeded) {
        _deleteQuietly(partial);
        _deleteQuietly(finalZip);
      }
    }
  }

  Future<BackupEntryHash> _hash(File f) async => BackupEntryHash(
    bytes: f.lengthSync(),
    sha256: (await sha256.bind(f.openRead()).first).toString(),
  );

  Future<BackupFileEntry> _entryFor(String path, File file) async {
    final h = await _hash(file);
    return BackupFileEntry(path: path, bytes: h.bytes, sha256: h.sha256);
  }

  Future<void> _writeZip(
    File partial,
    BackupManifest manifest,
    Map<String, File> sources,
  ) async {
    final encoder = ZipFileEncoder()..create(partial.path);
    try {
      encoder.addArchiveFile(
        ArchiveFile.string(BackupPaths.manifestName, manifest.encode()),
      );
      for (final e in sources.entries) {
        await encoder.addFile(
          e.value,
          e.key,
          e.key == BackupPaths.databasePath
              ? ZipFileEncoder.gzip
              : ZipFileEncoder.store,
        );
      }
    } finally {
      await encoder.close();
    }
  }

  /// Re-reads the finished ZIP: entry names must be exactly the manifest plus
  /// the listed files, and every file must match its size and SHA-256. Files
  /// are unpacked one at a time into a scratch folder and deleted right away.
  Future<void> _verifyZip(
    File zip,
    BackupManifest manifest,
    String backupId,
  ) async {
    final scratch = Directory(p.join(paths.exportTmpDir, 'verify_$backupId'))
      ..createSync(recursive: true);
    final input = InputFileStream(zip.path);
    try {
      final archive = ZipDecoder().decodeStream(input);
      final expected = {
        for (final f in manifest.files) f.path: f,
        BackupPaths.manifestName: null,
      };
      final seen = <String>{};
      for (final entry in archive) {
        if (!entry.isFile) continue;
        if (!expected.containsKey(entry.name) || !seen.add(entry.name)) {
          throw BackupException(BackupFailure.unknown, 'unexpected entry');
        }
        final spec = expected[entry.name];
        final out = File(p.join(scratch.path, 'entry.tmp'));
        final stream = OutputFileStream(out.path);
        entry.writeContent(stream);
        await stream.close();
        if (spec == null) {
          final parsed = BackupManifest.parse(out.readAsStringSync());
          if (parsed.backupId != backupId ||
              parsed.dataRevision != manifest.dataRevision) {
            throw const BackupException(BackupFailure.unknown, 'manifest');
          }
        } else {
          final h = await _hash(out);
          if (h.bytes != spec.bytes || h.sha256 != spec.sha256) {
            throw const BackupException(BackupFailure.unknown, 'zip content');
          }
        }
        out.deleteSync();
      }
      if (seen.length != expected.length) {
        throw const BackupException(BackupFailure.unknown, 'zip incomplete');
      }
    } on BackupManifestException {
      throw const BackupException(BackupFailure.unknown, 'manifest invalid');
    } finally {
      await input.close();
      try {
        scratch.deleteSync(recursive: true);
      } on FileSystemException {
        // Removed by the next cleanup.
      }
    }
  }

  // ---- temp file hygiene --------------------------------------------------------

  /// Removes leftovers of earlier runs: snapshots, partial ZIPs, verify
  /// folders, finished ZIPs that were never exported, and shared ZIPs older
  /// than [shareTtl]. Call only while holding the mutex (or at startup).
  Future<void> cleanTemporaryFiles({
    Duration shareTtl = const Duration(hours: 24),
  }) async {
    final tmp = Directory(paths.exportTmpDir);
    if (tmp.existsSync()) {
      for (final e in tmp.listSync()) {
        final name = p.basename(e.path);
        if (e is Directory && name == 'share') continue;
        _deleteQuietly(e);
      }
    }
    final share = Directory(_shareDir);
    if (share.existsSync()) {
      final cutoff = _clock().subtract(shareTtl);
      for (final e in share.listSync()) {
        if (e is File && e.lastModifiedSync().isBefore(cutoff)) {
          _deleteQuietly(e);
        }
        if (e is File && e.path.endsWith('.partial')) _deleteQuietly(e);
      }
    }
  }

  // ---- helpers ----------------------------------------------------------------------

  String _fileName(String backupId) {
    final t = _clock();
    String two(int v) => v.toString().padLeft(2, '0');
    final stamp =
        '${t.year}-${two(t.month)}-${two(t.day)}_'
        '${two(t.hour)}${two(t.minute)}${two(t.second)}';
    return 'OutfitVault_${stamp}_${backupId.substring(0, 8)}.zip';
  }

  _SnapshotFacts _readSnapshotFacts(String path) {
    final snap = raw.sqlite3.open(path, mode: raw.OpenMode.readOnly);
    try {
      int count(String table) =>
          snap.select('SELECT count(*) AS c FROM $table').first['c'] as int;
      final media = snap.select(
        'SELECT relative_path, byte_size, sha256 FROM media_assets '
        'ORDER BY relative_path',
      );
      return _SnapshotFacts(
        counts: BackupCounts(
          outfits: count('outfits'),
          products: count('products'),
          media: media.length,
        ),
        media: [
          for (final r in media)
            _MediaRow(
              r['relative_path'] as String,
              r['byte_size'] as int,
              r['sha256'] as String,
            ),
        ],
      );
    } finally {
      snap.close();
    }
  }

  BackupFailure _diskFailure(FileSystemException e) {
    final code = e.osError?.errorCode;
    // ENOSPC on Linux/Android; ERROR_DISK_FULL on Windows (test host).
    if (code == 28 || code == 112 || code == 39) return BackupFailure.noSpace;
    return BackupFailure.unknown;
  }

  BackupException _mapBridge(DocumentBridgeException e) {
    final failure = switch (e.failure) {
      DocumentFailure.noSpace => BackupFailure.noSpace,
      DocumentFailure.permissionDenied => BackupFailure.permissionDenied,
      _ => BackupFailure.writeFailed,
    };
    return BackupException(failure, e.failure.name);
  }

  void _deleteQuietly(FileSystemEntity? e) {
    if (e == null) return;
    try {
      if (e.existsSync()) e.deleteSync(recursive: true);
    } on FileSystemException {
      // Best effort; cleanTemporaryFiles retries on the next operation.
    }
  }
}

@visibleForTesting
class BackupEntryHash {
  const BackupEntryHash({required this.bytes, required this.sha256});
  final int bytes;
  final String sha256;
}

class _MediaRow {
  const _MediaRow(this.relativePath, this.bytes, this.sha256);
  final String relativePath;
  final int bytes;
  final String sha256;
}

class _SnapshotFacts {
  const _SnapshotFacts({required this.counts, required this.media});
  final BackupCounts counts;
  final List<_MediaRow> media;
}
