import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fixture.dart';

Future<void> _seed(Fixture f) async {
  final o = await f.outfits.create(title: 'Đi làm', imagePath: f.newImage());
  await f.outfits.addSlot(o, label: 'Giày');
  await f.outfits.create(title: 'Đi chơi', imagePath: f.newImage());
  await f.products.create(
    title: 'Giày lười da',
    url: 'https://shop.vn/giay',
    referencePriceVnd: 450000,
  );
}

Future<void> _openProduct(WidgetTester t) async {
  await settleReal(t);
  await t.tap(find.text('Muốn mua').last);
  await settleReal(
    t,
    until: () => find.text('Giày lười da').evaluate().isNotEmpty,
  );
  await t.tap(find.text('Giày lười da'));
  await t.pumpAndSettle();
}

void main() {
  appTest('UX3-08: gắn món vào bộ đồ từ màn chi tiết món', (t, f) async {
    await _openProduct(t);
    expect(find.text('Chưa dùng trong bộ đồ nào'), findsOneWidget);
    // UX3-04: the name is not repeated in the top bar.
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Giày lười da'),
      ),
      findsNothing,
    );
    await t.ensureVisible(find.text('Gắn vào bộ đồ'));
    await t.tap(find.text('Gắn vào bộ đồ'));
    await t.pumpAndSettle();
    expect(find.text('Gắn vào bộ đồ nào?'), findsOneWidget);
    await t.tap(find.text('Đi làm'));
    await settleReal(
      t,
      until: () => find.text('Gắn vào đây').evaluate().isNotEmpty,
    );
    // No empty-position button in this flow.
    expect(find.text('Chỉ tạo vị trí trống'), findsNothing);
    final slots = await t.runAsync(() => f.count('outfit_slots'));
    await t.tap(find.text('Giày (đang trống)'));
    await settleReal(
      t,
      until: () => find.text('Đã gắn vào “Đi làm”.').evaluate().isNotEmpty,
    );
    // The empty "Giày" position was filled, not a second one added.
    expect(await t.runAsync(() => f.count('outfit_slots')), slots);
    expect(await t.runAsync(() => f.count('slot_options')), 1);
    expect(find.text('Đang dùng trong 1 bộ đồ'), findsOneWidget);
  }, seed: _seed);

  appTest('UX3-17: Tạo bản sao có thông báo', (t, f) async {
    await _openProduct(t);
    await t.tap(find.byType(PopupMenuButton<String>).last);
    await t.pumpAndSettle();
    await t.tap(find.text('Tạo bản sao'));
    await settleReal(
      t,
      until: () => find
          .text('Đã tạo bản sao. Bạn đang xem bản sao.')
          .evaluate()
          .isNotEmpty,
    );
    expect(find.text('Đã tạo bản sao. Bạn đang xem bản sao.'), findsOneWidget);
    expect(await t.runAsync(() => f.count('products')), 2);
  }, seed: _seed);

  appTest('UX3-18: bộ đồ mới nói "Chưa có món nào"', (t, f) async {
    await settleReal(
      t,
      until: () => find.text('Đi chơi').evaluate().isNotEmpty,
    );
    await t.tap(find.text('Đi chơi'));
    await t.pumpAndSettle();
    expect(find.textContaining('Chưa có món nào'), findsOneWidget);
    expect(find.textContaining('thiết lập'), findsNothing);
  }, seed: _seed);
}
