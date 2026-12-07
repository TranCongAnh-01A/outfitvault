import '../../products/data/product_repository.dart';
import 'quick_add_draft_store.dart';

class QuickAddResult {
  const QuickAddResult({required this.productId, required this.alreadySaved});

  final String productId;

  /// True when this `draftId` had already been saved: nothing new was created
  /// and [productId] is the earlier Product (spec 4.6 step 4).
  final bool alreadySaved;
}

/// Saves a Quick Add form. `draftId` is the idempotency key: the same share
/// event never creates two Products, however often Save runs (double tap,
/// Recents, re-delivered Intent). A new share of the same URL has a new
/// `draftId` and may create a variant (T45).
class QuickAddService {
  QuickAddService({required this.products, required this.store});

  final ProductRepository products;
  final QuickAddDraftStore store;

  final _inFlight = <String, Future<QuickAddResult>>{};

  Future<QuickAddResult> save({
    required String draftId,
    String? url,
    String? title,
    String? imagePath,
    int? referencePriceVnd,
    String? categoryId,
    String? outfitId,
    String? slotId,
  }) {
    // A second call for the same draft while one runs joins the first.
    return _inFlight[draftId] ??=
        _save(
          draftId: draftId,
          url: url,
          title: title,
          imagePath: imagePath,
          referencePriceVnd: referencePriceVnd,
          categoryId: categoryId,
          outfitId: outfitId,
          slotId: slotId,
        ).whenComplete(() {
          // Block body: returning the removed future would make it wait on itself.
          _inFlight.remove(draftId);
        });
  }

  Future<QuickAddResult> _save({
    required String draftId,
    String? url,
    String? title,
    String? imagePath,
    int? referencePriceVnd,
    String? categoryId,
    String? outfitId,
    String? slotId,
  }) async {
    final known = await store.productFor(draftId);
    // The recorded product may be gone (deleted, or another dataset after a
    // restore): then this draft is saved again.
    if (known != null && await products.exists(known)) {
      return QuickAddResult(productId: known, alreadySaved: true);
    }
    final id = await products.create(
      title: title,
      imagePath: imagePath,
      url: url,
      referencePriceVnd: referencePriceVnd,
      categoryId: categoryId,
      attachToSlotId: slotId,
    );
    await store.record(draftId, id);
    if (outfitId != null) await store.setLastOutfitId(outfitId);
    return QuickAddResult(productId: id, alreadySaved: false);
  }
}
