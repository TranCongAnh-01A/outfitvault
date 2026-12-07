import 'url_utils.dart';

/// Default product name (spec 4.2): label -> link hostname -> generic.
String suggestProductName({String? label, String? url, required DateTime now}) {
  String two(int n) => n.toString().padLeft(2, '0');
  // UX4-10: one pattern for every default name, always with the time, so
  // two items made the same day from the same source do not share a name.
  final stamp =
      '${two(now.day)}/${two(now.month)} ${two(now.hour)}:${two(now.minute)}';
  final trimmed = label?.trim() ?? '';
  if (trimmed.isNotEmpty) return '$trimmed – $stamp';
  final uri = url == null ? null : parseHttpUrl(url);
  if (uri != null) return '${hostLabel(uri)} – $stamp';
  return 'Món đồ – $stamp';
}

final _slugSplit = RegExp(r'[-_+.\s]+');
final _digits = RegExp(r'^\d+$');
final _letter = RegExp(r'\p{L}', unicode: true);

/// A readable name from the last path segment of a shop link, offered to the
/// user as a one-tap suggestion (UX-14): `.../ao-khoac-nam-i.123.456` ->
/// `Ao khoac nam`. Null when the path has no words. The saved default name
/// still follows spec 4.2 (hostname); this only fills the field on request.
String? nameFromUrlSlug(Uri uri) {
  final segments = uri.pathSegments.where((s) => s.trim().isNotEmpty);
  if (segments.isEmpty) return null;
  var last = segments.last;
  try {
    last = Uri.decodeComponent(last);
  } on ArgumentError {
    // keep the raw segment
  }
  last = last.replaceFirst(
    RegExp(r'\.(html?|php|aspx?)$', caseSensitive: false),
    '',
  );
  final words = <String>[];
  for (final w in last.split(_slugSplit)) {
    if (w.isEmpty || _digits.hasMatch(w)) continue;
    // Shopee-style ids: `...-i.123.456` leaves a lone `i` before the digits.
    if (w.length == 1 && w.toLowerCase() == 'i') continue;
    if (!_letter.hasMatch(w)) continue;
    words.add(w);
  }
  if (words.isEmpty) return null;
  final letters = words.join().runes.length;
  if (words.length < 2 && letters < 4) return null;
  // UX2-22: keep the link's capitals ("NASA") and never cut inside a word.
  final text = clipAtWord(words.join(' '), 60);
  return text[0].toUpperCase() + text.substring(1);
}

/// [text] cut to at most [max] characters at a word boundary (a single word
/// longer than [max] is cut hard). Spaces are collapsed.
String clipAtWord(String text, int max) {
  final clean = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (clean.length <= max) return clean;
  final cut = clean.substring(0, max + 1);
  final space = cut.lastIndexOf(' ');
  return (space > 0 ? cut.substring(0, space) : clean.substring(0, max))
      .trimRight();
}
