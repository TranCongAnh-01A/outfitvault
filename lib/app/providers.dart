import 'dart:io';

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/app_database.dart';
import '../core/utils/photo_picker.dart';
import '../features/outfits/data/outfit_repository.dart';
import '../features/products/data/product_repository.dart';
import '../features/search/data/search_repository.dart';
import 'bootstrap.dart';

/// Overridden in `main` after bootstrap (and in tests).
final servicesProvider = Provider<AppServices>(
  (ref) => throw UnimplementedError('servicesProvider not overridden'),
);

/// One-shot message for the shell (e.g. after a restore); the shell shows it
/// once and sets it back to null. Seeded by `AppHost` for each new scope.
final appNoticeProvider = StateProvider<String?>((ref) => null);

final photoPickerProvider = Provider<PhotoPicker>((ref) => SystemPhotoPicker());

final outfitRepositoryProvider = Provider<OutfitRepository>((ref) {
  final s = ref.watch(servicesProvider);
  return OutfitRepository(db: s.db, media: s.mediaStore);
});

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  final s = ref.watch(servicesProvider);
  return ProductRepository(db: s.db, media: s.mediaStore);
});

final outfitListProvider = StreamProvider.autoDispose<List<OutfitListItem>>(
  (ref) => ref.watch(outfitRepositoryProvider).watchAll(),
);

final outfitDetailProvider = StreamProvider.autoDispose
    .family<OutfitDetail?, String>(
      (ref, id) => ref.watch(outfitRepositoryProvider).watchDetail(id),
    );

final productListProvider = StreamProvider.autoDispose<List<ProductListItem>>(
  (ref) => ref.watch(productRepositoryProvider).watchAll(),
);

final productDetailProvider = StreamProvider.autoDispose
    .family<ProductListItem?, String>(
      (ref, id) => ref.watch(productRepositoryProvider).watchOne(id),
    );

final categoriesProvider = StreamProvider.autoDispose<List<Category>>((ref) {
  final db = ref.watch(servicesProvider).db;
  return (db.select(db.categories)
        ..where((t) => t.archived.equals(false))
        ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
      .watch();
});

/// Cached thumbnail file per media id.
final thumbnailProvider = FutureProvider.family<File, String>(
  (ref, mediaId) =>
      ref.watch(servicesProvider).thumbnails.thumbnailFor(mediaId),
);

/// Full-size local file per media id (null if the row is unknown).
final mediaFileProvider = FutureProvider.family<File?, String>(
  (ref, mediaId) => ref.watch(servicesProvider).mediaStore.fileFor(mediaId),
);

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  final s = ref.watch(servicesProvider);
  return SearchRepository(
    db: s.db,
    products: ref.watch(productRepositoryProvider),
  );
});

/// Live: re-runs when outfits/products change (UX-06).
final searchResultsProvider = StreamProvider.autoDispose
    .family<SearchResults, String>(
      (ref, query) => ref.watch(searchRepositoryProvider).watch(query),
    );

/// All products including hidden ones; screens apply their own filters.
final allProductsProvider = StreamProvider.autoDispose<List<ProductListItem>>(
  (ref) => ref.watch(productRepositoryProvider).watchAll(includeArchived: true),
);
