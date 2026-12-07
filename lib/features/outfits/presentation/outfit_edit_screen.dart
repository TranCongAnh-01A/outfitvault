import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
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
  var _initial = const ['', '', ''];

  bool get _dirty =>
      _loaded &&
      !_saving &&
      (_title.text != _initial[0] ||
          _notes.text != _initial[1] ||
          _source.text != _initial[2]);

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    _source.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final ok = await guarded(context, () async {
      await ref
          .read(outfitRepositoryProvider)
          .update(
            widget.outfitId,
            title: _title.text,
            notes: _notes.text,
            sourceUrl: _source.text,
          );
      return true;
    });
    if (!mounted) return;
    if (ok == true) {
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
    final path = await ref.read(imageAdjusterProvider)(
      context,
      picked,
      outfitImageAspect,
    );
    if (path == null || !mounted) return;
    await guarded(
      context,
      () => ref
          .read(outfitRepositoryProvider)
          .replaceImage(widget.outfitId, path),
    );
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
                            child: MediaThumb(
                              mediaId: detail.coverMediaId,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _replaceImage,
                          icon: const Icon(Icons.photo_outlined),
                          label: const Text('Đổi ảnh'),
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
