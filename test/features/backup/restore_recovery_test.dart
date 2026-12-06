import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/database/app_database.dart';
import 'package:outfitvault/core/database/connection.dart';
import 'package:outfitvault/core/platform/document_bridge.dart';
import 'package:outfitvault/core/storage/dataset_paths.dart';
import 'package:outfitvault/core/storage/gc_controller.dart';
import 'package:outfitvault/features/backup/data/backup_service.dart';
import 'package:outfitvault/features/backup/data/operation_mutex.dart';
import 'package:outfitvault/features/backup/data/restore_journal.dart';
import 'package:outfitvault/features/backup/data/restore_service.dart';
import 'package:outfitvault/features/backup/domain/restore_failure.dart';
import 'package:path/path.dart' as p;

import 'backup_test_support.dart';

class _Switcher implements DatasetSwitcher {
  _Switcher(this.paths, String id) {
    open = openDatasetDatabase(paths, id);
  }
  final DatasetPaths paths;
  late AppDatabase open;
  bool closed = false;

  @override
  Future<void> closeActive() async {
    if (!closed) await open.close();
    closed = true;
  }

  @override
  Future<void> openDataset(String id) async {
    if (!closed) await open.close();
    open = openDatasetDatabase(paths, id);
    await open.customSelect('SELECT 1').get();
    closed = false;
  }
}

void main() {
  late TestDataset source;
  late File sourceZip;
  late Directory deviceRoot;
  late DatasetPaths device;
  late _Switcher switcher;
  late FakeDocumentBridge bridge;
  late RestoreService restore;
  late String oldId;

  setUp(() async {
    source = await TestDataset.create(mediaCount: 2);
    final artifact = await BackupService(
      paths: source.paths,
      datasetId: source.datasetId,
      db: source.db,
      gc: GcController(),
      bridge: FakeDocumentBridge(),
    ).createArchive();
    sourceZip = File(p.join(source.root.path, 'source.zip'))
      ..writeAsBytesSync(artifact.zip.readAsBytesSync());

    deviceRoot = Directory.systemTemp.createTempSync('ov_recovery');
    device = DatasetPaths(deviceRoot.path);
    oldId = await ActiveDatasetStore(device).readOrCreate();
    switcher = _Switcher(device, oldId);
    await switcher.open.customStatement(
      "INSERT INTO app_settings VALUES ('mine', 'old data')",
    );
    bridge = FakeDocumentBridge()..sourceZip = sourceZip;
    restore = RestoreService(
      paths: device,
      gc: GcController(),
      bridge: bridge,
      switcher: switcher,
      mutex: OperationMutex(),
    );
  });

  tearDown(() async {
    if (!switcher.closed) await switcher.open.close();
    await source.dispose();
    if (deviceRoot.existsSync()) deviceRoot.deleteSync(recursive: true);
  });

  List<String> datasetIds() => Directory(
    device.datasetsDir,
  ).listSync().map((e) => p.basename(e.path)).toList();

  /// "Next launch": the dead process's database is gone, recovery runs, and the
  /// active dataset must open and be intact.
  Future<RecoveryOutcome> relaunch() async {
    if (!switcher.closed) {
      await switcher.open.close();
      switcher.closed = true;
    }
    final outcome = await recoverInterruptedRestore(device);
    final active = (await ActiveDatasetStore(device).read())!;
    expect(isDatasetIntact(device, active), isTrue);
    final db = openDatasetDatabase(device, active);
    await db.customSelect('SELECT 1').get();
    await db.close();
    expect(File(device.operationJournalFile).existsSync(), isFalse);
    return outcome;
  }

  Future<void> killAt(RestorePhase phase) async {
    restore.phaseHook = (ph) async {
      if (ph == phase) throw SimulatedKill(phase);
    };
    final preview = (await restore.pickAndInspect())!;
    await expectLater(restore.apply(preview), throwsA(isA<SimulatedKill>()));
  }

  group('kill at each phase ends on exactly one intact dataset (T30)', () {
    final expected = {
      RestorePhase.verified: (RecoveryOutcome.none, 'old'),
      RestorePhase.datasetPrepared: (RecoveryOutcome.rolledBack, 'old'),
      RestorePhase.dbClosed: (RecoveryOutcome.rolledBack, 'old'),
      RestorePhase.pointerSwitched: (RecoveryOutcome.completed, 'new'),
      RestorePhase.newOpened: (RecoveryOutcome.completed, 'new'),
    };
    for (final phase in RestorePhase.values) {
      test(phase.name, () async {
        await killAt(phase);
        final (outcome, which) = expected[phase]!;
        expect(await relaunch(), outcome);
        final active = (await ActiveDatasetStore(device).read())!;
        if (which == 'old') {
          expect(active, oldId);
          expect(datasetIds(), [oldId]); // half-made dataset removed
        } else {
          expect(active, isNot(oldId));
          expect(datasetIds(), contains(oldId)); // undo window keeps old
        }
        // Staging leftovers are gone.
        final staged = Directory(device.stagingDir).existsSync()
            ? Directory(device.stagingDir).listSync()
            : <FileSystemEntity>[];
        expect(staged, isEmpty);
      });
    }
  });

  test(
    'killed while the new dataset is half-built (stage preparing)',
    () async {
      final newId = 'half-made';
      Directory(device.databaseDir(newId)).createSync(recursive: true);
      File(device.databaseFile(newId)).writeAsStringSync('partial');
      await RestoreJournal(device).write(
        JournalEntry(
          stage: JournalStage.preparing,
          oldDatasetId: oldId,
          newDatasetId: newId,
          startedAtUtc: DateTime.utc(2026, 12, 6),
        ),
      );
      expect(await relaunch(), RecoveryOutcome.rolledBack);
      expect(datasetIds(), [oldId]);
    },
  );

  test(
    'pointer switched but the new dataset is damaged: back to old',
    () async {
      await killAt(RestorePhase.pointerSwitched);
      final newId = (await ActiveDatasetStore(device).read())!;
      File(device.databaseFile(newId)).writeAsBytesSync([1, 2, 3, 4]);
      expect(await relaunch(), RecoveryOutcome.rolledBack);
      expect((await ActiveDatasetStore(device).read())!, oldId);
      expect(datasetIds(), [oldId]);
    },
  );

  test('journal that cannot be read: nothing is touched', () async {
    File(device.operationJournalFile).writeAsStringSync('{broken');
    expect(
      await recoverInterruptedRestore(device),
      RecoveryOutcome.needsAttention,
    );
    expect(datasetIds(), [oldId]);
    expect(File(device.operationJournalFile).existsSync(), isTrue);
  });

  test('pointer names a third dataset: nothing is deleted', () async {
    await killAt(RestorePhase.datasetPrepared);
    await switcher.closeActive();
    await ActiveDatasetStore(device).write('someone-else');
    final before = datasetIds().toSet();
    expect(
      await recoverInterruptedRestore(device),
      RecoveryOutcome.needsAttention,
    );
    expect(datasetIds().toSet(), before);
  });

  test('no journal: recovery is a no-op', () async {
    expect(await recoverInterruptedRestore(device), RecoveryOutcome.none);
    expect(datasetIds(), [oldId]);
  });

  group('fault injection while reading the backup (T30-T32)', () {
    Future<void> expectUntouched() async {
      expect((await ActiveDatasetStore(device).read())!, oldId);
      expect(datasetIds(), [oldId]);
      expect(Directory(device.stagingDir).listSync(), isEmpty);
      final rows = await switcher.open
          .customSelect(
            'SELECT value_json FROM app_settings WHERE "key" = \'mine\'',
          )
          .get();
      expect(rows, hasLength(1));
    }

    test('no space left while copying', () async {
      bridge.openCopyError = const DocumentBridgeException(
        DocumentFailure.noSpace,
      );
      await expectLater(
        restore.pickAndInspect(),
        throwsA(
          isA<RestoreException>().having(
            (e) => e.failure,
            'f',
            RestoreFailure.noSpace,
          ),
        ),
      );
      await expectUntouched();
    });

    test('connection lost while reading a Drive file', () async {
      bridge.openCopyError = const DocumentBridgeException(DocumentFailure.io);
      await expectLater(
        restore.pickAndInspect(),
        throwsA(
          isA<RestoreException>().having(
            (e) => e.failure,
            'f',
            RestoreFailure.readFailed,
          ),
        ),
      );
      await expectUntouched();
    });

    test('user cancels the copy', () async {
      bridge.openCopyError = const DocumentBridgeException(
        DocumentFailure.cancelled,
      );
      expect(await restore.pickAndInspect(), isNull);
      await expectUntouched();
    });
  });

  group('old dataset cleanup', () {
    Future<String> restoreOnce(DateTime now) async {
      final r = RestoreService(
        paths: device,
        gc: GcController(),
        bridge: bridge,
        switcher: switcher,
        mutex: OperationMutex(),
        clock: () => now,
      );
      final preview = (await r.pickAndInspect())!;
      return (await r.apply(preview)).newDatasetId;
    }

    test('keeps the previous dataset for 7 days, then removes it', () async {
      final at = DateTime.utc(2026, 12, 6);
      final newId = await restoreOnce(at);
      await switcher.closeActive();
      expect(datasetIds().toSet(), {oldId, newId});

      expect(
        await DatasetCleaner(
          device,
          clock: () => at.add(const Duration(days: 6)),
        ).cleanup(),
        isEmpty,
      );
      expect(datasetIds().toSet(), {oldId, newId});

      expect(
        await DatasetCleaner(
          device,
          clock: () => at.add(const Duration(days: 8)),
        ).cleanup(),
        [oldId],
      );
      expect(datasetIds(), [newId]);
    });

    test(
      'removes unrelated leftovers right away but never the active one',
      () async {
        final at = DateTime.utc(2026, 12, 6);
        final newId = await restoreOnce(at);
        await switcher.closeActive();
        Directory(device.datasetDir('orphan')).createSync(recursive: true);
        final removed = await DatasetCleaner(
          device,
          clock: () => at.add(const Duration(days: 1)),
        ).cleanup();
        expect(removed, ['orphan']);
        expect(datasetIds().toSet(), {oldId, newId});
      },
    );

    test(
      'does nothing while a journal exists or the active data is damaged',
      () async {
        await killAt(RestorePhase.datasetPrepared);
        await switcher.closeActive();
        expect(await DatasetCleaner(device).cleanup(), isEmpty);
        await File(device.operationJournalFile).delete();
        File(device.databaseFile(oldId)).writeAsBytesSync([9, 9, 9]);
        expect(await DatasetCleaner(device).cleanup(), isEmpty);
      },
    );

    test('restore_info records the previous dataset', () async {
      final newId = await restoreOnce(DateTime.utc(2026, 12, 6));
      final info =
          jsonDecode(File(device.restoreInfoFile(newId)).readAsStringSync())
              as Map<String, Object?>;
      expect(info['previousDatasetId'], oldId);
    });
  });
}
