import '../data/outfit_repository.dart';

/// Cost and progress of one outfit (spec 4.4). Pure: only the main product of
/// each slot counts, products are de-duplicated by id, archived products still
/// count, and an unknown price (null) is never treated as 0.
class OutfitMetrics {
  const OutfitMetrics({
    required this.totalReferenceVnd,
    required this.wishlistVnd,
    required this.orderedVnd,
    required this.unknownPriceCount,
    required this.requiredTotal,
    required this.requiredOwned,
  });

  factory OutfitMetrics.fromSlots(List<SlotView> slots) {
    final seen = <String>{};
    var total = 0, wishlist = 0, ordered = 0, unknown = 0;
    for (final s in slots) {
      final id = s.productId;
      if (id == null || !seen.add(id)) continue;
      final price = s.referencePriceVnd;
      if (price == null) {
        unknown++;
        continue;
      }
      total += price;
      if (s.purchaseStatus == 'wishlist') wishlist += price;
      if (s.purchaseStatus == 'ordered') ordered += price;
    }
    final required = slots.where((s) => s.isRequired).toList();
    return OutfitMetrics(
      totalReferenceVnd: total,
      wishlistVnd: wishlist,
      orderedVnd: ordered,
      unknownPriceCount: unknown,
      requiredTotal: required.length,
      requiredOwned: required.where((s) => s.purchaseStatus == 'owned').length,
    );
  }

  final int totalReferenceVnd;
  final int wishlistVnd;
  final int orderedVnd;
  final int unknownPriceCount;
  final int requiredTotal;
  final int requiredOwned;

  bool get hasRequired => requiredTotal > 0;
  bool get readyToWear => hasRequired && requiredOwned == requiredTotal;
}
