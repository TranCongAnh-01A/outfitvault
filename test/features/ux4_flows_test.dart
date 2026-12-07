import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/platform/share_bridge.dart';
import 'package:outfitvault/features/quick_add/application/quick_add_providers.dart';
import 'package:outfitvault/features/quick_add/domain/url_extraction.dart';

import '../support/app_harness.dart';
import '../support/fixture.dart';

/// Share bridge that hands out one share when asked (warm start).
class _FakeShare extends ShareBridge {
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

Future<void> _share(WidgetTester t, String text) async {
  final container = ProviderScope.containerOf(
    t.element(find.byType(Scaffold).first),
  );
  final bridge = container.read(shareBridgeProvider) as _FakeShare;
  await bridge.warm(SharePayload(draftId: 'd-${text.length}', text: text));
  await t.pumpAndSettle();
}

Future<String?> _one(WidgetTester t, Fixture f, String sql) async {
  final row = await t.runAsync(
    () => f.services.db.customSelect(sql).getSingleOrNull(),
  );
  return row?.data.values.first?.toString();
}

/// "Đi làm": Áo holds "Áo vest", Giày is empty.
Future<void> _seedOutfit(Fixture f) async {
  final o = await f.outfits.create(title: 'Đi làm', imagePath: f.newImage());
  final vest = await f.products.create(
    title: 'Áo vest',
    url: 'https://a.vn/vest',
  );
  final top = await f.outfits.addSlot(o, label: 'Áo');
  await f.outfits.setSlotProduct(top, vest);
  await f.outfits.addSlot(o, label: 'Giày', categoryId: 'cat-shoes');
}

const _shopee =
    'Xem Áo thun NASA form rộng với giá ₫129.000. Mua ngay trên Shopee! '
    'https://s.shopee.vn/abc';

const _jeans =
    'Xem Quần Jean Nam Ống Suông với giá ₫189.000. Mua ngay trên Shopee! '
    'https://s.shopee.vn/q1';

void main() {
  group('UX4-01: gắn vào bộ đồ không lặng lẽ tạo vị trí trùng', () {
    Future<void> seed(Fixture f) async {
      await _seedOutfit(f);
      await f.products.create(
        title: 'Kính râm',
        url: 'https://a.vn/kinh',
        categoryId: 'cat-accessory',
      );
    }

    Future<void> openAttach(WidgetTester t) async {
      await settleReal(t);
      await t.tap(find.text('Muốn mua').last);
      await settleReal(
        t,
        until: () => find.text('Kính râm').evaluate().isNotEmpty,
      );
      await t.tap(find.text('Kính râm'));
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Gắn vào bộ đồ'));
      await t.tap(find.text('Gắn vào bộ đồ'));
      await t.pumpAndSettle();
      await t.tap(find.text('Đi làm'));
      await settleReal(t);
    }

    appTest('chip đã có món hỏi Thay hay Thêm; Thay thì không thêm vị trí', (
      t,
      f,
    ) async {
      await openAttach(t);
      // The item's category leads and is marked.
      final first = t.widget<ActionChip>(find.byType(ActionChip).first);
      expect((first.label as Text).data, 'Phụ kiện');
      expect(find.byIcon(Icons.check), findsNothing);
      final slots = await t.runAsync(() => f.count('outfit_slots'));
      await t.tap(find.text('Áo (đã có món)'));
      await t.pumpAndSettle();
      expect(find.text('Vị trí “Áo” đã có món'), findsOneWidget);
      expect(find.textContaining('Đang là “Áo vest”'), findsOneWidget);
      // The safe choice is the prominent button.
      expect(find.widgetWithText(FilledButton, 'Hủy'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Thay món'), findsNothing);
      await t.tap(find.text('Thay món'));
      await settleReal(
        t,
        until: () => find.text('Đã gắn vào “Đi làm”.').evaluate().isNotEmpty,
      );
      expect(await t.runAsync(() => f.count('outfit_slots')), slots);
      expect(
        await _one(
          t,
          f,
          'SELECT p.title FROM slot_options o JOIN products p '
          'ON p.id = o.product_id JOIN outfit_slots s ON s.id = o.slot_id '
          "WHERE s.label = 'Áo'",
        ),
        'Kính râm',
      );

      // Attaching again to the same outfit warns first.
      await t.tap(find.text('Gắn vào bộ đồ'));
      await t.pumpAndSettle();
      await t.tap(find.text('Đi làm').last);
      await settleReal(t);
      expect(find.text('Món này đã có trong “Đi làm”'), findsOneWidget);
      await t.tap(find.text('Thôi'));
      await t.pumpAndSettle();
      expect(find.text('Món đồ ở vị trí nào?'), findsNothing);
      expect(await t.runAsync(() => f.count('outfit_slots')), slots);
    }, seed: seed);

    appTest('Thêm vị trí nữa là lựa chọn có chủ ý', (t, f) async {
      await openAttach(t);
      final slots = (await t.runAsync(() => f.count('outfit_slots')))!;
      await t.tap(find.text('Áo (đã có món)'));
      await t.pumpAndSettle();
      await t.tap(find.text('Thêm vị trí Áo nữa'));
      await settleReal(
        t,
        until: () => find.text('Đã gắn vào “Đi làm”.').evaluate().isNotEmpty,
      );
      expect(await t.runAsync(() => f.count('outfit_slots')), slots + 1);
    }, seed: seed);
  });

  appTest(
    'UX4-02: Lưu ngay vẫn dùng tên và giá đọc được từ chữ chia sẻ',
    (t, f) async {
      await settleReal(t);
      await _share(t, _shopee);
      expect(
        find.text('Để trống thì app đặt: Áo thun NASA form rộng'),
        findsOneWidget,
      );
      expect(
        find.text('Để trống thì dùng giá trong tin chia sẻ: 129.000đ'),
        findsOneWidget,
      );
      await t.tap(find.widgetWithText(FilledButton, 'Lưu'));
      await settleReal(t);
      expect(
        await _one(t, f, 'SELECT title FROM products'),
        'Áo thun NASA form rộng',
      );
      expect(
        await _one(t, f, 'SELECT reference_price_vnd FROM products'),
        '129000',
      );
    },
    shareBridge: _FakeShare(),
  );

  group('UX4-03: Thêm nhanh không tự gắn vào vị trí không khớp', () {
    Future<void> pickOutfit(WidgetTester t, String text) async {
      await settleReal(
        t,
        until: () => find.text('Đi làm').evaluate().isNotEmpty,
      );
      await _share(t, text);
      await t.ensureVisible(find.text('Không gắn, lưu riêng vào thư viện'));
      await t.tap(find.text('Không gắn, lưu riêng vào thư viện'));
      await t.pumpAndSettle();
      await t.tap(find.text('Đi làm').last);
      await settleReal(t);
    }

    appTest(
      'quần jean: không chọn sẵn Giày; tạo được vị trí mới Quần',
      (t, f) async {
        await pickOutfit(t, _jeans);
        expect(find.text('Chọn vị trí…'), findsOneWidget);
        await t.tap(find.widgetWithText(FilledButton, 'Lưu'));
        await settleReal(t);
        expect(find.text('Chọn vị trí để gắn món vào bộ đồ'), findsOneWidget);
        expect(await t.runAsync(() => f.count('products')), 1);

        final slotField = find.byType(DropdownButton<String?>).last;
        await t.ensureVisible(slotField);
        await t.pumpAndSettle();
        await t.tap(slotField);
        await t.pumpAndSettle();
        await t.tap(find.text('Vị trí mới…').last);
        await settleReal(t);
        await t.tap(find.text('Quần'));
        await t.pumpAndSettle();
        expect(find.text('Vị trí mới: Quần'), findsOneWidget);
        await t.tap(find.widgetWithText(FilledButton, 'Lưu'));
        await settleReal(t);
        expect(
          await _one(
            t,
            f,
            'SELECT p.title FROM slot_options o JOIN products p '
            'ON p.id = o.product_id JOIN outfit_slots s ON s.id = o.slot_id '
            "WHERE s.label = 'Quần'",
          ),
          'Quần Jean Nam Ống Suông',
        );
        expect(
          await _one(
            t,
            f,
            "SELECT category_id FROM products WHERE title LIKE 'Quần%'",
          ),
          'cat-bottom',
        );
        // The empty "Giày" stayed empty.
        expect(
          await _one(
            t,
            f,
            'SELECT COUNT(*) FROM slot_options o JOIN outfit_slots s '
            "ON s.id = o.slot_id WHERE s.label = 'Giày'",
          ),
          '0',
        );
      },
      shareBridge: _FakeShare(),
      seed: _seedOutfit,
    );

    appTest(
      'giày: tự chọn vị trí Giày',
      (t, f) async {
        await pickOutfit(
          t,
          'Xem Giày sneaker trắng với giá ₫300.000 https://s.shopee.vn/g1',
        );
        expect(find.text('Giày'), findsOneWidget);
        expect(find.text('Chọn vị trí…'), findsNothing);
      },
      shareBridge: _FakeShare(),
      seed: _seedOutfit,
    );
  });

  appTest(
    'UX4-04: tạo món mới từ vị trí Giày thì có sẵn danh mục Giày',
    (t, f) async {
      await settleReal(
        t,
        until: () => find.text('Đi làm').evaluate().isNotEmpty,
      );
      await t.tap(find.text('Đi làm'));
      await settleReal(t);
      await t.tap(find.textContaining('Chưa chọn món đồ'));
      await settleReal(t);
      await t.tap(find.text('Tạo món đồ mới'));
      await settleReal(t);
      expect(find.text('Thêm món đồ'), findsOneWidget);
      expect(find.text('Chưa chọn'), findsNothing);
      await t.enterText(
        find.widgetWithText(TextField, 'Link mua'),
        'https://a.vn/giay-moi',
      );
      await t.pump();
      await t.tap(find.widgetWithText(FilledButton, 'Lưu'));
      await settleReal(
        t,
        until: () => find.text('Thêm món đồ').evaluate().isEmpty,
      );
      expect(
        await _one(
          t,
          f,
          "SELECT category_id FROM products WHERE title <> 'Áo vest'",
        ),
        'cat-shoes',
      );
    },
    seed: _seedOutfit,
  );

  group('UX4-05: dán cả đoạn chữ chia sẻ vào ô Link', () {
    test('tách link, tên, giá', () {
      final r = splitPastedShare(_jeans)!;
      expect(r.link.toString(), 'https://s.shopee.vn/q1');
      expect(r.name, 'Quần Jean Nam Ống Suông');
      expect(r.price, 189000);
    });
    test('link trơn hoặc chữ không có link thì không tách', () {
      expect(splitPastedShare('https://s.shopee.vn/q1'), isNull);
      expect(splitPastedShare('  '), isNull);
      expect(splitPastedShare('Quần jean đẹp'), isNull);
    });

    appTest(
      'form món đồ: dán đoạn chữ thì ô Link chỉ còn link, tên và giá được điền',
      (t, f) async {
        await settleReal(
          t,
          until: () => find.text('Đi làm').evaluate().isNotEmpty,
        );
        await t.tap(find.text('Đi làm'));
        await settleReal(t);
        await t.tap(find.textContaining('Chưa chọn món đồ'));
        await settleReal(t);
        await t.tap(find.text('Tạo món đồ mới'));
        await settleReal(t);
        await t.enterText(find.widgetWithText(TextField, 'Link mua'), _jeans);
        await t.pump();
        expect(find.text('https://s.shopee.vn/q1'), findsOneWidget);
        expect(find.text('Quần Jean Nam Ống Suông'), findsOneWidget);
        expect(
          find.text('Đã lấy link, tên và giá từ đoạn chữ vừa dán.'),
          findsOneWidget,
        );
        await t.tap(find.widgetWithText(FilledButton, 'Lưu'));
        await settleReal(
          t,
          until: () => find.text('Thêm món đồ').evaluate().isEmpty,
        );
        expect(
          await _one(
            t,
            f,
            "SELECT title || '|' || reference_price_vnd FROM products "
            "WHERE title <> 'Áo vest'",
          ),
          'Quần Jean Nam Ống Suông|189000',
        );
      },
      seed: _seedOutfit,
    );
  });

  appTest(
    'UX4-13: nút Gắn vào bộ đồ nằm ngang tiêu đề, không bị đẩy xuống',
    (t, f) async {
      await settleReal(t);
      await t.tap(find.text('Muốn mua').last);
      await settleReal(
        t,
        until: () => find.text('Kính râm').evaluate().isNotEmpty,
      );
      await t.tap(find.text('Kính râm'));
      await t.pumpAndSettle();
      expect(find.text('Đang dùng trong 4 bộ đồ'), findsOneWidget);
      final header = t.getCenter(find.text('Đang dùng trong 4 bộ đồ'));
      final button = t.getCenter(find.text('Gắn vào bộ đồ'));
      expect((button.dy - header.dy).abs(), lessThan(8));
    },
    seed: (f) async {
      final kinh = await f.products.create(
        title: 'Kính râm',
        url: 'https://a.vn/kinh',
      );
      for (var i = 1; i <= 4; i++) {
        final o = await f.outfits.create(
          title: 'Bộ $i',
          imagePath: f.newImage(),
        );
        final slot = await f.outfits.addSlot(o, label: 'Kính');
        await f.outfits.setSlotProduct(slot, kinh);
      }
    },
  );
}
