import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import '../../../core/database/snapshot.dart';
import '../../../core/storage/dataset_paths.dart';

/// Stages written to `control/operation_journal.json` while a restore runs.
enum JournalStage {
  /// The new dataset directory is being created; the pointer is untouched.
  preparing,

  /// The new dataset is complete on disk; the pointer is untouched.
  prepared,

  /// About to flip (or just flipped) the pointer; recovery decides by pointer.
  switching,
}

class JournalEntry {
  const JournalEntry({
    required this.stage,
    required this.oldDatasetId,
    required this.newDatasetId,
    required this.startedAtUtc,
  });

  final JournalStage stage;
  final String? oldDatasetId;
  final String newDatasetId;
  final DateTime startedAtUtc;

  Map<String, Object?> toJson() => {
    'version': 1,
    'operation': 'restore',
    'stage': stage.name,
    'oldDatasetId': oldDatasetId,
    'newDatasetId': newDatasetId,
    'startedAtUtc': startedAtUtc.toIso8601String(),
  };

  JournalEntry withStage(JournalStage s) => JournalEntry(
    stage: s,
    oldDatasetId: oldDatasetId,
    newDatasetId: newDatasetId,
    startedAtUtc: startedAtUtc,
  );
}

/// Atomic read/write of the operation journal (temp file + flush + rename).
class RestoreJournal {
  RestoreJournal(this.paths);

  final DatasetPaths paths;

  Future<void> write(JournalEntry entry) async {
    await Directory(paths.controlDir).create(recursive: true);
    final tmp = File('${paths.operationJournalFile}.tmp');
    final raf = await tmp.open(mode: FileMode.write);
    try {
      await raf.writeString(jsonEncode(entry.toJson()));
      await raf.flush();
    } finally {
      await raf.close();
    }
    await tmp.rename(paths.operationJournalFile);
  }

  /// Returns null when there is no journal. A journal that cannot be parsed is
  /// reported as [JournalUnreadable] so recovery never guesses.
  Future<JournalEntry?> read() async {
    final f = File(paths.operationJournalFile);
    if (!await f.exists()) return null;
    try {
      final json = jsonDecode(await f.readAsString());
      if (json is! Map<String, Object?>) throw const FormatException('root');
      final stage = JournalStage.values.byName(json['stage']! as String);
      final newId = json['newDatasetId']! as String;
      final oldId = json['oldDatasetId'] as String?;
      if (!DatasetPaths.isValidDatasetId(newId) ||
          (oldId != null && !DatasetPaths.isValidDatasetId(oldId))) {
        throw const FormatException('id');
      }
      return JournalEntry(
        stage: stage,
        oldDatasetId: oldId,
        newDatasetId: newId,
        startedAtUtc: DateTime.parse(json['startedAtUtc']! as String),
      );
    } on Object {
      throw const JournalUnreadable();
    }
  }

  Future<void> clear() async {
    for (final path in [
      paths.operationJournalFile,
      '${paths.operationJournalFile}.tmp',
    ]) {
      final f = File(path);
      try {
        if (f.existsSync()) f.deleteSync();
      } on FileSystemException {
        // Left for the next start.
      }
    }
  }
}

class JournalUnreadable implements Exception {
  const JournalUnreadable();
}

enum RecoveryOutcome {
  /// No interrupted restore.
  none,

  /// The restore had reached the pointer flip and the new dataset is valid:
  /// the app starts on the restored data.
  completed,

  /// The restore was interrupted earlier (or the new dataset is invalid): the
  /// old dataset stays active and the half-made one is removed.
  rolledBack,

  /// The journal or pointer cannot be trusted. Nothing was deleted.
  needsAttention,
}

/// Runs at app start, **before** the database is opened. Guarantees exactly
/// one intact dataset is active (spec 9.5/9.7): finish a restore that already
/// switched to a valid new dataset, otherwise roll back to the old one.
Future<RecoveryOutcome> recoverInterruptedRestore(DatasetPaths paths) async {
  final journal = RestoreJournal(paths);
  final JournalEntry? entry;
  try {
    entry = await journal.read();
  } on JournalUnreadable {
    return RecoveryOutcome.needsAttention;
  }
  if (entry == null) {
    _removeStaging(paths);
    return RecoveryOutcome.none;
  }

  final store = ActiveDatasetStore(paths);
  final String? pointer;
  try {
    pointer = await store.read();
  } on ActiveDatasetCorruptException {
    return RecoveryOutcome.needsAttention;
  }

  final newId = entry.newDatasetId;
  final oldId = entry.oldDatasetId;
  var outcome = RecoveryOutcome.rolledBack;

  if (pointer == newId) {
    if (isDatasetIntact(paths, newId)) {
      outcome = RecoveryOutcome.completed;
    } else if (oldId != null && isDatasetIntact(paths, oldId)) {
      await store.write(oldId);
      _deleteDataset(paths, newId);
    } else {
      // Neither side is usable: do not delete anything.
      return RecoveryOutcome.needsAttention;
    }
  } else if (pointer == oldId || pointer == null) {
    // Pointer never moved: the new dataset is only ever a leftover.
    if (pointer == null && oldId != null && isDatasetIntact(paths, oldId)) {
      await store.write(oldId);
    }
    _deleteDataset(paths, newId);
  } else {
    // Pointer names a third dataset: leave everything alone.
    return RecoveryOutcome.needsAttention;
  }

  _removeStaging(paths);
  await journal.clear();
  return outcome;
}

/// True when the dataset's database passes integrity/foreign-key checks and
/// every media file it references exists.
bool isDatasetIntact(DatasetPaths paths, String datasetId) {
  try {
    final db = File(paths.databaseFile(datasetId));
    if (!db.existsSync()) return false;
    // A database in WAL mode keeps recent writes in `<db>-wal`; a read-only
    // inspection could miss them (or fail), so fold them into the main file.
    if (File('${db.path}-wal').existsSync()) {
      final rw = sqlite3.open(db.path);
      try {
        rw.execute('PRAGMA wal_checkpoint(TRUNCATE)');
      } finally {
        rw.close();
      }
    }
    final info = inspectSnapshot(db.path);
    if (!info.integrityOk || !info.foreignKeysOk) return false;
    for (final rel in info.referencedMediaPaths) {
      if (!File(paths.resolveMedia(datasetId, rel)).existsSync()) return false;
    }
    return true;
  } on Object {
    return false;
  }
}

void _deleteDataset(DatasetPaths paths, String id) {
  try {
    final d = Directory(paths.datasetDir(id));
    if (d.existsSync()) d.deleteSync(recursive: true);
  } on Object {
    // A leftover directory is harmless and is removed by the cleaner later.
  }
}

void _removeStaging(DatasetPaths paths) {
  final dir = Directory(paths.stagingDir);
  if (!dir.existsSync()) return;
  for (final e in dir.listSync()) {
    if (p.basename(e.path).startsWith('restore_')) {
      try {
        e.deleteSync(recursive: true);
      } on FileSystemException {
        // Removed next time.
      }
    }
  }
}

/// Policy for datasets that are no longer active (D3).
///
/// After a restore the previous dataset is kept for [retention] as an undo
/// window (recorded in the new dataset's `restore_info.json`); everything else
/// that is not active is removed. Runs after [recoverInterruptedRestore], and
/// does nothing when a journal exists or the active dataset is not intact.
class DatasetCleaner {
  DatasetCleaner(this.paths, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DatasetPaths paths;
  final DateTime Function() _clock;

  static const retention = Duration(days: 7);

  bool _onlyDataset(String active) {
    final root = Directory(paths.datasetsDir);
    if (!root.existsSync()) return true;
    return root.listSync().whereType<Directory>().every(
      (d) => p.basename(d.path) == active,
    );
  }

  /// Returns the ids removed.
  Future<List<String>> cleanup() async {
    if (File(paths.operationJournalFile).existsSync()) return const [];
    final String? active;
    try {
      active = await ActiveDatasetStore(paths).read();
    } on ActiveDatasetCorruptException {
      return const [];
    }
    if (active == null) return const [];
    // Nothing to clean when the active dataset is the only one: skip the
    // integrity check (it can be slow on large data and opens the DB file).
    if (_onlyDataset(active)) return const [];
    if (!isDatasetIntact(paths, active)) return const [];

    String? keep;
    final info = File(paths.restoreInfoFile(active));
    if (info.existsSync()) {
      try {
        final json = jsonDecode(info.readAsStringSync());
        if (json is Map<String, Object?>) {
          final prev = json['previousDatasetId'];
          final at = DateTime.tryParse('${json['restoredAt']}');
          if (prev is String &&
              at != null &&
              _clock().toUtc().difference(at) < retention) {
            keep = prev;
          }
        }
      } on Object {
        // Unreadable info: keep nothing extra, but delete nothing risky either.
        return const [];
      }
    }

    final removed = <String>[];
    final root = Directory(paths.datasetsDir);
    if (!root.existsSync()) return removed;
    for (final e in root.listSync()) {
      if (e is! Directory) continue;
      final id = p.basename(e.path);
      if (id == active || id == keep || !DatasetPaths.isValidDatasetId(id)) {
        continue;
      }
      try {
        e.deleteSync(recursive: true);
        removed.add(id);
      } on FileSystemException {
        // Retried at the next start.
      }
    }
    return removed;
  }
}
