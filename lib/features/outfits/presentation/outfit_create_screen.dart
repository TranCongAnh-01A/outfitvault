import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/image_adjust_screen.dart';
import '../../../core/widgets/discard_guard.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/save_bar.dart';

/// New outfit from one image; name is optional (UX-01: no typing required).
class OutfitCreateScreen extends ConsumerStatefulWidget {
  const OutfitCreateScreen({super.key});

  @override
  ConsumerState<OutfitCreateScreen> createState() => _OutfitCreateScreenState();
}

class _OutfitCreateScreenState extends ConsumerState<OutfitCreateScreen> {
  final _title = TextEditingController();
  String? _imagePath;

  /// The picked original, to adjust again with "Chỉnh lại" (UX3-13).
  String? _source;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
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
      outfitImageAspect,
    );
    if (path != null && mounted) {
      setState(() {
        _imagePath = path;
        _source = source;
      });
    }
  }

  Future<void> _save() async {
    final path = _imagePath;
    if (path == null || _saving) return;
    setState(() => _saving = true);
    final id = await guarded(
      context,
      () => ref
          .read(outfitRepositoryProvider)
          .create(title: _title.text, imagePath: path),
    );
    if (!mounted) return;
    if (id == null) {
      setState(() => _saving = false);
    } else {
      context.pushReplacement('/outfits/$id');
    }
  }

  bool get _dirty =>
      !_saving && (_imagePath != null || _title.text.trim().isNotEmpty);

  @override
  Widget build(BuildContext context) {
    final path = _imagePath;
    return DiscardGuard(
      dirty: _dirty,
      child: Scaffold(
        appBar: AppBar(title: const Text('Thêm bộ đồ')),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(Space.l),
                children: [
                  AspectRatio(
                    aspectRatio: outfitImageAspect,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: _saving ? null : _pick,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: path == null
                            ? DecoratedBox(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.outline,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.add_photo_alternate_outlined,
                                        size: 48,
                                      ),
                                      SizedBox(height: Space.s),
                                      Text('Chọn ảnh bộ đồ'),
                                    ],
                                  ),
                                ),
                              )
                            // Same as the edit form: the whole picture as it
                            // will be stored, never cropped (UX3-03).
                            : Image.file(File(path), fit: BoxFit.contain),
                      ),
                    ),
                  ),
                  if (path != null)
                    ImageActions(
                      onChange: _saving ? null : _pick,
                      onAdjust: _saving || _source == null
                          ? null
                          : () => _adjust(_source!),
                    ),
                  const SizedBox(height: Space.l),
                  TextField(
                    controller: _title,
                    enabled: !_saving,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Tên (không bắt buộc)',
                      helperText: 'Để trống thì app tự đặt tên theo ngày giờ.',
                    ),
                  ),
                ],
              ),
            ),
            SaveBar(
              label: 'Lưu bộ đồ',
              saving: _saving,
              hint: path == null ? 'Chọn một ảnh để lưu bộ đồ.' : null,
              onPressed: path == null ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
