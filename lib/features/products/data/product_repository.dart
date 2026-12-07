import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/storage/media_store.dart';
import '../../../core/utils/search_key.dart';
import '../../../core/utils/suggest_product_name.dart';
import '../../../core/utils/url_utils.dart';

/// A product row plus what lists need (cover media, primary link, usage).
class ProductListItem {
  const ProductListItem({
    required this.product,
    this.mediaId,
    this.url,
    this.outfitCount = 0,
  });

  final Product product;
  final String? mediaId;
  final String? url;
  final int outfitCount;
}

/// All writes to products, their image and link (MVP: 1 image, 1 link).
class ProductRepository {
  ProductRepository({
    required this.db,
    required this.media,
    DateTime Function()? clock,
    String Function()? idGenerator,
  }) : _clock = clock ?? DateTime.now,
       _newId = idGenerator ?? (() => const Uuid().v4());

  final AppDatabase db;
  final MediaStore media;
  final DateTime Function() _clock;
  final String Function() _newId;

  int get _nowMs => _clock().toUtc().millisecondsSinceEpoch;

  static const _listSql = '''
SELECT p.*,
  (SELECT pi.media_id FROM product_images pi WHERE pi.product_id = p.id
     ORDER BY pi.position LIMIT 1) AS cover_media_id,
  (SELECT l.url FROM product_links l WHERE l.product_id = p.id
     ORDER BY l.is_primary DESC, l.updated_at DESC LIMIT 1) AS link_url,
  (SELECT COUNT(DISTINCT s.outfit_id) FROM slot_options so
     JOIN outfit_slots s ON s.id = so.slot_id
     WHERE so.product_id = p.id) AS outfit_count
FROM products p''';

  Set<ResultSetImplementation<dynamic, dynamic>> get _reads => {
    db.products,
    db.productImages,
    db.productLinks,
    db.slotOptions,
    db.outfitSlots,
  };

  ProductListItem _map(QueryRow row) => ProductListItem(
    product: db.products.map(row.data),
    mediaId: row.readNullable<String>('cover_media_id'),
    url: row.readNullable<String>('link_url'),
    outfitCount: row.read<int>('outfit_count'),
  );

  /// Newest first. Archived products are hidden unless [includeArchived].
  Stream<List<ProductListItem>> watchAll({bool includeArchived = false}) {
    final where = includeArchived ? '' : ' WHERE p.is_archived = 0';
    return db
        .customSelect(
          '$_listSql$where ORDER BY p.updated_at DESC',
          readsFrom: _reads,
        )
        .watch()
        .map((rows) => rows.map(_map).toList());
  }

  Stream<ProductListItem?> watchOne(String id) {
    return db
        .customSelect(
          '$_listSql WHERE p.id = ?',
          variables: [Variable<String>(id)],
          readsFrom: _reads,
        )
        .watch()
        .map((rows) => rows.isEmpty ? null : _map(rows.first));
  }

  /// Creates a product. Needs an image or a link (spec 4.2); everything else is
  /// optional. [suggestionLabel] (slot or category name) feeds the default name.
  Future<String> create({
    String? title,
    String? imagePath,
    String? url,
    int? referencePriceVnd,
    int? purchasePriceVnd,
    String? categoryId,
    String? notes,
    String? suggestionLabel,
    String? attachToSlotId,
  }) async {
    final cleanUrl = _validatedUrl(url);
    if (imagePath == null && cleanUrl == null) {
      throw const AppException(AppErrorKind.unknown);
    }
    final mediaId = imagePath == null
        ? null
        : await media.importImage(imagePath);
    final id = _newId();
    final now = _nowMs;
    final name = (title?.trim().isNotEmpty ?? false)
        ? title!.trim()
        : suggestProductName(
            label: suggestionLabel,
            url: cleanUrl?.toString(),
            now: _clock(),
          );
    await db.transaction(() async {
      await db
          .into(db.products)
          .insert(
            ProductsCompanion.insert(
              id: id,
              title: name,
              searchKey: normalizeSearchKey(name),
              categoryId: Value(categoryId),
              referencePriceVnd: Value(referencePriceVnd),
              purchasePriceVnd: Value(purchasePriceVnd),
              notes: Value(_blankToNull(notes)),
              createdAt: now,
              updatedAt: now,
            ),
          );
      if (mediaId != null) {
        await _insertImage(id, mediaId);
      }
      if (cleanUrl != null) await _insertLink(id, cleanUrl, now);
      if (attachToSlotId != null) {
        // Same transaction as the product: a failure leaves neither behind.
        await (db.delete(
          db.slotOptions,
        )..where((t) => t.slotId.equals(attachToSlotId))).go();
        await db
            .into(db.slotOptions)
            .insert(
              SlotOptionsCompanion.insert(
                id: _newId(),
                slotId: attachToSlotId,
                productId: id,
                isPrimary: const Value(true),
              ),
            );
      }
    });
    return id;
  }

  /// Whether a product with [id] still exists (Quick Add idempotency check).
  Future<bool> exists(String id) async {
    final row =
        await (db.selectOnly(db.products)
              ..addColumns([db.products.id])
              ..where(db.products.id.equals(id)))
            .getSingleOrNull();
    return row != null;
  }

  /// Full overwrite of the editable fields. [url] null/blank removes the link.
  Future<void> update(
    String id, {
    required String title,
    String? url,
    int? referencePriceVnd,
    int? purchasePriceVnd,
    String? categoryId,
    String? notes,
  }) async {
    final cleanUrl = _validatedUrl(url);
    final name = title.trim();
    final now = _nowMs;
    await db.transaction(() async {
      await (db.update(db.products)..where((t) => t.id.equals(id))).write(
        ProductsCompanion(
          title: Value(name.isEmpty ? 'Món đồ' : name),
          searchKey: Value(normalizeSearchKey(name)),
          referencePriceVnd: Value(referencePriceVnd),
          purchasePriceVnd: Value(purchasePriceVnd),
          categoryId: Value(categoryId),
          notes: Value(_blankToNull(notes)),
          updatedAt: Value(now),
        ),
      );
      await (db.delete(
        db.productLinks,
      )..where((t) => t.productId.equals(id))).go();
      if (cleanUrl != null) await _insertLink(id, cleanUrl, now);
    });
  }

  /// Adds or replaces the single image (T03: image added after a link-only
  /// product). The new media is committed before the old reference is dropped;
  /// the old file is removed later by the GC.
  Future<void> setImage(String productId, String imagePath) async {
    final mediaId = await media.importImage(imagePath);
    await db.transaction(() async {
      await (db.delete(
        db.productImages,
      )..where((t) => t.productId.equals(productId))).go();
      await _insertImage(productId, mediaId);
      await _touch(productId);
    });
  }

  /// Quick rename from the detail screen (blank keeps the old name).
  Future<void> rename(String id, String title) async {
    final name = title.trim();
    if (name.isEmpty) return;
    await (db.update(db.products)..where((t) => t.id.equals(id))).write(
      ProductsCompanion(
        title: Value(name),
        searchKey: Value(normalizeSearchKey(name)),
        updatedAt: Value(_nowMs),
      ),
    );
  }

  /// A saved product with the same link (normalised), newest first; null
  /// when none (UX2-19: warn before saving the same link twice).
  Future<({String id, String title})?> findByUrl(String url) async {
    final uri = parseHttpUrl(url.trim());
    if (uri == null) return null;
    final rows = await db
        .customSelect(
          'SELECT p.id, p.title FROM products p '
          'JOIN product_links l ON l.product_id = p.id '
          'WHERE l.normalized_url = ? ORDER BY p.updated_at DESC LIMIT 1',
          variables: [Variable<String>(normalizeUrl(uri))],
          readsFrom: {db.products, db.productLinks},
        )
        .get();
    if (rows.isEmpty) return null;
    return (
      id: rows.first.read<String>('id'),
      title: rows.first.read<String>('title'),
    );
  }

  /// Sets or clears what was paid (UX2-12: edited right on the detail).
  Future<void> setPurchasePrice(String id, int? vnd) =>
      (db.update(db.products)..where((t) => t.id.equals(id))).write(
        ProductsCompanion(
          purchasePriceVnd: Value(vnd),
          updatedAt: Value(_nowMs),
        ),
      );

  Future<void> setPurchaseStatus(String id, String status) =>
      (db.update(db.products)..where((t) => t.id.equals(id))).write(
        ProductsCompanion(
          purchaseStatus: Value(status),
          updatedAt: Value(_nowMs),
        ),
      );

  Future<void> setArchived(String id, bool archived) =>
      (db.update(db.products)..where((t) => t.id.equals(id))).write(
        ProductsCompanion(
          isArchived: Value(archived),
          updatedAt: Value(_nowMs),
        ),
      );

  /// Deletes the product. Slots that used it become empty (FK cascade removes
  /// only the `slot_options` row); other products and outfits are untouched.
  Future<void> delete(String id) =>
      (db.delete(db.products)..where((t) => t.id.equals(id))).go();

  /// "Tạo bản sao" (spec 4.2): new id, same text and link, shares the image
  /// media by reference, status back to wishlist, not archived.
  Future<String> duplicate(String id) async {
    final src = await (db.select(
      db.products,
    )..where((t) => t.id.equals(id))).getSingle();
    final image = await (db.select(
      db.productImages,
    )..where((t) => t.productId.equals(id))).getSingleOrNull();
    final link =
        await (db.select(db.productLinks)
              ..where((t) => t.productId.equals(id))
              ..limit(1))
            .getSingleOrNull();
    final newId = _newId();
    final now = _nowMs;
    final name = '${src.title} (bản sao)';
    await db.transaction(() async {
      await db
          .into(db.products)
          .insert(
            ProductsCompanion.insert(
              id: newId,
              title: name,
              searchKey: normalizeSearchKey(name),
              categoryId: Value(src.categoryId),
              referencePriceVnd: Value(src.referencePriceVnd),
              color: Value(src.color),
              sizeLabel: Value(src.sizeLabel),
              brand: Value(src.brand),
              shopName: Value(src.shopName),
              notes: Value(src.notes),
              createdAt: now,
              updatedAt: now,
            ),
          );
      if (image != null) await _insertImage(newId, image.mediaId);
      if (link != null) {
        await db
            .into(db.productLinks)
            .insert(
              ProductLinksCompanion.insert(
                id: _newId(),
                productId: newId,
                url: link.url,
                normalizedUrl: link.normalizedUrl,
                isPrimary: const Value(true),
                updatedAt: now,
              ),
            );
      }
    });
    return newId;
  }

  Future<void> _touch(String id) =>
      (db.update(db.products)..where((t) => t.id.equals(id))).write(
        ProductsCompanion(updatedAt: Value(_nowMs)),
      );

  Future<void> _insertImage(String productId, String mediaId) => db
      .into(db.productImages)
      .insert(
        ProductImagesCompanion.insert(
          id: _newId(),
          productId: productId,
          mediaId: mediaId,
        ),
      );

  Future<void> _insertLink(String productId, Uri uri, int now) => db
      .into(db.productLinks)
      .insert(
        ProductLinksCompanion.insert(
          id: _newId(),
          productId: productId,
          url: uri.toString(),
          normalizedUrl: normalizeUrl(uri),
          isPrimary: const Value(true),
          updatedAt: now,
        ),
      );

  /// Null for blank input; throws [AppException] for a non-http(s) link.
  Uri? _validatedUrl(String? url) {
    final text = url?.trim() ?? '';
    if (text.isEmpty) return null;
    final uri = parseHttpUrl(text);
    if (uri == null) throw const AppException(AppErrorKind.invalidUrl);
    return uri;
  }

  String? _blankToNull(String? s) {
    final t = s?.trim() ?? '';
    return t.isEmpty ? null : t;
  }
}
