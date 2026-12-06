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

/// Accent-insensitive search (spec 7.5). Matching is done on normalised
/// strings in Dart; user input never reaches SQL text.
class SearchRepository {
  SearchRepository({required this.db, required this.products});

  final AppDatabase db;
  final ProductRepository products;

  Future<SearchResults> search(String query) async {
    final key = normalizeSearchKey(query);
    if (key.isEmpty) return const SearchResults();

    // Outfits: title, notes, or the name of a product placed in a slot.
    final rows = await db
        .customSelect(
          '''
SELECT o.*,
  (SELECT oi.media_id FROM outfit_images oi WHERE oi.outfit_id = o.id
     ORDER BY oi.position LIMIT 1) AS cover,
  (SELECT group_concat(p.search_key, ' | ') FROM outfit_slots s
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
        o.searchKey,
        normalizeSearchKey(o.notes ?? ''),
        r.readNullable<String>('related') ?? '',
      ].join(' | ');
      if (haystack.contains(key)) {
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
        p.searchKey,
        normalizeSearchKey(
          [p.brand, p.shopName, p.notes, p.color].whereType<String>().join(' '),
        ),
      ].join(' | ');
      return hay.contains(key);
    }).toList();
    return SearchResults(outfits: outfits, products: found);
  }
}
