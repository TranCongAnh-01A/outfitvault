import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:outfitvault/app/bootstrap.dart';
import 'package:outfitvault/core/database/connection.dart';
import 'package:outfitvault/core/storage/dataset_paths.dart';
import 'package:outfitvault/features/outfits/data/outfit_repository.dart';
import 'package:outfitvault/features/products/data/product_repository.dart';
import 'package:path/path.dart' as p;

/// In-memory DB + real media store in a temp dir, for repository tests.
class Fixture {
  Fixture._(this.tmp, this.services) {
    outfits = OutfitRepository(db: services.db, media: services.mediaStore);
    products = ProductRepository(db: services.db, media: services.mediaStore);
  }

  final Directory tmp;
  final AppServices services;
  late final OutfitRepository outfits;
  late final ProductRepository products;

  static Future<Fixture> create() async {
    final tmp = Directory.systemTemp.createTempSync('ov_repo');
    final paths = DatasetPaths(p.join(tmp.path, 'app'));
    await paths.ensureBaseDirs();
    await paths.ensureDatasetDirs('ds1');
    final services = AppServices(
      paths: paths,
      datasetId: 'ds1',
      db: openInMemoryDatabase(),
    );
    return Fixture._(tmp, services);
  }

  int _n = 0;

  /// Writes a small distinct JPEG and returns its path.
  String newImage() {
    final image = img.Image(width: 64, height: 64);
    final n = _n++;
    for (var y = 0; y < 64; y++) {
      for (var x = 0; x < 64; x++) {
        image.setPixelRgb(x, y, (x * 3 + n * 40) % 256, y * 4 % 256, n * 20);
      }
    }
    final f = File(p.join(tmp.path, 'src', 'img$n.jpg'))
      ..createSync(recursive: true)
      ..writeAsBytesSync(Uint8List.fromList(img.encodeJpg(image)));
    return f.path;
  }

  Future<int> count(String table) async {
    final r = await services.db
        .customSelect('SELECT COUNT(*) AS c FROM $table')
        .getSingle();
    return r.read<int>('c');
  }

  Future<void> dispose() async {
    await services.db.close();
    try {
      tmp.deleteSync(recursive: true);
    } on FileSystemException {
      // temp dir cleanup is best effort on Windows
    }
  }
}
