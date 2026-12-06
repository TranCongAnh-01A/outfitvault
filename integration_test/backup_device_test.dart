// Runs on a device/emulator: `flutter test integration_test/backup_device_test.dart -d <id>`.
// Proves VACUUM INTO + ZIP + verification work with Android's SQLite/files.
// The SAF picker itself needs a human and is covered by the manual checklist
// in docs/log/log_*_phienD.md.
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:outfitvault/core/database/connection.dart';
import 'package:outfitvault/core/platform/document_bridge.dart';
import 'package:outfitvault/core/storage/dataset_paths.dart';
import 'package:outfitvault/core/storage/gc_controller.dart';
import 'package:outfitvault/features/backup/data/backup_service.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('create a verified backup ZIP on the device', (t) async {
    final base = await getTemporaryDirectory();
    final root = Directory(p.join(base.path, 'ov_backup_it'));
    if (root.existsSync()) root.deleteSync(recursive: true);
    final paths = DatasetPaths(root.path);
    await paths.ensureBaseDirs();
    await paths.ensureDatasetDirs('it');
    final db = openDatasetDatabase(paths, 'it');
    addTearDown(() async {
      await db.close();
      root.deleteSync(recursive: true);
    });

    await db.customStatement(
      'INSERT INTO outfits (id, title, search_key, created_at, updated_at) '
      "VALUES ('o', 'Bộ', 'bo', 1, 1)",
    );
    for (var i = 0; i < 20; i++) {
      final bytes = Uint8List.fromList(
        List.generate(200000 + i, (k) => (k * 13 + i) & 255),
      );
      final rel = 'media/it$i.jpg';
      File(paths.resolveMedia('it', rel)).writeAsBytesSync(bytes);
      await db.customStatement(
        'INSERT INTO media_assets (id, relative_path, mime, byte_size, '
        'sha256, width, height, created_at) VALUES (?, ?, ?, ?, ?, 10, 10, 1)',
        [
          'it$i',
          rel,
          'image/jpeg',
          bytes.length,
          sha256.convert(bytes).toString(),
        ],
      );
      await db.customStatement(
        "INSERT INTO outfit_images VALUES ('i$i', 'o', 'it$i', $i)",
      );
    }

    final gc = GcController();
    final service = BackupService(
      paths: paths,
      datasetId: 'it',
      db: db,
      gc: gc,
      bridge: DocumentBridge(),
    );
    final watch = Stopwatch()..start();
    final artifact = await service.createArchive();
    // ignore: avoid_print
    print(
      'BACKUP_IT zip=${artifact.zip.lengthSync()}B in ${watch.elapsedMilliseconds}ms',
    );

    expect(gc.isPaused, isFalse);
    expect(artifact.manifest.counts.media, 20);
    final input = InputFileStream(artifact.zip.path);
    final names = [
      for (final e in ZipDecoder().decodeStream(input))
        if (e.isFile) e.name,
    ];
    await input.close();
    expect(names, hasLength(22)); // manifest + db + 20 media
    expect(names, contains('database/outfitvault.sqlite'));
  });
}
