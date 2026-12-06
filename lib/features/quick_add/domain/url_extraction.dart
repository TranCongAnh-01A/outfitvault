import '../../../core/utils/url_utils.dart';

final _urlPattern = RegExp(r'https?://[^\s<>"]+', caseSensitive: false);
const _trailing = '.,;:!?)]}\'"';

/// Finds http/https URLs in shared [text], in order, without duplicates.
/// Share text often reads "Name https://shop/item" or has several links; other
/// schemes (intent:, javascript:, file:) are never returned (LOCAL_RULE C).
List<Uri> extractHttpUrls(String text) {
  final seen = <String>{};
  final out = <Uri>[];
  for (final m in _urlPattern.allMatches(text)) {
    var raw = m.group(0)!;
    while (raw.isNotEmpty && _trailing.contains(raw[raw.length - 1])) {
      raw = raw.substring(0, raw.length - 1);
    }
    final uri = parseHttpUrl(raw);
    if (uri != null && seen.add(uri.toString())) out.add(uri);
  }
  return out;
}
