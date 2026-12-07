import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fixture.dart';

Future<void> _seed(Fixture f) async {
  final shoes = await f.products.create(
    title: 'Giày lười',
    url: 'https://shop.vn/giay',
    referencePriceVnd: 890000,
  );
  await f.products.setPurchaseStatus(shoes, 'owned');
  for (final title in ['Đi làm', 'Đi chơi']) {
    final o = await f.outfits.create(title: title, imagePath: f.newImage());
    final s = await f.outfits.addSlot(o, label: 'Giày');
    await f.outfits.setSlotProduct(s, shoes);
  }
}

Future<void> _openShoes(WidgetTester t) async {
  await settleReal(t, until: () => find.text('Đi làm').evaluate().isNotEmpty);
  await t.tap(find.text('Đi làm'));
  await t.pumpAndSettle();
  await t.tap(find.text('Giày lười'));
  await settleReal(
    t,
    until: () => find.text('Đang dùng trong 2 bộ đồ').evaluate().isNotEmpty,
  );
}

void main() {
  appTest('UX2-11: chi tiết món liệt kê các bộ đồ và mở được', (t, f) async {
    await _openShoes(t);
    expect(find.widgetWithText(ListTile, 'Đi làm'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Đi chơi'), findsOneWidget);
    await t.scrollUntilVisible(find.widgetWithText(ListTile, 'Đi chơi'), 200);
    await t.tap(find.widgetWithText(ListTile, 'Đi chơi'));
    await t.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Đi chơi'), findsOneWidget);
  }, seed: _seed);

  appTest('UX2-12: chạm "Giá đã mua" để nhập ngay', (t, f) async {
    await _openShoes(t);
    await t.tap(find.text('Giá đã mua: chưa nhập'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), '450000');
    await t.pump();
    expect(find.text('450.000'), findsOneWidget);
    await t.tap(find.widgetWithText(FilledButton, 'Lưu'));
    await settleReal(
      t,
      until: () => find.text('Giá đã mua: 450.000đ').evaluate().isNotEmpty,
    );
    expect(find.text('Giá đã mua: 450.000đ'), findsOneWidget);
  }, seed: _seed);
}
