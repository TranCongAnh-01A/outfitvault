import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as raw;

import '../../../core/database/app_database.dart';
import '../../../core/database/connection.dart';
import '../domain/backup_manifest.dart';
import '../domain/restore_failure.dart';

/// Size limits for an imported backup (spec 9.6). Adjustable, enforced on the
/// real byte counts as well as the headers.
class ArchiveLimits {
  const ArchiveLimits({
    this.maxZipBytes = 2 * 1024 * 1024 * 1024,
    this.maxTotalBytes = 4 * 1024 * 1024 * 1024,
    this.maxEntries = 20000,
    this.maxMediaBytes = 30 * 1024 * 1024,
    this.maxDatabaseBytes = 512 * 1024 * 1024,
  });

  final int maxZipBytes;
  final int maxTotalBytes;
  final int maxEntries;
  final int maxMediaBytes;
  final int maxDatabaseBytes;
}

/// A backup whose archive was unpacked into [payloadDir] and verified.
class VerifiedBackup {
  const VerifiedBackup({
    required this.manifest,
    required this.payloadDir,
    required this.totalBytes,
  });

  final BackupManifest manifest;

  /// Contains `database/outfitvault.sqlite` and `media/*`.
  final Directory payloadDir;
  final int totalBytes;

  File get databaseFile =>
      File(p.join(payloadDir.path, BackupPaths.databasePath));
}

/// Unpacks and verifies a backup ZIP. The ZIP is untrusted input
/// (LOCAL_RULE C): names are whitelisted, sizes bounded, every hash checked and
/// the database schema compared with the app's own before anything is opened
/// for real.
class BackupArchiveReader {
  const BackupArchiveReader({
    this.limits = const ArchiveLimits(),
    this.appVersion = '1.0.0',
    this.currentSchemaVersion = AppDatabase.currentSchemaVersion,
  });

  final ArchiveLimits limits;
  final String appVersion;
  final int currentSchemaVersion;

  /// Throws [RestoreException]; on failure the caller deletes [dest].
  Future<VerifiedBackup> extractAndVerify(File zip, Directory dest) async {
    if (zip.lengthSync() > limits.maxZipBytes) {
      throw const RestoreException(RestoreFailure.tooLarge, 'zip');
    }
    dest.createSync(recursive: true);
    final input = InputFileStream(zip.path);
    try {
      final Archive archive;
      try {
        archive = ZipDecoder().decodeStream(input);
      } on Object {
        throw const RestoreException(RestoreFailure.notABackup, 'not a zip');
      }
      if (archive.length > limits.maxEntries) {
        throw const RestoreException(RestoreFailure.unsafe, 'too many entries');
      }

      // Names first: nothing is written before every entry passed the whitelist.
      final entries = <String, ArchiveFile>{};
      for (final e in archive) {
        if (!e.isFile) {
          if (e.isSymbolicLink) {
            throw const RestoreException(RestoreFailure.unsafe, 'symlink');
          }
          continue; // plain directory entries carry no data
        }
        if (e.isSymbolicLink) {
          throw const RestoreException(RestoreFailure.unsafe, 'symlink');
        }
        final name = e.name;
        if (name != BackupPaths.manifestName &&
            !BackupPaths.isPayloadPath(name)) {
          throw const RestoreException(RestoreFailure.unsafe, 'entry name');
        }
        if (entries.containsKey(name.toLowerCase())) {
          throw const RestoreException(RestoreFailure.unsafe, 'duplicate');
        }
        final limit = name == BackupPaths.databasePath
            ? limits.maxDatabaseBytes
            : name == BackupPaths.manifestName
            ? 1024 * 1024
            : limits.maxMediaBytes;
        if (e.size > limit) {
          throw const RestoreException(RestoreFailure.tooLarge, 'entry size');
        }
        entries[name.toLowerCase()] = e;
      }
      final manifestEntry = entries[BackupPaths.manifestName];
      if (manifestEntry == null) {
        throw const RestoreException(RestoreFailure.notABackup, 'no manifest');
      }

      // Manifest first: refuse newer/unknown versions before unpacking data.
      final manifestFile = await _extract(manifestEntry, dest, 1024 * 1024);
      final BackupManifest manifest;
      try {
        manifest = BackupManifest.parse(manifestFile.readAsStringSync());
      } on BackupManifestException catch (e) {
        throw RestoreException(RestoreFailure.notABackup, e.reason);
      }
      _checkVersions(manifest);

      final listed = {for (final f in manifest.files) f.path.toLowerCase(): f};
      if (listed.length != entries.length - 1 ||
          !entries.keys.every(
            (k) => k == BackupPaths.manifestName || listed.containsKey(k),
          )) {
        throw const RestoreException(
          RestoreFailure.corrupt,
          'entries differ from manifest',
        );
      }
      if (manifest.files.length > limits.maxEntries) {
        throw const RestoreException(RestoreFailure.unsafe, 'too many files');
      }

      var total = manifestFile.lengthSync();
      for (final spec in manifest.files) {
        final entry = entries[spec.path.toLowerCase()]!;
        final cap = spec.path == BackupPaths.databasePath
            ? limits.maxDatabaseBytes
            : limits.maxMediaBytes;
        final file = await _extract(entry, dest, cap);
        total += file.lengthSync();
        if (total > limits.maxTotalBytes) {
          throw const RestoreException(RestoreFailure.tooLarge, 'total');
        }
        if (file.lengthSync() != spec.bytes ||
            (await sha256.bind(file.openRead()).first).toString() !=
                spec.sha256) {
          throw const RestoreException(RestoreFailure.corrupt, 'hash or size');
        }
      }

      await verifyDatabase(
        File(p.join(dest.path, BackupPaths.databasePath)),
        manifest,
      );
      return VerifiedBackup(
        manifest: manifest,
        payloadDir: dest,
        totalBytes: total,
      );
    } on RestoreException {
      rethrow;
    } on FileSystemException catch (e) {
      final code = e.osError?.errorCode;
      throw RestoreException(
        code == 28 || code == 112 || code == 39
            ? RestoreFailure.noSpace
            : RestoreFailure.unknown,
        'io',
      );
    } on Object catch (e) {
      throw RestoreException(RestoreFailure.corrupt, '${e.runtimeType}');
    } finally {
      await input.close();
    }
  }

  /// Re-checks bytes already extracted (used right before applying a restore,
  /// so what is applied is exactly what was verified).
  Future<void> recheck(VerifiedBackup backup) async {
    for (final spec in backup.manifest.files) {
      final file = File(p.join(backup.payloadDir.path, spec.path));
      if (!file.existsSync() || file.lengthSync() != spec.bytes) {
        throw const RestoreException(RestoreFailure.corrupt, 'changed on disk');
      }
    }
    final db = backup.manifest.files.firstWhere(
      (f) => f.path == BackupPaths.databasePath,
    );
    final hash = (await sha256.bind(backup.databaseFile.openRead()).first)
        .toString();
    if (hash != db.sha256) {
      throw const RestoreException(RestoreFailure.corrupt, 'db changed');
    }
  }

  void _checkVersions(BackupManifest m) {
    if (m.formatVersion > BackupManifest.currentFormatVersion) {
      throw const RestoreException(RestoreFailure.needsAppUpdate, 'format');
    }
    if (m.databaseSchemaVersion > currentSchemaVersion ||
        _compareVersions(m.minAppVersion, appVersion) > 0) {
      throw const RestoreException(RestoreFailure.needsAppUpdate, 'version');
    }
    // Older schemas need a drift_schemas dump + migration test (LOCAL_RULE B)
    // and the same DDL as today (see AppDatabase.restorableSchemaVersions);
    // anything else is refused rather than guessed. An accepted older file is
    // migrated by AppDatabase when the restored dataset is opened.
    if (m.databaseSchemaVersion != currentSchemaVersion &&
        !AppDatabase.restorableSchemaVersions.contains(
          m.databaseSchemaVersion,
        )) {
      throw const RestoreException(RestoreFailure.unsupportedVersion, 'schema');
    }
  }

  static int _compareVersions(String a, String b) {
    final x = a.split('.').map(int.parse).toList();
    final y = b.split('.').map(int.parse).toList();
    for (var i = 0; i < 3; i++) {
      if (x[i] != y[i]) return x[i].compareTo(y[i]);
    }
    return 0;
  }

  /// Writes one entry to `dest/<name>` with a hard cap on the real size.
  Future<File> _extract(ArchiveFile entry, Directory dest, int cap) async {
    final target = File(p.join(dest.path, entry.name));
    final root = p.canonicalize(dest.path);
    if (!p.isWithin(root, p.canonicalize(target.path))) {
      throw const RestoreException(RestoreFailure.unsafe, 'escapes staging');
    }
    target.parent.createSync(recursive: true);
    final out = OutputFileStream(target.path);
    try {
      entry.writeContent(out);
    } finally {
      await out.close();
    }
    if (target.lengthSync() > cap) {
      target.deleteSync();
      throw const RestoreException(RestoreFailure.tooLarge, 'real size');
    }
    return target;
  }

  /// Opens the staged database read-only and checks it against the manifest
  /// and the app's own schema. No SQL from the backup is executed; extension
  /// loading is never enabled.
  Future<void> verifyDatabase(File file, BackupManifest manifest) async {
    final raw.Database db;
    try {
      db = raw.sqlite3.open(file.path, mode: raw.OpenMode.readOnly);
    } on Object {
      throw const RestoreException(RestoreFailure.corrupt, 'cannot open db');
    }
    try {
      // 1. Schema first: only reads sqlite_master.
      final expected = await _expectedSchema();
      final actual = _schemaOf(db);
      if (actual.join('\n') != expected.join('\n')) {
        throw const RestoreException(RestoreFailure.unsafe, 'schema differs');
      }
      final version = db.select('PRAGMA user_version').first.values.first;
      if (version != manifest.databaseSchemaVersion) {
        throw const RestoreException(RestoreFailure.corrupt, 'user_version');
      }
      // 2. Integrity.
      final integrity = db.select('PRAGMA integrity_check');
      if (integrity.length != 1 || integrity.first.values.first != 'ok') {
        throw const RestoreException(RestoreFailure.corrupt, 'integrity');
      }
      if (db.select('PRAGMA foreign_key_check').isNotEmpty) {
        throw const RestoreException(RestoreFailure.corrupt, 'foreign keys');
      }
      // 3. Facts must match the manifest.
      final meta = db.select(
        'SELECT data_revision FROM dataset_meta WHERE id = 1',
      );
      if (meta.isEmpty ||
          meta.first['data_revision'] != manifest.dataRevision) {
        throw const RestoreException(RestoreFailure.corrupt, 'revision');
      }
      int count(String t) =>
          db.select('SELECT count(*) AS c FROM $t').first['c'] as int;
      if (count('outfits') != manifest.counts.outfits ||
          count('products') != manifest.counts.products) {
        throw const RestoreException(RestoreFailure.corrupt, 'counts');
      }
      final rows = db.select(
        'SELECT relative_path, byte_size, sha256 FROM media_assets',
      );
      final byPath = {
        for (final f in manifest.files)
          if (BackupPaths.isMedia(f.path)) f.path: f,
      };
      if (rows.length != byPath.length ||
          manifest.counts.media != byPath.length) {
        throw const RestoreException(RestoreFailure.corrupt, 'media count');
      }
      for (final r in rows) {
        final spec = byPath[r['relative_path']];
        if (spec == null ||
            spec.bytes != r['byte_size'] ||
            spec.sha256 != r['sha256']) {
          throw const RestoreException(RestoreFailure.corrupt, 'media row');
        }
      }
    } on raw.SqliteException {
      throw const RestoreException(RestoreFailure.corrupt, 'sqlite');
    } finally {
      db.close();
    }
  }

  /// The schema this app creates for [currentSchemaVersion], through drift.
  Future<List<String>> _expectedSchema() async {
    final app = openInMemoryDatabase();
    try {
      final rows = await app
          .customSelect(
            'SELECT type, name, tbl_name, sql FROM sqlite_master '
            "WHERE name NOT LIKE 'sqlite_%' ORDER BY type, name",
          )
          .get();
      return [
        for (final r in rows)
          '${r.read<String>('type')}|${r.read<String>('name')}|'
              '${r.read<String?>('sql')}',
      ];
    } finally {
      await app.close();
    }
  }

  static List<String> _schemaOf(raw.Database db) {
    final rows = db.select(
      'SELECT type, name, tbl_name, sql FROM sqlite_master '
      "WHERE name NOT LIKE 'sqlite_%' ORDER BY type, name",
    );
    return [for (final r in rows) '${r['type']}|${r['name']}|${r['sql']}'];
  }
}
