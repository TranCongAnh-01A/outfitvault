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

  group('matchesSearch (UX-07)', () {
    bool m(String text, String q) => matchesSearch(text, searchTokens(q));

    test('khớp mọi từ, không phụ thuộc thứ tự', () {
      expect(m('Bo dau', 'dau bo'), isTrue);
      expect(m('Bộ đậu', 'dau bo'), isTrue);
      expect(m('Áo sơ mi trắng', 'trang ao'), isTrue);
      expect(m('Áo sơ mi trắng', 'ao den'), isFalse);
    });

    test('bỏ dấu với tên có dấu tạo trong app', () {
      expect(m('Đầm đen', 'dam'), isTrue);
      expect(m('Áo sơ mi', 'ao so mi'), isTrue);
      expect(m('ÁO SƠ MI', 'áo sơ mi'), isTrue);
      // NFD input (some keyboards) behaves like precomposed.
      expect(m('Ào sơ mi', 'ao so mi'), isTrue);
    });

    test('bỏ ký tự đặc biệt và cho gõ thiếu cách', () {
      expect(m('[UX] Bo dau', 'ux bo'), isTrue);
      expect(m('Áo sơ-mi', 'so mi'), isTrue);
      expect(m('Áo sơ mi', 'somi'), isTrue);
      expect(searchTokens('  [!] '), isEmpty);
      expect(m('Áo', '  '), isFalse);
    });
  });
}
