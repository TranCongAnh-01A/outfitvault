/// `289.000đ`; null means unknown price and shows `Chưa có giá` (0 is a real
/// price and shows `0đ`; spec T09).
String formatVnd(int? amount) {
  if (amount == null) return 'Chưa có giá';
  final digits = amount.toString();
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write('.');
    out.write(digits[i]);
  }
  return '$outđ';
}

/// Parses user input such as `289.000`, `289,000` or `289000`; blank -> null.
/// Returns -1 for input that is not a non-negative whole number.
int? parseVnd(String input) {
  final t = input.trim();
  if (t.isEmpty) return null;
  final digits = t.replaceAll(RegExp(r'[.,\s]'), '');
  final v = int.tryParse(digits);
  return (v == null || v < 0) ? -1 : v;
}

/// Error under a price field (UX2-13: "số không âm" was unclear).
const priceErrorText = 'Chỉ nhập số, ví dụ 1500000';

/// Groups thousands while typing a price (`1500000` → `1.500.000`, UX2-13)
/// so a missing or extra zero is easy to see. Keeps only digits; the cursor
/// stays after the same digit.
String groupVndDigits(String input) {
  final digits = input.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return '';
  final trimmed = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
  final out = StringBuffer();
  for (var i = 0; i < trimmed.length; i++) {
    if (i > 0 && (trimmed.length - i) % 3 == 0) out.write('.');
    out.write(trimmed[i]);
  }
  return out.toString();
}
