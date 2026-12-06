import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/utils/url_utils.dart';

void main() {
  group('parseHttpUrl (T04)', () {
    test('chấp nhận http/https', () {
      expect(parseHttpUrl('https://shopee.vn/abc?x=1')?.host, 'shopee.vn');
      expect(parseHttpUrl('  http://example.com  ')?.scheme, 'http');
      expect(isValidHttpUrl('HTTPS://Example.com/Path'), isTrue);
    });

    test('từ chối scheme nguy hiểm hoặc sai', () {
      for (final s in [
        'javascript:alert(1)',
        'intent://scan/#Intent;scheme=zxing;end',
        'file:///sdcard/a.jpg',
        'ftp://a.com',
        'content://x/y',
        'market://details?id=a',
      ]) {
        expect(parseHttpUrl(s), isNull, reason: s);
      }
    });

    test('từ chối chuỗi không phải URL', () {
      for (final s in [
        '',
        '   ',
        'shopee.vn',
        'https://',
        'http:///a',
        'https://a b.com',
      ]) {
        expect(parseHttpUrl(s), isNull, reason: s);
      }
    });
  });

  group('hostLabel', () {
    test('bỏ www. và viết thường', () {
      expect(hostLabel(Uri.parse('https://WWW.Shopee.vn/x')), 'shopee.vn');
      expect(hostLabel(Uri.parse('https://m.zara.com/a')), 'm.zara.com');
    });
  });
}
