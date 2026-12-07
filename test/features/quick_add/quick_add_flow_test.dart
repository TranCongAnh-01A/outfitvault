import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/platform/share_bridge.dart';
import 'package:outfitvault/features/quick_add/application/quick_add_providers.dart';

import '../../support/app_harness.dart';
import '../../support/fixture.dart';

/// Share bridge that hands out one pending share, like a cold start.
class _FakeShare extends ShareBridge {
  _FakeShare(this._pending);
  SharePayload? _pending;
  void Function()? onShare;

  @override
  Future<SharePayload?> takePending() async {
    final p = _pending;
    _pending = null;
    return p;
  }

  @override
  void listen(void Function()? cb) => onShare = cb;

  Future<void> warm(SharePayload p) async {
    _pending = p;
    onShare?.call();
  }
}

void main() {
  // T16: cold start opens the form with the link; nothing is saved before Save.
  appTest('a shared link opens the form and saves once', (tester, f) async {
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    expect(container.read(shareBridgeProvider), isA<_FakeShare>());
    final bridge = container.read(shareBridgeProvider) as _FakeShare;
    await bridge.warm(
      const SharePayload(
        draftId: 'draft-1',
        text: 'Xem nè https://shop.vn/ao-1',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Thêm nhanh'), findsOneWidget);
    expect(find.text('https://shop.vn/ao-1'), findsOneWidget);
    expect(await f.count('products'), 0);

    await tester.tap(find.widgetWithText(FilledButton, 'Lưu'));
    await tester.pump();
    // While saving the button is locked.
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    await settleReal(tester);
    expect(await tester.runAsync(() => f.count('products')), 1);
    expect(find.text('Thêm nhanh'), findsNothing);
  }, shareBridge: _FakeShare(null));

  // UX2-04: choosing an outfit must not silently save unattached.
  Future<void> seedOutfit(Fixture f, {required bool emptyShoes}) async {
    final o = await f.outfits.create(
      title: 'Dự tiệc cưới',
      imagePath: f.newImage(),
    );
    final top = await f.products.create(
      title: 'Áo vest',
      url: 'https://a.vn/1',
    );
    final s1 = await f.outfits.addSlot(o, label: 'Áo');
    await f.outfits.setSlotProduct(s1, top);
    final s2 = await f.outfits.addSlot(o, label: 'Giày');
    if (!emptyShoes) await f.outfits.setSlotProduct(s2, top);
  }

  Future<void> openShareAndPickOutfit(WidgetTester tester) async {
    await settleReal(
      tester,
      until: () => find.text('Dự tiệc cưới').evaluate().isNotEmpty,
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    final bridge = container.read(shareBridgeProvider) as _FakeShare;
    await bridge.warm(
      const SharePayload(draftId: 'draft-2', text: 'https://shop.vn/giay-1'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Không gắn, lưu riêng vào thư viện'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dự tiệc cưới').last);
    await settleReal(tester);
  }

  appTest(
    'UX2-04: chọn bộ đồ thì tự chọn vị trí trống và báo đã gắn',
    (tester, f) async {
      await openShareAndPickOutfit(tester);
      expect(find.text('Giày'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Lưu'));
      await settleReal(tester);
      expect(await tester.runAsync(() => f.count('products')), 2);
      expect(await tester.runAsync(() => f.count('slot_options')), 2);
      expect(find.text('Đã lưu và gắn vào “Dự tiệc cưới”.'), findsOneWidget);
      expect(find.text('Xem'), findsOneWidget);
    },
    shareBridge: _FakeShare(null),
    seed: (f) => seedOutfit(f, emptyShoes: true),
  );

  appTest(
    'UX2-04: bộ đồ không còn vị trí trống thì bắt chọn vị trí trước khi lưu',
    (tester, f) async {
      await openShareAndPickOutfit(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Lưu'));
      await settleReal(tester);
      expect(find.text('Chọn vị trí để gắn món vào bộ đồ'), findsOneWidget);
      expect(await tester.runAsync(() => f.count('products')), 1);
    },
    shareBridge: _FakeShare(null),
    seed: (f) => seedOutfit(f, emptyShoes: false),
  );
}
