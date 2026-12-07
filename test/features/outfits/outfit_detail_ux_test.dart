import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fixture.dart';

/// One outfit with two required slots; the jacket is expensive.
Future<void> _seed(Fixture f) async {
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
}
