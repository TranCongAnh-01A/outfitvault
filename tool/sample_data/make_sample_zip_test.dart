// Dev tool: builds a backup ZIP with a small, realistic sample dataset
// (Vietnamese names, shared products, mixed statuses, prices, links) written
// through the app's own repositories, so search keys and media are exactly
// what the app would write. Restore the ZIP in the app to try it out.
//
//   flutter test tool/sample_data/make_sample_zip_test.dart
//     --dart-define=SAMPLE_OUT=C:/path/OutfitVault_mau.zip
//
// Images are drawn placeholders (no real photos). Not part of the app.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:outfitvault/app/bootstrap.dart';
import 'package:outfitvault/core/platform/document_bridge.dart';
import 'package:outfitvault/core/storage/dataset_paths.dart';
import 'package:outfitvault/core/storage/gc_controller.dart';
import 'package:outfitvault/features/backup/data/backup_service.dart';
import 'package:outfitvault/features/outfits/data/outfit_repository.dart';
import 'package:outfitvault/features/products/data/product_repository.dart';
import 'package:path/path.dart' as p;

/// A drawn placeholder: coloured background, a simple garment shape and an
/// ASCII label (the bitmap font has no Vietnamese accents).
String _drawImage(
  Directory dir,
  String name, {
  required String label,
  required img.Color bg,
  required img.Color fg,
  required String shape,
  int width = 900,
  int height = 1200,
}) {
  final im = img.Image(width: width, height: height);
  img.fill(im, color: bg);
  final cx = width ~/ 2;
  final cy = height ~/ 2;
  switch (shape) {
    case 'top': // body + sleeves
      img.fillRect(
        im,
        x1: cx - 200,
        y1: cy - 260,
        x2: cx + 200,
        y2: cy + 260,
        color: fg,
      );
      img.fillRect(
        im,
        x1: cx - 330,
        y1: cy - 260,
        x2: cx - 200,
        y2: cy - 20,
        color: fg,
      );
      img.fillRect(
        im,
        x1: cx + 200,
        y1: cy - 260,
        x2: cx + 330,
        y2: cy - 20,
        color: fg,
      );
    case 'pants':
      img.fillRect(
        im,
        x1: cx - 200,
        y1: cy - 320,
        x2: cx + 200,
        y2: cy - 200,
        color: fg,
      );
      img.fillRect(
        im,
        x1: cx - 200,
        y1: cy - 200,
        x2: cx - 20,
        y2: cy + 340,
        color: fg,
      );
      img.fillRect(
        im,
        x1: cx + 20,
        y1: cy - 200,
        x2: cx + 200,
        y2: cy + 340,
        color: fg,
      );
    case 'dress':
      img.fillPolygon(
        im,
        vertices: [
          img.Point(cx - 110, cy - 320),
          img.Point(cx + 110, cy - 320),
          img.Point(cx + 300, cy + 340),
          img.Point(cx - 300, cy + 340),
        ],
        color: fg,
      );
    case 'shoes':
      img.fillRect(
        im,
        x1: cx - 320,
        y1: cy + 40,
        x2: cx - 30,
        y2: cy + 160,
        color: fg,
      );
      img.fillRect(
        im,
        x1: cx - 320,
        y1: cy - 60,
        x2: cx - 200,
        y2: cy + 60,
        color: fg,
      );
      img.fillRect(
        im,
        x1: cx + 30,
        y1: cy + 40,
        x2: cx + 320,
        y2: cy + 160,
        color: fg,
      );
      img.fillRect(
        im,
        x1: cx + 30,
        y1: cy - 60,
        x2: cx + 150,
        y2: cy + 60,
        color: fg,
      );
    case 'bag':
      img.fillRect(
        im,
        x1: cx - 250,
        y1: cy - 120,
        x2: cx + 250,
        y2: cy + 260,
        color: fg,
      );
      img.drawCircle(im, x: cx, y: cy - 120, radius: 140, color: fg);
    case 'outfit': // a figure: head, top, legs
      img.fillCircle(im, x: cx, y: cy - 400, radius: 90, color: fg);
      img.fillRect(
        im,
        x1: cx - 170,
        y1: cy - 300,
        x2: cx + 170,
        y2: cy + 60,
        color: fg,
      );
      img.fillRect(
        im,
        x1: cx - 150,
        y1: cy + 60,
        x2: cx - 20,
        y2: cy + 480,
        color: fg,
      );
      img.fillRect(
        im,
        x1: cx + 20,
        y1: cy + 60,
        x2: cx + 150,
        y2: cy + 480,
        color: fg,
      );
    default:
      img.fillCircle(im, x: cx, y: cy, radius: 260, color: fg);
  }
  img.drawString(im, label, font: img.arial48, x: 40, y: 40, color: fg);
  final file = File(p.join(dir.path, '$name.jpg'))
    ..writeAsBytesSync(img.encodeJpg(im, quality: 85));
  return file.path;
}

img.Color _c(int r, int g, int b) => img.ColorRgb8(r, g, b);

void main() {
  const out = String.fromEnvironment('SAMPLE_OUT');
  test('build sample zip', () async {
    expect(out, isNotEmpty, reason: 'pass --dart-define=SAMPLE_OUT=...');
    final root = Directory.systemTemp.createTempSync('ov_sample');
    final pics = Directory(p.join(root.path, 'pics'))..createSync();
    final paths = DatasetPaths(p.join(root.path, 'app'));
    await paths.ensureBaseDirs();
    await paths.ensureDatasetDirs('sample');
    final gc = GcController();
    final s = await openServices(paths, 'sample', gc);
    final products = ProductRepository(db: s.db, media: s.mediaStore);
    final outfits = OutfitRepository(db: s.db, media: s.mediaStore);

    // ---- products (some shared by several outfits) -------------------------
    final ids = <String, String>{};
    Future<void> product(
      String key,
      String title, {
      required String category,
      required String shape,
      required img.Color fg,
      img.Color? bg,
      int? price,
      String? url,
      String status = 'wishlist',
      int? paid,
      String? notes,
      bool image = true,
    }) async {
      final id = await products.create(
        title: title,
        imagePath: image
            ? _drawImage(
                pics,
                key,
                label: key.toUpperCase(),
                bg: bg ?? _c(245, 243, 238),
                fg: fg,
                shape: shape,
              )
            : null,
        url: url,
        referencePriceVnd: price,
        purchasePriceVnd: paid,
        categoryId: category,
        notes: notes,
      );
      if (status != 'wishlist') await products.setPurchaseStatus(id, status);
      ids[key] = id;
    }

    final navy = _c(30, 45, 90);
    final white = _c(250, 250, 250);
    final beige = _c(210, 190, 160);
    final black = _c(30, 30, 30);
    final denim = _c(70, 100, 150);
    final olive = _c(110, 120, 70);
    final pink = _c(225, 150, 170);
    final brown = _c(120, 80, 50);
    final grey = _c(150, 150, 150);
    final cream = _c(240, 230, 210);

    await product(
      'somi-trang',
      'Áo sơ mi trắng oxford',
      category: 'cat-top',
      shape: 'top',
      fg: white,
      bg: _c(200, 210, 225),
      price: 450000,
      url: 'https://shopee.vn/ao-so-mi-trang-oxford-i.1001.2001',
      status: 'owned',
      paid: 390000,
    );
    await product(
      'thun-den',
      'Áo thun đen basic',
      category: 'cat-top',
      shape: 'top',
      fg: black,
      price: 199000,
      url: 'https://shopee.vn/ao-thun-den-basic-i.1001.2002',
      status: 'owned',
      paid: 179000,
    );
    await product(
      'polo-navy',
      'Áo polo xanh navy',
      category: 'cat-top',
      shape: 'top',
      fg: navy,
      price: 320000,
      url: 'https://www.lazada.vn/products/ao-polo-navy-i3003.html',
    );
    await product(
      'len-be',
      'Áo len cổ tròn màu be',
      category: 'cat-top',
      shape: 'top',
      fg: beige,
      price: 590000,
      url: 'https://shopee.vn/ao-len-co-tron-be-i.1001.2004',
      notes: 'Chọn size M, chất len mỏng',
    );
    await product(
      'croptop-hong',
      'Áo croptop hồng',
      category: 'cat-top',
      shape: 'top',
      fg: pink,
      price: 159000,
      url: 'https://shopee.vn/ao-croptop-hong-i.1001.2005',
      status: 'ordered',
    );
    await product(
      'blazer-be',
      'Áo blazer be dáng suông',
      category: 'cat-jacket',
      shape: 'top',
      fg: beige,
      bg: _c(60, 60, 60),
      price: 890000,
      url: 'https://www.lazada.vn/products/ao-blazer-be-i3006.html',
    );
    await product(
      'jacket-jean',
      'Áo khoác jean wash nhạt',
      category: 'cat-jacket',
      shape: 'top',
      fg: denim,
      price: 650000,
      url: 'https://shopee.vn/ao-khoac-jean-wash-i.1001.2007',
      status: 'owned',
      paid: 520000,
    );
    await product(
      'bomber-reu',
      'Áo bomber xanh rêu',
      category: 'cat-jacket',
      shape: 'top',
      fg: olive,
      price: 720000,
      url: 'https://shopee.vn/ao-bomber-xanh-reu-i.1001.2008',
    );
    await product(
      'jean-dung',
      'Quần jean ống đứng',
      category: 'cat-bottom',
      shape: 'pants',
      fg: denim,
      price: 480000,
      url: 'https://shopee.vn/quan-jean-ong-dung-i.1001.2009',
      status: 'owned',
      paid: 450000,
    );
    await product(
      'kaki-be',
      'Quần kaki be',
      category: 'cat-bottom',
      shape: 'pants',
      fg: beige,
      price: 390000,
      url: 'https://www.lazada.vn/products/quan-kaki-be-i3010.html',
    );
    await product(
      'tay-den',
      'Quần tây đen ống suông',
      category: 'cat-bottom',
      shape: 'pants',
      fg: black,
      price: 550000,
      url: 'https://shopee.vn/quan-tay-den-ong-suong-i.1001.2011',
      status: 'owned',
      paid: 550000,
    );
    await product(
      'short-kem',
      'Quần short kem',
      category: 'cat-bottom',
      shape: 'pants',
      fg: cream,
      bg: _c(170, 190, 200),
      price: 250000,
      url: 'https://shopee.vn/quan-short-kem-i.1001.2012',
    );
    await product(
      'vay-midi',
      'Chân váy midi xếp ly',
      category: 'cat-bottom',
      shape: 'dress',
      fg: grey,
      price: 420000,
      url: 'https://shopee.vn/chan-vay-midi-xep-ly-i.1001.2013',
    );
    await product(
      'dam-hoa',
      'Đầm hoa nhí đi biển',
      category: 'cat-other',
      shape: 'dress',
      fg: pink,
      price: 520000,
      url: 'https://shopee.vn/dam-hoa-nhi-di-bien-i.1001.2014',
    );
    await product(
      'dam-den',
      'Đầm đen dự tiệc',
      category: 'cat-other',
      shape: 'dress',
      fg: black,
      bg: _c(230, 215, 200),
      price: 980000,
      url: 'https://www.lazada.vn/products/dam-den-du-tiec-i3015.html',
      status: 'ordered',
    );
    await product(
      'sneaker-trang',
      'Giày sneaker trắng',
      category: 'cat-shoes',
      shape: 'shoes',
      fg: white,
      bg: _c(180, 200, 190),
      price: 1250000,
      url: 'https://shopee.vn/giay-sneaker-trang-i.1001.2016',
      status: 'owned',
      paid: 1100000,
    );
    await product(
      'loafer-nau',
      'Giày loafer da nâu',
      category: 'cat-shoes',
      shape: 'shoes',
      fg: brown,
      price: 890000,
      url: 'https://shopee.vn/giay-loafer-da-nau-i.1001.2017',
    );
    await product(
      'sandal-be',
      'Sandal quai mảnh be',
      category: 'cat-shoes',
      shape: 'shoes',
      fg: beige,
      bg: _c(90, 90, 90),
      price: 350000,
      url: 'https://shopee.vn/sandal-quai-manh-i.1001.2018',
    );
    await product(
      'tote-vai',
      'Túi tote vải canvas',
      category: 'cat-bag',
      shape: 'bag',
      fg: cream,
      bg: _c(120, 140, 120),
      price: 180000,
      url: 'https://shopee.vn/tui-tote-canvas-i.1001.2019',
      status: 'owned',
      paid: 150000,
    );
    await product(
      'tui-deo-cheo',
      'Túi đeo chéo da đen',
      category: 'cat-bag',
      shape: 'bag',
      fg: black,
      price: 690000,
      url: 'https://www.lazada.vn/products/tui-deo-cheo-da-den-i3020.html',
    );
    await product(
      'mu-luoi-trai',
      'Mũ lưỡi trai be',
      category: 'cat-accessory',
      shape: 'other',
      fg: beige,
      bg: _c(50, 70, 90),
      price: 120000,
      url: 'https://shopee.vn/mu-luoi-trai-be-i.1001.2021',
    );
    await product(
      'kinh-mat',
      'Kính mát gọng đen',
      category: 'cat-accessory',
      shape: 'other',
      fg: black,
      price: 260000,
      url: 'https://shopee.vn/kinh-mat-gong-den-i.1001.2022',
    );
    // Link only, no image (as saved from Quick Add).
    await product(
      'that-lung',
      'Thắt lưng da',
      category: 'cat-accessory',
      shape: 'other',
      fg: brown,
      price: 290000,
      url: 'https://shopee.vn/that-lung-da-nam-i.1001.2023',
      image: false,
    );
    await product(
      'khan-lua',
      'Khăn lụa họa tiết',
      category: 'cat-accessory',
      shape: 'other',
      fg: pink,
      url: 'https://www.lazada.vn/products/khan-lua-hoa-tiet-i3024.html',
      image: false,
    );

    // ---- outfits -----------------------------------------------------------
    // Each slot: (label, product key or null, required).
    Future<void> outfit(
      String key,
      String title,
      img.Color fg,
      img.Color bg,
      List<(String, String?, bool)> slots,
    ) async {
      final id = await outfits.create(
        title: title,
        imagePath: _drawImage(
          pics,
          'outfit-$key',
          label: key.toUpperCase(),
          bg: bg,
          fg: fg,
          shape: 'outfit',
          height: 1350,
        ),
      );
      for (final (label, productKey, required) in slots) {
        final slot = await outfits.addSlot(id, label: label);
        await outfits.setRequired(slot, required);
        if (productKey != null) {
          await outfits.setSlotProduct(slot, ids[productKey]);
        }
      }
    }

    await outfit('di-lam', 'Đi làm thứ Hai', navy, _c(225, 230, 240), [
      ('Áo', 'somi-trang', true),
      ('Quần', 'tay-den', true),
      ('Giày', 'loafer-nau', true),
      ('Túi', 'tui-deo-cheo', false),
    ]);
    await outfit('cafe', 'Cà phê cuối tuần', denim, _c(245, 235, 220), [
      ('Áo', 'thun-den', true),
      ('Áo khoác', 'jacket-jean', false),
      ('Quần', 'jean-dung', true),
      ('Giày', 'sneaker-trang', true),
    ]);
    await outfit('hen-ho', 'Hẹn hò tối thứ Bảy', black, _c(240, 220, 215), [
      ('Đầm', 'dam-den', true),
      ('Giày', 'sandal-be', true),
      ('Túi', 'tui-deo-cheo', false),
    ]);
    await outfit('di-bien', 'Đi biển Nha Trang', pink, _c(200, 230, 240), [
      ('Đầm', 'dam-hoa', true),
      ('Giày', 'sandal-be', true),
      ('Mũ', 'mu-luoi-trai', false),
      ('Kính', 'kinh-mat', false),
    ]);
    await outfit('smart-casual', 'Smart casual đi họp', beige, _c(60, 65, 75), [
      ('Áo khoác', 'blazer-be', true),
      ('Áo', 'thun-den', true),
      ('Quần', 'kaki-be', true),
      ('Giày', 'loafer-nau', true),
      ('Thắt lưng', 'that-lung', false),
    ]);
    await outfit('dao-pho', 'Dạo phố mùa thu', olive, _c(235, 225, 205), [
      ('Áo', 'len-be', true),
      ('Áo khoác', 'bomber-reu', false),
      ('Quần', 'jean-dung', true),
      ('Giày', 'sneaker-trang', true),
    ]);
    await outfit(
      'basic-den-trang',
      'Basic đen trắng',
      black,
      _c(235, 235, 235),
      [
        ('Áo', 'somi-trang', true),
        ('Quần', 'jean-dung', true),
        ('Giày', 'sneaker-trang', true),
        ('Túi', 'tote-vai', false),
      ],
    );
    await outfit('nu-tinh', 'Nữ tính đi chơi', pink, _c(250, 240, 240), [
      ('Áo', 'croptop-hong', true),
      ('Chân váy', 'vay-midi', true),
      ('Giày', 'sandal-be', true),
      ('Khăn', 'khan-lua', false),
    ]);
    await outfit('the-thao', 'Thể thao nhẹ nhàng', grey, _c(215, 230, 220), [
      ('Áo', 'polo-navy', true),
      ('Quần', 'short-kem', true),
      ('Giày', 'sneaker-trang', true),
      ('Mũ', 'mu-luoi-trai', false),
    ]);
    // An outfit with an empty slot still to fill.
    await outfit('du-tiec-cuoi', 'Dự tiệc cưới', brown, _c(245, 240, 230), [
      ('Áo khoác', 'blazer-be', true),
      ('Quần', 'tay-den', true),
      ('Giày', null, true),
    ]);

    final backup = BackupService(
      paths: paths,
      datasetId: 'sample',
      db: s.db,
      gc: gc,
      bridge: DocumentBridge(),
    );
    final a = await backup.createArchive();
    File(a.zip.path).copySync(out);
    // ignore: avoid_print
    print(
      'ZIP ${File(out).lengthSync()} bytes: ${a.manifest.counts.outfits} outfits, '
      '${a.manifest.counts.products} products, ${a.manifest.counts.media} images',
    );
    await s.db.close();
    try {
      root.deleteSync(recursive: true);
    } on FileSystemException {
      // best effort
    }
  }, timeout: const Timeout(Duration(minutes: 5)));
}
