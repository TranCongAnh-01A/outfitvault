import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/utils/number_format.dart';

void main() {
  test('formatCount ngăn nghìn bằng dấu chấm', () {
    expect(formatCount(0), '0');
    expect(formatCount(501), '501');
    expect(formatCount(1501), '1.501');
    expect(formatCount(1234567), '1.234.567');
  });

  test('UX-15: dung lượng dùng dấu phẩy thập phân', () {
    expect(formatBytes(512), '512 B');
    expect(formatBytes(2048), '2 KB');
    expect(formatBytes((106.5 * 1024 * 1024).round()), '106,5 MB');
    expect(formatBytes(1200 * 1024 * 1024), '1.200,0 MB');
  });
}
