import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/feedback.dart';

/// New outfit from one image; name is optional (UX-01: no typing required).
class OutfitCreateScreen extends ConsumerStatefulWidget {
  const OutfitCreateScreen({super.key});

  @override
  ConsumerState<OutfitCreateScreen> createState() => _OutfitCreateScreenState();
}

class _OutfitCreateScreenState extends ConsumerState<OutfitCreateScreen> {
  final _title = TextEditingController();
  String? _imagePath;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final path = await guarded(
      context,
      () => ref.read(photoPickerProvider).pickImage(),
    );
    if (path != null && mounted) setState(() => _imagePath = path);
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

  @override
  Widget build(BuildContext context) {
    final path = _imagePath;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thêm bộ đồ'),
        actions: [
          TextButton(
            onPressed: path == null || _saving ? null : _save,
            child: const Text('Lưu'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(Space.l),
        children: [
          AspectRatio(
            aspectRatio: 3 / 4,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: _saving ? null : _pick,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: path == null
                    ? DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Theme.of(context).colorScheme.outline,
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
                    : Image.file(File(path), fit: BoxFit.cover),
              ),
            ),
          ),
          const SizedBox(height: Space.l),
          TextField(
            controller: _title,
            enabled: !_saving,
            decoration: const InputDecoration(
              labelText: 'Tên (không bắt buộc)',
              helperText: 'Để trống thì app tự đặt tên theo ngày giờ.',
            ),
          ),
          const SizedBox(height: Space.xl),
          FilledButton(
            onPressed: path == null || _saving ? null : _save,
            child: Text(_saving ? 'Đang lưu...' : 'Lưu bộ đồ'),
          ),
        ],
      ),
    );
  }
}
