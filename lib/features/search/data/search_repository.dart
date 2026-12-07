import '../../../core/database/app_database.dart';
import '../../../core/utils/search_key.dart';
import '../../outfits/data/outfit_repository.dart';
import '../../products/data/product_repository.dart';

class SearchResults {
  const SearchResults({this.outfits = const [], this.products = const []});
  final List<OutfitListItem> outfits;
  final List<ProductListItem> products;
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
  (SELECT group_concat(p.title, ' | ') FROM outfit_slots s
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
    for (final r in rows) {
      final o = db.outfits.map(r.data);
      final haystack = [
        o.title,
        o.notes ?? '',
        r.readNullable<String>('related') ?? '',
      ].join(' | ');
      if (matchesSearch(haystack, tokens)) {
        outfits.add(
          OutfitListItem(
            outfit: o,
            coverMediaId: r.readNullable<String>('cover'),
          ),
        );
      }
    }

    final all = await products.watchAll(includeArchived: true).first;
    final found = all.where((e) {
      final p = e.product;
      final hay = [
        p.title,
        p.brand,
        p.shopName,
        p.notes,
        p.color,
      ].whereType<String>().join(' | ');
      return matchesSearch(hay, tokens);
    }).toList();
    return SearchResults(outfits: outfits, products: found);
  }
}
