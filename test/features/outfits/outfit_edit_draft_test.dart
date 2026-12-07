import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fixture.dart';

Future<String> _seed(Fixture f) =>
    f.outfits.create(title: 'Đi làm', imagePath: f.newImage());

Future<String?> _cover(Fixture f) async {
  final rows = await f.services.db
      .customSelect('SELECT media_id FROM outfit_images')
      .get();
  return rows.single.read<String>('media_id');
}

Future<void> _openEdit(WidgetTester t) async {
  await settleReal(t, until: () => find.text('Đi làm').evaluate().isNotEmpty);
  await t.tap(find.text('Đi làm'));
  await t.pumpAndSettle();
  await t.tap(find.byType(PopupMenuButton<String>).first);
  await t.pumpAndSettle();
  await t.tap(find.text('Sửa'));
  await t.pumpAndSettle();
  expect(find.text('Sửa bộ đồ'), findsOneWidget);
}

void main() {
  appTest(
    'UX3-01: Đổi ảnh rồi Back thì hỏi, Bỏ thì ảnh cũ còn nguyên',
    (t, f) async {
      final before = await t.runAsync(() => _cover(f));
      final media = await t.runAsync(() => f.count('media_assets'));
      await _openEdit(t);

      await t.tap(find.text('Đổi ảnh'));
      await settleReal(
        t,
        until: () => find
            .text('Ảnh mới sẽ được dùng khi bạn bấm Lưu.')
            .evaluate()
            .isNotEmpty,
      );
      // Nothing is written before Lưu.
      expect(await t.runAsync(() => _cover(f)), before);
      expect(await t.runAsync(() => f.count('media_assets')), media);

      final nav = t.state<NavigatorState>(find.byType(Navigator).last);
      await nav.maybePop();
      await t.pumpAndSettle();
      expect(find.text('Bỏ nội dung đang nhập?'), findsOneWidget);
      await t.tap(find.text('Bỏ'));
      await t.pumpAndSettle();

      expect(find.text('Sửa bộ đồ'), findsNothing);
      expect(await t.runAsync(() => _cover(f)), before);
      expect(await t.runAsync(() => f.count('media_assets')), media);
    },
    seed: _seed,
    pickedImages: const ['new'],
  );

  appTest(
    'UX3-01: Đổi ảnh rồi Lưu thì mới thay ảnh bìa',
    (t, f) async {
      final before = await t.runAsync(() => _cover(f));
      await _openEdit(t);

      await t.tap(find.text('Đổi ảnh'));
      await settleReal(
        t,
        until: () => find
            .text('Ảnh mới sẽ được dùng khi bạn bấm Lưu.')
            .evaluate()
            .isNotEmpty,
      );
      await t.tap(find.text('Lưu'));
      await settleReal(
        t,
        until: () => find.text('Sửa bộ đồ').evaluate().isEmpty,
      );

      final after = await t.runAsync(() => _cover(f));
      expect(after, isNotNull);
      expect(after, isNot(before));
    },
    seed: _seed,
    pickedImages: const ['new'],
  );
}
