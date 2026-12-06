import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/app/app.dart';
import 'package:outfitvault/app/theme/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> _prefs([Map<String, Object> initial = const {}]) {
  SharedPreferences.setMockInitialValues(initial);
  return SharedPreferences.getInstance();
}

Future<void> _pump(WidgetTester tester, SharedPreferences prefs) =>
    tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const OutfitVaultApp(),
      ),
    );

void main() {
  testWidgets('app mở ra tab Bộ đồ với empty state', (tester) async {
    await _pump(tester, await _prefs());
    await tester.pumpAndSettle();
    expect(find.text('OutfitVault'), findsOneWidget);
    expect(find.text('Tạo bộ đồ đầu tiên'), findsOneWidget);
    expect(find.text('Khôi phục bản sao lưu'), findsOneWidget);
  });

  testWidgets('chuyển giữa 3 tab', (tester) async {
    await _pump(tester, await _prefs());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Muốn mua'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa có món muốn mua'), findsOneWidget);
    await tester.tap(find.text('Đã có'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa có món đã sở hữu'), findsOneWidget);
  });

  testWidgets('Settings đổi theme và lưu lại', (tester) async {
    final prefs = await _prefs();
    await _pump(tester, prefs);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Cài đặt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tối'));
    await tester.pumpAndSettle();
    expect(prefs.getString('theme_mode'), 'dark');
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });

  testWidgets('đọc lại theme đã lưu khi khởi động', (tester) async {
    await _pump(tester, await _prefs({'theme_mode': 'light'}));
    await tester.pumpAndSettle();
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.light);
  });
}
