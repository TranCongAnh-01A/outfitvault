import 'package:drift/drift.dart';

import 'app_database.dart';

/// Queries on `media_assets` used by [MediaStore] and the GC.
///
/// Part of the data layer (Phiên A). Business repositories reference media via
/// `outfit_images` / `product_images` rows; they never delete from here.
class MediaDao {
  MediaDao(this.db);

  final AppDatabase db;

  Future<void> insert(MediaAssetsCompanion row) =>
      db.into(db.mediaAssets).insert(row);

  Future<MediaAsset?> findById(String id) => (db.select(
    db.mediaAssets,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<MediaAsset>> all() => db.select(db.mediaAssets).get();

  /// Media rows nobody references (no outfit/product image) created before
  /// [createdBefore] (epoch ms). The age guard protects an import whose caller
  /// has not committed its reference row yet.
  Future<List<MediaAsset>> findUnreferenced(int createdBefore) {
    return db
        .customSelect(
          'SELECT m.* FROM media_assets m '
          'WHERE m.created_at < ? '
          'AND NOT EXISTS (SELECT 1 FROM outfit_images o WHERE o.media_id = m.id) '
          'AND NOT EXISTS (SELECT 1 FROM product_images p WHERE p.media_id = m.id)',
          variables: [Variable<int>(createdBefore)],
          readsFrom: {db.mediaAssets, db.outfitImages, db.productImages},
        )
        .map((row) => db.mediaAssets.map(row.data))
        .get();
  }

  /// Deletes a media row only if it is still unreferenced (single statement,
  /// so a reference added meanwhile wins). Returns true when a row was removed.
  Future<bool> deleteIfUnreferenced(String id) async {
    final affected = await db.customUpdate(
      'DELETE FROM media_assets WHERE id = ? '
      'AND NOT EXISTS (SELECT 1 FROM outfit_images o WHERE o.media_id = media_assets.id) '
      'AND NOT EXISTS (SELECT 1 FROM product_images p WHERE p.media_id = media_assets.id)',
      variables: [Variable<String>(id)],
      updates: {db.mediaAssets},
      updateKind: UpdateKind.delete,
    );
    return affected > 0;
  }

  /// Total stored bytes of all media (for Settings).
  Future<int> totalBytes() async {
    final row = await db
        .customSelect(
          'SELECT COALESCE(SUM(byte_size), 0) AS total FROM media_assets',
          readsFrom: {db.mediaAssets},
        )
        .getSingle();
    return row.read<int>('total');
  }
}
