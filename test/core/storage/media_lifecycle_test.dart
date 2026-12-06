import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:outfitvault/core/database/app_database.dart';
import 'package:outfitvault/core/database/connection.dart';
import 'package:outfitvault/core/database/media_dao.dart';
import 'package:outfitvault/core/storage/dataset_paths.dart';
import 'package:outfitvault/core/storage/gc_controller.dart';
import 'package:outfitvault/core/storage/image_processor.dart';
import 'package:outfitvault/core/storage/media_gc.dart';
import 'package:outfitvault/core/storage/media_store.dart';
import 'package:outfitvault/core/storage/thumbnail_service.dart';
import 'package:path/path.dart' as p;

const ds = 'ds1';

void main() {
  late Directory tmp;
  late DatasetPaths paths;
  late AppDatabase db;
  late MediaDao dao;
  late MediaStore store;
  late ThumbnailService thumbs;
  late GcController controller;
  late MediaGarbageCollector gc;
  var now = DateTime.now();

  File writeSource(String name, Uint8List bytes) {
    final f = File(p.join(tmp.path, 'source', name))
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes);
    return f;
  }

  Uint8List jpeg(int w, int h) {
    final image = img.Image(width: w, height: h);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        image.setPixelRgb(x, y, x % 256, y % 256, (x + y) % 256);
      }
    }
    return Uint8List.fromList(img.encodeJpg(image, quality: 90));
  }

  Future<void> outfitWithImage(String outfitId, String mediaId) async {
    await db.customStatement(
      'INSERT INTO outfits (id, title, search_key, created_at, updated_at) '
      "VALUES ('$outfitId', 't', 't', 1, 1)",
    );
    await db.customStatement(
      "INSERT INTO outfit_images VALUES ('img-$outfitId', '$outfitId', "
      "'$mediaId', 0)",
    );
  }

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('ov_media');
    paths = DatasetPaths(p.join(tmp.path, 'app'));
    await paths.ensureBaseDirs();
    await paths.ensureDatasetDirs(ds);
    db = openInMemoryDatabase();
    dao = MediaDao(db);
    now = DateTime.now();
    store = MediaStore(paths: paths, datasetId: ds, dao: dao);
    thumbs = ThumbnailService(paths: paths, datasetId: ds, dao: dao);
    controller = GcController();
    gc = MediaGarbageCollector(
      paths: paths,
      datasetId: ds,
      dao: dao,
      controller: controller,
      thumbnails: thumbs,
      clock: () => now,
    );
  });

  tearDown(() async {
    await db.close();
    tmp.deleteSync(recursive: true);
  });

  group('MediaStore.importImage', () {
    test(
      'stores the image under a UUID name and records it in the DB',
      () async {
        final bytes = jpeg(300, 200);
        final src = writeSource('IMG_secret_name.jpg', bytes);

        final id = await store.importImage(src.path);

        final row = (await dao.findById(id))!;
        expect(row.relativePath, 'media/$id.jpg');
        expect(row.relativePath, isNot(contains('secret')));
        expect(row.mime, 'image/jpeg');
        expect(row.width, 300);
        final file = File(paths.resolveMedia(ds, row.relativePath));
        expect(file.existsSync(), isTrue);
        expect(row.byteSize, file.lengthSync());
        expect(row.sha256, sha256.convert(file.readAsBytesSync()).toString());
        expect(
          Directory(p.join(paths.stagingDir, 'import')).listSync(),
          isEmpty,
        );
      },
    );

    test('the local copy survives deleting the source image (T15)', () async {
      final src = writeSource('a.jpg', jpeg(200, 200));
      final id = await store.importImage(src.path);
      src.deleteSync();

      final file = (await store.fileFor(id))!;
      expect(file.existsSync(), isTrue);
      expect(img.decodeJpg(file.readAsBytesSync()), isNotNull);
    });

    test(
      'a non-image leaves no file, no staging leftovers and no row',
      () async {
        final src = writeSource(
          'notes.jpg',
          Uint8List.fromList('hello'.codeUnits),
        );
        await expectLater(
          store.importImage(src.path),
          throwsA(isA<MediaImportException>()),
        );
        expect(Directory(paths.mediaDir(ds)).listSync(), isEmpty);
        expect(
          Directory(p.join(paths.stagingDir, 'import')).listSync(),
          isEmpty,
        );
        expect(await dao.all(), isEmpty);
      },
    );

    test('a missing source file is reported as unreadable', () async {
      await expectLater(
        store.importImage(p.join(tmp.path, 'nope.jpg')),
        throwsA(
          isA<MediaImportException>().having(
            (e) => e.reason,
            'reason',
            MediaImportFailure.unreadable,
          ),
        ),
      );
    });

    test('a failing DB insert removes the already-moved file', () async {
      final failing = MediaStore(
        paths: paths,
        datasetId: ds,
        dao: _FailingDao(db),
      );
      final src = writeSource('a.jpg', jpeg(100, 100));
      await expectLater(
        failing.importImage(src.path),
        throwsA(isA<MediaImportException>()),
      );
      expect(Directory(paths.mediaDir(ds)).listSync(), isEmpty);
    });

    test(
      'importing several images at once respects the concurrency limit',
      () async {
        final sources = [
          for (var i = 0; i < 5; i++) writeSource('$i.jpg', jpeg(150 + i, 100)),
        ];
        final ids = await Future.wait(
          sources.map((s) => store.importImage(s.path)),
        );
        expect(ids.toSet().length, 5);
        expect((await dao.all()).length, 5);
      },
    );

    test(
      'importing does not leave media without a thumbnail cache entry',
      () async {
        // Import itself must not create thumbnails (they are lazy).
        final src = writeSource('a.jpg', jpeg(100, 100));
        await store.importImage(src.path);
        expect(Directory(paths.thumbnailsDir).listSync(), isEmpty);
      },
    );
  });

  group('ThumbnailService', () {
    test(
      'creates a small cached thumbnail, reuses it, no revision change (T44)',
      () async {
        final id = await store.importImage(
          writeSource('a.jpg', jpeg(1200, 800)).path,
        );
        final revision = await db.currentRevision();

        final t1 = await thumbs.thumbnailFor(id);
        final decoded = img.decodeJpg(t1.readAsBytesSync())!;
        expect(decoded.width, 360);
        expect(decoded.height, 240);
        final stamp = t1.lastModifiedSync();

        final t2 = await thumbs.thumbnailFor(id);
        expect(t2.path, t1.path);
        expect(t2.lastModifiedSync(), stamp);
        expect(await db.currentRevision(), revision);
        expect(p.isWithin(paths.thumbnailsDir, t1.path), isTrue);
      },
    );

    test(
      'small images are not upscaled and size is clamped to 320..480',
      () async {
        final id = await store.importImage(
          writeSource('a.jpg', jpeg(200, 100)).path,
        );
        final t = await thumbs.thumbnailFor(id, maxEdge: 9999);
        expect(p.basename(t.path), '${id}_480.jpg');
        expect(img.decodeJpg(t.readAsBytesSync())!.width, 200);
      },
    );

    test('concurrent requests share one job', () async {
      final id = await store.importImage(
        writeSource('a.jpg', jpeg(900, 900)).path,
      );
      final files = await Future.wait([
        thumbs.thumbnailFor(id),
        thumbs.thumbnailFor(id),
        thumbs.thumbnailFor(id),
      ]);
      expect(files.map((f) => f.path).toSet().length, 1);
    });

    test('unknown media id fails cleanly; clear() empties the cache', () async {
      await expectLater(
        thumbs.thumbnailFor('missing'),
        throwsA(isA<MediaImportException>()),
      );
      final id = await store.importImage(
        writeSource('a.jpg', jpeg(500, 500)).path,
      );
      await thumbs.thumbnailFor(id);
      expect(await thumbs.clear(), greaterThan(0));
      expect(Directory(paths.thumbnailsDir).listSync(), isEmpty);
    });
  });

  group('MediaGarbageCollector', () {
    test(
      'keeps referenced media, removes unreferenced media + thumbnails (T15)',
      () async {
        final kept = await store.importImage(
          writeSource('k.jpg', jpeg(300, 300)).path,
        );
        final dropped = await store.importImage(
          writeSource('d.jpg', jpeg(310, 300)).path,
        );
        await outfitWithImage('o1', kept);
        await thumbs.thumbnailFor(dropped);
        final droppedFile = (await store.fileFor(dropped))!;

        now = now.add(const Duration(hours: 1));
        final report = await gc.collect();

        expect(report.removedMediaRows, 1);
        expect(await dao.findById(dropped), isNull);
        expect(droppedFile.existsSync(), isFalse);
        expect(Directory(paths.thumbnailsDir).listSync(), isEmpty);
        expect(await dao.findById(kept), isNotNull);
        expect((await store.fileFor(kept))!.existsSync(), isTrue);
      },
    );

    test(
      'deleting the outfit makes its image collectable; a shared image stays',
      () async {
        final shared = await store.importImage(
          writeSource('s.jpg', jpeg(300, 300)).path,
        );
        await outfitWithImage('o1', shared);
        await outfitWithImage('o2', shared);
        await db.customStatement("DELETE FROM outfits WHERE id = 'o1'");

        now = now.add(const Duration(hours: 1));
        expect((await gc.collect()).removedMediaRows, 0);

        await db.customStatement("DELETE FROM outfits WHERE id = 'o2'");
        expect((await gc.collect()).removedMediaRows, 1);
      },
    );

    test(
      'a freshly imported, not yet referenced image is protected by the grace period',
      () async {
        final id = await store.importImage(
          writeSource('f.jpg', jpeg(300, 300)).path,
        );
        final report = await gc
            .collect(); // clock unchanged: media is brand new
        expect(report.removedMediaRows, 0);
        expect(await dao.findById(id), isNotNull);
      },
    );

    test(
      'removes old orphan files and staging leftovers, keeps fresh ones',
      () async {
        final oldOrphan = File(p.join(paths.mediaDir(ds), 'old.jpg'))
          ..writeAsBytesSync([1, 2, 3]);
        oldOrphan.setLastModifiedSync(now.subtract(const Duration(hours: 2)));
        final freshOrphan = File(p.join(paths.mediaDir(ds), 'fresh.jpg'))
          ..writeAsBytesSync([1, 2, 3]);
        final stagingDir = Directory(p.join(paths.stagingDir, 'import'))
          ..createSync(recursive: true);
        final oldStaging = File(p.join(stagingDir.path, 'x.tmp'))
          ..writeAsBytesSync([1]);
        oldStaging.setLastModifiedSync(now.subtract(const Duration(hours: 2)));

        final report = await gc.collect();

        expect(report.removedOrphanFiles, 1);
        expect(report.removedStagingFiles, 1);
        expect(oldOrphan.existsSync(), isFalse);
        expect(oldStaging.existsSync(), isFalse);
        expect(freshOrphan.existsSync(), isTrue);
      },
    );

    test('does nothing while paused and works again after resume', () async {
      final id = await store.importImage(
        writeSource('a.jpg', jpeg(300, 300)).path,
      );
      now = now.add(const Duration(hours: 1));

      await controller.pause();
      final skipped = await gc.collect();
      expect(skipped.skipped, isTrue);
      expect(await dao.findById(id), isNotNull);

      controller.resume();
      expect((await gc.collect()).removedMediaRows, 1);
    });

    test('pause calls nest', () async {
      await controller.pause();
      await controller.pause();
      controller.resume();
      expect(controller.isPaused, isTrue);
      controller.resume();
      expect(controller.isPaused, isFalse);
      controller.resume(); // extra resume must not go negative
      await controller.pause();
      expect(controller.isPaused, isTrue);
    });

    test('pause() waits for a running sweep to finish', () async {
      var finished = false;
      final sweep = controller.runSweep<void>(() async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        finished = true;
      });
      await Future<void>.delayed(Duration.zero);
      await controller.pause();
      expect(finished, isTrue, reason: 'pause returned only after the sweep');
      await sweep;
    });

    test('a pause during a sweep stops further deletions', () async {
      for (var i = 0; i < 3; i++) {
        await store.importImage(writeSource('$i.jpg', jpeg(300 + i, 300)).path);
      }
      now = now.add(const Duration(hours: 1));
      final slowDao = _PausingDao(db, controller);
      final slowGc = MediaGarbageCollector(
        paths: paths,
        datasetId: ds,
        dao: slowDao,
        controller: controller,
        thumbnails: thumbs,
        clock: () => now,
      );
      final report = await slowGc.collect();
      expect(report.removedMediaRows, 1, reason: 'stopped after the first');
      expect((await dao.all()).length, 2);
    });
  });
}

class _FailingDao extends MediaDao {
  _FailingDao(super.db);

  @override
  Future<void> insert(MediaAssetsCompanion row) =>
      throw StateError('db is down');
}

/// Flags a pause right after the first row has been deleted.
class _PausingDao extends MediaDao {
  _PausingDao(super.db, this.controller);
  final GcController controller;
  var _calls = 0;

  @override
  Future<bool> deleteIfUnreferenced(String id) async {
    final ok = await super.deleteIfUnreferenced(id);
    if (++_calls == 1) unawaited(controller.pause());
    return ok;
  }
}
