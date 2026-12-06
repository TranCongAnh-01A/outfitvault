import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

void main() {
  appTest(
    'đổi sở hữu một lần: món chuyển từ Muốn mua sang Đã có, ẩn không mất',
    (tester, f) async {
      final id = (await tester.runAsync(
        () => f.products.create(
          title: 'Áo len',
          url: 'https://a.vn/len',
          referencePriceVnd: 250000,
        ),
      ))!;
      await tester.tap(find.text('Muốn mua'));
      await settleReal(
        tester,
        until: () => find.text('Áo len').evaluate().isNotEmpty,
      );
      expect(find.text('Áo len'), findsOneWidget);
      expect(find.textContaining('Còn muốn mua: 250.000đ'), findsOneWidget);

      await tester.runAsync(() => f.products.setPurchaseStatus(id, 'owned'));
      await settleReal(
        tester,
        until: () => find.text('Áo len').evaluate().isEmpty,
      );
      expect(find.text('Chưa có món muốn mua'), findsOneWidget);

      await tester.tap(find.text('Đã có'));
      await tester.pumpAndSettle();
      expect(find.text('Áo len'), findsOneWidget);

      await tester.runAsync(() => f.products.setArchived(id, true));
      await settleReal(
        tester,
        until: () => find.text('Áo len').evaluate().isEmpty,
      );
      await tester.ensureVisible(find.text('Xem món đã ẩn'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xem món đã ẩn'));
      await tester.pumpAndSettle();
      expect(find.text('Áo len'), findsOneWidget);
      expect(find.textContaining('Đã ẩn'), findsWidgets);
    },
  );
}
