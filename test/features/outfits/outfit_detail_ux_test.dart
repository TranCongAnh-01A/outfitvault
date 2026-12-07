import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fixture.dart';

/// One outfit with two required slots; the jacket is expensive.
Future<String> _seed(Fixture f) async {
  final o = await f.outfits.create(title: 'Đi làm', imagePath: f.newImage());
  final jacket = await f.products.create(
    title: 'Áo khoác dạ dáng dài hai hàng khuy màu be rất đẹp',
    url: 'https://shop.vn/ao-khoac',
    referencePriceVnd: 1357000,
  );
  final shoes = await f.products.create(
    title: 'Giày lười',
    url: 'https://shop.vn/giay',
    referencePriceVnd: 890000,
  );
  await f.products.setPurchaseStatus(shoes, 'owned');
  final s1 = await f.outfits.addSlot(o, label: 'Áo');
  await f.outfits.setSlotProduct(s1, jacket);
  final s2 = await f.outfits.addSlot(o, label: 'Giày');
  await f.outfits.setSlotProduct(s2, shoes);
  return o;
}

Future<void> _openOutfit(WidgetTester t) async {
  await settleReal(t, until: () => find.text('Đi làm').evaluate().isNotEmpty);
  await t.tap(find.text('Đi làm'));
  await t.pumpAndSettle();
}

void main() {
  appTest('UX-18: thẻ bộ đồ trên Home có chip tiến độ', (t, f) async {
    await settleReal(t, until: () => find.text('Đi làm').evaluate().isNotEmpty);
    expect(find.text('1/2 đã có'), findsOneWidget);
  }, seed: _seed);

  appTest('UX-03: mỗi dòng hiện trạng thái và đổi được ngay tại dòng', (
    t,
    f,
  ) async {
    await _openOutfit(t);
    expect(find.text('Muốn mua'), findsOneWidget);
    expect(find.text('Đã có'), findsOneWidget);
    expect(find.text('Đã có 1/2 món đồ bắt buộc'), findsOneWidget);

    await t.tap(find.text('Muốn mua'));
    await t.pumpAndSettle();
    await t.tap(find.text('Đã có').last);
    await settleReal(
      t,
      until: () => find.text('Sẵn sàng để mặc').evaluate().isNotEmpty,
    );
    expect(find.text('Đã có 2/2 món đồ bắt buộc'), findsOneWidget);
    expect(find.text('Sẵn sàng để mặc'), findsOneWidget);
  }, seed: _seed);

  appTest('UX-08: chữ 160% không cắt giá', (t, f) async {
    t.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await _openOutfit(t);
    final price = find.text('1.357.000đ');
    expect(price, findsOneWidget);
    final paragraph = t.renderObject<RenderParagraph>(price);
    expect(paragraph.didExceedMaxLines, isFalse);
    // The whole price fits inside its box (no clipping by the row).
    final size = t.getSize(price);
    expect(size.width, greaterThan(paragraph.getMaxIntrinsicWidth(100) - 1));
    expect(t.takeException(), isNull);
  }, seed: _seed);

  appTest('UX-04: không còn chữ "Slot" trên màn chi tiết và Thêm nhanh', (
    t,
    f,
  ) async {
    await _openOutfit(t);
    expect(find.textContaining('Slot'), findsNothing);
    expect(find.text('Thêm món đồ'), findsOneWidget);
  }, seed: _seed);

  group('UX2-02: thêm món đồ không tạo vị trí rỗng', () {
    Future<void> seedEmptyShoes(Fixture f) async {
      final o = await _seed(f);
      await f.outfits.addSlot(o, label: 'Giày');
      await f.products.create(
        title: 'Sandal quai mảnh',
        url: 'https://shop.vn/sandal',
      );
    }

    Future<void> openAddDialog(WidgetTester t) async {
      await _openOutfit(t);
      await t.scrollUntilVisible(find.text('Thêm món đồ'), 200);
      await t.tap(find.text('Thêm món đồ'));
      await t.pumpAndSettle();
    }

    appTest('chọn vị trí rồi Back ở màn chọn món: không tạo gì', (t, f) async {
      final before = await t.runAsync(() => f.count('outfit_slots'));
      await openAddDialog(t);
      await t.tap(find.widgetWithText(ActionChip, 'Quần'));
      await t.pumpAndSettle();
      expect(find.text('Chọn món đồ'), findsOneWidget);
      await t.tap(find.byType(BackButton));
      await settleReal(t);
      expect(await t.runAsync(() => f.count('outfit_slots')), before);
    }, seed: _seed);

    appTest('vị trí cùng tên đang trống thì dùng lại', (t, f) async {
      final before = await t.runAsync(() => f.count('outfit_slots'));
      await openAddDialog(t);
      // The dialog tells which positions already exist.
      expect(find.text('Giày (đang trống)'), findsOneWidget);
      await t.tap(find.text('Giày (đang trống)'));
      await t.pumpAndSettle();
      await t.tap(find.text('Sandal quai mảnh'));
      await settleReal(t);
      expect(await t.runAsync(() => f.count('outfit_slots')), before);
      expect(await t.runAsync(() => f.count('slot_options')), 3);
    }, seed: seedEmptyShoes);

    appTest('chọn món xong mới tạo vị trí mới, có món luôn', (t, f) async {
      final before = await t.runAsync(() => f.count('outfit_slots'));
      await openAddDialog(t);
      await t.tap(find.widgetWithText(ActionChip, 'Quần'));
      await t.pumpAndSettle();
      await t.tap(find.text('Sandal quai mảnh'));
      await settleReal(t);
      expect(await t.runAsync(() => f.count('outfit_slots')), before! + 1);
      expect(await t.runAsync(() => f.count('slot_options')), 3);
    }, seed: seedEmptyShoes);

    appTest('"Tạo vị trí trống" là lựa chọn riêng', (t, f) async {
      final before = await t.runAsync(() => f.count('outfit_slots'));
      await openAddDialog(t);
      await t.enterText(find.byType(TextField), 'Túi');
      await t.pump();
      await t.tap(find.text('Chỉ tạo vị trí trống'));
      await settleReal(t);
      expect(await t.runAsync(() => f.count('outfit_slots')), before! + 1);
    }, seed: _seed);
  });

  appTest('UX2-06: xóa vị trí đang có món phải xác nhận', (t, f) async {
    await _openOutfit(t);
    final before = await t.runAsync(() => f.count('outfit_slots'));
    await t.tap(find.byTooltip('Tùy chọn').first);
    await t.pumpAndSettle();
    await t.tap(find.text('Xóa vị trí'));
    await t.pumpAndSettle();
    expect(find.text('Xóa vị trí “Áo”?'), findsOneWidget);
    expect(find.textContaining('vẫn còn trong thư viện'), findsOneWidget);
    await t.tap(find.text('Hủy'));
    await settleReal(t);
    expect(await t.runAsync(() => f.count('outfit_slots')), before);

    await t.tap(find.byTooltip('Tùy chọn').first);
    await t.pumpAndSettle();
    await t.tap(find.text('Xóa vị trí'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Xóa vị trí'));
    await settleReal(t);
    expect(await t.runAsync(() => f.count('outfit_slots')), before! - 1);
    expect(await t.runAsync(() => f.count('products')), 2);
  }, seed: _seed);

  appTest('UX2-20: đổi tên vị trí', (t, f) async {
    await _openOutfit(t);
    await t.tap(find.byTooltip('Tùy chọn').first);
    await t.pumpAndSettle();
    await t.tap(find.text('Đổi tên vị trí'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'Áo ngoài');
    await t.tap(find.widgetWithText(FilledButton, 'Lưu'));
    await settleReal(
      t,
      until: () => find.text('Áo ngoài').evaluate().isNotEmpty,
    );
    expect(find.text('Áo ngoài'), findsOneWidget);
  }, seed: _seed);
}
