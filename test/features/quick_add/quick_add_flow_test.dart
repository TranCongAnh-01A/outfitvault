import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/platform/share_bridge.dart';
import 'package:outfitvault/features/quick_add/application/quick_add_providers.dart';

import '../../support/app_harness.dart';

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
}
