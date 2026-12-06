import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/utils/search_key.dart';

void main() {
  group('normalizeSearchKey (T14)', () {
    test('bỏ dấu và map đ -> d', () {
      expect(normalizeSearchKey('Đầm đen'), 'dam den');
      expect(normalizeSearchKey('ĐẦM ĐEN'), 'dam den');
    });

    test('gõ không dấu khớp tên có dấu', () {
      expect(
        normalizeSearchKey('Áo khoác dạ').contains(normalizeSearchKey('khoac')),
        isTrue,
      );
      expect(normalizeSearchKey('dam'), normalizeSearchKey('Đầm'));
    });

    test('xử lý đủ nguyên âm tiếng Việt', () {
      expect(normalizeSearchKey('ăâêôơư ĂÂÊÔƠƯ'), 'aaeoou aaeoou');
      expect(normalizeSearchKey('Quần jean Nữ'), 'quan jean nu');
      expect(normalizeSearchKey('Giày thể thao'), 'giay the thao');
    });

    test('chuẩn hóa chuỗi dạng tổ hợp (NFD)', () {
      expect(normalizeSearchKey('a\u0300'), 'a');
      expect(normalizeSearchKey('e\u0302\u0301'), 'e');
    });

    test('gộp khoảng trắng và trim', () {
      expect(normalizeSearchKey('  Áo   Sơ  mi '), 'ao so mi');
      expect(normalizeSearchKey(''), '');
    });
  });
}
