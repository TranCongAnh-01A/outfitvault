import 'package:flutter/services.dart';

import 'money.dart';

/// [TextInputFormatter] for price fields: digits only, dots every three
/// digits (UX2-13). [parseVnd] reads the result.
class VndInputFormatter extends TextInputFormatter {
  const VndInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = groupVndDigits(newValue.text);
    final cursor = newValue.selection.isValid
        ? newValue.selection.extentOffset.clamp(0, newValue.text.length)
        : newValue.text.length;
    var digitsBefore = newValue.text
        .substring(0, cursor)
        .replaceAll(RegExp(r'[^0-9]'), '')
        .length;
    // Leading zeros dropped by grouping are not counted.
    final allDigits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    final dropped = allDigits.length - text.replaceAll('.', '').length;
    digitsBefore = (digitsBefore - dropped).clamp(0, text.length);
    var offset = 0;
    var seen = 0;
    while (offset < text.length && seen < digitsBefore) {
      if (text[offset] != '.') seen++;
      offset++;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
