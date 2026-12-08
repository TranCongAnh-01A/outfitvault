import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/features/quick_add/data/quick_add_draft_store.dart';
import 'package:outfitvault/features/quick_add/data/quick_add_service.dart';
import 'package:outfitvault/features/quick_add/domain/url_extraction.dart';
import 'package:path/path.dart' as p;

import '../../support/fixture.dart';

void main() {
  group('extractHttpUrls', () {
    test('finds the link in a typical share text', () {
      final urls = extractHttpUrls(
        'Áo khoác đẹp quá https://shop.vn/ao-1?id=3.',
      );
      expect(urls.map((u) => u.toString()), ['https://shop.vn/ao-1?id=3']);
    });

    test('several links keep order and drop duplicates', () {
      final urls = extractHttpUrls(
        'a https://a.vn/x b (http://b.vn/y) c https://a.vn/x',
      );
      expect(urls.map((u) => u.host), ['a.vn', 'b.vn']);
    });

    test('never returns other schemes', () {
      expect(
        extractHttpUrls('intent://x#Intent;end javascript:alert(1) file:///a'),
        isEmpty,
      );
      expect(extractHttpUrls('chỉ có chữ'), isEmpty);
    });
  });

  group('QuickAddDraftStore', () {
    late Directory tmp;
    setUp(() => tmp = Directory.systemTemp.createTempSync('ov_qa'));
    tearDown(() => tmp.deleteSync(recursive: true));

    test('remembers a draft and expires it after the TTL', () async {
      var now = DateTime.utc(2026, 12, 1);
      final path = p.join(tmp.path, 'control', 'quick_add.json');
      final store = QuickAddDraftStore(path, clock: () => now);
      await store.record('d1', 'p1');
      expect(await store.productFor('d1'), 'p1');
      now = now.add(const Duration(days: 29));
      expect(await store.productFor('d1'), 'p1');
      now = now.add(const Duration(days: 2));
      expect(await store.productFor('d1'), isNull);
    });

    test('a corrupt file reads as empty', () async {
      final path = p.join(tmp.path, 'q.json');
      File(path).writeAsStringSync('{not json');
      final store = QuickAddDraftStore(path);
      expect(await store.productFor('x'), isNull);
      await store.record('x', 'p');
      expect(await store.productFor('x'), 'p');
    });
  });

  group('QuickAddService', () {
    late Fixture f;
    late QuickAddService service;
    late QuickAddDraftStore store;

    setUp(() async {
      f = (await Fixture.create());
      store = QuickAddDraftStore(
        p.join(f.services.paths.controlDir, 'quick_add.json'),
      );
      service = QuickAddService(products: f.products, store: store);
    });
    tearDown(() async => f.dispose());

    // T16 / T16b: the same share event never saves twice.
    test('same draftId twice creates one product', () async {
      final a = await service.save(draftId: 'd1', url: 'https://shop.vn/a');
      final b = await service.save(draftId: 'd1', url: 'https://shop.vn/a');
      expect(a.alreadySaved, isFalse);
      expect(b.alreadySaved, isTrue);
      expect(b.productId, a.productId);
      expect(await f.count('products'), 1);
    });

    test('concurrent saves of one draft join into one product', () async {
      final results = await Future.wait([
        service.save(draftId: 'd1', url: 'https://shop.vn/a'),
        service.save(draftId: 'd1', url: 'https://shop.vn/a'),
      ]);
      expect(results[0].productId, results[1].productId);
      expect(await f.count('products'), 1);
    });

    // T45: a new share event of the same URL may make a variant.
    test('same URL with a new draftId creates a second product', () async {
      final a = await service.save(draftId: 'd1', url: 'https://shop.vn/a');
      final b = await service.save(draftId: 'd2', url: 'https://shop.vn/a');
      expect(b.productId, isNot(a.productId));
      expect(await f.count('products'), 2);
    });

    test('a deleted product lets the draft be saved again', () async {
      final a = await service.save(draftId: 'd1', url: 'https://shop.vn/a');
      await f.products.delete(a.productId);
      final b = await service.save(draftId: 'd1', url: 'https://shop.vn/a');
      expect(b.alreadySaved, isFalse);
      expect(await f.count('products'), 1);
    });

    // T52: link-only product, no slot, hostname name.
    test('link-only product gets a hostname name and no slot', () async {
      final r = await service.save(
        draftId: 'd1',
        url: 'https://www.zara.com/vn/x',
      );
      final item = await f.products.watchOne(r.productId).first;
      expect(item!.product.title, startsWith('zara.com'));
      expect(item.url, 'https://www.zara.com/vn/x');
      expect(await f.count('slot_options'), 0);
    });

    test('attaches to the chosen slot in the same write', () async {
      final img = f.newImage();
      final outfit = await f.outfits.create(imagePath: img);
      final slot = await f.outfits.addSlot(outfit, label: 'Áo');
      final r = await service.save(
        draftId: 'd1',
        url: 'https://shop.vn/a',
        outfitId: outfit,
        slotId: slot,
      );
      final detail = await f.outfits.watchDetail(outfit).first;
      expect(detail!.slots.single.productId, r.productId);
      expect(await store.lastOutfitId(), outfit);
    });

    test('needs a link or an image', () async {
      await expectLater(service.save(draftId: 'd1'), throwsA(anything));
      expect(await f.count('products'), 0);
    });
  });

  test('UX2-19: chữ đi kèm link thành gợi ý tên', () {
    expect(
      sharedTextName('Áo thun NASA mèo con https://shopee.vn/x-i.1.2'),
      'Áo thun NASA mèo con',
    );
    expect(sharedTextName('https://shop.vn/a'), isNull);
    expect(sharedTextName('ao dep qua'), 'ao dep qua');
    expect(sharedTextName(' 123 '), isNull);
  });

  group('UX3-10: chữ chia sẻ kiểu Shopee', () {
    const shopee =
        'Xem Áo thun NASA form rộng tay lỡ unisex cotton 100% Form Rộng '
        'với giá ₫129.000. Mua ngay trên Shopee! https://s.shopee.vn/abc';

    test('bỏ "Xem" đầu câu và câu bán hàng ở cuối', () {
      expect(
        sharedTextName(shopee),
        'Áo thun NASA form rộng tay lỡ unisex cotton 100% Form Rộng',
      );
      expect(
        sharedTextName(
          'Check out Giày sneaker trắng for ₫350.000. Get it on Shopee now! '
          'https://shopee.vn/x',
        ),
        'Giày sneaker trắng',
      );
      expect(
        sharedTextName('Đầm hoa nhí - Mua ngay! https://shop.vn/d'),
        'Đầm hoa nhí',
      );
      // Ordinary names are kept as they are.
      expect(sharedTextName('Xem phim áo thun'), 'phim áo thun');
      expect(
        sharedTextName('Áo thun NASA mèo con https://shopee.vn/x-i.1.2'),
        'Áo thun NASA mèo con',
      );
    });

    test('gợi ý giá lấy từ chữ', () {
      expect(sharedTextPrice(shopee), 129000);
      expect(sharedTextPrice('Váy ₫99.000 - ₫129.000 https://a.vn'), 99000);
      expect(sharedTextPrice('Quần 250.000đ'), 250000);
      expect(sharedTextPrice('Quần 1,250,000 VND'), 1250000);
      expect(sharedTextPrice('Áo 2 màu https://a.vn/p/129000'), isNull);
      expect(sharedTextPrice('Áo cotton 100%'), isNull);
      expect(sharedTextPrice('Size 38 đẹp'), isNull);
    });
  });

  group('PH-04: chuỗi Shopee thật (điện thoại thật)', () {
    const real =
        'Cơ hội sở hữu Áo khoác bò was chất liệu jean cotton áo khoác nam '
        'thời trang thiết kế dày dặn nam tính - Chất jean cao cấp với giá '
        'chỉ 181.640₫! Mua ngay trên Shopee! https://vn.shp.ee/3cUzPsY2';

    test('bỏ "Cơ hội sở hữu", lấy đủ tên trước "với giá chỉ"', () {
      expect(
        sharedTextName(real),
        'Áo khoác bò was chất liệu jean cotton áo khoác nam thời trang '
        'thiết kế dày dặn nam tính - Chất jean cao cấp',
      );
    });

    test('giá có ₫ đứng sau số', () {
      expect(sharedTextPrice(real), 181640);
    });

    test('link rút gọn vn.shp.ee được lấy', () {
      expect(
        extractHttpUrls(real).single.toString(),
        'https://vn.shp.ee/3cUzPsY2',
      );
    });

    test('tên quá dài chỉ cắt ở ranh giới từ', () {
      final long = 'Áo ${List.filled(60, 'dài').join(' ')} https://a.vn/x';
      final name = sharedTextName(long)!;
      expect(name.length, lessThanOrEqualTo(sharedNameMaxLength));
      expect(name.endsWith('dài'), isTrue);
    });
  });
}
