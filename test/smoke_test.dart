import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/app_harness.dart';

void main() {
  appTest('app mở ra tab Bộ đồ với empty state', (tester, f) async {
    expect(find.text('OutfitVault'), findsOneWidget);
    expect(find.text('Tạo bộ đồ đầu tiên'), findsOneWidget);
    expect(find.text('Khôi phục bản sao lưu'), findsOneWidget);
  });

  appTest('chuyển giữa 3 tab', (tester, f) async {
    await tester.tap(find.text('Muốn mua'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa có món muốn mua'), findsOneWidget);
    await tester.tap(find.text('Đã có'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa có món đã sở hữu'), findsOneWidget);
  });

  appTest('Settings đổi theme và lưu lại', (tester, f) async {
    await tester.tap(find.byTooltip('Cài đặt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tối'));
    await tester.pumpAndSettle();
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });

  appTest('đọc lại theme đã lưu khi khởi động', (tester, f) async {
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.light);
  }, prefs: {'theme_mode': 'light'});
}
