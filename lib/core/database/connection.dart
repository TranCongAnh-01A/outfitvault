import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart';

import '../storage/dataset_paths.dart';
import 'app_database.dart';

/// Per-connection setup: foreign keys on, WAL, extension loading is never
/// enabled (LOCAL_RULE C).
void _configure(Database db) {
  db.execute('PRAGMA foreign_keys = ON');
  db.execute('PRAGMA journal_mode = WAL');
}

/// Opens the database file of [datasetId] on a background isolate so queries
/// never block the UI isolate.
AppDatabase openDatasetDatabase(DatasetPaths paths, String datasetId) {
  final file = File(paths.databaseFile(datasetId));
  return AppDatabase(
    NativeDatabase.createInBackground(file, setup: _configure),
  );
}

/// Opens an arbitrary database file (tests, staging checks).
AppDatabase openDatabaseFile(File file, {bool background = false}) {
  final QueryExecutor executor = background
      ? NativeDatabase.createInBackground(file, setup: _configure)
      : NativeDatabase(file, setup: _configure);
  return AppDatabase(executor);
}

/// In-memory database for tests.
AppDatabase openInMemoryDatabase() {
  return AppDatabase(NativeDatabase.memory(setup: _configure));
}
