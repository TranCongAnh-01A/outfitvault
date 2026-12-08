import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show UpdateKind;
import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/database/media_dao.dart';
import 'package:outfitvault/core/platform/document_bridge.dart';
import 'package:outfitvault/core/storage/gc_controller.dart';
import 'package:outfitvault/core/storage/media_gc.dart';
import 'package:outfitvault/core/storage/thumbnail_service.dart';
import 'package:outfitvault/features/backup/data/backup_service.dart';
import 'package:outfitvault/features/backup/data/export_marker.dart';
import 'package:outfitvault/features/backup/domain/backup_failure.dart';
import 'package:outfitvault/features/backup/domain/backup_manifest.dart';
import 'package:outfitvault/features/backup/domain/backup_reminder.dart';
import 'package:path/path.dart' as p;

import 'backup_test_support.dart';

void main() {
  late TestDataset ds;
  late GcController gc;
  late FakeDocumentBridge bridge;
  late FakeShareLauncher share;
  late BackupService service;

  Future<void> setUpService({int mediaCount = 3}) async {
    ds = await TestDataset.create(mediaCount: mediaCount);
    gc = GcController();
    bridge = FakeDocumentBridge();
    share = FakeShareLauncher();
    service = BackupService(
      paths: ds.paths,
      datasetId: ds.datasetId,
      db: ds.db,
      gc: gc,
      bridge: bridge,
      shareLauncher: share,
    );
  }

  tearDown(() => ds.dispose());

  Archive readZip(File zip) {
    final input = InputFileStream(zip.path);
    addTearDown(input.close);
    return ZipDecoder().decodeStream(input);
  }

  List<String> leftovers() {
    final dir = Directory(ds.paths.exportTmpDir);
    if (!dir.existsSync()) return [];
    return [
      for (final e in dir.listSync(recursive: true))
        if (e is File) p.relative(e.path, from: dir.path),
    ];
  }

  group('createArchive (T19, T20, PR-06 "xong khi")', () {
    setUp(() => setUpService());

    test('ZIP has manifest, database and every media, nothing else', () async {
      final a = await service.createArchive();
      final archive = readZip(a.zip);
      final names = {
        for (final e in archive)
          if (e.isFile) e.name,
      };
      expect(names, {
        'manifest.json',
        'database/outfitvault.sqlite',
        for (final m in a.manifest.files)
          if (m.path.startsWith('media/')) m.path,
      });
      expect(names.where((n) => n.startsWith('media/')), hasLength(3));
      for (final n in names) {
        expect(n.contains('wal'), isFalse);
        expect(n.contains('thumbnail'), isFalse);
        expect(n.contains('marker'), isFalse);
        expect(n.contains('restore_info'), isFalse);
        expect(n.startsWith('/'), isFalse);
        expect(n.contains(ds.root.path), isFalse);
      }
    });

    test('manifest is correct and hashes match the stored bytes', () async {
      final a = await service.createArchive();
      final archive = readZip(a.zip);
      final manifest = BackupManifest.parse(
        String.fromCharCodes(archive.findFile('manifest.json')!.readBytes()!),
      );
      expect(manifest.formatVersion, 1);
      expect(manifest.sourceDatasetId, ds.datasetId);
      expect(manifest.counts.outfits, 1);
      expect(manifest.counts.media, 3);
      expect(manifest.dataRevision, await ds.db.currentRevision());
      for (final f in manifest.files) {
        final bytes = archive.findFile(f.path)!.readBytes()!;
        expect(bytes.length, f.bytes);
        expect(sha256.convert(bytes).toString(), f.sha256);
      }
      // No absolute paths anywhere in the manifest.
      expect(a.manifest.encode().contains(ds.root.path), isFalse);
    });

    test('SQLite uses DEFLATE and media use STORE', () async {
      final a = await service.createArchive();
      final archive = readZip(a.zip);
      expect(
        archive.findFile('database/outfitvault.sqlite')!.compression,
        CompressionType.deflate,
      );
      final media = archive.where((e) => e.name.startsWith('media/'));
      expect(media, isNotEmpty);
      for (final e in media) {
        expect(e.compression, CompressionType.none);
      }
    });

    test('file name follows the spec pattern', () async {
      final a = await service.createArchive();
      expect(
        a.fileName,
        matches(
          RegExp(r'^OutfitVault_\d{4}-\d\d-\d\d_\d{6}_[0-9a-f]{8}\.zip$'),
        ),
      );
    });

    test('leaves only the finished ZIP in export_tmp, GC resumed', () async {
      final a = await service.createArchive();
      expect(leftovers(), [a.fileName]);
      expect(gc.isPaused, isFalse);
      expect(service.mutex.isHeld, isFalse);
    });

    test('hundreds of media files still work (T20)', () async {
      await ds.addOutfitWithMedia(550, outfitId: 'big');
      final a = await service.createArchive();
      expect(a.manifest.counts.media, 553);
      expect(
        readZip(a.zip).where((e) => e.name.startsWith('media/')),
        hasLength(553),
      );
    });
  });

  group('failures leave no trace', () {
    setUp(() => setUpService());

    test('missing media file refuses the backup, GC resumed', () async {
      File(
        ds.paths.resolveMedia(ds.datasetId, 'media/m-outfit-0-1.jpg'),
      ).deleteSync();
      await expectLater(
        service.createArchive(),
        throwsA(
          isA<BackupException>().having(
            (e) => e.failure,
            'failure',
            BackupFailure.missingMedia,
          ),
        ),
      );
      expect(leftovers(), isEmpty);
      expect(gc.isPaused, isFalse);
      expect(service.mutex.isHeld, isFalse);
    });

    test('media bytes that differ from the database row are refused', () async {
      File(
        ds.paths.resolveMedia(ds.datasetId, 'media/m-outfit-0-0.jpg'),
      ).writeAsBytesSync([1, 2, 3]);
      await expectLater(
        service.createArchive(),
        throwsA(isA<BackupException>()),
      );
      expect(leftovers(), isEmpty);
      expect(gc.isPaused, isFalse);
    });

    test('an error inside the build still resumes GC', () async {
      service.afterSnapshotHook = () async => throw StateError('boom');
      await expectLater(
        service.createArchive(),
        throwsA(isA<BackupException>()),
      );
      expect(gc.isPaused, isFalse);
      expect(leftovers(), isEmpty);
    });
  });

  group('operation mutex', () {
    setUp(() => setUpService());

    test('a second backup while one runs is refused', () async {
      final gate = Completer<void>();
      service.afterSnapshotHook = () => gate.future;
      final first = service.createArchive();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await expectLater(
        service.createArchive(),
        throwsA(
          isA<BackupException>().having(
            (e) => e.failure,
            'failure',
            BackupFailure.busy,
          ),
        ),
      );
      gate.complete();
      await first;
      // The lock is free again afterwards.
      await service.createArchive();
    });
  });

  group('GC and concurrent edits (T48, T49)', () {
    setUp(() => setUpService());

    test('deleting the outfit after the snapshot keeps its media in the ZIP; '
        'GC removes it only after the backup ends', () async {
      final dao = MediaDao(ds.db);
      final collector = MediaGarbageCollector(
        paths: ds.paths,
        datasetId: ds.datasetId,
        dao: dao,
        controller: gc,
        thumbnails: ThumbnailService(
          paths: ds.paths,
          datasetId: ds.datasetId,
          dao: dao,
        ),
      );
      service.afterSnapshotHook = () async {
        await ds.db.customStatement("DELETE FROM outfits WHERE id='outfit-0'");
        final report = await collector.collect();
        expect(report.skipped, isTrue); // paused
      };
      final a = await service.createArchive();
      expect(a.manifest.counts.media, 3);
      expect(
        readZip(a.zip).where((e) => e.name.startsWith('media/')),
        hasLength(3),
      );
      // After the backup the media are unreferenced and collectable.
      final report = await collector.collect();
      expect(report.removedMediaRows, 3);
    });

    test(
      'editing during the build does not block and is not in the ZIP',
      () async {
        final before = await ds.db.currentRevision();
        service.afterSnapshotHook = ds.edit; // revision before+1 after snapshot
        final a = await service.createArchive();
        expect(a.revision, before);
        expect(await ds.db.currentRevision(), greaterThan(before));
      },
    );
  });

  group('exportWithPicker (T21, T33, T41)', () {
    setUp(() => setUpService());

    test('success writes the marker with the snapshot revision', () async {
      final before = await ds.db.currentRevision();
      final dest = File(p.join(ds.root.path, 'out.zip'));
      bridge.destination = dest;
      final r = (await service.exportWithPicker())!;
      expect(r.revision, before);
      expect(r.markerWritten, isTrue);
      expect(dest.lengthSync(), r.bytes);
      final marker = await service.markers.read(ds.datasetId);
      expect(marker!.revision, before);
      expect(marker.filename, r.fileName);
      expect(leftovers(), isEmpty); // temp ZIP removed
      expect(gc.isPaused, isFalse);
    });

    test('marker keeps snapshot revision when data changes while writing '
        '(T41)', () async {
      final r100 = await ds.db.currentRevision();
      bridge.duringCopy = ds.edit; // revision moves while provider writes
      final r = (await service.exportWithPicker())!;
      expect(r.revision, r100);
      final overview = await service.loadOverview();
      expect(overview.revision, greaterThan(r100));
      expect(overview.status.state, BackupState.changedSinceBackup);
    });

    test('cancelled picker: no marker, no temp files, not an error', () async {
      bridge.createUri = null;
      expect(await service.exportWithPicker(), isNull);
      expect(await service.markers.read(ds.datasetId), isNull);
      expect(leftovers(), isEmpty);
      expect(bridge.copied, isEmpty);
    });

    test('copy cancelled: no marker', () async {
      bridge.copyError = const DocumentBridgeException(
        DocumentFailure.cancelled,
      );
      expect(await service.exportWithPicker(), isNull);
      expect(await service.markers.read(ds.datasetId), isNull);
      expect(leftovers(), isEmpty);
    });

    for (final c in {
      DocumentFailure.provider: BackupFailure.writeFailed,
      DocumentFailure.io: BackupFailure.writeFailed,
      DocumentFailure.noSpace: BackupFailure.noSpace,
      DocumentFailure.permissionDenied: BackupFailure.permissionDenied,
    }.entries) {
      test(
        'provider failure ${c.key.name}: no marker, friendly error',
        () async {
          bridge.copyError = DocumentBridgeException(c.key);
          await expectLater(
            service.exportWithPicker(),
            throwsA(
              isA<BackupException>().having((e) => e.failure, 'f', c.value),
            ),
          );
          expect(await service.markers.read(ds.datasetId), isNull);
          expect(leftovers(), isEmpty);
          expect(gc.isPaused, isFalse);
          expect(service.mutex.isHeld, isFalse);
        },
      );
    }

    test(
      'destination byte count differs: treated as failed, no marker',
      () async {
        bridge.reportedBytes = 5;
        await expectLater(
          service.exportWithPicker(),
          throwsA(isA<BackupException>()),
        );
        expect(await service.markers.read(ds.datasetId), isNull);
      },
    );

    test('a failed export keeps the previous marker', () async {
      await service.exportWithPicker();
      final first = (await service.markers.read(ds.datasetId))!;
      await ds.edit();
      bridge.copyError = const DocumentBridgeException(DocumentFailure.io);
      await expectLater(
        service.exportWithPicker(),
        throwsA(isA<BackupException>()),
      );
      final after = (await service.markers.read(ds.datasetId))!;
      expect(after.revision, first.revision);
    });
  });

  group('share', () {
    setUp(() => setUpService());

    test(
      'shares a ZIP from the share folder and never writes a marker',
      () async {
        final a = await service.shareBackup();
        expect(share.shared, [a.zip.path]);
        expect(p.basename(p.dirname(a.zip.path)), 'share');
        expect(a.zip.existsSync(), isTrue);
        expect(await service.markers.read(ds.datasetId), isNull);
      },
    );

    test(
      'launcher failure removes the file and reports a friendly error',
      () async {
        share.error = StateError('no app');
        await expectLater(
          service.shareBackup(),
          throwsA(
            isA<BackupException>().having(
              (e) => e.failure,
              'f',
              BackupFailure.shareUnavailable,
            ),
          ),
        );
        expect(leftovers(), isEmpty);
      },
    );

    test('PH-10: chia sẻ lần nữa thì xoá file ZIP chia sẻ cũ', () async {
      final a = await service.shareBackup();
      final b = await service.shareBackup();
      expect(a.zip.existsSync(), isFalse);
      expect(b.zip.existsSync(), isTrue);
      expect(
        Directory(p.dirname(b.zip.path)).listSync().whereType<File>(),
        hasLength(1),
      );
    });

    test('old shared files are removed after the TTL', () async {
      final a = await service.shareBackup();
      a.zip.setLastModifiedSync(
        DateTime.now().subtract(const Duration(days: 2)),
      );
      await service.cleanTemporaryFiles();
      expect(a.zip.existsSync(), isFalse);
    });
  });

  group('overview and marker', () {
    setUp(() => setUpService());

    test('counts, never-backed-up, then up to date, then changed', () async {
      var o = await service.loadOverview();
      expect(o.outfits, 1);
      expect(o.images, 3);
      expect(o.status.state, BackupState.neverBackedUp);

      await service.exportWithPicker();
      o = await service.loadOverview();
      expect(o.status.state, BackupState.upToDate);

      await ds.edit();
      o = await service.loadOverview();
      expect(o.status.state, BackupState.changedSinceBackup);
    });

    test(
      'watchOverview follows writes after an export (UX2-01: no stale counts)',
      () async {
        await service.exportWithPicker();
        final it = StreamIterator(service.watchOverview());
        addTearDown(it.cancel);
        expect(await it.moveNext().timeout(const Duration(seconds: 5)), isTrue);
        expect(it.current.outfits, 1);
        expect(it.current.status.state, BackupState.upToDate);

        // A repository-style write (drift API) deletes the outfit.
        await ds.db.customUpdate(
          'DELETE FROM outfits',
          updates: {ds.db.outfits},
          updateKind: UpdateKind.delete,
        );
        expect(await it.moveNext().timeout(const Duration(seconds: 5)), isTrue);
        expect(it.current.outfits, 0);
        expect(it.current.status.state, BackupState.changedSinceBackup);
      },
    );

    test(
      'PH-07: vừa khôi phục, chưa sửa gì thì coi như đã có bản sao lưu',
      () async {
        final rev = await ds.db.currentRevision();
        final created = DateTime.utc(2026, 12, 1, 8, 30);
        File(ds.paths.restoreInfoFile(ds.datasetId)).writeAsStringSync(
          jsonEncode({
            'version': 1,
            'backupCreatedAtUtc': created.toIso8601String(),
            'backupDataRevision': rev,
          }),
        );
        var o = await service.loadOverview();
        expect(o.status.state, BackupState.restoredUnchanged);
        expect(o.status.restoredFrom!.backupCreatedAt, created);
        expect(o.status.marker, isNull);
        expect(
          shouldRemindBackup(
            status: o.status,
            itemCount: 50,
            now: DateTime.now(),
          ),
          isFalse,
        );

        // Changed after the restore: no backup holds it any more.
        await ds.edit();
        o = await service.loadOverview();
        expect(o.status.state, BackupState.neverBackedUp);

        // An export from this device wins over the restore origin.
        await service.exportWithPicker();
        o = await service.loadOverview();
        expect(o.status.state, BackupState.upToDate);
      },
    );

    test('PH-07: restore_info hỏng thì vẫn báo chưa sao lưu', () async {
      File(
        ds.paths.restoreInfoFile(ds.datasetId),
      ).writeAsStringSync('{"backupDataRevision": "x"}');
      final o = await service.loadOverview();
      expect(o.status.state, BackupState.neverBackedUp);
    });

    test('a corrupt marker reads as never backed up', () async {
      File(ds.paths.exportMarkerFile(ds.datasetId)).writeAsStringSync('{bad');
      expect(await service.markers.read(ds.datasetId), isNull);
      final o = await service.loadOverview();
      expect(o.status.state, BackupState.neverBackedUp);
    });

    test('writing the marker does not change data_revision (T44)', () async {
      final before = await ds.db.currentRevision();
      await service.markers.write(
        ds.datasetId,
        ExportMarker(
          revision: before,
          exportedAt: DateTime.now(),
          filename: 'x.zip',
        ),
      );
      expect(await ds.db.currentRevision(), before);
    });
  });
}
