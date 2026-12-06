import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../database/app_database.dart';
import '../../database/connection.dart';
import '../../database/media_dao.dart';
import '../../database/snapshot.dart';
import '../dataset_paths.dart';
import '../gc_controller.dart';
import '../media_store.dart';

/// Phase A3 proof of concept: seed a dataset, `VACUUM INTO` a snapshot, pack
/// it into a raw ZIP, unpack into a brand-new dataset and verify everything
/// came back. Throwaway code to measure feasibility; Phiên D builds the real
/// BackupService (manifest v1, journal, fault injection) separately.
class PocRunner {
  PocRunner({required this.paths, GcController? gc})
    : gc = gc ?? GcController();

  final DatasetPaths paths;
  final GcController gc;

  static const sourceId = 'poc-src';

  static final _allowedEntry = RegExp(
    r'^(manifest\.json|database/outfitvault\.sqlite|media/[A-Za-z0-9_-]+\.(jpg|png))$',
  );

  /// Whole pipeline in one call (also used by the host test).
  Future<PocReport> runAll() async {
    final steps = <PocStep>[];
    final source = await seedSource(steps);
    final zip = await createZip(source, steps);
    final restoredId = 'poc-restored-${const Uuid().v4().substring(0, 8)}';
    await restoreAndVerify(zip.file, restoredId, steps);
    await source.close();
    return PocReport(steps: steps, zipBytes: zip.file.lengthSync());
  }

  // ---- 1. seed -----------------------------------------------------------

  Future<PocSource> seedSource(List<PocStep> steps) async {
    final watch = Stopwatch()..start();
    await paths.ensureBaseDirs();
    final dir = Directory(paths.datasetDir(sourceId));
    if (dir.existsSync()) dir.deleteSync(recursive: true);
    await paths.ensureDatasetDirs(sourceId);

    final db = openDatasetDatabase(paths, sourceId);
    final dao = MediaDao(db);
    final store = MediaStore(paths: paths, datasetId: sourceId, dao: dao);
    final scratch = Directory(p.join(paths.stagingDir, 'poc_seed'))
      ..createSync(recursive: true);

    Future<String> media(String name, int w, int h) async {
      final file = File(p.join(scratch.path, name))
        ..writeAsBytesSync(img.encodeJpg(_pattern(w, h), quality: 90));
      return store.importImage(file.path);
    }

    const uuid = Uuid();
    final outfitId = uuid.v4();
    final outfitMedia = await media('outfit.jpg', 1600, 2400);
    final productMedia = [
      for (var i = 0; i < 3; i++) await media('product$i.jpg', 800, 800),
    ];
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;

    await db.transaction(() async {
      await db.customStatement(
        'INSERT INTO outfits (id, title, search_key, created_at, updated_at) '
        'VALUES (?, ?, ?, ?, ?)',
        [outfitId, 'Bộ thử PoC', 'bo thu poc', now, now],
      );
      await db.customStatement(
        'INSERT INTO outfit_images (id, outfit_id, media_id, position) '
        'VALUES (?, ?, ?, 0)',
        [uuid.v4(), outfitId, outfitMedia],
      );
      for (var i = 0; i < 3; i++) {
        final productId = uuid.v4();
        final slotId = uuid.v4();
        await db.customStatement(
          'INSERT INTO products (id, title, search_key, category_id, '
          'purchase_status, reference_price_vnd, created_at, updated_at) '
          'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
          [
            productId,
            'Món $i',
            'mon $i',
            const ['cat-top', 'cat-bottom', 'cat-shoes'][i],
            const ['wishlist', 'ordered', 'owned'][i],
            i == 2 ? null : 250000 * (i + 1),
            now,
            now,
          ],
        );
        await db.customStatement(
          'INSERT INTO product_images (id, product_id, media_id, position) '
          'VALUES (?, ?, ?, 0)',
          [uuid.v4(), productId, productMedia[i]],
        );
        await db.customStatement(
          'INSERT INTO product_links (id, product_id, url, normalized_url, '
          'is_primary, updated_at) VALUES (?, ?, ?, ?, 1, ?)',
          [
            uuid.v4(),
            productId,
            'https://shop.example/p$i',
            'https://shop.example/p$i',
            now,
          ],
        );
        await db.customStatement(
          'INSERT INTO outfit_slots (id, outfit_id, label, category_id, '
          'position) VALUES (?, ?, ?, ?, ?)',
          [slotId, outfitId, 'Slot $i', 'cat-top', i],
        );
        await db.customStatement(
          'INSERT INTO slot_options (id, slot_id, product_id, is_primary, '
          'position) VALUES (?, ?, ?, 1, 0)',
          [uuid.v4(), slotId, productId],
        );
      }
    });
    scratch.deleteSync(recursive: true);

    steps.add(
      PocStep(
        'Tạo dữ liệu mẫu (1 Outfit, 3 Product, 4 ảnh)',
        watch.elapsedMilliseconds,
        'revision ${await db.currentRevision()}',
      ),
    );
    return PocSource(db, store);
  }

  // ---- 2. snapshot + ZIP ---------------------------------------------------

  Future<PocZip> createZip(PocSource source, List<PocStep> steps) async {
    final tmp = Directory(paths.exportTmpDir)..createSync(recursive: true);
    final snapshotFile = File(p.join(tmp.path, 'snapshot.sqlite'));
    final zipFile = File(p.join(tmp.path, 'poc_backup.zip'));
    for (final f in [snapshotFile, zipFile]) {
      if (f.existsSync()) f.deleteSync();
    }

    await gc.pause();
    try {
      var watch = Stopwatch()..start();
      await source.db.snapshotTo(snapshotFile.path);
      final info = inspectSnapshot(snapshotFile.path);
      steps.add(
        PocStep(
          'VACUUM INTO snapshot',
          watch.elapsedMilliseconds,
          '${snapshotFile.lengthSync()} B, revision ${info.dataRevision}, '
              'integrity ${info.integrityOk ? "ok" : "LỖI"}, '
              'foreign_key_check ${info.foreignKeysOk ? "ok" : "LỖI"}',
        ),
      );
      if (!info.integrityOk || !info.foreignKeysOk) {
        throw StateError('snapshot failed integrity checks');
      }

      watch = Stopwatch()..start();
      final files = <String, File>{
        'database/outfitvault.sqlite': snapshotFile,
        for (final rel in info.referencedMediaPaths)
          rel: File(paths.resolveMedia(sourceId, rel)),
      };
      final manifestFiles = <Map<String, Object>>[];
      for (final e in files.entries) {
        if (!e.value.existsSync()) {
          throw StateError('missing media for snapshot: ${e.key}');
        }
        manifestFiles.add({
          'path': e.key,
          'bytes': e.value.lengthSync(),
          'sha256': await _sha256(e.value),
        });
      }
      final manifest = jsonEncode({
        'format': 'outfitvault-poc',
        'schemaVersion': info.schemaVersion,
        'dataRevision': info.dataRevision,
        'files': manifestFiles,
      });

      final encoder = ZipFileEncoder()..create('${zipFile.path}.partial');
      encoder.addArchiveFile(ArchiveFile.string('manifest.json', manifest));
      for (final e in files.entries) {
        final isDb = e.key.startsWith('database/');
        await encoder.addFile(
          e.value,
          e.key,
          isDb ? ZipFileEncoder.gzip : ZipFileEncoder.store,
        );
      }
      await encoder.close();
      File('${zipFile.path}.partial').renameSync(zipFile.path);
      steps.add(
        PocStep(
          'ZIP (SQLite DEFLATE, ảnh STORE)',
          watch.elapsedMilliseconds,
          '${zipFile.lengthSync()} B, ${info.referencedMediaPaths.length} ảnh',
        ),
      );
      snapshotFile.deleteSync();
      return PocZip(zipFile, info.dataRevision);
    } finally {
      gc.resume();
    }
  }

  // ---- 3. restore into a new dataset ---------------------------------------

  /// Unpacks [zip] into a fresh dataset [datasetId] (never the source) and
  /// checks hashes, schema, integrity, row counts and every media file.
  Future<void> restoreAndVerify(
    File zip,
    String datasetId,
    List<PocStep> steps,
  ) async {
    final watch = Stopwatch()..start();
    final staging = Directory(
      p.join(paths.stagingDir, 'poc_restore_$datasetId'),
    )..createSync(recursive: true);
    final input = InputFileStream(zip.path);
    final Map<String, Object?> manifest;
    try {
      final archive = ZipDecoder().decodeStream(input);
      if (archive.length > 10000) throw StateError('too many entries');
      for (final entry in archive) {
        if (!entry.isFile) continue;
        if (!_allowedEntry.hasMatch(entry.name)) {
          throw StateError('entry not allowed: ${entry.name}');
        }
        final dest = File(p.join(staging.path, entry.name))
          ..parent.createSync(recursive: true);
        final out = OutputFileStream(dest.path);
        entry.writeContent(out);
        await out.close();
      }
      manifest =
          jsonDecode(
                File(p.join(staging.path, 'manifest.json')).readAsStringSync(),
              )
              as Map<String, Object?>;
    } finally {
      await input.close();
    }

    final listed = (manifest['files']! as List<Object?>)
        .cast<Map<String, Object?>>();
    for (final f in listed) {
      final file = File(p.join(staging.path, f['path']! as String));
      if (!file.existsSync() || file.lengthSync() != f['bytes']) {
        throw StateError('size mismatch: ${f['path']}');
      }
      if (await _sha256(file) != f['sha256']) {
        throw StateError('hash mismatch: ${f['path']}');
      }
    }

    // Move into a new dataset directory and activate nothing: the PoC only
    // proves the data can be opened and is complete.
    await paths.ensureDatasetDirs(datasetId);
    File(
      p.join(staging.path, 'database/outfitvault.sqlite'),
    ).renameSync(paths.databaseFile(datasetId));
    for (final f in listed) {
      final rel = f['path']! as String;
      if (rel.startsWith('media/')) {
        File(
          p.join(staging.path, rel),
        ).renameSync(paths.resolveMedia(datasetId, rel));
      }
    }
    staging.deleteSync(recursive: true);

    final restored = openDatasetDatabase(paths, datasetId);
    try {
      final info = inspectSnapshot(paths.databaseFile(datasetId));
      if (!info.integrityOk || !info.foreignKeysOk) {
        throw StateError('restored database failed integrity checks');
      }
      if (info.dataRevision != manifest['dataRevision']) {
        throw StateError('revision differs from manifest');
      }
      // Same schema as a fresh database: tables, indexes, triggers.
      final fresh = openInMemoryDatabase();
      try {
        final a = await _schema(fresh);
        final b = await _schema(restored);
        if (a.join('\n') != b.join('\n')) {
          throw StateError('schema differs from the app schema');
        }
      } finally {
        await fresh.close();
      }
      // The app can still read it, and every referenced media file is there.
      final outfits = await _count(restored, 'outfits');
      final products = await _count(restored, 'products');
      final mediaRows = await MediaDao(restored).all();
      for (final m in mediaRows) {
        final file = File(paths.resolveMedia(datasetId, m.relativePath));
        if (!file.existsSync() || await _sha256(file) != m.sha256) {
          throw StateError('media check failed: ${m.relativePath}');
        }
      }
      steps.add(
        PocStep(
          'Giải nén + khôi phục vào dataset mới',
          watch.elapsedMilliseconds,
          '$outfits Outfit, $products Product, ${mediaRows.length} ảnh khớp '
              'sha256, schema khớp, revision ${info.dataRevision}',
        ),
      );
    } finally {
      await restored.close();
    }
  }

  /// Removes the PoC datasets and temp files.
  Future<void> cleanUp() async {
    final datasets = Directory(paths.datasetsDir);
    if (datasets.existsSync()) {
      for (final e in datasets.listSync()) {
        if (p.basename(e.path).startsWith('poc-')) {
          e.deleteSync(recursive: true);
        }
      }
    }
    for (final d in [paths.exportTmpDir, paths.stagingDir]) {
      final dir = Directory(d);
      if (dir.existsSync()) {
        for (final e in dir.listSync()) {
          final name = p.basename(e.path);
          if (name.startsWith('poc') || name == 'snapshot.sqlite') {
            e.deleteSync(recursive: true);
          }
        }
      }
    }
  }

  // ---- helpers -------------------------------------------------------------

  Future<List<String>> _schema(AppDatabase db) async {
    final rows = await db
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
  }

  Future<int> _count(AppDatabase db, String table) async {
    final row = await db
        .customSelect('SELECT count(*) AS c FROM $table')
        .getSingle();
    return row.read<int>('c');
  }

  Future<String> _sha256(File f) => sha256Of(f);

  static Future<String> sha256Of(File f) async =>
      (await sha256.bind(f.openRead()).first).toString();

  /// Photo-like synthetic image: smooth gradients plus noise, so JPEG output
  /// has a realistic size.
  img.Image _pattern(int w, int h) {
    final image = img.Image(width: w, height: h);
    var seed = w * 31 + h;
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        seed = (seed * 1103515245 + 12345) & 0x7fffffff;
        final noise = (seed >> 16) % 24;
        image.setPixelRgb(
          x,
          y,
          ((x * 255 ~/ w) + noise) & 255,
          ((y * 255 ~/ h) + noise) & 255,
          (((x + y) * 255 ~/ (w + h)) + noise) & 255,
        );
      }
    }
    return image;
  }
}

class PocSource {
  PocSource(this.db, this.store);
  final AppDatabase db;
  final MediaStore store;
  Future<void> close() => db.close();
}

class PocZip {
  const PocZip(this.file, this.revision);
  final File file;
  final int revision;
}

class PocStep {
  const PocStep(this.name, this.millis, this.detail);
  final String name;
  final int millis;
  final String detail;
}

class PocReport {
  const PocReport({required this.steps, required this.zipBytes});
  final List<PocStep> steps;
  final int zipBytes;

  String toText() {
    final b = StringBuffer();
    for (final s in steps) {
      b.writeln('• ${s.name}: ${s.millis} ms — ${s.detail}');
    }
    b.writeln('ZIP: $zipBytes B');
    return b.toString();
  }
}
