import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/main.dart';

void main() {
  testWidgets('app khởi động và hiện tên OutfitVault', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: OutfitVaultApp()));
    expect(find.text('OutfitVault'), findsOneWidget);
  });
}
