import '../../../core/utils/suggest_product_name.dart';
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

/// Lead-in words shops put before the product name ("Xem …", "Check out …",
/// "Cơ hội sở hữu …" — PH-04).
final _leadIn = RegExp(
  r'^(cơ hội sở hữu|xem|check out|mua|săn ngay|deal hot)[:\s]+',
  caseSensitive: false,
  unicode: true,
);

/// Where the shop's sales sentence starts after the name: "… với giá ₫129.000.
/// Mua ngay trên Shopee!", "… với giá chỉ 181.640₫!" (PH-04), "… for
/// ₫129.000. Get it on Shopee now!".
final _salesTail = RegExp(
  r'(\s+(với giá(\s+chỉ)?|giá chỉ|giá|for|at)\s*[₫đ]?\s*\d.*$)|'
  r'(\s*[.!]?\s*(mua ngay|get it|shop now|buy now)\b.*$)',
  caseSensitive: false,
  unicode: true,
);

/// Longest name suggested from shared words (PH-04: 80 cut real names).
const sharedNameMaxLength = 150;

/// The words shared along with the link (often the product name), without
/// the links themselves: offered as a name suggestion (UX2-19). Shop phrases
/// around the name are dropped (UX3-10). Null when nothing readable is left.
String? sharedTextName(String text) {
  var rest = text.replaceAll(_urlPattern, ' ').replaceAll(RegExp(r'\s+'), ' ');
  rest = rest.trim().replaceFirst(_leadIn, '');
  rest = rest.replaceFirst(_salesTail, '');
  rest = rest.trim().replaceFirst(RegExp(r'[\s.,;:!\-–|]+$'), '').trim();
  if (!RegExp(r'\p{L}', unicode: true).hasMatch(rest)) return null;
  // PH-04: shop names run long; keep the whole name, only very long text is
  // cut (at a word).
  final name = clipAtWord(rest, sharedNameMaxLength);
  return name.isEmpty ? null : name;
}

/// Amounts written like `₫129.000`, `129.000đ`, `129,000 VND`.
final _pricePattern = RegExp(
  r'(?:₫\s?(\d{1,3}(?:[.,]\d{3})+|\d+))|'
  r'(?:(\d{1,3}(?:[.,]\d{3})+|\d+)\s?(?:₫|đ|vnd|vnđ)(?![\p{L}]))',
  caseSensitive: false,
  unicode: true,
);

/// The first price in the shared words (outside links), offered as a
/// suggestion (UX3-10). For a range (`₫99.000 - ₫129.000`) that is the lower
/// one. Null when there is none or it is not a plausible price.
int? sharedTextPrice(String text) {
  final rest = text.replaceAll(_urlPattern, ' ');
  final m = _pricePattern.firstMatch(rest);
  if (m == null) return null;
  final raw = (m.group(1) ?? m.group(2))!.replaceAll(RegExp(r'[.,]'), '');
  final v = int.tryParse(raw);
  if (v == null || v < 1000 || v > 999999999) return null;
  return v;
}

/// UX4-05: a whole share message ("Xem … với giá ₫129.000 … https://…")
/// pasted into a link field. Returns its first link plus the name and price
/// found in the words, or null when [text] is already a plain link, is empty,
/// or has no link at all.
({Uri link, String? name, int? price})? splitPastedShare(String text) {
  final t = text.trim();
  if (t.isEmpty || isValidHttpUrl(t)) return null;
  final urls = extractHttpUrls(t);
  if (urls.isEmpty) return null;
  return (link: urls.first, name: sharedTextName(t), price: sharedTextPrice(t));
}
