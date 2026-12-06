import 'package:sqlite3/sqlite3.dart';

/// What a backup needs to know about a snapshot file (spec 9.4 step 3).
class SnapshotInfo {
  const SnapshotInfo({
    required this.dataRevision,
    required this.schemaVersion,
    required this.integrityOk,
    required this.foreignKeysOk,
    required this.referencedMediaPaths,
  });

  /// `dataset_meta.data_revision` at the moment of the snapshot (R).
  final int dataRevision;

  /// `PRAGMA user_version` (the drift schema version).
  final int schemaVersion;

  final bool integrityOk;
  final bool foreignKeysOk;

  /// `media_assets.relative_path` of every media row in the snapshot.
  final List<String> referencedMediaPaths;
}

/// Opens [path] read-only (no extension loading, no writes) and reads the
/// facts a backup needs. Synchronous and cheap for MVP-sized data; call it from
/// a background isolate for big libraries.
SnapshotInfo inspectSnapshot(String path) {
  final db = sqlite3.open(path, mode: OpenMode.readOnly);
  try {
    final revision = db.select(
      'SELECT data_revision FROM dataset_meta WHERE id = 1',
    );
    if (revision.isEmpty) {
      throw const FormatException('snapshot has no dataset_meta row');
    }
    final version = db.select('PRAGMA user_version').first.values.first as int;
    final integrity = db.select('PRAGMA integrity_check');
    final fk = db.select('PRAGMA foreign_key_check');
    final media = db.select('SELECT relative_path FROM media_assets');
    return SnapshotInfo(
      dataRevision: revision.first['data_revision'] as int,
      schemaVersion: version,
      integrityOk:
          integrity.length == 1 && integrity.first.values.first == 'ok',
      foreignKeysOk: fk.isEmpty,
      referencedMediaPaths: [
        for (final r in media) r['relative_path'] as String,
      ],
    );
  } finally {
    db.close();
  }
}
