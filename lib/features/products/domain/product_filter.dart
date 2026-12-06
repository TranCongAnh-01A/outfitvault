import '../data/product_repository.dart';

enum PriceFilter { any, known, unknown }

class ProductFilter {
  const ProductFilter({
    required this.statuses,
    this.categoryId,
    this.price = PriceFilter.any,
    this.includeArchived = false,
  });

  final Set<String> statuses;
  final String? categoryId;
  final PriceFilter price;
  final bool includeArchived;
}

List<ProductListItem> filterProducts(
  List<ProductListItem> items,
  ProductFilter f,
) {
  return items.where((e) {
    final p = e.product;
    if (!f.statuses.contains(p.purchaseStatus)) return false;
    if (p.isArchived && !f.includeArchived) return false;
    if (f.categoryId != null && p.categoryId != f.categoryId) return false;
    final known = p.referencePriceVnd != null;
    if (f.price == PriceFilter.known && !known) return false;
    if (f.price == PriceFilter.unknown && known) return false;
    return true;
  }).toList();
}

/// Sum of known reference prices of `wishlist` products plus how many have no
/// price. Items come from the library, so ids are already unique.
({int sumVnd, int unknownCount}) wishlistTotal(List<ProductListItem> items) {
  var sum = 0, unknown = 0;
  for (final e in items) {
    if (e.product.purchaseStatus != 'wishlist') continue;
    final price = e.product.referencePriceVnd;
    if (price == null) {
      unknown++;
    } else {
      sum += price;
    }
  }
  return (sumVnd: sum, unknownCount: unknown);
}
