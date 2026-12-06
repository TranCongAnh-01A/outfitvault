import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../../core/database/snapshot.dart';
import '../../../core/platform/document_bridge.dart';
import '../../../core/storage/dataset_paths.dart';
import '../../../core/storage/gc_controller.dart';
import '../domain/backup_manifest.dart';
import '../domain/restore_failure.dart';
import 'backup_archive_reader.dart';
import 'operation_mutex.dart';
import 'restore_journal.dart';

/// Implemented by bootstrap: closes the open database and workers, and opens
/// another dataset (rebuilding Riverpod state and the router).
abstract class DatasetSwitcher {
  /// Closes the active database and everything holding it (GC, thumbnails).
  Future<void> closeActive();

  /// Opens [datasetId] and makes the app use it. Throws when it cannot open.
  Future<void> openDataset(String datasetId);
}

/// Stages of an apply, reported to [RestoreService.phaseHook] so the journal
/// (D3) and fault injection can act at each of them.
enum RestorePhase {
  verified,
  datasetPrepared,
  dbClosed,
  pointerSwitched,
  newOpened,
}

/// What the preview screen shows. Bound to one verified staging directory:
/// applying re-checks those exact bytes and never re-reads the source.
class RestorePreview {
  const RestorePreview({
    required this.token,
    required this.manifest,
    required this.totalBytes,
    required this.stagingRoot,
    required this.payloadDir,
  });

  final String token;
  final BackupManifest manifest;
  final int totalBytes;
  final Directory stagingRoot;
  final Directory payloadDir;

  DateTime get backupCreatedAt => manifest.createdAtUtc;
}

/// Thrown by a [RestoreService.phaseHook] to imitate the process being killed:
/// [RestoreService.apply] rethrows it at once without rolling back, so the
/// disk is left exactly as a real crash would leave it (tests, debug builds).
class SimulatedKill implements Exception {
  const SimulatedKill(this.phase);
  final RestorePhase phase;

  @override
  String toString() => 'SimulatedKill(${phase.name})';
}

class RestoreResult {
  const RestoreResult({required this.newDatasetId, required this.oldDatasetId});
  final String newDatasetId;
  final String? oldDatasetId;
}

/// Restore = Replace (spec 9.5). Never writes into the active dataset: the
/// backup is unpacked and verified in staging, moved into a brand-new dataset
/// directory, and only then does `active_dataset.json` point at it. Any
/// failure leaves the old dataset active.
class RestoreService {
  RestoreService({
    required this.paths,
    required this.gc,
    required this.bridge,
    required this.switcher,
    required this.mutex,
    ActiveDatasetStore? store,
    RestoreJournal? journal,
    BackupArchiveReader? reader,
    DateTime Function()? clock,
    this.phaseHook,
  }) : store = store ?? ActiveDatasetStore(paths),
       journal = journal ?? RestoreJournal(paths),
       reader = reader ?? const BackupArchiveReader(),
       _clock = clock ?? DateTime.now;

  final DatasetPaths paths;
  final GcController gc;
  final DocumentBridge bridge;
  final DatasetSwitcher switcher;

  /// Shared with `BackupService`: backup and restore never overlap.
  final OperationMutex mutex;
  final ActiveDatasetStore store;
  final RestoreJournal journal;
  final BackupArchiveReader reader;
  final DateTime Function() _clock;

  /// Called at each [RestorePhase]; may throw to simulate a crash (tests, D3).
  Future<void> Function(RestorePhase phase)? phaseHook;

  static const _uuid = Uuid();

  RestorePreview? _current;
  VerifiedBackup? _verified;
  String? _copyOperationId;

  RestorePreview? get currentPreview => _current;

  // ---- pick + inspect -------------------------------------------------------

  /// Lets the user choose a ZIP, copies it into staging, unpacks and verifies
  /// it. Returns null when the user cancelled. Holds the operation mutex until
  /// [discard] or [apply]. Throws [RestoreException].
  Future<RestorePreview?> pickAndInspect() async {
    if (!mutex.tryAcquire()) {
      throw const RestoreException(RestoreFailure.busy);
    }
    Directory? root;
    var keepLock = false;
    try {
      await paths.ensureBaseDirs();
      await _cleanStaging();
      final String? uri;
      try {
        uri = await bridge.pickOpenDocument();
      } on DocumentBridgeException catch (e) {
        throw _mapBridge(e);
      }
      if (uri == null) return null;

      final token = _uuid.v4();
      root = Directory(p.join(paths.stagingDir, 'restore_$token'))
        ..createSync(recursive: true);
      final zip = File(p.join(root.path, 'backup.zip'));
      final opId = _uuid.v4();
      _copyOperationId = opId;
      try {
        await bridge.copyUriToFile(
          uri: uri,
          destPath: zip.path,
          maxBytes: reader.limits.maxZipBytes,
          operationId: opId,
        );
      } on DocumentBridgeException catch (e) {
        if (e.failure == DocumentFailure.cancelled) return null;
        throw _mapBridge(e);
      } finally {
        _copyOperationId = null;
      }

      final payload = Directory(p.join(root.path, 'payload'));
      final verified = await reader.extractAndVerify(zip, payload);
      zip.deleteSync(); // only the verified payload is kept

      final preview = RestorePreview(
        token: token,
        manifest: verified.manifest,
        totalBytes: verified.totalBytes,
        stagingRoot: root,
        payloadDir: payload,
      );
      _current = preview;
      _verified = verified;
      keepLock = true;
      return preview;
    } on RestoreException {
      rethrow;
    } on Object catch (e) {
      throw RestoreException(RestoreFailure.unknown, '${e.runtimeType}');
    } finally {
      if (!keepLock) {
        _deleteQuietly(root);
        mutex.release();
      }
    }
  }

  /// Stops a running copy from the provider.
  Future<void> cancelPick() async {
    final id = _copyOperationId;
    if (id != null) await bridge.cancel(id);
  }

  /// Drops the staged backup (user cancelled or left the preview).
  Future<void> discard(RestorePreview preview) async {
    if (_current?.token != preview.token) return;
    _clear();
    _deleteQuietly(preview.stagingRoot);
    mutex.release();
  }

  // ---- apply -----------------------------------------------------------------

  /// Replaces the active dataset with the verified backup behind [preview].
  Future<RestoreResult> apply(RestorePreview preview) async {
    final verified = _verified;
    if (_current?.token != preview.token || verified == null) {
      throw const RestoreException(RestoreFailure.sessionExpired);
    }
    String? newId;
    String? oldId;
    var pointerMoved = false;
    var oldClosed = false;
    JournalEntry? entry;
    try {
      await gc.pause();
      // 1. The bytes about to be applied are the ones verified earlier.
      await reader.recheck(verified);
      await phaseHook?.call(RestorePhase.verified);

      // 2. Complete new dataset on disk, never touching the active one.
      oldId = await store.read();
      newId = _uuid.v4();
      entry = JournalEntry(
        stage: JournalStage.preparing,
        oldDatasetId: oldId,
        newDatasetId: newId,
        startedAtUtc: _clock().toUtc(),
      );
      await journal.write(entry);
      await _prepareDataset(newId, verified, oldId);
      entry = entry.withStage(JournalStage.prepared);
      await journal.write(entry);
      await phaseHook?.call(RestorePhase.datasetPrepared);

      // 3. Close the old database, flip the pointer atomically, open the new.
      await switcher.closeActive();
      oldClosed = true;
      await phaseHook?.call(RestorePhase.dbClosed);
      await journal.write(entry.withStage(JournalStage.switching));
      await store.write(newId);
      pointerMoved = true;
      await phaseHook?.call(RestorePhase.pointerSwitched);
      await switcher.openDataset(newId);
      await phaseHook?.call(RestorePhase.newOpened);
      await journal.clear();

      _clear();
      _deleteQuietly(preview.stagingRoot);
      return RestoreResult(newDatasetId: newId, oldDatasetId: oldId);
    } on SimulatedKill {
      _clear();
      rethrow;
    } on Object catch (e) {
      await _rollback(
        newId: newId,
        oldId: oldId,
        pointerMoved: pointerMoved,
        oldClosed: oldClosed,
      );
      _clear();
      _deleteQuietly(preview.stagingRoot);
      if (e is RestoreException) rethrow;
      throw RestoreException(
        pointerMoved || oldClosed
            ? RestoreFailure.activationFailed
            : RestoreFailure.unknown,
        '${e.runtimeType}',
      );
    } finally {
      gc.resume();
      mutex.release();
    }
  }

  /// Puts the app back on the old dataset and removes the half-made new one.
  Future<void> _rollback({
    required String? newId,
    required String? oldId,
    required bool pointerMoved,
    required bool oldClosed,
  }) async {
    var pointerOk = true;
    try {
      if (pointerMoved && oldId != null) await store.write(oldId);
    } on Object {
      // The journal stays: recovery at next start resolves a stuck pointer.
      pointerOk = false;
    }
    if (oldClosed && oldId != null) {
      try {
        await switcher.openDataset(oldId);
      } on Object {
        // Nothing more to do here; the old files are intact on disk.
      }
    }
    if (!pointerOk) return;
    if (newId != null && newId != oldId) {
      _deleteQuietly(Directory(paths.datasetDir(newId)));
    }
    await journal.clear();
  }

  Future<void> _prepareDataset(
    String newId,
    VerifiedBackup verified,
    String? oldId,
  ) async {
    final target = Directory(paths.datasetDir(newId));
    if (target.existsSync()) {
      throw const RestoreException(RestoreFailure.unknown, 'id collision');
    }
    await Directory(paths.datasetsDir).create(recursive: true);
    target.createSync();
    final payload = verified.payloadDir.path;
    Directory(
      p.join(payload, 'database'),
    ).renameSync(p.join(target.path, 'database'));
    final media = Directory(p.join(payload, 'media'));
    if (media.existsSync()) {
      media.renameSync(p.join(target.path, 'media'));
    } else {
      Directory(paths.mediaDir(newId)).createSync();
    }
    final m = verified.manifest;
    File(paths.restoreInfoFile(newId)).writeAsStringSync(
      jsonEncode({
        'version': 1,
        'restoredAt': _clock().toUtc().toIso8601String(),
        'previousDatasetId': oldId,
        'sourceBackupId': m.backupId,
        'backupCreatedAtUtc': m.createdAtUtc.toIso8601String(),
        'backupDataRevision': m.dataRevision,
      }),
      flush: true,
    );
    // The new dataset must open cleanly before the pointer moves.
    final info = inspectSnapshot(paths.databaseFile(newId));
    if (!info.integrityOk || !info.foreignKeysOk) {
      throw const RestoreException(RestoreFailure.corrupt, 'prepared db');
    }
    for (final rel in info.referencedMediaPaths) {
      if (!File(paths.resolveMedia(newId, rel)).existsSync()) {
        throw const RestoreException(RestoreFailure.corrupt, 'prepared media');
      }
    }
  }

  // ---- helpers -----------------------------------------------------------------

  /// Staging never holds anything needed for recovery in D2 (a prepared
  /// dataset is already under datasets/), so leftovers are simply removed.
  Future<void> _cleanStaging() async {
    final dir = Directory(paths.stagingDir);
    if (!dir.existsSync()) return;
    for (final e in dir.listSync()) {
      if (p.basename(e.path).startsWith('restore_')) _deleteQuietly(e);
    }
  }

  void _clear() {
    _current = null;
    _verified = null;
  }

  RestoreException _mapBridge(DocumentBridgeException e) {
    final f = switch (e.failure) {
      DocumentFailure.noSpace => RestoreFailure.noSpace,
      DocumentFailure.permissionDenied => RestoreFailure.permissionDenied,
      DocumentFailure.tooLarge => RestoreFailure.tooLarge,
      DocumentFailure.busy => RestoreFailure.busy,
      _ => RestoreFailure.readFailed,
    };
    return RestoreException(f, e.failure.name);
  }

  void _deleteQuietly(FileSystemEntity? e) {
    if (e == null) return;
    try {
      if (e.existsSync()) e.deleteSync(recursive: true);
    } on FileSystemException {
      // Removed by the next staging cleanup.
    }
  }

  @visibleForTesting
  Directory? get debugStagingRoot => _current?.stagingRoot;
}
