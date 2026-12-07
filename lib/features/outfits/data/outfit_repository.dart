import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/storage/media_store.dart';
import '../../../core/utils/search_key.dart';
import '../../../core/utils/url_utils.dart';

class OutfitListItem {
  const OutfitListItem({
    required this.outfit,
    this.coverMediaId,
    this.requiredTotal = 0,
    this.requiredOwned = 0,
  });
  final Outfit outfit;
  final String? coverMediaId;

  /// Required slots, and those whose main product is owned (spec 4.4), for
  /// the progress badge on the Home grid (UX-18).
  final int requiredTotal;
  final int requiredOwned;

  bool get readyToWear => requiredTotal > 0 && requiredOwned == requiredTotal;
}

/// One slot with its main product (MVP: at most one) for the detail screen.
class SlotView {
  const SlotView({
    required this.slotId,
    required this.label,
    required this.position,
    required this.isRequired,
    this.categoryId,
    this.productId,
    this.productTitle,
    this.purchaseStatus,
    this.referencePriceVnd,
    this.mediaId,
    this.url,
  });

  final String slotId;
  final String label;
  final int position;
  final bool isRequired;
  final String? categoryId;
  final String? productId;
  final String? productTitle;
  final String? purchaseStatus;
  final int? referencePriceVnd;
  final String? mediaId;
  final String? url;

  bool get hasProduct => productId != null;
}

class OutfitDetail {
  const OutfitDetail({
    required this.outfit,
    required this.slots,
    this.coverMediaId,
  });
  final Outfit outfit;
  final String? coverMediaId;
  final List<SlotView> slots;
}

/// All writes to outfits, their cover image and slots (MVP limits: 1 image per
/// outfit, 1 main product per slot).
class OutfitRepository {
  OutfitRepository({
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

  /// Default name (spec 4.1): `Outfit – dd/MM/yyyy HH:mm`.
  String defaultTitle() {
    String two(int n) => n.toString().padLeft(2, '0');
    final t = _clock();
    return 'Outfit – ${two(t.day)}/${two(t.month)}/${t.year} ${two(t.hour)}:${two(t.minute)}';
  }

  Stream<List<OutfitListItem>> watchAll() {
    return db
        .customSelect(
          '''
SELECT o.*,
  (SELECT oi.media_id FROM outfit_images oi WHERE oi.outfit_id = o.id
     ORDER BY oi.position LIMIT 1) AS cover,
  (SELECT COUNT(*) FROM outfit_slots s
     WHERE s.outfit_id = o.id AND s.is_required = 1) AS req_total,
  (SELECT COUNT(*) FROM outfit_slots s
     JOIN slot_options so ON so.slot_id = s.id AND so.is_primary = 1
     JOIN products p ON p.id = so.product_id
     WHERE s.outfit_id = o.id AND s.is_required = 1
       AND p.purchase_status = 'owned') AS req_owned
FROM outfits o ORDER BY o.created_at DESC''',
          readsFrom: {
            db.outfits,
            db.outfitImages,
            db.outfitSlots,
            db.slotOptions,
            db.products,
          },
        )
        .watch()
        .map(
          (rows) => [
            for (final r in rows)
              OutfitListItem(
                outfit: db.outfits.map(r.data),
                coverMediaId: r.readNullable<String>('cover'),
                requiredTotal: r.read<int>('req_total'),
                requiredOwned: r.read<int>('req_owned'),
              ),
          ],
        );
  }

  /// Outfits that use [productId] in some position, newest first (UX2-11:
  /// the product screen lists them and links to each).
  Stream<List<({String id, String title, String? coverMediaId})>>
  watchUsingProduct(String productId) {
    return db
        .customSelect(
          '''
SELECT o.id, o.title,
  (SELECT oi.media_id FROM outfit_images oi WHERE oi.outfit_id = o.id
     ORDER BY oi.position LIMIT 1) AS cover
FROM outfits o
WHERE EXISTS (SELECT 1 FROM outfit_slots s
  JOIN slot_options so ON so.slot_id = s.id
  WHERE s.outfit_id = o.id AND so.product_id = ?)
ORDER BY o.created_at DESC''',
          variables: [Variable<String>(productId)],
          readsFrom: {
            db.outfits,
            db.outfitImages,
            db.outfitSlots,
            db.slotOptions,
          },
        )
        .watch()
        .map(
          (rows) => [
            for (final r in rows)
              (
                id: r.read<String>('id'),
                title: r.read<String>('title'),
                coverMediaId: r.readNullable<String>('cover'),
              ),
          ],
        );
  }

  /// Emits whenever the outfit, its slots or any product shown in them change.
  Stream<OutfitDetail?> watchDetail(String id) {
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
        .asyncMap((_) => _loadDetail(id));
  }

  Future<OutfitDetail?> _loadDetail(String id) async {
    final rows = await db
        .customSelect(
          'SELECT o.*, (SELECT oi.media_id FROM outfit_images oi '
          'WHERE oi.outfit_id = o.id ORDER BY oi.position LIMIT 1) AS cover '
          'FROM outfits o WHERE o.id = ?',
          variables: [Variable<String>(id)],
          readsFrom: {db.outfits, db.outfitImages},
        )
        .get();
    if (rows.isEmpty) return null;
    final slots = await db
        .customSelect(
          '''
SELECT s.id AS slot_id, s.label, s.category_id, s.position, s.is_required,
  p.id AS product_id, p.title AS product_title, p.purchase_status,
  p.reference_price_vnd,
  (SELECT pi.media_id FROM product_images pi WHERE pi.product_id = p.id
     ORDER BY pi.position LIMIT 1) AS media_id,
  (SELECT l.url FROM product_links l WHERE l.product_id = p.id
     ORDER BY l.is_primary DESC LIMIT 1) AS url
FROM outfit_slots s
LEFT JOIN slot_options so ON so.slot_id = s.id AND so.is_primary = 1
LEFT JOIN products p ON p.id = so.product_id
WHERE s.outfit_id = ?
ORDER BY s.position''',
          variables: [Variable<String>(id)],
          readsFrom: {db.outfitSlots, db.slotOptions, db.products},
        )
        .get();
    final r = rows.first;
    return OutfitDetail(
      outfit: db.outfits.map(r.data),
      coverMediaId: r.readNullable<String>('cover'),
      slots: [
        for (final x in slots)
          SlotView(
            slotId: x.read<String>('slot_id'),
            label: x.read<String>('label'),
            position: x.read<int>('position'),
            isRequired: x.read<bool>('is_required'),
            categoryId: x.readNullable<String>('category_id'),
            productId: x.readNullable<String>('product_id'),
            productTitle: x.readNullable<String>('product_title'),
            purchaseStatus: x.readNullable<String>('purchase_status'),
            referencePriceVnd: x.readNullable<int>('reference_price_vnd'),
            mediaId: x.readNullable<String>('media_id'),
            url: x.readNullable<String>('url'),
          ),
      ],
    );
  }

  /// Creates an outfit from one image. Name is optional (T01).
  Future<String> create({String? title, required String imagePath}) async {
    final mediaId = await media.importImage(imagePath);
    final id = _newId();
    final now = _nowMs;
    final name = (title?.trim().isNotEmpty ?? false)
        ? title!.trim()
        : defaultTitle();
    await db.transaction(() async {
      await db
          .into(db.outfits)
          .insert(
            OutfitsCompanion.insert(
              id: id,
              title: name,
              searchKey: normalizeSearchKey(name),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await _insertCover(id, mediaId);
    });
    return id;
  }

  Future<void> update(
    String id, {
    required String title,
    String? notes,
    String? sourceUrl,
  }) async {
    final text = sourceUrl?.trim() ?? '';
    if (text.isNotEmpty && parseHttpUrl(text) == null) {
      throw const AppException(AppErrorKind.invalidUrl);
    }
    final name = title.trim().isEmpty ? defaultTitle() : title.trim();
    final note = notes?.trim() ?? '';
    await (db.update(db.outfits)..where((t) => t.id.equals(id))).write(
      OutfitsCompanion(
        title: Value(name),
        searchKey: Value(normalizeSearchKey(name)),
        notes: Value(note.isEmpty ? null : note),
        sourceUrl: Value(text.isEmpty ? null : text),
        updatedAt: Value(_nowMs),
      ),
    );
  }

  Future<void> setFavorite(String id, bool favorite) =>
      (db.update(db.outfits)..where((t) => t.id.equals(id))).write(
        OutfitsCompanion(favorite: Value(favorite), updatedAt: Value(_nowMs)),
      );

  /// Replaces the cover: the new image is imported and committed first, then
  /// the old reference is dropped (an outfit never ends up without an image).
  Future<void> replaceImage(String id, String imagePath) async {
    final mediaId = await media.importImage(imagePath);
    await db.transaction(() async {
      await (db.delete(
        db.outfitImages,
      )..where((t) => t.outfitId.equals(id))).go();
      await _insertCover(id, mediaId);
      await (db.update(db.outfits)..where((t) => t.id.equals(id))).write(
        OutfitsCompanion(updatedAt: Value(_nowMs)),
      );
    });
  }

  /// Deletes the outfit, its image reference and its slots. Products stay; the
  /// media is removed by the GC only when nothing references it.
  Future<void> delete(String id) =>
      (db.delete(db.outfits)..where((t) => t.id.equals(id))).go();

  // ---- slots -------------------------------------------------------------

  /// Adds a slot at the end; with [productId] the product is attached in
  /// the same transaction (UX2-02: a slot is only created once the user has
  /// picked what goes in it).
  Future<String> addSlot(
    String outfitId, {
    required String label,
    String? categoryId,
    String? productId,
  }) async {
    final id = _newId();
    await db.transaction(() async {
      final last = await db
          .customSelect(
            'SELECT COALESCE(MAX(position), -1) AS m FROM outfit_slots '
            'WHERE outfit_id = ?',
            variables: [Variable<String>(outfitId)],
            readsFrom: {db.outfitSlots},
          )
          .getSingle();
      await db
          .into(db.outfitSlots)
          .insert(
            OutfitSlotsCompanion.insert(
              id: id,
              outfitId: outfitId,
              label: label.trim().isEmpty ? 'Món đồ' : label.trim(),
              categoryId: Value(categoryId),
              position: Value(last.read<int>('m') + 1),
            ),
          );
      if (productId != null) {
        await db
            .into(db.slotOptions)
            .insert(
              SlotOptionsCompanion.insert(
                id: _newId(),
                slotId: id,
                productId: productId,
                isPrimary: const Value(true),
              ),
            );
      }
    });
    return id;
  }

  /// Renames a position (UX2-20); a blank name keeps the default.
  Future<void> renameSlot(String slotId, String label) =>
      (db.update(db.outfitSlots)..where((t) => t.id.equals(slotId))).write(
        OutfitSlotsCompanion(
          label: Value(label.trim().isEmpty ? 'Món đồ' : label.trim()),
        ),
      );

  Future<void> deleteSlot(String slotId) =>
      (db.delete(db.outfitSlots)..where((t) => t.id.equals(slotId))).go();

  /// Slots default to required (T50); this flips the flag.
  Future<void> setRequired(String slotId, bool required) =>
      (db.update(db.outfitSlots)..where((t) => t.id.equals(slotId))).write(
        OutfitSlotsCompanion(isRequired: Value(required)),
      );

  /// Moves a slot up (-1) or down (+1) by swapping positions with its
  /// neighbour.
  Future<void> moveSlot(String outfitId, String slotId, int delta) async {
    await db.transaction(() async {
      final slots =
          await (db.select(db.outfitSlots)
                ..where((t) => t.outfitId.equals(outfitId))
                ..orderBy([(t) => OrderingTerm.asc(t.position)]))
              .get();
      final from = slots.indexWhere((s) => s.id == slotId);
      final to = from + delta;
      if (from < 0 || to < 0 || to >= slots.length) return;
      final order = [...slots];
      final moved = order.removeAt(from);
      order.insert(to, moved);
      for (var i = 0; i < order.length; i++) {
        await (db.update(db.outfitSlots)
              ..where((t) => t.id.equals(order[i].id)))
            .write(OutfitSlotsCompanion(position: Value(i)));
      }
    });
  }

  /// Sets (or with null clears) the slot's main product.
  Future<void> setSlotProduct(String slotId, String? productId) async {
    await db.transaction(() async {
      await (db.delete(
        db.slotOptions,
      )..where((t) => t.slotId.equals(slotId))).go();
      if (productId != null) {
        await db
            .into(db.slotOptions)
            .insert(
              SlotOptionsCompanion.insert(
                id: _newId(),
                slotId: slotId,
                productId: productId,
                isPrimary: const Value(true),
              ),
            );
      }
    });
  }

  Future<void> _insertCover(String outfitId, String mediaId) => db
      .into(db.outfitImages)
      .insert(
        OutfitImagesCompanion.insert(
          id: _newId(),
          outfitId: outfitId,
          mediaId: mediaId,
        ),
      );
}
