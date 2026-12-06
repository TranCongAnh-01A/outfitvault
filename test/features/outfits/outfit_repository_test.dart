import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/errors/app_error.dart';

import '../../support/fixture.dart';

void main() {
  late Fixture f;
  setUp(() async => f = await Fixture.create());
  tearDown(() => f.dispose());

  test('T01: tạo Outfit chỉ có ảnh, tên mặc định', () async {
    final id = await f.outfits.create(imagePath: f.newImage());
    final detail = await f.outfits.watchDetail(id).first;
    expect(detail!.outfit.title, startsWith('Outfit – '));
    expect(detail.coverMediaId, isNotNull);
    expect(detail.slots, isEmpty);
  });

  test('tên tự đặt được lưu kèm search_key không dấu', () async {
    final id = await f.outfits.create(
      title: 'Đi cà phê',
      imagePath: f.newImage(),
    );
    final d = (await f.outfits.watchDetail(id).first)!;
    expect(d.outfit.title, 'Đi cà phê');
    expect(d.outfit.searchKey, 'di ca phe');
  });

  test(
    'T50: Slot mới mặc định bắt buộc, đổi được sang không bắt buộc',
    () async {
      final id = await f.outfits.create(imagePath: f.newImage());
      final slot = await f.outfits.addSlot(id, label: 'Áo ngoài');
      var d = (await f.outfits.watchDetail(id).first)!;
      expect(d.slots.single.isRequired, isTrue);
      await f.outfits.setRequired(slot, false);
      d = (await f.outfits.watchDetail(id).first)!;
      expect(d.slots.single.isRequired, isFalse);
    },
  );

  test('sắp xếp Slot lên/xuống', () async {
    final id = await f.outfits.create(imagePath: f.newImage());
    final a = await f.outfits.addSlot(id, label: 'A');
    await f.outfits.addSlot(id, label: 'B');
    await f.outfits.addSlot(id, label: 'C');
    await f.outfits.moveSlot(id, a, 1);
    var d = (await f.outfits.watchDetail(id).first)!;
    expect(d.slots.map((s) => s.label), ['B', 'A', 'C']);
    await f.outfits.moveSlot(id, a, -5 + 4); // -1: back to the top
    d = (await f.outfits.watchDetail(id).first)!;
    expect(d.slots.map((s) => s.label), ['A', 'B', 'C']);
  });

  test('T05: 1 Product dùng ở 3 Outfit, không nhân bản Product', () async {
    final product = await f.products.create(url: 'https://shop.vn/ao');
    for (var i = 0; i < 3; i++) {
      final o = await f.outfits.create(imagePath: f.newImage());
      final s = await f.outfits.addSlot(o, label: 'Áo');
      await f.outfits.setSlotProduct(s, product);
    }
    expect(await f.count('products'), 1);
    final item = (await f.products.watchOne(product).first)!;
    expect(item.outfitCount, 3);
  });

  test('T07: xóa Outfit giữ Product dùng chung', () async {
    final product = await f.products.create(url: 'https://shop.vn/ao');
    final o = await f.outfits.create(imagePath: f.newImage());
    final s = await f.outfits.addSlot(o, label: 'Áo');
    await f.outfits.setSlotProduct(s, product);
    await f.outfits.delete(o);
    expect(await f.count('products'), 1);
    expect(await f.count('outfit_slots'), 0);
    expect((await f.products.watchOne(product).first)!.outfitCount, 0);
  });

  test('T08: xóa Product đang dùng làm Slot trống, Slot còn nguyên', () async {
    final product = await f.products.create(url: 'https://shop.vn/ao');
    final o = await f.outfits.create(imagePath: f.newImage());
    final s = await f.outfits.addSlot(o, label: 'Áo');
    await f.outfits.setSlotProduct(s, product);
    await f.products.delete(product);
    final d = (await f.outfits.watchDetail(o).first)!;
    expect(d.slots, hasLength(1));
    expect(d.slots.single.hasProduct, isFalse);
  });

  test('đổi món chính của Slot chỉ còn một lựa chọn', () async {
    final a = await f.products.create(url: 'https://a.vn/x');
    final b = await f.products.create(url: 'https://b.vn/x');
    final o = await f.outfits.create(imagePath: f.newImage());
    final s = await f.outfits.addSlot(o, label: 'Áo');
    await f.outfits.setSlotProduct(s, a);
    await f.outfits.setSlotProduct(s, b);
    expect(await f.count('slot_options'), 1);
    final d = (await f.outfits.watchDetail(o).first)!;
    expect(d.slots.single.productId, b);
    await f.outfits.setSlotProduct(s, null);
    expect(await f.count('slot_options'), 0);
  });

  test('thay ảnh: Outfit luôn có đúng một ảnh', () async {
    final o = await f.outfits.create(imagePath: f.newImage());
    final before = (await f.outfits.watchDetail(o).first)!.coverMediaId;
    await f.outfits.replaceImage(o, f.newImage());
    final after = (await f.outfits.watchDetail(o).first)!.coverMediaId;
    expect(after, isNot(before));
    expect(await f.count('outfit_images'), 1);
  });

  test('sửa Outfit: link nguồn sai bị từ chối', () async {
    final o = await f.outfits.create(imagePath: f.newImage());
    expect(
      () => f.outfits.update(o, title: 'x', sourceUrl: 'javascript:1'),
      throwsA(
        isA<AppException>().having(
          (e) => e.kind,
          'kind',
          AppErrorKind.invalidUrl,
        ),
      ),
    );
    await f.outfits.update(
      o,
      title: 'Mới',
      notes: ' ghi chú ',
      sourceUrl: 'https://x.vn',
    );
    final d = (await f.outfits.watchDetail(o).first)!;
    expect(d.outfit.notes, 'ghi chú');
    expect(d.outfit.sourceUrl, 'https://x.vn');
  });

  test('yêu thích bật/tắt', () async {
    final o = await f.outfits.create(imagePath: f.newImage());
    await f.outfits.setFavorite(o, true);
    expect((await f.outfits.watchAll().first).single.outfit.favorite, isTrue);
  });
}
