import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/app/bootstrap.dart';
import 'package:outfitvault/core/database/connection.dart';
import 'package:outfitvault/core/storage/dataset_paths.dart';
import 'package:outfitvault/features/backup/data/restore_journal.dart';

Future<void> _makeDataset(DatasetPaths paths, String id) async {
  await paths.ensureDatasetDirs(id);
  final db = openDatasetDatabase(paths, id);
  await db.customSelect('SELECT 1').get();
  await db.close();
}

void main() {
  late Directory tmp;
  late DatasetPaths paths;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('ov_boot');
    paths = DatasetPaths(tmp.path);
    await paths.ensureBaseDirs();
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  test('clean install creates the first dataset', () async {
    final r = await bootstrap(paths: paths);
    expect(r.needsAttention, isFalse);
    expect(r.datasetId, isNotNull);
    expect(Directory(paths.datasetDir(r.datasetId!)).existsSync(), isTrue);
  });

  test('unreadable journal: needsAttention, nothing created', () async {
    File(paths.operationJournalFile).writeAsStringSync('not json');
    final r = await bootstrap(paths: paths);
    expect(r.needsAttention, isTrue);
    expect(r.datasetId, isNull);
    expect(File(paths.activeDatasetFile).existsSync(), isFalse);
    expect(Directory(paths.datasetsDir).listSync(), isEmpty);
  });

  test('prepared journal: rolls back and keeps the old dataset', () async {
    await _makeDataset(paths, 'old');
    await _makeDataset(paths, 'new');
    await ActiveDatasetStore(paths).write('old');
    await RestoreJournal(paths).write(
      JournalEntry(
        stage: JournalStage.prepared,
        oldDatasetId: 'old',
        newDatasetId: 'new',
        startedAtUtc: DateTime.now().toUtc(),
      ),
    );
    final r = await bootstrap(paths: paths);
    expect(r.needsAttention, isFalse);
    expect(r.datasetId, 'old');
    expect(Directory(paths.datasetDir('new')).existsSync(), isFalse);
    expect(File(paths.operationJournalFile).existsSync(), isFalse);
  });

  group('DatasetCleaner', () {
    test('only the active dataset: nothing removed', () async {
      await _makeDataset(paths, 'a');
      await ActiveDatasetStore(paths).write('a');
      expect(await DatasetCleaner(paths).cleanup(), isEmpty);
      expect(Directory(paths.datasetDir('a')).existsSync(), isTrue);
    });

    test('previous dataset older than 7 days is deleted', () async {
      await _makeDataset(paths, 'prev');
      await _makeDataset(paths, 'cur');
      await ActiveDatasetStore(paths).write('cur');
      File(paths.restoreInfoFile('cur')).writeAsStringSync(
        jsonEncode({
          'previousDatasetId': 'prev',
          'restoredAt': DateTime.now()
              .toUtc()
              .subtract(const Duration(days: 10))
              .toIso8601String(),
        }),
      );
      expect(await DatasetCleaner(paths).cleanup(), ['prev']);
      expect(Directory(paths.datasetDir('cur')).existsSync(), isTrue);
    });

    test('previous dataset within 7 days is kept', () async {
      await _makeDataset(paths, 'prev');
      await _makeDataset(paths, 'cur');
      await ActiveDatasetStore(paths).write('cur');
      File(paths.restoreInfoFile('cur')).writeAsStringSync(
        jsonEncode({
          'previousDatasetId': 'prev',
          'restoredAt': DateTime.now().toUtc().toIso8601String(),
        }),
      );
      expect(await DatasetCleaner(paths).cleanup(), isEmpty);
    });
  });

  test('isDatasetIntact is true while the DB still has a -wal file', () async {
    await paths.ensureDatasetDirs('w');
    final db = openDatasetDatabase(paths, 'w');
    await db.customStatement(
      "INSERT OR REPLACE INTO app_settings VALUES ('k', 'v')",
    );
    // Connection stays open, so recent writes live in the -wal file.
    expect(isDatasetIntact(paths, 'w'), isTrue);
    await db.close();
  });
}
