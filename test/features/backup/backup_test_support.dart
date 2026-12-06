import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:outfitvault/core/database/app_database.dart';
import 'package:outfitvault/core/database/connection.dart';
import 'package:outfitvault/core/platform/document_bridge.dart';
import 'package:outfitvault/core/storage/dataset_paths.dart';
import 'package:outfitvault/features/backup/data/backup_share_launcher.dart';
import 'package:path/path.dart' as p;

/// A real on-disk dataset with `n` media files, built without the image
/// pipeline so tests stay fast.
class TestDataset {
  TestDataset._(this.root, this.paths, this.datasetId, this.db);

  final Directory root;
  final DatasetPaths paths;
  final String datasetId;
  final AppDatabase db;

  static Future<TestDataset> create({
    String datasetId = 'ds-src',
    int mediaCount = 3,
  }) async {
    final root = Directory.systemTemp.createTempSync('ov_backup');
    final paths = DatasetPaths(root.path);
    await paths.ensureBaseDirs();
    await paths.ensureDatasetDirs(datasetId);
    final db = openDatasetDatabase(paths, datasetId);
    final ds = TestDataset._(root, paths, datasetId, db);
    await db.customStatement('SELECT 1'); // force creation + seed
    await ds.addOutfitWithMedia(mediaCount);
    return ds;
  }

  int _n = 0;

  /// Adds one outfit with [count] images, writing real media files.
  Future<String> addOutfitWithMedia(int count, {String? outfitId}) async {
    final id = outfitId ?? 'outfit-${_n++}';
    await db.customStatement(
      'INSERT INTO outfits (id, title, search_key, created_at, updated_at) '
      "VALUES ('$id', 'Bộ $id', 'bo $id', 1, 1)",
    );
    for (var i = 0; i < count; i++) {
      final mediaId = 'm-$id-$i';
      final bytes = Uint8List.fromList(
        List.generate(2000 + i, (k) => (k * 7 + i + id.length) & 255),
      );
      final rel = 'media/$mediaId.jpg';
      final file = File(paths.resolveMedia(datasetId, rel))
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(bytes);
      await db.customStatement(
        'INSERT INTO media_assets (id, relative_path, mime, byte_size, '
        'sha256, width, height, created_at) VALUES (?, ?, ?, ?, ?, 10, 10, 1)',
        [
          mediaId,
          rel,
          'image/jpeg',
          file.lengthSync(),
          sha256.convert(bytes).toString(),
        ],
      );
      await db.customStatement(
        'INSERT INTO outfit_images (id, outfit_id, media_id, position) '
        "VALUES ('img-$mediaId', '$id', '$mediaId', $i)",
      );
    }
    return id;
  }

  Future<void> edit() => db.customStatement(
    "INSERT OR REPLACE INTO app_settings VALUES ('k', '${_n++}')",
  );

  Future<void> dispose() async {
    await db.close();
    if (root.existsSync()) root.deleteSync(recursive: true);
  }
}

/// Scriptable [DocumentBridge]: records calls, copies the file for real into
/// [destination] so tests can inspect the exported bytes.
class FakeDocumentBridge extends DocumentBridge {
  String? createUri = 'content://fake/doc/1';
  Object? copyError;
  int? reportedBytes;
  Future<void> Function()? duringCopy;
  File? destination;
  final copied = <String>[];
  final cancelled = <String>[];

  @override
  Future<String?> pickCreateDocument({
    required String suggestedName,
    String mimeType = 'application/zip',
  }) async => createUri;

  @override
  Future<int> copyFileToUri({
    required String sourcePath,
    required String uri,
    String? operationId,
  }) async {
    copied.add(sourcePath);
    await duringCopy?.call();
    final error = copyError;
    if (error != null) throw error;
    final src = File(sourcePath);
    if (destination != null) src.copySync(destination!.path);
    return reportedBytes ?? src.lengthSync();
  }

  @override
  Future<void> cancel(String operationId) async => cancelled.add(operationId);
}

class FakeShareLauncher implements BackupShareLauncher {
  final shared = <String>[];
  Object? error;

  @override
  Future<void> shareFile(String path, String mimeType) async {
    if (error != null) throw error!;
    shared.add(path);
  }
}

String readEntryText(List<int> bytes) => utf8.decode(bytes);

String joinTmp(Directory root, String name) => p.join(root.path, name);
