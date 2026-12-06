import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/utils/suggest_product_name.dart';

void main() {
  final now = DateTime(2026, 12, 6, 9, 5);

  group('suggestProductName (T52)', () {
    test('ưu tiên nhãn Slot/danh mục', () {
      expect(
        suggestProductName(
          label: 'Áo ngoài',
          url: 'https://shopee.vn/a',
          now: now,
        ),
        'Áo ngoài – 06/12',
      );
    });

    test('không có nhãn thì dùng hostname', () {
      expect(
        suggestProductName(url: 'https://www.shopee.vn/a', now: now),
        'shopee.vn – 06/12',
      );
    });

    test('nhãn rỗng được coi như không có', () {
      expect(
        suggestProductName(label: '  ', url: 'https://zara.com', now: now),
        'zara.com – 06/12',
      );
    });

    test('link không hợp lệ hoặc không có thì dùng tên mặc định kèm giờ', () {
      expect(
        suggestProductName(url: 'javascript:x', now: now),
        'Món đồ – 06/12 09:05',
      );
      expect(suggestProductName(now: now), 'Món đồ – 06/12 09:05');
    });
  });
}
