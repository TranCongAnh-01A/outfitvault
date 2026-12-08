import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/database/app_database.dart';
import 'package:outfitvault/core/utils/label_match.dart';
import 'package:outfitvault/features/outfits/data/outfit_repository.dart';
import 'package:outfitvault/features/outfits/domain/slot_reuse.dart';

import '../support/app_harness.dart';
import '../support/fixture.dart';

SlotView _slot(String id, String label, {String? categoryId}) => SlotView(
  slotId: id,
  label: label,
  position: 0,
  isRequired: true,
  categoryId: categoryId,
);

/// "Đi làm" with two empty positions the user typed: "Đầm" and "Mũ".
Future<void> _seed(Fixture f) async {
  final o = await f.outfits.create(title: 'Đi làm', imagePath: f.newImage());
  await f.outfits.addSlot(o, label: 'Đầm');
  await f.outfits.addSlot(o, label: 'Mũ');
  await f.products.create(
    title: 'Đầm hoa nhí',
    url: 'https://a.vn/dam',
    categoryId: 'cat-dress',
  );
  await f.products.create(title: 'Áo thun', url: 'https://a.vn/ao');
  // Newest last, so it is at the top of Muốn mua even with big text.
  await f.products.create(
    title: 'Mũ bucket kaki',
    url: 'https://a.vn/mu',
    categoryId: 'cat-hat',
  );
}

Future<String?> _one(WidgetTester t, Fixture f, String sql) async {
  final row = await t.runAsync(
    () => f.services.db.customSelect(sql).getSingleOrNull(),
  );
  return row?.data.values.first?.toString();
}

void _expectWhole(WidgetTester t, Finder text) {
  final paragraph = t.renderObject<RenderParagraph>(text);
  expect(paragraph.didExceedMaxLines, isFalse);
  expect(
    paragraph.size.width,
    greaterThanOrEqualTo(paragraph.getMaxIntrinsicWidth(double.infinity) - 1),
  );
}

void main() {
  group('UX3-11: danh mục mặc định', () {
    test('9 mục theo thứ tự, có Váy/Đầm và Mũ', () {
      expect(
        [for (final c in defaultCategories) c.name],
        [
          'Áo',
          'Áo khoác',
          'Quần',
          'Váy/Đầm',
          'Giày',
          'Mũ',
          'Phụ kiện',
          'Túi',
          'Khác',
        ],
      );
      expect(defaultCategories.map((c) => c.id).toSet(), hasLength(9));
    });

    test('nhãn "Váy", "Đầm" khớp danh mục "Váy/Đầm"; "Mũ" khớp "Mũ"', () {
      expect(sameLabel('Đầm', 'Váy/Đầm'), isTrue);
      expect(sameLabel('vay ', 'Váy/Đầm'), isTrue);
      expect(sameLabel('Váy/Đầm', 'váy/đầm'), isTrue);
      expect(sameLabel('MŨ', 'Mũ'), isTrue);
      expect(sameLabel('Mũ', 'Váy/Đầm'), isFalse);
      expect(sameLabel('Áo', 'Áo khoác'), isFalse);
      expect(sameLabel('', 'Áo'), isFalse);
    });

    test('đoán vị trí: vị trí "Mũ"/"Đầm" người dùng gõ khớp danh mục mới', () {
      final slots = [_slot('dam', 'Đầm'), _slot('mu', 'Mũ'), _slot('ao', 'Áo')];
      expect(
        suggestedEmptySlot(
          slots,
          categoryId: 'cat-hat',
          categoryName: 'Mũ',
        )?.slotId,
        'mu',
      );
      expect(
        suggestedEmptySlot(
          slots,
          categoryId: 'cat-dress',
          categoryName: 'Váy/Đầm',
        )?.slotId,
        'dam',
      );
      // A "Váy" position also takes a dress, and a "Váy/Đầm" position takes
      // an item named "Đầm …" with no category yet.
      expect(
        suggestedEmptySlot([
          _slot('vay', 'Váy'),
        ], categoryName: 'Váy/Đầm')?.slotId,
        'vay',
      );
      expect(
        suggestedEmptySlot([
          _slot('vd', 'Váy/Đầm'),
        ], name: 'Đầm hoa nhí đi biển')?.slotId,
        'vd',
      );
      expect(suggestedEmptySlot(slots, name: 'Mũ bucket kaki')?.slotId, 'mu');
    });
  });

  Future<void> openAttach(WidgetTester t, String item) async {
    await settleReal(t);
    await t.tap(find.text('Muốn mua').last);
    await settleReal(t, until: () => find.text(item).evaluate().isNotEmpty);
    await t.tap(find.text(item));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Gắn vào bộ đồ'));
    await t.tap(find.text('Gắn vào bộ đồ'));
    await t.pumpAndSettle();
    await t.tap(find.text('Đi làm'));
    await settleReal(t);
  }

  /// Every chip whole (it may wrap, never cut) and inside the dialog.
  void expectChipsFit(WidgetTester t, List<String?> labels) {
    final dialog = t.getRect(find.byType(AlertDialog));
    for (final l in labels) {
      final paragraph = t.renderObject<RenderParagraph>(find.text(l!));
      expect(paragraph.didExceedMaxLines, isFalse, reason: l);
      final chip = t.getRect(
        find.ancestor(of: find.text(l), matching: find.byType(ActionChip)),
      );
      expect(dialog.contains(chip.topLeft), isTrue, reason: l);
      expect(chip.right, lessThanOrEqualTo(dialog.right), reason: l);
    }
  }

  List<String?> chipLabels(WidgetTester t) => [
    for (final c in t.widgetList<ActionChip>(find.byType(ActionChip)))
      (c.label as Text).data,
  ];

  for (final scale in [1.0, 1.6]) {
    appTest('UX3-11: hộp Thêm món đồ có đủ 9 chip, gọn ở cỡ chữ $scale', (
      t,
      f,
    ) async {
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await settleReal(
        t,
        until: () => find.text('Đi làm').evaluate().isNotEmpty,
      );
      await t.tap(find.text('Đi làm'));
      await settleReal(t);
      await t.tap(find.text('Thêm món đồ').last);
      await t.pumpAndSettle();
      final labels = chipLabels(t);
      expect(labels, [
        'Áo',
        'Áo khoác',
        'Quần',
        'Váy/Đầm (đang trống)',
        'Giày',
        'Mũ (đang trống)',
        'Phụ kiện',
        'Túi',
        'Khác',
      ]);
      expectChipsFit(t, labels);
      expect(t.takeException(), isNull);
    }, seed: _seed);
  }

  appTest(
    'UX3-11: Gắn vào bộ đồ: chip Mũ đứng đầu, điền vị trí "Mũ" có sẵn',
    (t, f) async {
      await openAttach(t, 'Mũ bucket kaki');
      final labels = chipLabels(t);
      // The item's own category first, then the rest in order.
      expect(labels.first, 'Mũ (đang trống)');
      expect(labels, contains('Váy/Đầm (đang trống)'));
      expect(labels, hasLength(9));
      expectChipsFit(t, labels);
      expect(t.takeException(), isNull);

      // Picking it fills the typed "Mũ" position, no second one.
      final slots = await t.runAsync(() => f.count('outfit_slots'));
      await t.tap(find.text('Mũ (đang trống)'));
      await settleReal(
        t,
        until: () => find.text('Đã gắn vào “Đi làm”.').evaluate().isNotEmpty,
      );
      expect(await t.runAsync(() => f.count('outfit_slots')), slots);
      expect(
        await _one(
          t,
          f,
          'SELECT s.label FROM slot_options o JOIN outfit_slots s '
          'ON s.id = o.slot_id WHERE o.product_id IN '
          "(SELECT id FROM products WHERE title = 'Mũ bucket kaki')",
        ),
        'Mũ',
      );
    },
    seed: _seed,
  );

  for (final scale in [1.0, 1.6]) {
    appTest('UX3-11: lọc Muốn mua theo Váy/Đầm ở cỡ chữ $scale', (t, f) async {
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await settleReal(t);
      await t.tap(find.text('Muốn mua').last);
      await settleReal(
        t,
        until: () => find.text('Danh mục').evaluate().isNotEmpty,
      );
      await t.tap(find.text('Danh mục'));
      await t.pumpAndSettle();
      for (final c in defaultCategories) {
        expect(find.text(c.name), findsWidgets, reason: c.name);
      }
      await t.tap(find.text('Váy/Đầm').last);
      await t.pumpAndSettle();
      expect(find.text('Đầm hoa nhí'), findsOneWidget);
      expect(find.text('Mũ bucket kaki'), findsNothing);
      expect(find.text('Áo thun'), findsNothing);
      for (final label in ['Váy/Đầm', 'Có giá?', 'Sắp xếp']) {
        _expectWhole(t, find.text(label).first);
      }
      expect(t.takeException(), isNull);
    }, seed: _seed);
  }

  appTest('UX4-04: tạo món từ vị trí "Mũ" thì có sẵn danh mục Mũ', (
    t,
    f,
  ) async {
    await settleReal(t, until: () => find.text('Đi làm').evaluate().isNotEmpty);
    await t.tap(find.text('Đi làm'));
    await settleReal(t);
    // Second empty position ("Mũ").
    await t.tap(find.textContaining('Chưa chọn món đồ').last);
    await settleReal(t);
    expect(find.text('Cho vị trí: Mũ'), findsOneWidget);
    // The hat is offered first for this position.
    final mu = t.getTopLeft(find.text('Mũ bucket kaki')).dy;
    final ao = t.getTopLeft(find.text('Áo thun')).dy;
    expect(mu, lessThan(ao));
    await t.tap(find.text('Tạo món đồ mới'));
    await settleReal(t);
    expect(find.text('Thêm món đồ'), findsOneWidget);
    await t.enterText(
      find.widgetWithText(TextField, 'Link mua'),
      'https://a.vn/mu-moi',
    );
    await t.pump();
    await t.tap(find.widgetWithText(FilledButton, 'Lưu'));
    await settleReal(
      t,
      until: () => find.text('Thêm món đồ').evaluate().isEmpty,
    );
    expect(
      await _one(
        t,
        f,
        'SELECT category_id FROM products WHERE title NOT IN '
        "('Mũ bucket kaki', 'Đầm hoa nhí', 'Áo thun')",
      ),
      'cat-hat',
    );
  }, seed: _seed);
}
