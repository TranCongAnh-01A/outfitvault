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

  group('nameFromUrlSlug (UX-14)', () {
    String? n(String url) => nameFromUrlSlug(Uri.parse(url));
    test('lấy chữ từ đường dẫn, bỏ mã số', () {
      expect(n('https://shopee.vn/Ao-khoac-nam-i.123.456'), 'Ao khoac nam');
      expect(n('https://shop.vn/san-pham/dam-hoa-nhi.html'), 'Dam hoa nhi');
      expect(n('https://shop.vn/ao_thun%20trang?x=1'), 'Ao thun trang');
    });
    test('không có chữ thì không gợi ý', () {
      expect(n('https://shop.vn/'), isNull);
      expect(n('https://shop.vn/12345'), isNull);
      expect(n('https://s.vn/a'), isNull);
    });
  });
}
