import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/media_image.dart';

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
    final path = await guarded(
      context,
      () => ref.read(photoPickerProvider).pickImage(),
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
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sửa bộ đồ'),
        actions: [
          TextButton(
            onPressed: _saving || detail == null ? null : _save,
            child: const Text('Lưu'),
          ),
        ],
      ),
      body: detail == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(Space.l),
              children: [
                SizedBox(
                  height: 200,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: MediaThumb(mediaId: detail.coverMediaId),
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
                  decoration: const InputDecoration(labelText: 'Tên'),
                ),
                const SizedBox(height: Space.m),
                TextField(
                  controller: _notes,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Ghi chú'),
                ),
                const SizedBox(height: Space.m),
                TextField(
                  controller: _source,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Nguồn cảm hứng (link)',
                  ),
                ),
              ],
            ),
    );
  }
}
