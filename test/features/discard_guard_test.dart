import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

Future<void> _openNewOutfit(WidgetTester t) async {
  await t.tap(find.text('Tạo bộ đồ đầu tiên'));
  await t.pumpAndSettle();
  expect(find.text('Thêm bộ đồ'), findsOneWidget);
}

/// System Back (button or swipe) goes through `maybePop`, like this.
Future<void> _back(WidgetTester t) async {
  await t.binding.handlePopRoute();
  await t.pumpAndSettle();
}

void main() {
  appTest('UX-02: form trống thì Back thoát ngay, không hỏi', (t, f) async {
    await _openNewOutfit(t);
    await _back(t);
    expect(find.text('Bỏ nội dung đang nhập?'), findsNothing);
    expect(find.text('Thêm bộ đồ'), findsNothing);
  });

  appTest('UX-02: đã nhập thì Back hỏi trước khi bỏ', (t, f) async {
    await _openNewOutfit(t);
    await t.enterText(find.byType(TextField), 'Đi tiệc');
    await t.pump();
    await _back(t);
    expect(find.text('Bỏ nội dung đang nhập?'), findsOneWidget);

    await t.tap(find.text('Tiếp tục nhập'));
    await t.pumpAndSettle();
    expect(find.text('Thêm bộ đồ'), findsOneWidget);
    expect(find.text('Đi tiệc'), findsOneWidget);

    await _back(t);
    await t.tap(find.text('Bỏ'));
    await t.pumpAndSettle();
    expect(find.text('Thêm bộ đồ'), findsNothing);
    expect(find.text('Chưa có bộ đồ nào'), findsOneWidget);
  });

  appTest('UX-02: Thêm nhanh có link dán tay cũng được hỏi', (t, f) async {
    await t.tap(find.byTooltip('Thêm nhanh bằng link'));
    await t.pumpAndSettle();
    await t.enterText(
      find.widgetWithText(TextField, 'Link mua'),
      'https://shop.vn/ao-khoac',
    );
    await t.pump();
    // UX-14: a name suggested from the link, filled only on request.
    expect(find.text('Dùng tên: Ao khoac'), findsOneWidget);
    await _back(t);
    expect(find.text('Bỏ nội dung đang nhập?'), findsOneWidget);
    await t.tap(find.text('Bỏ'));
    await t.pumpAndSettle();
    expect(find.text('Thêm nhanh'), findsNothing);
  });

  appTest('UX-13: chỉ một nút Lưu, nói cần chọn ảnh', (t, f) async {
    await _openNewOutfit(t);
    expect(find.text('Chọn một ảnh để lưu bộ đồ.'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Lưu'), findsNothing);
    final save = t.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Lưu bộ đồ'),
    );
    expect(save.onPressed, isNull);
  });
}
