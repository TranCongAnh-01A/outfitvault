import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

void main() {
  appTest('Settings → Sao lưu & khôi phục opens /settings/backup', (
    tester,
    f,
  ) async {
    await tester.tap(find.byTooltip('Cài đặt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sao lưu & khôi phục'));
    // The overview reads real files, so let real IO finish between pumps.
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.takeException(), isNull);
    expect(find.text('Sao lưu & khôi phục'), findsWidgets);
  });
}
