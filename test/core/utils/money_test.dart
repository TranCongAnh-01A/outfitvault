import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/utils/money.dart';
import 'package:outfitvault/core/utils/vnd_input_formatter.dart';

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

  test('UX2-13: groupVndDigits chèn dấu chấm khi gõ', () {
    expect(groupVndDigits(''), '');
    expect(groupVndDigits('480000'), '480.000');
    expect(groupVndDigits('1.100.0000'), '11.000.000');
    expect(groupVndDigits('007'), '7');
    expect(groupVndDigits('0'), '0');
    expect(parseVnd(groupVndDigits('1500000')), 1500000);
  });

  test('UX2-13: VndInputFormatter giữ con trỏ sau đúng chữ số', () {
    const f = VndInputFormatter();
    final r = f.formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(
        text: '48000',
        selection: TextSelection.collapsed(offset: 5),
      ),
    );
    expect(r.text, '48.000');
    expect(r.selection.baseOffset, 6);
    // Typing a digit in the middle: "1.5|00" + "0" -> "15.0|00".
    final m = f.formatEditUpdate(
      const TextEditingValue(text: '1.500'),
      const TextEditingValue(
        text: '1.5000',
        selection: TextSelection.collapsed(offset: 4),
      ),
    );
    expect(m.text, '15.000');
    expect(m.selection.baseOffset, 4);
  });
}
