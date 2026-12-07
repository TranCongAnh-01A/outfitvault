import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/image_adjust_screen.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/search_key.dart';
import '../../../core/utils/vnd_input_formatter.dart';
import '../../../core/utils/url_utils.dart';
import '../../../core/widgets/discard_guard.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/media_image.dart';
import '../../../core/widgets/save_bar.dart';
import '../../quick_add/domain/url_extraction.dart';

/// Create (productId == null) or edit a product. Pops the product id.
class ProductFormScreen extends ConsumerStatefulWidget {
  const ProductFormScreen({super.key, this.productId, this.suggestionLabel});

  final String? productId;
  final String? suggestionLabel;

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  final _title = TextEditingController();
  final _url = TextEditingController();
  final _price = TextEditingController();
  final _purchase = TextEditingController();
  final _notes = TextEditingController();
  String? _categoryId;
  var _categoryPrefilled = false;
  String? _imagePath;

  /// The picked original, to adjust again with "Chỉnh lại" (UX3-13).
  String? _source;
  bool _loaded = false;
  bool _saving = false;
  String? _urlError;
  String? _priceError;
  String? _paidError;
  var _initial = const <String?>['', '', '', '', '', null];

  bool get _isEdit => widget.productId != null;

  List<String?> get _values => [
    _title.text,
    _url.text,
    _price.text,
    _purchase.text,
    _notes.text,
    _categoryId,
  ];

  bool get _dirty {
    if (_saving || (_isEdit && !_loaded)) return false;
    if (_imagePath != null) return true;
    final now = _values;
    for (var i = 0; i < now.length; i++) {
      if (now[i] != _initial[i]) return true;
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    for (final c in [_title, _url, _price, _purchase, _notes]) {
      c.addListener(_onEdit);
    }
  }

  var _filling = false;

  /// The link field holds the link taken from a pasted message (UX4-05).
  var _splitFromPaste = false;

  /// UX4-05: a whole share message pasted as the link keeps only the link;
  /// its name and price fill the empty fields.
  void _onUrlChanged(String text) {
    final split = splitPastedShare(text);
    if (split == null) {
      if (text.trim().isEmpty && _splitFromPaste) {
        setState(() => _splitFromPaste = false);
      }
      return;
    }
    _url.text = split.link.toString();
    if (_title.text.trim().isEmpty && split.name != null) {
      _title.text = split.name!;
    }
    if (_price.text.trim().isEmpty && split.price != null) {
      _price.text = groupVndDigits('${split.price}');
    }
    setState(() => _splitFromPaste = true);
  }

  void _onEdit() {
    // Filling the fields from the stored product happens during build.
    if (mounted && !_filling) setState(() {});
  }

  @override
  void dispose() {
    _title.dispose();
    _url.dispose();
    _price.dispose();
    _purchase.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final picked = await guarded(
      context,
      () => ref.read(photoPickerProvider).pickImage(),
    );
    if (picked == null || !mounted) return;
    await _adjust(picked);
  }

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

  bool get _missingImageAndLink =>
      !_isEdit && _imagePath == null && _url.text.trim().isEmpty;

  Future<void> _save() async {
    final urlText = _url.text.trim();
    final price = parseVnd(_price.text);
    final paid = parseVnd(_purchase.text);
    setState(() {
      _urlError = urlText.isNotEmpty && !isValidHttpUrl(urlText)
          ? 'Link phải bắt đầu bằng http:// hoặc https://'
          : null;
      _priceError = price == -1 ? priceErrorText : null;
      _paidError = paid == -1 ? priceErrorText : null;
    });
    if (_urlError != null || _priceError != null || _paidError != null) return;
    if (!_isEdit && _imagePath == null && urlText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hãy chọn ảnh hoặc dán link mua.')),
      );
      return;
    }
    setState(() => _saving = true);
    final repo = ref.read(productRepositoryProvider);
    final id = await guarded(context, () async {
      final String id;
      if (_isEdit) {
        id = widget.productId!;
        await repo.update(
          id,
          title: _title.text,
          url: urlText,
          referencePriceVnd: price,
          purchasePriceVnd: paid,
          categoryId: _categoryId,
          notes: _notes.text,
        );
        if (_imagePath != null) await repo.setImage(id, _imagePath!);
      } else {
        id = await repo.create(
          title: _title.text,
          imagePath: _imagePath,
          url: urlText,
          referencePriceVnd: price,
          purchasePriceVnd: paid,
          categoryId: _categoryId,
          notes: _notes.text,
          suggestionLabel: widget.suggestionLabel,
        );
      }
      return id;
    });
    if (!mounted) return;
    if (id == null) {
      setState(() => _saving = false);
    } else {
      context.pop(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider).valueOrNull ?? const [];
    final existing = _isEdit
        ? ref.watch(productDetailProvider(widget.productId!)).valueOrNull
        : null;
    if (existing != null && !_loaded) {
      _loaded = true;
      _filling = true;
      final p = existing.product;
      _title.text = p.title;
      _url.text = existing.url ?? '';
      _price.text = groupVndDigits(p.referencePriceVnd?.toString() ?? '');
      _purchase.text = groupVndDigits(p.purchasePriceVnd?.toString() ?? '');
      _notes.text = p.notes ?? '';
      _categoryId = p.categoryId;
      _initial = _values;
      _filling = false;
    }
    // UX4-04: a new item made for a position ("Giày") starts in the
    // category named like it, so it shows under that filter and is offered
    // first next time. It counts as the starting value: Back asks nothing.
    final label = widget.suggestionLabel;
    if (!_isEdit && !_categoryPrefilled && label != null) {
      if (categories.isNotEmpty) {
        _categoryPrefilled = true;
        final match = categories.where(
          (c) => normalizeSearchKey(c.name) == normalizeSearchKey(label),
        );
        if (match.isNotEmpty && _categoryId == null) {
          _categoryId = match.first.id;
          _initial = [..._initial.take(5), _categoryId];
        }
      }
    }
    final Widget image;
    if (_imagePath != null) {
      image = Image.file(File(_imagePath!), fit: BoxFit.contain);
    } else if (existing?.mediaId != null) {
      image = MediaThumb(mediaId: existing!.mediaId, fit: BoxFit.contain);
    } else {
      image = const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_photo_alternate_outlined, size: 40),
            SizedBox(height: Space.s),
            Text('Chọn ảnh'),
          ],
        ),
      );
    }
    return DiscardGuard(
      dirty: _dirty,
      child: Scaffold(
        appBar: AppBar(title: Text(_isEdit ? 'Sửa món đồ' : 'Thêm món đồ')),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(Space.l),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    // Square, like the frame the picture is adjusted in
                    // (UX3-13).
                    child: SizedBox(
                      width: 160,
                      height: 160,
                      child: InkWell(
                        onTap: _saving ? null : _pick,
                        borderRadius: BorderRadius.circular(16),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Theme.of(context).colorScheme.outline,
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: image,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_imagePath != null || existing?.mediaId != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: ImageActions(
                        onChange: _saving ? null : _pick,
                        onAdjust: _saving || _source == null
                            ? null
                            : () => _adjust(_source!),
                      ),
                    ),
                  const SizedBox(height: Space.l),
                  TextField(
                    controller: _url,
                    keyboardType: TextInputType.url,
                    onChanged: _onUrlChanged,
                    decoration: InputDecoration(
                      labelText: 'Link mua',
                      hintText: 'Dán link sản phẩm',
                      errorText: _urlError,
                      helperText: _splitFromPaste
                          ? 'Đã lấy link, tên và giá từ đoạn chữ vừa dán.'
                          : null,
                      helperMaxLines: 2,
                    ),
                  ),
                  const SizedBox(height: Space.m),
                  TextField(
                    controller: _title,
                    decoration: InputDecoration(
                      labelText: 'Tên (không bắt buộc)',
                      helperText: _isEdit
                          ? null
                          : 'Để trống thì app tự đặt tên gợi ý.',
                    ),
                  ),
                  const SizedBox(height: Space.m),
                  TextField(
                    controller: _price,
                    keyboardType: TextInputType.number,
                    inputFormatters: const [VndInputFormatter()],
                    decoration: InputDecoration(
                      labelText: 'Giá tham khảo (đ)',
                      errorText: _priceError,
                      errorMaxLines: 2,
                    ),
                  ),
                  const SizedBox(height: Space.m),
                  DropdownButtonFormField<String?>(
                    // Rebuilt once the category is prefilled (UX4-04).
                    key: ValueKey('category-$_categoryPrefilled'),
                    initialValue: categories.any((c) => c.id == _categoryId)
                        ? _categoryId
                        : null,
                    decoration: const InputDecoration(labelText: 'Danh mục'),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('Chưa chọn'),
                      ),
                      for (final c in categories)
                        DropdownMenuItem(value: c.id, child: Text(c.name)),
                    ],
                    onChanged: (v) => setState(() => _categoryId = v),
                  ),
                  const SizedBox(height: Space.m),
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    initiallyExpanded: _purchase.text.isNotEmpty,
                    title: const Text('Thông tin bổ sung'),
                    children: [
                      TextField(
                        controller: _purchase,
                        keyboardType: TextInputType.number,
                        inputFormatters: const [VndInputFormatter()],
                        decoration: InputDecoration(
                          labelText: 'Giá đã mua (đ)',
                          helperText:
                              'Số tiền bạn đã trả. Không thay giá tham khảo; tổng dự kiến vẫn dùng giá tham khảo.',
                          helperMaxLines: 3,
                          errorMaxLines: 2,
                          errorText: _paidError,
                        ),
                      ),
                      const SizedBox(height: Space.m),
                    ],
                  ),
                  TextField(
                    controller: _notes,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Ghi chú'),
                  ),
                ],
              ),
            ),
            SaveBar(
              saving: _saving,
              // UX2-18: say up front what a new item needs, instead of a
              // message that covers the Save button.
              hint: _missingImageAndLink
                  ? 'Chọn ảnh hoặc dán link mua để lưu món đồ.'
                  : null,
              onPressed: _missingImageAndLink ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
