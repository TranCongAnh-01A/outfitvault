import 'search_key.dart';

/// Names a position or category label goes by, accent-free: the whole label
/// and, for a combined name like "Váy/Đầm", each part ("vay", "dam").
Set<String> labelAliases(String label) {
  final whole = normalizeSearchKey(label);
  return {
    if (whole.isNotEmpty) whole,
    for (final part in whole.split('/'))
      if (part.trim().isNotEmpty) part.trim(),
  };
}

/// Whether two labels name the same thing: "Giày" = "giay ", and a position
/// "Đầm" or "Váy" = the category "Váy/Đầm" (UX3-11).
bool sameLabel(String a, String b) =>
    labelAliases(a).intersection(labelAliases(b)).isNotEmpty;
