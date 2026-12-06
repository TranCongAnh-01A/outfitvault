import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/utils/money.dart';

void main() {
  test('T09: null và 0 hiển thị khác nhau', () {
    expect(formatVnd(null), 'Chưa có giá');
    expect(formatVnd(0), '0đ');
    expect(formatVnd(289000), '289.000đ');
    expect(formatVnd(1250000), '1.250.000đ');
  });

  test('parseVnd', () {
    expect(parseVnd(''), isNull);
    expect(parseVnd('289.000'), 289000);
    expect(parseVnd(' 1,250,000 '), 1250000);
    expect(parseVnd('abc'), -1);
    expect(parseVnd('-5'), -1);
  });
}
