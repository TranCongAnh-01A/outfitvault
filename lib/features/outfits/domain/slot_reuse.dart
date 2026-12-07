import '../../../core/utils/search_key.dart';
import '../data/outfit_repository.dart';

/// Whether two slot labels name the same position ("Giày", "giay ", "GIÀY").
bool sameSlotLabel(String a, String b) =>
    normalizeSearchKey(a) == normalizeSearchKey(b);

/// The first empty slot named like [label], to fill instead of adding a
/// second "Giày" row (UX2-02). Null when there is none.
SlotView? reusableEmptySlot(List<SlotView> slots, String label) {
  for (final s in slots) {
    if (!s.hasProduct && sameSlotLabel(s.label, label)) return s;
  }
  return null;
}

/// The first filled slot named like [label] (UX4-01: the user picked a
/// position that already holds something).
SlotView? filledSlotNamed(List<SlotView> slots, String label) {
  for (final s in slots) {
    if (s.hasProduct && sameSlotLabel(s.label, label)) return s;
  }
  return null;
}

/// UX4-03: the empty slot that fits an item, or null when none clearly does
/// (then the user picks; never "the first empty one" — jeans ended up in
/// "Giày").
///
/// A slot fits when it has the item's category ([categoryId], or a label
/// equal to [categoryName]), or when its label is a whole phrase of the
/// item's [name] ("Giày" in "Giày sneaker trắng"). The longest matching
/// label wins, so "Áo khoác bò" goes to "Áo khoác", not "Áo".
SlotView? suggestedEmptySlot(
  List<SlotView> slots, {
  String? categoryId,
  String? categoryName,
  String? name,
}) {
  final empty = [
    for (final s in slots)
      if (!s.hasProduct) s,
  ];
  if (categoryId != null || categoryName != null) {
    for (final s in empty) {
      if (categoryId != null && s.categoryId == categoryId) return s;
      if (categoryName != null && sameSlotLabel(s.label, categoryName)) {
        return s;
      }
    }
  }
  final words = name == null ? const <String>[] : searchTokens(name);
  if (words.isEmpty) return null;
  final text = ' ${words.join(' ')} ';
  SlotView? best;
  var bestLength = 0;
  for (final s in empty) {
    final label = searchTokens(s.label).join(' ');
    if (label.isEmpty || !text.contains(' $label ')) continue;
    if (label.length > bestLength) {
      best = s;
      bestLength = label.length;
    }
  }
  return best;
}
