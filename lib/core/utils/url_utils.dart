/// Parses [input] as an http/https URL; returns null for anything else
/// (javascript:, intent:, file:, missing host, spaces...).
Uri? parseHttpUrl(String input) {
  final text = input.trim();
  if (text.isEmpty || text.contains(RegExp(r'\s'))) return null;
  final uri = Uri.tryParse(text);
  if (uri == null || !uri.hasAuthority || uri.host.isEmpty) return null;
  final scheme = uri.scheme.toLowerCase();
  if (scheme != 'http' && scheme != 'https') return null;
  return uri;
}

bool isValidHttpUrl(String input) => parseHttpUrl(input) != null;

/// Host shown to the user: lower-case, without a leading `www.`.
String hostLabel(Uri uri) {
  final host = uri.host.toLowerCase();
  return host.startsWith('www.') ? host.substring(4) : host;
}
