/// Vietnamese letters with diacritics, grouped by their base letter.
const _viet = <String, String>{
  'a': 'àáạảãâầấậẩẫăằắặẳẵ',
  'e': 'èéẹẻẽêềếệểễ',
  'i': 'ìíịỉĩ',
  'o': 'òóọỏõôồốộổỗơờớợởỡ',
  'u': 'ùúụủũưừứựửữ',
  'y': 'ỳýỵỷỹ',
  'd': 'đ',
};

final _foldMap = <int, String>{
  for (final e in _viet.entries)
    for (final r in e.value.runes) r: e.key,
};

final _combining = RegExp('[\u0300-\u036f]');
final _spaces = RegExp(r'\s+');

/// Lower-case, strip diacritics (đ -> d), collapse spaces.
/// Used for both stored search keys and user queries (spec 7.5).
String normalizeSearchKey(String input) {
  final lower = input.toLowerCase().replaceAll(_combining, '');
  final out = StringBuffer();
  for (final r in lower.runes) {
    out.write(_foldMap[r] ?? String.fromCharCode(r));
  }
  return out.toString().replaceAll(_spaces, ' ').trim();
}
