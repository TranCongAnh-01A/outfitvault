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

final _nonWord = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

/// Words of a search query: accent-free, lower-case, punctuation dropped
/// (`[UX] Bộ-đồ` -> `ux`, `bo`, `do`).
List<String> searchTokens(String query) => normalizeSearchKey(
  query,
).replaceAll(_nonWord, ' ').split(' ').where((t) => t.isNotEmpty).toList();

/// True when every token occurs in [text], in any order (UX-07). [text] is
/// normalised here from the raw value, so it does not depend on a stored key.
/// A token also matches across a missing space (`somi` finds `Sơ mi`).
bool matchesSearch(String text, List<String> tokens) {
  if (tokens.isEmpty) return false;
  final words = normalizeSearchKey(text).replaceAll(_nonWord, ' ');
  final joined = words.replaceAll(' ', '');
  return tokens.every((t) => words.contains(t) || joined.contains(t));
}

/// True when every token starts a word of [text] ("be" starts "Be" in "Áo
/// be", not "bomber"). Used to list such matches first (UX2-14); looser
/// matches from [matchesSearch] still show, after them.
bool matchesAtWordStart(String text, List<String> tokens) {
  if (tokens.isEmpty) return false;
  final words = normalizeSearchKey(
    text,
  ).replaceAll(_nonWord, ' ').split(' ').where((w) => w.isNotEmpty);
  return tokens.every((t) => words.any((w) => w.startsWith(t)));
}

/// [items] with word-start matches first; order is otherwise kept.
List<T> rankByWordStart<T>(
  List<T> items,
  String Function(T) text,
  List<String> tokens,
) {
  final first = <T>[], rest = <T>[];
  for (final e in items) {
    (matchesAtWordStart(text(e), tokens) ? first : rest).add(e);
  }
  return [...first, ...rest];
}
