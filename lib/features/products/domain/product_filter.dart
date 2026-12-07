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

/// Same as [wishlistTotal] for `ordered` products: the wishlist tab shows
/// both sums, so the "Đã đặt" filter never reads 0đ (UX2-05).
({int sumVnd, int unknownCount}) orderedTotal(List<ProductListItem> items) {
  var sum = 0, unknown = 0;
  for (final e in items) {
    if (e.product.purchaseStatus != 'ordered') continue;
    final price = e.product.referencePriceVnd;
    if (price == null) {
      unknown++;
    } else {
      sum += price;
    }
  }
  return (sumVnd: sum, unknownCount: unknown);
}

/// List order of the Muốn mua / Đã có tabs (UX2-16).
enum ProductSort { recent, priceAsc, priceDesc }

/// The price a row shows and sorts by: what was paid for an owned item when
/// known, else the reference price.
int? displayPriceVnd(ProductListItem e) {
  final p = e.product;
  if (p.purchaseStatus == 'owned' && p.purchasePriceVnd != null) {
    return p.purchasePriceVnd;
  }
  return p.referencePriceVnd;
}

/// Sorts by price; items without a price go last. [ProductSort.recent] keeps
/// the repository order (newest first). Stable for equal prices.
List<ProductListItem> sortProducts(
  List<ProductListItem> items,
  ProductSort sort,
) {
  if (sort == ProductSort.recent) return items;
  final indexed = [for (var i = 0; i < items.length; i++) (i, items[i])];
  indexed.sort((a, b) {
    final pa = displayPriceVnd(a.$2), pb = displayPriceVnd(b.$2);
    if (pa == null && pb == null) return a.$1.compareTo(b.$1);
    if (pa == null) return 1;
    if (pb == null) return -1;
    final c = sort == ProductSort.priceAsc
        ? pa.compareTo(pb)
        : pb.compareTo(pa);
    return c != 0 ? c : a.$1.compareTo(b.$1);
  });
  return [for (final e in indexed) e.$2];
}

/// Picker order for a position (UX2-07): items of [categoryId] first, the
/// rest after, each group keeping its order. Returns how many matched.
({List<ProductListItem> items, int matching}) rankForCategory(
  List<ProductListItem> items,
  String? categoryId,
) {
  if (categoryId == null) return (items: items, matching: 0);
  final first = [
    for (final e in items)
      if (e.product.categoryId == categoryId) e,
  ];
  final rest = [
    for (final e in items)
      if (e.product.categoryId != categoryId) e,
  ];
  return (items: [...first, ...rest], matching: first.length);
}
