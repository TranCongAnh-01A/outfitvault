import '../../../core/database/app_database.dart';
import '../../../core/utils/search_key.dart';
import '../../outfits/data/outfit_repository.dart';
import '../../products/data/product_repository.dart';

class SearchResults {
  const SearchResults({
    this.outfits = const [],
    this.products = const [],
    this.outfitMatchedBy = const {},
  });
  final List<OutfitListItem> outfits;
  final List<ProductListItem> products;

  /// Outfit id -> name of the item that matched the query best, for outfits
  /// found only through an item (UX2-14: say why it is listed; UX3-07: the
  /// item matching the most words, so "sneaker trang" names the sneaker).
  final Map<String, String> outfitMatchedBy;
  bool get isEmpty => outfits.isEmpty && products.isEmpty;
}

/// Accent-insensitive search (spec 7.5). Matching is done in Dart on text
/// normalised at query time (every word of the query, any order, UX-07); user
/// input never reaches SQL text. The stored `search_key` is not relied on, so
/// rows whose key was written by an older rule still match.
class SearchRepository {
  SearchRepository({required this.db, required this.products});

  final AppDatabase db;
  final ProductRepository products;

  /// Results that refresh whenever outfits or products change, so a row
  /// deleted from a result screen disappears when the user comes back (UX-06).
  Stream<SearchResults> watch(String query) {
    if (searchTokens(query).isEmpty) {
      return Stream.value(const SearchResults());
    }
    return db
        .customSelect(
          'SELECT 1',
          readsFrom: {
            db.outfits,
            db.outfitImages,
            db.outfitSlots,
            db.slotOptions,
            db.products,
            db.productImages,
            db.productLinks,
            db.categories,
          },
        )
        .watch()
        .asyncMap((_) => search(query));
  }

  Future<SearchResults> search(String query) async {
    final tokens = searchTokens(query);
    if (tokens.isEmpty) return const SearchResults();

    // Outfits: title, notes, or the name of a product placed in a slot.
    final rows = await db
        .customSelect(
          '''
SELECT o.*,
  (SELECT oi.media_id FROM outfit_images oi WHERE oi.outfit_id = o.id
     ORDER BY oi.position LIMIT 1) AS cover,
  (SELECT group_concat(p.title, char(31)) FROM outfit_slots s
     JOIN slot_options so ON so.slot_id = s.id
     JOIN products p ON p.id = so.product_id
     WHERE s.outfit_id = o.id) AS related
FROM outfits o ORDER BY o.created_at DESC''',
          readsFrom: {
            db.outfits,
            db.outfitImages,
            db.outfitSlots,
            db.slotOptions,
            db.products,
          },
        )
        .get();
    final outfits = <OutfitListItem>[];
    final matchedBy = <String, String>{};
    for (final r in rows) {
      final o = db.outfits.map(r.data);
      final items = (r.readNullable<String>('related') ?? '')
          .split('')
          .where((t) => t.isNotEmpty)
          .toList();
      final own = [o.title, o.notes ?? ''].join(' | ');
      final haystack = [own, ...items].join(' | ');
      if (matchesSearch(haystack, tokens)) {
        outfits.add(
          OutfitListItem(
            outfit: o,
            coverMediaId: r.readNullable<String>('cover'),
          ),
        );
        if (!matchesSearch(own, tokens)) {
          final best = bestMatchingItem(items, tokens);
          if (best != null) matchedBy[o.id] = best;
        }
      }
    }

    // Spec M06: the category name counts too ("giay" finds a Sandal filed
    // under Giày, UX2-14).
    final categoryNames = {
      for (final c in await db.select(db.categories).get()) c.id: c.name,
    };
    final all = await products.watchAll(includeArchived: true).first;
    String productText(ProductListItem e) {
      final p = e.product;
      return [
        p.title,
        p.brand,
        p.shopName,
        p.notes,
        p.color,
        categoryNames[p.categoryId],
      ].whereType<String>().join(' | ');
    }

    final found = all.where((e) => matchesSearch(productText(e), tokens));
    return SearchResults(
      outfits: rankByWordStart(
        outfits,
        (o) => [
          o.outfit.title,
          o.outfit.notes ?? '',
          matchedBy[o.outfit.id] ?? '',
        ].join(' | '),
        tokens,
      ),
      products: rankByWordStart(found.toList(), productText, tokens),
      outfitMatchedBy: matchedBy,
    );
  }
}

/// The item matching the most query words (first one on a tie), or null when
/// none matches any word.
String? bestMatchingItem(List<String> items, List<String> tokens) {
  String? best;
  var bestScore = 0;
  for (final item in items) {
    final score = tokens.where((k) => matchesSearch(item, [k])).length;
    if (score > bestScore) {
      best = item;
      bestScore = score;
    }
  }
  return best;
}
