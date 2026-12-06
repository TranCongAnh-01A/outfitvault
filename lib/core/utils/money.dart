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
