import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/image_adjust_screen.dart';
import '../../../core/platform/share_bridge.dart';
import '../../../core/utils/label_match.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/vnd_input_formatter.dart';
import '../../../core/utils/suggest_product_name.dart';
import '../../../core/utils/url_utils.dart';
import '../../../core/widgets/discard_guard.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/save_bar.dart';
import '../../outfits/data/outfit_repository.dart';
import '../../outfits/domain/slot_reuse.dart';
import '../../outfits/presentation/outfit_detail_screen.dart';
import '../application/quick_add_providers.dart';
import '../domain/url_extraction.dart';

/// Quick Add form (spec 4.6, 5.6). Opened from a share ([share] set) or by
/// hand (null: empty form, link pasted by the user). Nothing is written until
/// the user presses Save.
/// A product already saved with this link (UX2-19), or null.
final _sameLinkProvider = FutureProvider.autoDispose
    .family<({String id, String title})?, String>(
      (ref, url) => ref.watch(productRepositoryProvider).findByUrl(url),
    );

class QuickAddScreen extends ConsumerStatefulWidget {
  const QuickAddScreen({super.key, this.share});

  final SharePayload? share;

  @override
  ConsumerState<QuickAddScreen> createState() => _QuickAddScreenState();
}

class _QuickAddScreenState extends ConsumerState<QuickAddScreen> {
  final _url = TextEditingController();
  final _title = TextEditingController();
  final _price = TextEditingController();
  late final String _draftId;
  late final List<Uri> _found;

  late final ShareBridge _shareBridge;

  /// Toast shown in the sharing app when this form, opened by a share,
  /// closes after a save (PH-03).
  String? _leaveMessage;

  /// Words shared with the link, offered as the name (UX2-19).
  String? _sharedName;

  /// Price found in the shared words, offered with one tap (UX3-10).
  int? _sharedPrice;

  /// Chosen category; when none is chosen the position's category is used,
  /// so items saved here can be filtered like the others (UX3-10).
  String? _categoryId;
  String? _imagePath;
  String? _outfitId;
  String? _slotId;

  /// The user chose the position themselves; it is no longer re-guessed
  /// when the name or category changes (UX4-03).
  var _slotPickedByUser = false;

  /// A position to create on Save ("Vị trí mới…", UX4-03); [_slotId] is
  /// then [_newSlotValue].
  SlotChoice? _newSlot;
  static const _newSlotValue = '__new_slot__';
  var _slotFieldVersion = 0;
  String? _urlError;
  String? _priceError;
  String? _slotError;
  var _saving = false;
  var _initialUrl = '';

  /// Anything the user typed or picked beyond what the share brought (UX-02).
  bool get _dirty =>
      !_saving &&
      (_url.text.trim() != _initialUrl ||
          _title.text.trim().isNotEmpty ||
          _price.text.trim().isNotEmpty ||
          _imagePath != null ||
          _categoryId != null ||
          _slotId != null);

  @override
  void initState() {
    super.initState();
    _draftId = widget.share?.draftId ?? const Uuid().v4();
    _found = widget.share == null
        ? const []
        : extractHttpUrls(widget.share!.text);
    if (_found.isNotEmpty) _url.text = _found.first.toString();
    // PH-05: Chrome sends only the link as text and the page title as the
    // subject; the words beside the link still win when there are some.
    final share = widget.share;
    _sharedName = share == null
        ? null
        : sharedTextName(share.text) ??
              (share.subject == null ? null : sharedTextName(share.subject!));
    _shareBridge = ref.read(shareBridgeProvider);
    _sharedPrice = widget.share == null
        ? null
        : sharedTextPrice(widget.share!.text);
    _initialUrl = _url.text.trim();
    for (final c in [_title, _price]) {
      c.addListener(() {
        if (mounted) setState(() {});
      });
    }
    _title.addListener(_reguessSlot);
    _loadLastOutfit();
  }

  Future<void> _loadLastOutfit() async {
    final last = await ref.read(quickAddStoreProvider).lastOutfitId();
    if (last == null || !mounted) return;
    final outfits = await ref.read(outfitListProvider.future);
    if (mounted &&
        _outfitId == null &&
        outfits.any((o) => o.outfit.id == last)) {
      await _chooseOutfit(last, remembered: true);
    }
  }

  /// UX2-04: choosing an outfit preselects an empty position, so
  /// "Gắn vào bộ đồ" never silently means "not attached".
  /// UX4-03: only a position that fits the item (its category, or its name
  /// in the item's name); otherwise the user picks — jeans used to land in
  /// the only empty position, "Giày".
  /// A [remembered] outfit (last time's choice) is only kept when such a
  /// position exists; otherwise the form would block Save for a choice the
  /// user never made.
  Future<void> _chooseOutfit(String? id, {bool remembered = false}) async {
    setState(() {
      _outfitId = id;
      _slotId = null;
      _newSlot = null;
      _slotPickedByUser = false;
      _slotError = null;
    });
    if (id == null) return;
    final detail = await ref.read(outfitDetailProvider(id).future);
    if (!mounted || _outfitId != id || _slotId != null || detail == null) {
      return;
    }
    final fit = _fittingSlot(detail.slots);
    if (fit != null) {
      setState(() => _slotId = fit.slotId);
    } else if (remembered) {
      setState(() => _outfitId = null);
    }
  }

  /// The link field holds the link taken from a pasted message (UX4-05).
  var _splitFromPaste = false;

  /// UX4-05: pasting a whole share message ("Xem … với giá … https://…")
  /// keeps only its link in the field and offers the name and price from
  /// the words, like a share into the app does.
  void _onUrlChanged(String text) {
    final split = splitPastedShare(text);
    setState(() {
      if (split != null) {
        _url.text = split.link.toString();
        _sharedName = split.name ?? _sharedName;
        _sharedPrice = split.price ?? _sharedPrice;
        _splitFromPaste = true;
      } else if (text.trim().isEmpty) {
        _splitFromPaste = false;
      }
    });
    _reguessSlot();
  }

  /// Name the item will be saved under: what was typed, else the suggestion.
  String? get _effectiveName {
    final typed = _title.text.trim();
    if (typed.isNotEmpty) return typed;
    final link = parseHttpUrl(_url.text);
    return _sharedName ?? (link == null ? null : nameFromUrlSlug(link));
  }

  SlotView? _fittingSlot(List<SlotView> slots) {
    final categories = ref.read(categoriesProvider).valueOrNull ?? const [];
    final category = categories.where((c) => c.id == _categoryId);
    return suggestedEmptySlot(
      slots,
      categoryId: _categoryId,
      categoryName: category.isEmpty ? null : category.first.name,
      name: _effectiveName,
    );
  }

  /// UX4-03: a guessed position follows the name and category as they
  /// change, until the user picks one.
  void _reguessSlot() {
    if (!mounted || _slotPickedByUser || _outfitId == null) return;
    final detail = ref.read(outfitDetailProvider(_outfitId!)).valueOrNull;
    if (detail == null) return;
    final fit = _fittingSlot(detail.slots)?.slotId;
    if (fit != _slotId) {
      setState(() {
        _slotId = fit;
        _newSlot = null;
      });
    }
  }

  /// "Vị trí mới…": asks for the position, reusing an empty one with the
  /// same name (UX4-03).
  Future<void> _askNewSlot(List<SlotView> slots) async {
    final title = _outfitTitle(_outfitId) ?? '';
    final picked = await showDialog<SlotChoice>(
      context: context,
      builder: (_) => AddSlotDialog(
        existing: slots,
        prompt: 'Chạm vị trí mới cho món này trong “$title”:',
        confirmLabel: 'Dùng vị trí này',
        allowEmpty: false,
        suggestedCategoryId: _categoryId,
      ),
    );
    if (!mounted) return;
    setState(() {
      // The dropdown already shows "Vị trí mới…"; rebuild it either way.
      _slotFieldVersion++;
      if (picked == null || picked.label.trim().isEmpty) return;
      _slotPickedByUser = true;
      _slotError = null;
      final reuse = reusableEmptySlot(slots, picked.label.trim());
      if (reuse != null) {
        _slotId = reuse.slotId;
        _newSlot = null;
      } else {
        _slotId = _newSlotValue;
        _newSlot = picked;
      }
    });
  }

  @override
  void dispose() {
    _url.dispose();
    _title.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await guarded(
      context,
      () => ref.read(photoPickerProvider).pickImage(),
    );
    if (picked == null || !mounted) return;
    await _adjust(picked);
  }

  /// The picked original, to adjust again with "Chỉnh lại" (UX3-13).
  String? _source;

  Future<void> _adjust(String source) async {
    final path = await ref.read(imageAdjusterProvider)(
      context,
      source,
      productImageAspect,
    );
    if (path != null && mounted) {
      setState(() {
        _imagePath = path;
        _source = source;
      });
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    final urlText = _url.text.trim();
    final typedPrice = parseVnd(_price.text);
    setState(() {
      _urlError = urlText.isNotEmpty && !isValidHttpUrl(urlText)
          ? 'Link phải bắt đầu bằng http:// hoặc https://'
          : null;
      _priceError = typedPrice == -1 ? priceErrorText : null;
      _slotError = _needsSlot ? 'Chọn vị trí để gắn món vào bộ đồ' : null;
    });
    if (_urlError != null || _priceError != null || _slotError != null) {
      return;
    }
    if (_imagePath == null && urlText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hãy dán link mua hoặc chọn ảnh.')),
      );
      return;
    }
    // UX4-02: what the share already told us is used when the field is
    // left empty — saving right away gave "s.shopee.vn – 07/12", no price.
    final price = typedPrice ?? _sharedPrice;
    final title = _effectiveName ?? '';
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final service = ref.read(quickAddServiceProvider);
    final attachedTo = _slotId == null ? null : _outfitTitle(_outfitId);
    final outfitId = _outfitId;
    final newSlot = _slotId == _newSlotValue ? _newSlot : null;
    final result = await guarded(context, () async {
      var slotId = _slotId;
      if (newSlot != null && outfitId != null) {
        slotId = await ref
            .read(outfitRepositoryProvider)
            .addSlot(
              outfitId,
              label: newSlot.label,
              categoryId: newSlot.categoryId,
            );
      }
      return service.save(
        draftId: _draftId,
        url: urlText,
        title: title,
        imagePath: _imagePath,
        referencePriceVnd: price,
        categoryId: _categoryId ?? newSlot?.categoryId ?? _slotCategory(),
        outfitId: _outfitId,
        slotId: slotId,
      );
    });
    if (!mounted) return;
    if (result == null) {
      setState(() => _saving = false);
      return;
    }
    if (result.alreadySaved) {
      unawaited(router.pushReplacement<void>('/products/${result.productId}'));
      messenger.showSnackBar(
        const SnackBar(content: Text('Món này đã được lưu trước đó.')),
      );
    } else if (widget.share != null) {
      // PH-03: opened by a share, so go back to the app that shared; the
      // toast is what the user sees there (a SnackBar would wait for them
      // to come back).
      _leaveMessage = attachedTo == null
          ? 'Đã lưu vào OutfitVault.'
          : 'Đã lưu vào OutfitVault, gắn vào “$attachedTo”.';
      router.pop();
    } else {
      router.pop();
      final productId = result.productId;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            attachedTo == null
                ? 'Đã lưu vào thư viện, chưa gắn vào bộ đồ nào.'
                : 'Đã lưu và gắn vào “$attachedTo”.',
          ),
          // With an action the SnackBar would stay until dismissed.
          persist: false,
          action: SnackBarAction(
            label: 'Xem',
            onPressed: () => router.push<void>(
              attachedTo == null
                  ? '/products/$productId'
                  : '/outfits/$outfitId',
            ),
          ),
        ),
      );
    }
  }

  /// An outfit with positions is chosen but none of them is (UX2-04).
  bool get _needsSlot {
    if (_outfitId == null || _slotId != null) return false;
    final detail = ref.read(outfitDetailProvider(_outfitId!)).valueOrNull;
    return detail != null && detail.slots.isNotEmpty;
  }

  /// Category of the chosen position: its own, else the category named like
  /// it (a typed "Mũ" position -> "Mũ", "Đầm" -> "Váy/Đầm"; UX4-04).
  String? _slotCategory() {
    if (_outfitId == null || _slotId == null) return null;
    final detail = ref.read(outfitDetailProvider(_outfitId!)).valueOrNull;
    for (final s in detail?.slots ?? const <SlotView>[]) {
      if (s.slotId != _slotId) continue;
      if (s.categoryId != null) return s.categoryId;
      final categories = ref.read(categoriesProvider).valueOrNull ?? const [];
      return categories
          .where((c) => sameLabel(c.name, s.label))
          .firstOrNull
          ?.id;
    }
    return null;
  }

  static const _noOutfitLabel = 'Không gắn, lưu riêng vào thư viện';

  static String _slotPlaceholder(bool noSlots) =>
      noSlots ? 'Chưa có vị trí (chỉ lưu vào thư viện)' : 'Chọn vị trí…';

  static const _newSlotLabel = 'Vị trí mới…';

  static String _slotLabel(SlotView s) =>
      s.hasProduct ? '${s.label} (sẽ thay món hiện có)' : s.label;

  /// The chosen value inside a dropdown: wraps to two lines instead of being
  /// cut at large text sizes (UX2-21).
  static Widget _selected(String text) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis),
  );

  String? _outfitTitle(String? id) {
    final all = ref.read(outfitListProvider).valueOrNull ?? const [];
    for (final o in all) {
      if (o.outfit.id == id) return o.outfit.title;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return DiscardGuard(
      dirty: _dirty,
      child: PopScope<Object?>(
        // PH-03: a form opened by a share hands the user back to the app
        // that shared once it closes (saved or left), instead of leaving
        // them in OutfitVault. Opened from the app itself, nothing changes.
        onPopInvokedWithResult: (didPop, _) {
          if (didPop && widget.share != null) {
            unawaited(_shareBridge.returnToSource(message: _leaveMessage));
          }
        },
        child: _buildScaffold(context),
      ),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    final outfits = ref.watch(outfitListProvider).valueOrNull ?? const [];
    final categories = ref.watch(categoriesProvider).valueOrNull ?? const [];
    final recent = outfits.take(10).toList();
    // Keep the chosen outfit selectable even when it is not among the newest.
    if (_outfitId != null && !recent.any((o) => o.outfit.id == _outfitId)) {
      final chosen = outfits.where((o) => o.outfit.id == _outfitId);
      if (chosen.isNotEmpty) recent.insert(0, chosen.first);
    }
    final detail = _outfitId == null
        ? null
        : ref.watch(outfitDetailProvider(_outfitId!)).valueOrNull;
    final slots = detail?.slots ?? const [];
    final linkUri = parseHttpUrl(_url.text);
    final hint = suggestProductName(
      url: linkUri?.toString(),
      now: DateTime.now(),
    );
    final slugName =
        _sharedName ?? (linkUri == null ? null : nameFromUrlSlug(linkUri));
    final sameLink = linkUri == null
        ? null
        : ref.watch(_sameLinkProvider(linkUri.toString())).valueOrNull;
    return Scaffold(
      appBar: AppBar(title: const Text('Thêm nhanh')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(Space.l),
              children: [
                if (widget.share != null && _found.isEmpty) ...[
                  // UX2-19: say why the link field is empty.
                  Text(
                    'Không thấy link trong nội dung được chia sẻ. Bạn có '
                    'thể dán link mua hoặc chọn ảnh.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: Space.m),
                ],
                if (_found.length > 1) ...[
                  const Text(
                    'Tìm thấy nhiều link, chọn một. Các link còn lại sẽ không được '
                    'lưu.',
                  ),
                  const SizedBox(height: Space.s),
                  RadioGroup<String>(
                    groupValue: _url.text.trim(),
                    onChanged: (v) {
                      if (v != null) setState(() => _url.text = v);
                    },
                    child: Column(
                      children: [
                        for (final u in _found)
                          RadioListTile<String>(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            value: u.toString(),
                            title: Text(
                              hostLabel(u),
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            subtitle: Text(
                              u.toString(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Space.m),
                ],
                TextField(
                  controller: _url,
                  keyboardType: TextInputType.url,
                  enabled: !_saving,
                  onChanged: _onUrlChanged,
                  decoration: InputDecoration(
                    labelText: 'Link mua',
                    hintText: 'Dán link sản phẩm',
                    errorText: _urlError,
                    helperText: linkUri == null
                        ? null
                        : _splitFromPaste
                        ? 'Đã lấy link từ đoạn chữ vừa dán · '
                              '${hostLabel(linkUri)}'
                        : 'Từ ${hostLabel(linkUri)}',
                    helperMaxLines: 2,
                  ),
                ),
                if (sameLink != null && !_saving)
                  Padding(
                    padding: const EdgeInsets.only(top: Space.s),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 18,
                          color: Theme.of(context).colorScheme.tertiary,
                        ),
                        const SizedBox(width: Space.s),
                        Expanded(
                          child: Text(
                            'Link này đã có ở món “${sameLink.title}”.',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              context.push('/products/${sameLink.id}'),
                          child: const Text('Xem'),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: Space.m),
                TextField(
                  controller: _title,
                  enabled: !_saving,
                  decoration: InputDecoration(
                    labelText: 'Tên (không bắt buộc)',
                    // UX4-02: the suggestion is what an empty field saves.
                    helperText: _title.text.trim().isNotEmpty
                        ? null
                        : 'Để trống thì app đặt: ${slugName ?? hint}',
                    helperMaxLines: 2,
                  ),
                ),
                if (slugName != null &&
                    _title.text.trim().isEmpty &&
                    !_saving) ...[
                  const SizedBox(height: Space.s),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _SuggestionButton(
                      icon: Icons.auto_fix_high,
                      text: 'Dùng tên: $slugName',
                      onPressed: () => _title.text = slugName,
                    ),
                  ),
                ],
                const SizedBox(height: Space.m),
                TextField(
                  controller: _price,
                  enabled: !_saving,
                  keyboardType: TextInputType.number,
                  inputFormatters: const [VndInputFormatter()],
                  decoration: InputDecoration(
                    // Same words as the product form (UX3-18).
                    labelText: 'Giá tham khảo (đ)',
                    helperText:
                        _sharedPrice != null && _price.text.trim().isEmpty
                        ? 'Để trống thì dùng giá trong tin chia sẻ: '
                              '${formatVnd(_sharedPrice)}'
                        : 'Không bắt buộc',
                    helperMaxLines: 2,
                    errorText: _priceError,
                    errorMaxLines: 2,
                  ),
                ),
                if (_sharedPrice != null &&
                    _price.text.trim().isEmpty &&
                    !_saving) ...[
                  const SizedBox(height: Space.s),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _SuggestionButton(
                      icon: Icons.sell_outlined,
                      text: 'Dùng giá: ${formatVnd(_sharedPrice)}',
                      onPressed: () =>
                          _price.text = groupVndDigits('$_sharedPrice'),
                    ),
                  ),
                ],
                const SizedBox(height: Space.m),
                DropdownButtonFormField<String?>(
                  key: ValueKey('category-$_categoryId'),
                  initialValue: _categoryId,
                  isExpanded: true,
                  itemHeight: null,
                  isDense: false,
                  decoration: const InputDecoration(
                    labelText: 'Danh mục (không bắt buộc)',
                    helperText: 'Để trống thì lấy theo vị trí được gắn.',
                    helperMaxLines: 2,
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('Chưa chọn'),
                    ),
                    for (final c in categories)
                      DropdownMenuItem(value: c.id, child: Text(c.name)),
                  ],
                  onChanged: _saving
                      ? null
                      : (v) {
                          setState(() => _categoryId = v);
                          _reguessSlot();
                        },
                ),
                const SizedBox(height: Space.m),
                Wrap(
                  spacing: Space.m,
                  runSpacing: Space.s,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _saving ? null : _pickImage,
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: Text(_imagePath == null ? 'Thêm ảnh' : 'Đổi ảnh'),
                    ),
                    if (_imagePath != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(_imagePath!),
                          width: 48,
                          height: 48,
                          fit: BoxFit.contain,
                        ),
                      ),
                      if (_source != null)
                        TextButton.icon(
                          onPressed: _saving ? null : () => _adjust(_source!),
                          icon: const Icon(Icons.crop),
                          label: const Text('Chỉnh lại'),
                        ),
                    ],
                  ],
                ),
                const SizedBox(height: Space.l),
                DropdownButtonFormField<String?>(
                  key: ValueKey('outfit-$_outfitId'),
                  initialValue: _outfitId,
                  isExpanded: true,
                  // Taller items at large text sizes (UX2-21). A dense
                  // button is one line high: at 160% the chosen text lost
                  // its last word and the bottom of its letters.
                  itemHeight: null,
                  isDense: false,
                  selectedItemBuilder: (_) => [
                    _selected(_noOutfitLabel),
                    for (final o in recent) _selected(o.outfit.title),
                  ],
                  decoration: const InputDecoration(labelText: 'Gắn vào bộ đồ'),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text(_noOutfitLabel),
                    ),
                    for (final o in recent)
                      DropdownMenuItem(
                        value: o.outfit.id,
                        child: Text(
                          o.outfit.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: _saving ? null : _chooseOutfit,
                ),
                if (_outfitId != null) ...[
                  const SizedBox(height: Space.m),
                  DropdownButtonFormField<String?>(
                    key: ValueKey(
                      'slot-$_outfitId-$_slotId-${_newSlot?.label}-$_slotFieldVersion',
                    ),
                    initialValue:
                        _slotId == _newSlotValue ||
                            slots.any((s) => s.slotId == _slotId)
                        ? _slotId
                        : null,
                    isExpanded: true,
                    // Taller items at large text sizes (UX2-21).
                    itemHeight: null,
                    isDense: false,
                    selectedItemBuilder: (_) => [
                      _selected(_slotPlaceholder(slots.isEmpty)),
                      for (final s in slots) _selected(_slotLabel(s)),
                      _selected(
                        _newSlot == null
                            ? _newSlotLabel
                            : 'Vị trí mới: ${_newSlot!.label.trim()}',
                      ),
                    ],
                    decoration: InputDecoration(
                      labelText: 'Vị trí trong bộ đồ',
                      errorText: _slotError,
                      helperText: slots.isEmpty && _newSlot == null
                          ? 'Bộ đồ chưa có vị trí: món sẽ chỉ lưu vào thư '
                                'viện. Chọn "$_newSlotLabel" để thêm.'
                          : null,
                      helperMaxLines: 3,
                      errorMaxLines: 2,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text(_slotPlaceholder(slots.isEmpty)),
                      ),
                      for (final s in slots)
                        DropdownMenuItem(
                          value: s.slotId,
                          child: Text(
                            _slotLabel(s),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      // UX4-03: a fitting position may not exist yet.
                      const DropdownMenuItem(
                        value: _newSlotValue,
                        child: Text(_newSlotLabel),
                      ),
                    ],
                    onChanged: _saving
                        ? null
                        : (v) {
                            if (v == _newSlotValue) {
                              _askNewSlot(slots);
                              return;
                            }
                            setState(() {
                              _slotId = v;
                              _newSlot = null;
                              _slotPickedByUser = true;
                              _slotError = null;
                            });
                          },
                  ),
                ],
              ],
            ),
          ),
          SaveBar(saving: _saving, onPressed: _save),
        ],
      ),
    );
  }
}

/// One-tap suggestion under a field ("Dùng tên: …", "Dùng giá: …").
/// PH-01: an ActionChip kept a single line's height, so a name that just
/// wrapped lost its second line with no "…". A button grows with its text:
/// up to two lines, then "…".
class _SuggestionButton extends StatelessWidget {
  const _SuggestionButton({
    required this.icon,
    required this.text,
    required this.onPressed,
  });

  final IconData icon;
  final String text;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    style: OutlinedButton.styleFrom(
      alignment: AlignmentDirectional.centerStart,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    onPressed: onPressed,
    icon: Icon(icon, size: 18),
    label: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis),
  );
}
