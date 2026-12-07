import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

void main() {
  appTest(
    'tạo bộ đồ từ ảnh, thêm Slot, tạo món mới từ link và gắn vào Slot',
    (tester, f) async {
      await tester.tap(find.text('Tạo bộ đồ đầu tiên'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chọn ảnh bộ đồ'));
      await settleReal(tester, until: () => true);
      await tester.tap(find.widgetWithText(FilledButton, 'Lưu bộ đồ'));
      await settleReal(tester);

      // Detail screen of the new outfit (default name, no slots yet).
      expect(find.textContaining('Outfit – '), findsWidgets);
      await tester.tap(find.text('Thêm món đồ'));
      await tester.pumpAndSettle();
      // One tap on a position goes straight to the picker (UX-10).
      await tester.tap(find.widgetWithText(ActionChip, 'Áo'));
      await tester.pumpAndSettle();

      // Picker opens right away; create a new product from a link only.
      expect(find.text('Chọn món đồ'), findsOneWidget);
      await tester.tap(find.text('Tạo món đồ mới'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Link mua'),
        'https://www.shopee.vn/ao-khoac',
      );
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Lưu'));
      await settleReal(tester);

      // Back on the detail screen, slot shows the new product.
      expect(find.textContaining('Áo – '), findsOneWidget);
      expect(find.text('Chưa chọn món đồ, chạm để chọn'), findsNothing);
      // UX-03: the row shows the status of the item.
      expect(find.text('Muốn mua'), findsOneWidget);
      expect(await f.count('products'), 1);
      expect(await tester.runAsync(() => f.count('slot_options')), 1);
    },
    pickedImages: ['outfit'],
  );

  appTest('link sai trong form món đồ báo lỗi tại trường', (tester, f) async {
    await tester.tap(find.byTooltip('Thêm'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thêm món đồ'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Link mua'),
      'javascript:alert(1)',
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Lưu'));
    await tester.pumpAndSettle();
    expect(find.textContaining('http://'), findsOneWidget);
    expect(await tester.runAsync(() => f.count('products')), 0);
  });
}
