import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/errors/app_error.dart';

import '../../support/fixture.dart';

void main() {
  late Fixture f;
  setUp(() async => f = await Fixture.create());
  tearDown(() => f.dispose());

  test('T02: Product có ảnh nhưng không giá/link lưu được', () async {
    final id = await f.products.create(imagePath: f.newImage());
    final item = (await f.products.watchOne(id).first)!;
    expect(item.mediaId, isNotNull);
    expect(item.url, isNull);
    expect(item.product.referencePriceVnd, isNull);
    expect(item.product.purchaseStatus, 'wishlist');
  });

  test(
    'T03: chỉ có link hợp lệ, tên gợi ý theo hostname, bổ sung ảnh sau',
    () async {
      final id = await f.products.create(url: 'https://www.shopee.vn/ao-1');
      var item = (await f.products.watchOne(id).first)!;
      expect(item.product.title, startsWith('shopee.vn – '));
      expect(item.mediaId, isNull);
      await f.products.setImage(id, f.newImage());
      item = (await f.products.watchOne(id).first)!;
      expect(item.mediaId, isNotNull);
    },
  );

  test('cần ít nhất ảnh hoặc link; link sai scheme bị từ chối', () async {
    expect(() => f.products.create(), throwsA(isA<AppException>()));
    expect(
      () => f.products.create(url: 'intent://x'),
      throwsA(
        isA<AppException>().having(
          (e) => e.kind,
          'kind',
          AppErrorKind.invalidUrl,
        ),
      ),
    );
    expect(await f.count('products'), 0);
  });

  test('giá null và giá 0 được lưu khác nhau (T09)', () async {
    final a = await f.products.create(url: 'https://a.vn/1');
    final b = await f.products.create(
      url: 'https://a.vn/2',
      referencePriceVnd: 0,
    );
    expect(
      (await f.products.watchOne(a).first)!.product.referencePriceVnd,
      isNull,
    );
    expect((await f.products.watchOne(b).first)!.product.referencePriceVnd, 0);
  });

  test('T38: cùng URL, hai Product độc lập về trạng thái sở hữu', () async {
    final black = await f.products.create(
      title: 'Áo đen M',
      url: 'https://a.vn/ao',
    );
    final white = await f.products.create(
      title: 'Áo trắng M',
      url: 'https://a.vn/ao',
    );
    await f.products.setPurchaseStatus(black, 'owned');
    expect(
      (await f.products.watchOne(black).first)!.product.purchaseStatus,
      'owned',
    );
    expect(
      (await f.products.watchOne(white).first)!.product.purchaseStatus,
      'wishlist',
    );
  });

  test('T06: đánh dấu owned một lần, mọi Outfit thấy', () async {
    final p = await f.products.create(url: 'https://a.vn/ao');
    final o1 = await f.outfits.create(imagePath: f.newImage());
    final o2 = await f.outfits.create(imagePath: f.newImage());
    for (final o in [o1, o2]) {
      final s = await f.outfits.addSlot(o, label: 'Áo');
      await f.outfits.setSlotProduct(s, p);
    }
    await f.products.setPurchaseStatus(p, 'owned');
    for (final o in [o1, o2]) {
      final d = (await f.outfits.watchDetail(o).first)!;
      expect(d.slots.single.purchaseStatus, 'owned');
    }
  });

  test(
    'T40: sửa Product dùng chung tác động mọi nơi; bản sao độc lập',
    () async {
      final p = await f.products.create(
        title: 'Áo',
        url: 'https://a.vn/ao',
        imagePath: f.newImage(),
      );
      final o1 = await f.outfits.create(imagePath: f.newImage());
      final o2 = await f.outfits.create(imagePath: f.newImage());
      for (final o in [o1, o2]) {
        final s = await f.outfits.addSlot(o, label: 'Áo');
        await f.outfits.setSlotProduct(s, p);
      }
      await f.products.update(
        p,
        title: 'Áo len',
        url: 'https://a.vn/ao',
        referencePriceVnd: 300000,
      );
      for (final o in [o1, o2]) {
        final d = (await f.outfits.watchDetail(o).first)!;
        expect(d.slots.single.productTitle, 'Áo len');
      }
      await f.products.setPurchaseStatus(p, 'owned');
      final copy = await f.products.duplicate(p);
      final c = (await f.products.watchOne(copy).first)!;
      expect(copy, isNot(p));
      expect(c.product.purchaseStatus, 'wishlist');
      expect(c.product.isArchived, isFalse);
      expect(c.url, 'https://a.vn/ao');
      expect(c.mediaId, (await f.products.watchOne(p).first)!.mediaId);
      expect(c.outfitCount, 0);
      expect((await f.products.watchOne(p).first)!.outfitCount, 2);
    },
  );

  test('ẩn/hiện lại Product không đổi trạng thái sở hữu', () async {
    final p = await f.products.create(url: 'https://a.vn/ao');
    await f.products.setPurchaseStatus(p, 'owned');
    await f.products.setArchived(p, true);
    expect(await f.products.watchAll().first, isEmpty);
    final all = await f.products.watchAll(includeArchived: true).first;
    expect(all.single.product.purchaseStatus, 'owned');
    await f.products.setArchived(p, false);
    expect(await f.products.watchAll().first, hasLength(1));
  });

  test('sửa: xóa link khi để trống', () async {
    final p = await f.products.create(
      title: 'x',
      url: 'https://a.vn/ao',
      imagePath: f.newImage(),
    );
    await f.products.update(p, title: 'x', url: '  ');
    expect((await f.products.watchOne(p).first)!.url, isNull);
  });

  test(
    'T47: giá đã mua tách riêng; tổng dự kiến vẫn dùng giá tham khảo',
    () async {
      final p = await f.products.create(
        url: 'https://a.vn/ao',
        referencePriceVnd: 250000,
        purchasePriceVnd: 0,
      );
      var row = (await f.products.watchOne(p).first)!.product;
      expect(row.referencePriceVnd, 250000);
      expect(row.purchasePriceVnd, 0); // 0 is a real price, not "unknown"
      final o = await f.outfits.create(imagePath: f.newImage());
      final s = await f.outfits.addSlot(o, label: 'Áo');
      await f.outfits.setSlotProduct(s, p);
      await f.products.update(
        p,
        title: 'Áo',
        url: 'https://a.vn/ao',
        referencePriceVnd: 250000,
        purchasePriceVnd: 270000,
      );
      row = (await f.products.watchOne(p).first)!.product;
      expect(row.purchasePriceVnd, 270000);
      final d = (await f.outfits.watchDetail(o).first)!;
      expect(d.slots.single.referencePriceVnd, 250000);
      final none = await f.products.create(url: 'https://a.vn/x');
      expect(
        (await f.products.watchOne(none).first)!.product.purchasePriceVnd,
        isNull,
      );
    },
  );
}
