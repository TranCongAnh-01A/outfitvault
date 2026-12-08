import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/features/backup/data/operation_mutex.dart';
import 'package:outfitvault/core/database/app_database.dart';
import 'package:outfitvault/core/database/connection.dart';
import 'package:outfitvault/core/platform/document_bridge.dart';
import 'package:outfitvault/core/storage/dataset_paths.dart';
import 'package:outfitvault/core/storage/gc_controller.dart';
import 'package:outfitvault/features/backup/data/backup_archive_reader.dart';
import 'package:outfitvault/features/backup/data/backup_service.dart';
import 'package:outfitvault/features/backup/data/export_marker.dart';
import 'package:outfitvault/features/backup/data/restore_service.dart';
import 'package:outfitvault/features/backup/domain/restore_failure.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as raw;

import 'backup_test_support.dart';

/// Stands in for bootstrap: tracks which dataset is open on the "device".
class FakeSwitcher implements DatasetSwitcher {
  FakeSwitcher(this.paths, this.initial) {
    open = openDatasetDatabase(paths, initial);
    openId = initial;
  }

  final DatasetPaths paths;
  final String initial;
  late AppDatabase open;
  String? openId;
  bool closed = false;
  Object? failOpenFor;
  final log = <String>[];

  @override
  Future<void> closeActive() async {
    log.add('close');
    if (!closed) await open.close();
    closed = true;
    openId = null;
  }

  @override
  Future<void> openDataset(String id) async {
    log.add('open:$id');
    if (!closed) await open.close();
    if (failOpenFor == id) throw StateError('cannot open');
    open = openDatasetDatabase(paths, id);
    await open.customSelect('SELECT 1').get();
    closed = false;
    openId = id;
  }
}

void main() {
  late TestDataset source; // the phone the backup came from
  late File sourceZip;
  late Map<String, Object?> baseManifest;
  late Directory deviceRoot; // "fresh install" with its own dataset
  late DatasetPaths device;
  late FakeSwitcher switcher;
  late FakeDocumentBridge bridge;
  late OperationMutex mutex;
  late RestoreService restore;
  late String oldId;

  Future<RestoreService> build({
    BackupArchiveReader reader = const BackupArchiveReader(),
  }) async {
    return RestoreService(
      paths: device,
      gc: GcController(),
      bridge: bridge,
      switcher: switcher,
      mutex: mutex,
      reader: reader,
    );
  }

  setUp(() async {
    source = await TestDataset.create(mediaCount: 3);
    final backup = BackupService(
      paths: source.paths,
      datasetId: source.datasetId,
      db: source.db,
      gc: GcController(),
      bridge: FakeDocumentBridge(),
    );
    final artifact = await backup.createArchive();
    sourceZip = File(p.join(source.root.path, 'source.zip'))
      ..writeAsBytesSync(artifact.zip.readAsBytesSync());
    baseManifest = artifact.manifest.toJson();

    deviceRoot = Directory.systemTemp.createTempSync('ov_device');
    device = DatasetPaths(deviceRoot.path);
    oldId = await ActiveDatasetStore(device).readOrCreate();
    switcher = FakeSwitcher(device, oldId);
    // The current phone has its own (different) data and a marker.
    await switcher.open.customStatement(
      "INSERT INTO app_settings VALUES ('mine', 'old data')",
    );
    await ExportMarkerStore(device).write(
      oldId,
      ExportMarker(
        revision: 1,
        exportedAt: DateTime.utc(2026, 1, 1),
        filename: 'old.zip',
      ),
    );
    bridge = FakeDocumentBridge()..sourceZip = sourceZip;
    mutex = OperationMutex();
    restore = await build();
  });

  tearDown(() async {
    if (!switcher.closed) await switcher.open.close();
    await source.dispose();
    if (deviceRoot.existsSync()) deviceRoot.deleteSync(recursive: true);
  });

  Future<String> activeId() async => (await ActiveDatasetStore(device).read())!;

  Future<void> expectRefused(
    RestoreFailure failure, {
    BackupArchiveReader? reader,
    RestoreFailure? alsoAccept,
  }) async {
    final service = reader == null ? restore : await build(reader: reader);
    await expectLater(
      service.pickAndInspect(),
      throwsA(
        isA<RestoreException>().having(
          (e) => e.failure,
          'failure',
          anyOf(failure, alsoAccept ?? failure),
        ),
      ),
    );
    // Nothing changed: same active dataset, same data, staging gone, lock free.
    expect(await activeId(), oldId);
    expect(switcher.closed, isFalse);
    final rows = await switcher.open
        .customSelect(
          "SELECT value_json FROM app_settings WHERE \"key\" = 'mine'",
        )
        .get();
    expect(rows, hasLength(1));
    expect(
      Directory(
        device.stagingDir,
      ).listSync().where((e) => p.basename(e.path).startsWith('restore_')),
      isEmpty,
    );
    expect(mutex.isHeld, isFalse);
    expect(Directory(device.datasetsDir).listSync(), hasLength(1));
  }

  group('roundtrip (T23, T42)', () {
    test('restores into a NEW dataset and switches to it', () async {
      final preview = (await restore.pickAndInspect())!;
      expect(preview.manifest.counts.outfits, 1);
      expect(preview.manifest.counts.media, 3);
      expect(mutex.isHeld, isTrue); // held while the preview is open

      final result = await restore.apply(preview);
      expect(result.oldDatasetId, oldId);
      expect(result.newDatasetId, isNot(oldId));
      expect(await activeId(), result.newDatasetId);
      expect(switcher.openId, result.newDatasetId);
      expect(switcher.log, ['close', 'open:${result.newDatasetId}']);

      // Data, revision and every media file match the snapshot.
      final db = switcher.open;
      final outfits = await db.customSelect('SELECT id FROM outfits').get();
      expect(outfits, hasLength(1));
      expect(await db.currentRevision(), preview.manifest.dataRevision);
      for (final m in preview.manifest.files.where(
        (f) => f.path.startsWith('media/'),
      )) {
        final f = File(device.resolveMedia(result.newDatasetId, m.path));
        expect(sha256.convert(f.readAsBytesSync()).toString(), m.sha256);
      }

      // New dataset has restore_info and no marker; the old one is untouched.
      final info =
          jsonDecode(
                File(
                  device.restoreInfoFile(result.newDatasetId),
                ).readAsStringSync(),
              )
              as Map<String, Object?>;
      expect(info['sourceBackupId'], preview.manifest.backupId);
      expect(
        File(device.exportMarkerFile(result.newDatasetId)).existsSync(),
        isFalse,
      );
      expect(Directory(device.datasetDir(oldId)).existsSync(), isTrue);
      expect(await ExportMarkerStore(device).read(oldId), isNotNull);

      // Staging and lock are released.
      expect(preview.stagingRoot.existsSync(), isFalse);
      expect(mutex.isHeld, isFalse);
    });

    test('cancelling the picker changes nothing', () async {
      bridge.openUri = null;
      expect(await restore.pickAndInspect(), isNull);
      expect(await activeId(), oldId);
      expect(mutex.isHeld, isFalse);
    });

    test('hủy preview (T29): staging removed, data unchanged', () async {
      final preview = (await restore.pickAndInspect())!;
      await restore.discard(preview);
      expect(preview.stagingRoot.existsSync(), isFalse);
      expect(await activeId(), oldId);
      expect(switcher.log, isEmpty);
      expect(mutex.isHeld, isFalse);
      await expectLater(
        restore.apply(preview),
        throwsA(isA<RestoreException>()),
      );
    });

    test('a second operation is refused while a preview is open', () async {
      final preview = (await restore.pickAndInspect())!;
      await expectLater(
        restore.pickAndInspect(),
        throwsA(
          isA<RestoreException>().having(
            (e) => e.failure,
            'f',
            RestoreFailure.busy,
          ),
        ),
      );
      await restore.discard(preview);
    });
  });

  group('schema versions (UX3-11)', () {
    /// The source backup turned back into what a v1 app would have written:
    /// no "Váy/Đầm"/"Mũ", seven categories at 0..6, `user_version` 1.
    Map<String, List<int>> v1Entries() {
      final files = readZipEntries(sourceZip)..remove('manifest.json');
      final dbFile = File(p.join(source.root.path, 'v1.sqlite'))
        ..writeAsBytesSync(files['database/outfitvault.sqlite']!);
      final v1 = raw.sqlite3.open(dbFile.path);
      v1.execute("DELETE FROM categories WHERE id IN ('cat-dress', 'cat-hat')");
      const order = [
        'cat-top',
        'cat-jacket',
        'cat-bottom',
        'cat-shoes',
        'cat-accessory',
        'cat-bag',
        'cat-other',
      ];
      for (var i = 0; i < order.length; i++) {
        v1.execute('UPDATE categories SET sort_order = ? WHERE id = ?', [
          i,
          order[i],
        ]);
      }
      v1.execute('PRAGMA user_version = 1');
      v1.close();
      files['database/outfitvault.sqlite'] = dbFile.readAsBytesSync();
      return files;
    }

    int revisionOf(List<int> dbBytes) {
      final f = File(p.join(source.root.path, 'rev.sqlite'))
        ..writeAsBytesSync(dbBytes);
      final db = raw.sqlite3.open(f.path);
      try {
        return db
                .select('SELECT data_revision FROM dataset_meta')
                .first
                .values
                .first!
            as int;
      } finally {
        db.close();
        f.deleteSync();
      }
    }

    test('a backup made by this app is schema 2 with nine categories', () {
      expect(baseManifest['databaseSchemaVersion'], 2);
      final files = readZipEntries(sourceZip);
      final f = File(p.join(source.root.path, 'v2.sqlite'))
        ..writeAsBytesSync(files['database/outfitvault.sqlite']!);
      final db = raw.sqlite3.open(f.path);
      addTearDown(db.close);
      expect(db.select('PRAGMA user_version').first.values.first, 2);
      expect(
        db.select('SELECT count(*) AS c FROM categories').first['c'],
        defaultCategories.length,
      );
    });

    test('a schema 1 backup restores, gains the new categories, keeps the '
        'data and stays "restored, unchanged"', () async {
      final files = v1Entries();
      final revision = revisionOf(files['database/outfitvault.sqlite']!);
      bridge.sourceZip = craftZip(
        File(p.join(source.root.path, 'v1.zip')),
        files: files,
        baseManifest: baseManifest,
        manifestPatch: {'databaseSchemaVersion': 1, 'dataRevision': revision},
      );

      final preview = (await restore.pickAndInspect())!;
      expect(preview.manifest.databaseSchemaVersion, 1);
      final result = await restore.apply(preview);
      expect(await activeId(), result.newDatasetId);

      final db = switcher.open;
      final cats = await db
          .customSelect('SELECT id FROM categories ORDER BY sort_order')
          .get();
      expect(
        [for (final c in cats) c.read<String>('id')],
        [for (final c in defaultCategories) c.id],
      );
      expect(
        await db.customSelect('SELECT id FROM outfits').get(),
        hasLength(1),
      );
      expect(
        await db.customSelect('SELECT id FROM media_assets').get(),
        hasLength(3),
      );
      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.data.values.single, 2);
      // The upgrade did not count as a change (PH-07 state survives).
      expect(await db.currentRevision(), revision);
      final overview = await BackupService(
        paths: device,
        datasetId: result.newDatasetId,
        db: db,
        gc: GcController(),
        bridge: FakeDocumentBridge(),
      ).loadOverview();
      expect(overview.status.state, BackupState.restoredUnchanged);
    });

    test('a schema 2 backup restores into this app', () async {
      final preview = (await restore.pickAndInspect())!;
      expect(preview.manifest.databaseSchemaVersion, 2);
      final result = await restore.apply(preview);
      final db = switcher.open;
      expect(
        await db.customSelect('SELECT id FROM categories').get(),
        hasLength(defaultCategories.length),
      );
      expect(await db.currentRevision(), preview.manifest.dataRevision);
      expect(await activeId(), result.newDatasetId);
    });

    test('an app that only knows schema 1 asks to be updated for a schema 2 '
        'backup', () async {
      await expectRefused(
        RestoreFailure.needsAppUpdate,
        reader: const BackupArchiveReader(currentSchemaVersion: 1),
      );
    });
  });

  group('refuses bad backups, data untouched', () {
    Map<String, List<int>> entries() =>
        readZipEntries(sourceZip)..remove('manifest.json');

    void useZip(
      Map<String, List<int>> files, {
      Map<String, Object?> patch = const {},
      bool keepFileList = false,
    }) {
      bridge.sourceZip = craftZip(
        File(p.join(source.root.path, 'crafted.zip')),
        files: files,
        baseManifest: baseManifest,
        manifestPatch: patch,
        keepFileList: keepFileList,
      );
    }

    test('not a zip (T24)', () async {
      final junk = File(p.join(source.root.path, 'junk.zip'))
        ..writeAsStringSync('hello');
      bridge.sourceZip = junk;
      await expectRefused(RestoreFailure.notABackup);
    });

    test('media bytes changed after hashing (T24)', () async {
      final files = entries();
      final key = files.keys.firstWhere((k) => k.startsWith('media/'));
      files[key] = [...files[key]!]..[0] ^= 0xFF;
      useZip(files, keepFileList: true); // manifest keeps the old hashes
      await expectRefused(RestoreFailure.corrupt);
    });

    test('a media file listed in the manifest is missing (T24)', () async {
      final files = entries();
      files.remove(files.keys.firstWhere((k) => k.startsWith('media/')));
      useZip(files, keepFileList: true);
      await expectRefused(RestoreFailure.corrupt);
    });

    for (final name in [
      '../evil.jpg',
      'media/../../evil.jpg',
      '/etc/evil.jpg',
      r'media\evil.jpg',
      'evil.sh',
      'media/sub/x.jpg',
      'database/outfitvault.sqlite-wal',
    ]) {
      test('unsafe entry name "$name" (T25)', () async {
        useZip(entries()..[name] = [1, 2, 3], keepFileList: true);
        // Windows hosts turn a backslash into a plain "/" before we see it;
        // the extra file is then refused as not being in the manifest.
        await expectRefused(
          RestoreFailure.unsafe,
          alsoAccept: name.contains(r'\') ? RestoreFailure.corrupt : null,
        );
      });
    }

    test('a duplicate name cannot smuggle different bytes (T25)', () async {
      final files = entries();
      final key = files.keys.firstWhere((k) => k.startsWith('media/'));
      bridge.sourceZip = craftZip(
        File(p.join(source.root.path, 'dup.zip')),
        files: files,
        baseManifest: baseManifest,
        keepFileList: true,
        extraEntries: [
          MapEntry(key, [9, 9, 9]),
        ],
      );
      await expectRefused(RestoreFailure.corrupt);
    });

    test('too many entries / oversize media (T26)', () async {
      await expectRefused(
        RestoreFailure.unsafe,
        reader: const BackupArchiveReader(limits: ArchiveLimits(maxEntries: 2)),
      );
      await expectRefused(
        RestoreFailure.tooLarge,
        reader: const BackupArchiveReader(
          limits: ArchiveLimits(maxMediaBytes: 100),
        ),
      );
      await expectRefused(
        RestoreFailure.tooLarge,
        reader: const BackupArchiveReader(
          limits: ArchiveLimits(maxZipBytes: 100),
        ),
      );
    });

    test('newer schema / app version / format (T27)', () async {
      for (final patch in [
        {'databaseSchemaVersion': AppDatabase.currentSchemaVersion + 1},
        {'minAppVersion': '9.0.0'},
        {'formatVersion': 2},
      ]) {
        useZip(entries(), patch: patch);
        await expectRefused(RestoreFailure.needsAppUpdate);
      }
    });

    test('schema version the app has no dump for is refused', () async {
      useZip(entries(), patch: {'databaseSchemaVersion': 0});
      // 0 fails manifest validation (version out of range) -> not a backup.
      await expectRefused(RestoreFailure.notABackup);
    });

    test('foreign table in the database (T36)', () async {
      final files = entries();
      final dbFile = File(p.join(source.root.path, 'evil.sqlite'))
        ..writeAsBytesSync(files['database/outfitvault.sqlite']!);
      final evil = raw.sqlite3.open(dbFile.path);
      evil.execute('CREATE TABLE evil (x TEXT)');
      evil.close();
      files['database/outfitvault.sqlite'] = dbFile.readAsBytesSync();
      useZip(files);
      await expectRefused(RestoreFailure.unsafe);
    });

    test('foreign trigger in the database (T36)', () async {
      final files = entries();
      final dbFile = File(p.join(source.root.path, 'evil.sqlite'))
        ..writeAsBytesSync(files['database/outfitvault.sqlite']!);
      final evil = raw.sqlite3.open(dbFile.path);
      evil.execute(
        'CREATE TRIGGER evil AFTER INSERT ON outfits BEGIN SELECT 1; END',
      );
      evil.close();
      files['database/outfitvault.sqlite'] = dbFile.readAsBytesSync();
      useZip(files);
      await expectRefused(RestoreFailure.unsafe);
    });

    test('database that is not SQLite, with a matching hash (T31)', () async {
      final files = entries()
        ..['database/outfitvault.sqlite'] = List.filled(5000, 7);
      useZip(files);
      await expectRefused(RestoreFailure.corrupt);
    });

    test('manifest revision differs from the database (T24)', () async {
      useZip(entries(), patch: {'dataRevision': 999});
      await expectRefused(RestoreFailure.corrupt);
    });

    test('manifest counts differ from the database', () async {
      useZip(
        entries(),
        patch: {
          'counts': {'outfits': 5, 'products': 0, 'media': 3},
        },
      );
      await expectRefused(RestoreFailure.corrupt);
    });

    test(
      'read failure while copying (T32): friendly error, data kept',
      () async {
        bridge.openCopyError = const DocumentBridgeException(
          DocumentFailure.io,
        );
        await expectRefused(RestoreFailure.readFailed);
      },
    );
  });

  group('apply failures roll back (T31)', () {
    test(
      'new dataset cannot be opened: pointer back to old, new removed',
      () async {
        final failing = _FailingSwitcher(switcher);
        final service = RestoreService(
          paths: device,
          gc: GcController(),
          bridge: bridge,
          switcher: failing,
          mutex: mutex,
        );
        final preview = (await service.pickAndInspect())!;
        await expectLater(
          service.apply(preview),
          throwsA(
            isA<RestoreException>().having(
              (e) => e.failure,
              'f',
              RestoreFailure.activationFailed,
            ),
          ),
        );
        expect(await activeId(), oldId);
        expect(Directory(device.datasetsDir).listSync(), hasLength(1));
        expect(failing.log.last, 'open:$oldId'); // old data reopened
        expect(mutex.isHeld, isFalse);
      },
    );

    for (final phase in RestorePhase.values) {
      test(
        'crash-like failure at ${phase.name} leaves one intact dataset',
        () async {
          restore.phaseHook = (ph) async {
            if (ph == phase) throw StateError('injected');
          };
          final preview = (await restore.pickAndInspect())!;
          await expectLater(
            restore.apply(preview),
            throwsA(isA<RestoreException>()),
          );
          expect(await activeId(), oldId);
          expect(Directory(device.datasetsDir).listSync(), hasLength(1));
          // Old data still readable (reopened by the rollback when it was closed).
          final rows = await switcher.open
              .customSelect(
                "SELECT value_json FROM app_settings WHERE \"key\" = 'mine'",
              )
              .get();
          expect(rows, hasLength(1));
          expect(mutex.isHeld, isFalse);
          expect(preview.stagingRoot.existsSync(), isFalse);
        },
      );
    }

    test('staged bytes changed after the preview are refused', () async {
      final preview = (await restore.pickAndInspect())!;
      final db = File(
        p.join(preview.payloadDir.path, 'database', 'outfitvault.sqlite'),
      );
      final bytes = db.readAsBytesSync();
      bytes[bytes.length - 1] ^= 0xFF;
      db.writeAsBytesSync(bytes);
      await expectLater(
        restore.apply(preview),
        throwsA(
          isA<RestoreException>().having(
            (e) => e.failure,
            'f',
            RestoreFailure.corrupt,
          ),
        ),
      );
      expect(await activeId(), oldId);
      expect(switcher.log, isEmpty); // old database was never closed
    });

    test('a preview that is not the current one is refused', () async {
      final preview = (await restore.pickAndInspect())!;
      final other = RestorePreview(
        token: 'other',
        manifest: preview.manifest,
        totalBytes: 1,
        stagingRoot: preview.stagingRoot,
        payloadDir: preview.payloadDir,
      );
      await expectLater(
        restore.apply(other),
        throwsA(
          isA<RestoreException>().having(
            (e) => e.failure,
            'f',
            RestoreFailure.sessionExpired,
          ),
        ),
      );
      await restore.discard(preview);
    });
  });
}

/// Switcher whose `openDataset` fails for any dataset except the old one.
class _FailingSwitcher implements DatasetSwitcher {
  _FailingSwitcher(this.inner);
  final FakeSwitcher inner;
  final log = <String>[];

  @override
  Future<void> closeActive() {
    log.add('close');
    return inner.closeActive();
  }

  @override
  Future<void> openDataset(String id) async {
    log.add('open:$id');
    if (id != inner.initial) throw StateError('cannot open new');
    inner.failOpenFor = null;
    await inner.openDataset(id);
  }
}
