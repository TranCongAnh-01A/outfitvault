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
