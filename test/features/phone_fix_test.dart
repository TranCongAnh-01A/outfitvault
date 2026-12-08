import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

void main() {
  appTest('PH-06: thông báo dưới đáy đẩy nút "+" lên, không che', (t, f) async {
    await settleReal(t);
    final fab = find.byTooltip('Thêm');
    expect(fab, findsOneWidget);
    final before = t.getRect(fab);
    ScaffoldMessenger.of(
      t.element(fab),
    ).showSnackBar(const SnackBar(content: Text('Đã khôi phục xong.')));
    await t.pumpAndSettle();
    final bar = t.getRect(find.byType(SnackBar));
    final after = t.getRect(fab);
    expect(after.bottom, lessThanOrEqualTo(bar.top));
    expect(after.top, lessThan(before.top));
  });

  appTest('PH-06: nút "+" chỉ có ở tab Bộ đồ', (t, f) async {
    await settleReal(t);
    expect(find.byTooltip('Thêm'), findsOneWidget);
    await t.tap(find.text('Muốn mua'));
    await t.pumpAndSettle();
    expect(find.byTooltip('Thêm'), findsNothing);
  });
}
