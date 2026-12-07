import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:outfitvault/core/widgets/media_image.dart';

import '../support/app_harness.dart';
import '../support/fixture.dart';

Future<void> _seed(Fixture f) async {
  final o = await f.outfits.create(title: 'Đi làm', imagePath: f.newImage());
  final shoes = await f.products.create(
    title: 'Giày Penny loafer Da Bò Công Sở đế cao su chống trượt màu nâu',
    url: 'https://shopee.vn/giay',
    referencePriceVnd: 450000,
  );
  final s = await f.outfits.addSlot(o, label: 'Giày');
  await f.outfits.setSlotProduct(s, shoes);
}

/// The text is drawn whole: not cut by maxLines nor narrower than it needs.
void _expectWhole(WidgetTester t, Finder text) {
  final paragraph = t.renderObject<RenderParagraph>(text);
  expect(paragraph.didExceedMaxLines, isFalse);
  expect(
    paragraph.size.width,
    greaterThanOrEqualTo(paragraph.getMaxIntrinsicWidth(double.infinity) - 1),
  );
}

void _bigText(WidgetTester t) {
  t.platformDispatcher.textScaleFactorTestValue = 1.6;
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<void> _push(WidgetTester t, String route) async {
  unawaited(
    GoRouter.of(t.element(find.byType(Scaffold).first)).push<void>(route),
  );
  await t.pumpAndSettle();
}

void main() {
  appTest('UX3-05: chip lọc không cắt chữ ở cỡ chữ 160%', (t, f) async {
    _bigText(t);
    await settleReal(t);
    await t.tap(find.text('Muốn mua').last);
    await settleReal(
      t,
      until: () => find.text('Danh mục').evaluate().isNotEmpty,
    );
    for (final label in ['Danh mục', 'Có giá?', 'Sắp xếp']) {
      _expectWhole(t, find.text(label));
    }
    // Long shop names get two lines (UX3-04).
    final title = find.textContaining('Giày Penny loafer');
    expect(t.widget<Text>(title).maxLines, 2);
    expect(t.takeException(), isNull);
  }, seed: _seed);

  appTest('UX3-16: lọc ra 0 món có nút Bỏ lọc', (t, f) async {
    await settleReal(t);
    await t.tap(find.text('Muốn mua').last);
    await settleReal(t, until: () => find.text('Đã đặt').evaluate().isNotEmpty);
    await t.tap(find.widgetWithText(ChoiceChip, 'Đã đặt'));
    await t.pumpAndSettle();
    expect(find.text('Không có món phù hợp'), findsOneWidget);
    await t.tap(find.text('Bỏ lọc'));
    await t.pumpAndSettle();
    expect(find.textContaining('Giày Penny loafer'), findsOneWidget);
  }, seed: _seed);

  appTest('UX2-21: Thêm nhanh ở cỡ chữ 160% hiện đủ ô "Không gắn…"', (
    t,
    f,
  ) async {
    _bigText(t);
    await settleReal(t);
    await _push(t, '/quick-add');
    final text = find.text('Không gắn, lưu riêng vào thư viện').first;
    await t.ensureVisible(text);
    await t.pumpAndSettle();
    // The test font draws every letter as a wide square, so the words wrap
    // more than on a phone; what matters is that the field grows with them.
    final paragraph = t.renderObject<RenderParagraph>(text);
    expect(paragraph.size.height, greaterThan(40));
    // The field is tall enough for the (wrapped) text: nothing is clipped.
    final field = t.getRect(
      find.ancestor(of: text, matching: find.byType(InputDecorator)).first,
    );
    final rect = t.getRect(text);
    expect(rect.bottom, lessThanOrEqualTo(field.bottom));
    expect(rect.top, greaterThanOrEqualTo(field.top));
    expect(t.takeException(), isNull);
  }, seed: _seed);

  appTest('UX3-09: "Chọn món đồ" mờ cho tới khi gõ tên vị trí', (t, f) async {
    await settleReal(t, until: () => find.text('Đi làm').evaluate().isNotEmpty);
    await t.tap(find.text('Đi làm'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('Thêm món đồ'), 200);
    await t.tap(find.text('Thêm món đồ'));
    await t.pumpAndSettle();
    FilledButton button() => t.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Chọn món đồ'),
    );
    expect(button().onPressed, isNull);
    await t.enterText(find.byType(TextField), 'Áo ngoài');
    await t.pump();
    expect(button().onPressed, isNotNull);
  }, seed: _seed);

  appTest('UX3-15: ảnh thẻ bộ đồ ở Home đúng tỷ lệ 3:4', (t, f) async {
    await settleReal(t, until: () => find.text('Đi làm').evaluate().isNotEmpty);
    final size = t.getSize(find.byType(MediaThumb).first);
    expect(size.width / size.height, closeTo(3 / 4, 0.01));
  }, seed: _seed);
}
