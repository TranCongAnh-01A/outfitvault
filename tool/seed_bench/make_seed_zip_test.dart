// Temporary tool (Phiên E, NFR-02/03): builds a backup ZIP with a synthetic
// dataset of 500 outfits / 1500 products / 2000 images (fake JPEG content, no
// real user data) so the app can restore it on a device and be timed.
//
//   flutter test tool/seed_bench/make_seed_zip_test.dart
//     --dart-define=SEED_OUT=C:/path/seed.zip
//
// Not part of the app; never ships. Delete the ZIP after measuring.
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:outfitvault/core/database/connection.dart';
import 'package:outfitvault/core/platform/document_bridge.dart';
import 'package:outfitvault/core/storage/dataset_paths.dart';
import 'package:outfitvault/core/storage/gc_controller.dart';
import 'package:outfitvault/features/backup/data/backup_service.dart';
import 'package:outfitvault/features/backup/data/backup_share_launcher.dart';
import 'package:path/path.dart' as p;

class _NoShare implements BackupShareLauncher {
  @override
  Future<void> shareFile(String path, String mimeType) async {}
}

void main() {
  const out = String.fromEnvironment('SEED_OUT');
  test('build seed zip', () async {
    expect(out, isNotEmpty, reason: 'pass --dart-define=SEED_OUT=...');
    final root = Directory.systemTemp.createTempSync('ov_seed');
    final paths = DatasetPaths(root.path);
    await paths.ensureBaseDirs();
    await paths.ensureDatasetDirs('seed');
    final db = openDatasetDatabase(paths, 'seed');
    await db.customStatement('SELECT 1');

    final bases = <Uint8List>[];
    for (var n = 0; n < 12; n++) {
      final im = img.Image(width: 1024, height: 1365);
      for (var y = 0; y < 1365; y += 1) {
        for (var x = 0; x < 1024; x += 1) {
          im.setPixelRgb(x, y, (x ~/ 4 + n * 20) % 256, (y ~/ 5) % 256, n * 20);
        }
      }
      bases.add(Uint8List.fromList(img.encodeJpg(im, quality: 80)));
    }
    var seq = 0;
    Future<String> media() async {
      final id = 'm${seq++}';
      final base = bases[seq % bases.length];
      final bytes = Uint8List(base.length + 8)..setAll(0, base);
      for (var i = 0; i < 8; i++) {
        bytes[base.length + i] = (seq >> (i % 3 * 8)) & 255;
      }
      final rel = 'media/$id.jpg';
      File(paths.resolveMedia('seed', rel)).writeAsBytesSync(bytes);
      await db.customStatement(
        'INSERT INTO media_assets VALUES (?,?,?,?,?,1024,1365,1)',
        [id, rel, 'image/jpeg', bytes.length, sha256.convert(bytes).toString()],
      );
      return id;
    }

    const names = ['Đầm', 'Áo sơ mi', 'Quần jean', 'Giày', 'Túi', 'Áo khoác'];
    await db.transaction(() async {
      for (var i = 0; i < 1500; i++) {
        final m = await media();
        final t = '${names[i % 6]} mẫu $i';
        await db.customStatement(
          'INSERT INTO products (id,title,search_key,purchase_status,'
          'reference_price_vnd,created_at,updated_at) VALUES (?,?,?,?,?,1,1)',
          [
            'p$i',
            t,
            t.toLowerCase(),
            i % 3 == 0 ? 'owned' : 'wishlist',
            100000 + i * 1000,
          ],
        );
        await db.customStatement(
          'INSERT INTO product_images VALUES (?,?,?,0)',
          ['pi$i', 'p$i', m],
        );
      }
      for (var i = 0; i < 500; i++) {
        final m = await media();
        await db.customStatement(
          'INSERT INTO outfits (id,title,search_key,created_at,updated_at) '
          'VALUES (?,?,?,?,?)',
          ['o$i', 'Bộ phối $i', 'bo phoi $i', 1000 + i, 1000 + i],
        );
        await db.customStatement('INSERT INTO outfit_images VALUES (?,?,?,0)', [
          'oi$i',
          'o$i',
          m,
        ]);
        for (var s = 0; s < 3; s++) {
          await db.customStatement(
            'INSERT INTO outfit_slots (id,outfit_id,label,position) '
            'VALUES (?,?,?,?)',
            ['s$i-$s', 'o$i', 'Slot $s', s],
          );
          await db.customStatement(
            'INSERT INTO slot_options VALUES (?,?,?,1,0)',
            ['so$i-$s', 's$i-$s', 'p${(i * 3 + s) % 1500}'],
          );
        }
      }
    });

    final service = BackupService(
      paths: paths,
      datasetId: 'seed',
      db: db,
      gc: GcController(),
      bridge: DocumentBridge(),
      shareLauncher: _NoShare(),
    );
    final a = await service.createArchive();
    File(a.zip.path).copySync(out);
    // ignore: avoid_print
    print(
      'ZIP ${File(out).lengthSync()} bytes, media ${a.manifest.counts.media}',
    );
    await db.close();
    try {
      root.deleteSync(recursive: true);
    } on FileSystemException {
      // best effort
    }
    expect(p.extension(out), '.zip');
  }, timeout: const Timeout(Duration(minutes: 10)));
}
