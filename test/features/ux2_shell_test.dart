import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

void main() {
  appTest('UX2-08: Back ở tab Muốn mua về tab Bộ đồ, không thoát app', (
    t,
    f,
  ) async {
    await t.tap(find.text('Muốn mua').last);
    await t.pumpAndSettle();
    NavigationBar bar() => t.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar().selectedIndex, 1);
    final handled = await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(handled, isTrue);
    expect(bar().selectedIndex, 0);
  });

  appTest('UX2-09: chữ hệ thống của Material là tiếng Việt', (t, f) async {
    final context = t.element(find.byType(NavigationBar));
    final l = MaterialLocalizations.of(context);
    expect(Localizations.localeOf(context).languageCode, 'vi');
    expect(l.copyButtonLabel, isNot('Copy'));
    expect(l.pasteButtonLabel, isNot('Paste'));
    expect(l.backButtonTooltip, isNot('Back'));
  });
}
