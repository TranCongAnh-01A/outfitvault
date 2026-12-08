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

  /// Messages passed to [returnToSource] (PH-03), in order.
  final returned = <String?>[];

  @override
  Future<void> returnToSource({String? message}) async => returned.add(message);
}

_FakeShare _bridge(WidgetTester tester) =>
    ProviderScope.containerOf(
          tester.element(find.byType(Scaffold).first),
        ).read(shareBridgeProvider)
        as _FakeShare;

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
      // PH-03: opened by a share, the user goes back to the sharing app and
      // is told there (toast), not with a SnackBar waiting in OutfitVault.
      final bridge = _bridge(tester);
      expect(bridge.returned, [
        'Đã lưu vào OutfitVault, gắn vào “Dự tiệc cưới”.',
      ]);
      expect(find.text('Đã lưu và gắn vào “Dự tiệc cưới”.'), findsNothing);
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

  appTest(
    'UX2-19: báo link đã lưu, gợi ý tên từ chữ chia sẻ',
    (tester, f) async {
      final container = ProviderScope.containerOf(
        tester.element(find.byType(Scaffold).first),
      );
      final bridge = container.read(shareBridgeProvider) as _FakeShare;
      await bridge.warm(
        const SharePayload(
          draftId: 'draft-3',
          text: 'Áo thun NASA https://shop.vn/ao-1',
        ),
      );
      await settleReal(
        tester,
        until: () =>
            find.textContaining('Link này đã có').evaluate().isNotEmpty,
      );
      expect(find.text('Link này đã có ở món “Áo cũ”.'), findsOneWidget);
      expect(find.text('Dùng tên: Áo thun NASA'), findsOneWidget);
    },
    shareBridge: _FakeShare(null),
    seed: (f) => f.products.create(title: 'Áo cũ', url: 'https://shop.vn/ao-1'),
  );

  appTest(
    'UX2-19: chia sẻ chữ không có link thì giải thích',
    (tester, f) async {
      final container = ProviderScope.containerOf(
        tester.element(find.byType(Scaffold).first),
      );
      final bridge = container.read(shareBridgeProvider) as _FakeShare;
      await bridge.warm(
        const SharePayload(draftId: 'draft-4', text: 'ao dep qua'),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Không thấy link trong nội dung được chia sẻ'),
        findsOneWidget,
      );
      expect(find.text('Dùng tên: ao dep qua'), findsOneWidget);
    },
    shareBridge: _FakeShare(null),
  );

  appTest(
    'UX3-10: chữ Shopee cho gợi ý tên sạch, gợi ý giá và lưu được danh mục',
    (tester, f) async {
      await settleReal(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(Scaffold).first),
      );
      final bridge = container.read(shareBridgeProvider) as _FakeShare;
      await bridge.warm(
        const SharePayload(
          draftId: 'draft-shopee',
          text:
              'Xem Áo thun NASA form rộng với giá ₫129.000. Mua ngay trên '
              'Shopee! https://s.shopee.vn/abc',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Dùng tên: Áo thun NASA form rộng'), findsOneWidget);
      await tester.tap(find.text('Dùng giá: 129.000đ'));
      await tester.pump();
      expect(find.text('129.000'), findsOneWidget);

      await tester.ensureVisible(find.text('Chưa chọn'));
      await tester.tap(find.text('Chưa chọn'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Áo').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Lưu'));
      await settleReal(tester);
      final row = await tester.runAsync(
        () => f.services.db
            .customSelect(
              'SELECT reference_price_vnd AS p, category_id AS c '
              'FROM products',
            )
            .getSingle(),
      );
      expect(row!.read<int>('p'), 129000);
      expect(row.read<String?>('c'), isNotNull);
    },
    shareBridge: _FakeShare(null),
  );

  group('PH-03/PH-05: chia sẻ xong quay về app nguồn', () {
    appTest(
      'Back ở form mở từ chia sẻ cũng quay về app nguồn',
      (t, f) async {
        await settleReal(t);
        await _bridge(t).warm(
          const SharePayload(draftId: 'ph03-back', text: 'https://shop.vn/x'),
        );
        await t.pumpAndSettle();
        expect(find.text('Thêm nhanh'), findsOneWidget);
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
        expect(find.text('Thêm nhanh'), findsNothing);
        expect(_bridge(t).returned, [null]);
        expect(await t.runAsync(() => f.count('products')), 0);
      },
      shareBridge: _FakeShare(null),
    );

    appTest(
      'Thêm nhanh mở từ nút trong app thì ở lại app như cũ',
      (t, f) async {
        await settleReal(t);
        await t.tap(find.byTooltip('Thêm nhanh bằng link'));
        await t.pumpAndSettle();
        await t.enterText(find.byType(TextField).first, 'https://shop.vn/y');
        await t.pump();
        await t.tap(find.widgetWithText(FilledButton, 'Lưu'));
        await settleReal(t);
        expect(await t.runAsync(() => f.count('products')), 1);
        expect(_bridge(t).returned, isEmpty);
        expect(
          find.text('Đã lưu vào thư viện, chưa gắn vào bộ đồ nào.'),
          findsOneWidget,
        );
      },
      shareBridge: _FakeShare(null),
    );

    appTest(
      'Chrome: chỉ có link thì lấy tiêu đề trang làm tên gợi ý',
      (t, f) async {
        await settleReal(t);
        await _bridge(t).warm(
          const SharePayload(
            draftId: 'ph05',
            text: 'https://example.com/',
            subject: 'Example Domain',
          ),
        );
        await t.pumpAndSettle();
        expect(find.text('Dùng tên: Example Domain'), findsOneWidget);
      },
      shareBridge: _FakeShare(null),
    );
  });
}
