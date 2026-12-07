import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/image_framing.dart';
import '../../../core/widgets/image_adjust_screen.dart';
import '../../../core/widgets/discard_guard.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/media_image.dart';
import '../../../core/widgets/save_bar.dart';

class OutfitEditScreen extends ConsumerStatefulWidget {
  const OutfitEditScreen({super.key, required this.outfitId});

  final String outfitId;

  @override
  ConsumerState<OutfitEditScreen> createState() => _OutfitEditScreenState();
}

class _OutfitEditScreenState extends ConsumerState<OutfitEditScreen> {
  final _title = TextEditingController();
  final _notes = TextEditingController();
  final _source = TextEditingController();
  bool _loaded = false;
  bool _saving = false;
  bool _saved = false;
  var _initial = const ['', '', ''];

  /// New cover picked with "Đổi ảnh" but not saved yet (UX3-01): it is only
  /// imported when the user taps Lưu; leaving the screen drops it.
  String? _draftImage;

  /// The picked original of [_draftImage], for "Chỉnh lại" (UX3-13).
  String? _draftSource;

  bool get _dirty =>
      _loaded &&
      !_saving &&
      (_draftImage != null ||
          _title.text != _initial[0] ||
          _notes.text != _initial[1] ||
          _source.text != _initial[2]);

  bool get _textChanged =>
      _title.text != _initial[0] ||
      _notes.text != _initial[1] ||
      _source.text != _initial[2];

  /// UX4-11: when only the picture changed, say so — "những gì bạn vừa
  /// nhập" was odd after just picking a photo.
  String? get _discardTitle =>
      _draftImage != null && !_textChanged ? 'Bỏ ảnh mới?' : null;
  String? get _discardMessage => _draftImage == null
      ? null
      : _textChanged
      ? 'Ảnh mới và những gì bạn vừa sửa sẽ không được lưu.'
      : 'Ảnh mới chưa được lưu. Bộ đồ sẽ giữ ảnh cũ.';

  @override
  void dispose() {
    if (!_saved) discardFramedTemp(_draftImage);
    _title.dispose();
    _notes.dispose();
    _source.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final draft = _draftImage;
    final ok = await guarded(context, () async {
      final repo = ref.read(outfitRepositoryProvider);
      // Text first: it may be rejected (bad link) before any image is stored.
      await repo.update(
        widget.outfitId,
        title: _title.text,
        notes: _notes.text,
        sourceUrl: _source.text,
      );
      if (draft != null) {
        await repo.replaceImage(widget.outfitId, draft);
        // Imported into the media folder; the temp copy is no longer needed.
        discardFramedTemp(draft);
        _draftImage = null;
      }
      return true;
    });
    if (!mounted) return;
    if (ok == true) {
      _saved = true;
      context.pop();
    } else {
      setState(() => _saving = false);
    }
  }

  Future<void> _replaceImage() async {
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
      outfitImageAspect,
    );
    if (path == null || !mounted) {
      if (path != null) discardFramedTemp(path);
      return;
    }
    final previous = _draftImage;
    setState(() {
      _draftImage = path;
      _draftSource = source;
    });
    if (previous != path) discardFramedTemp(previous);
  }

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(outfitDetailProvider(widget.outfitId)).valueOrNull;
    if (detail != null && !_loaded) {
      _loaded = true;
      _title.text = detail.outfit.title;
      _notes.text = detail.outfit.notes ?? '';
      _source.text = detail.outfit.sourceUrl ?? '';
      _initial = [_title.text, _notes.text, _source.text];
    }
    return DiscardGuard(
      dirty: _dirty,
      title: _discardTitle,
      message: _discardMessage,
      child: Scaffold(
        appBar: AppBar(title: const Text('Sửa bộ đồ')),
        body: detail == null
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(Space.l),
                      children: [
                        SizedBox(
                          height: 200,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: _draftImage != null
                                ? Image.file(
                                    File(_draftImage!),
                                    fit: BoxFit.contain,
                                  )
                                : MediaThumb(
                                    mediaId: detail.coverMediaId,
                                    fit: BoxFit.contain,
                                  ),
                          ),
                        ),
                        Center(
                          child: ImageActions(
                            onChange: _saving ? null : _replaceImage,
                            onAdjust: _saving || _draftSource == null
                                ? null
                                : () => _adjust(_draftSource!),
                          ),
                        ),
                        if (_draftImage != null)
                          Text(
                            'Ảnh mới sẽ được dùng khi bạn bấm Lưu.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        const SizedBox(height: Space.m),
                        TextField(
                          controller: _title,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(labelText: 'Tên'),
                        ),
                        const SizedBox(height: Space.m),
                        TextField(
                          controller: _notes,
                          maxLines: 3,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Ghi chú',
                          ),
                        ),
                        const SizedBox(height: Space.m),
                        TextField(
                          controller: _source,
                          keyboardType: TextInputType.url,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Nguồn cảm hứng (link)',
                          ),
                        ),
                      ],
                    ),
                  ),
                  SaveBar(saving: _saving, onPressed: _save),
                ],
              ),
      ),
    );
  }
}
