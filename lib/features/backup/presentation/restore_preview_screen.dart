import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_host.dart' show AppHostState;
import '../../../app/theme/app_colors.dart';
import '../application/backup_providers.dart';
import '../data/restore_service.dart';
import '../domain/restore_failure.dart';
import 'backup_screen.dart' show formatBytes, formatLocal;

/// `/settings/restore-preview`: shows what a verified backup contains and asks
/// for confirmation before replacing the current data (spec 9.5 step 6).
class RestorePreviewScreen extends ConsumerStatefulWidget {
  const RestorePreviewScreen({super.key});

  @override
  ConsumerState<RestorePreviewScreen> createState() =>
      _RestorePreviewScreenState();
}

class _RestorePreviewScreenState extends ConsumerState<RestorePreviewScreen> {
  bool _busy = false;
  String? _error;
  late final RestoreService _service;
  RestorePreview? _preview;

  @override
  void initState() {
    super.initState();
    _service = ref.read(restoreServiceProvider);
    _preview = ref.read(restorePreviewProvider);
  }

  @override
  void dispose() {
    // Leaving the screen without applying drops the staged copy.
    final preview = _preview;
    if (preview != null) {
      _service.discard(preview).ignore();
    }
    super.dispose();
  }

  Future<void> _apply() async {
    final preview = _preview!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thay thế dữ liệu hiện tại?'),
        content: const Text(
          'Toàn bộ bộ đồ, món và ảnh đang có trên máy sẽ được thay bằng nội '
          'dung của bản sao lưu. Dữ liệu cũ được giữ tạm trên máy để có thể '
          'quay lại nếu có lỗi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Không'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Thay thế'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    // A failure after the old database was closed rebuilds the app scope, so
    // this screen is gone by then; the host can still tell the user.
    final host = context.findAncestorStateOfType<AppHostState>();
    try {
      await _service.apply(preview);
      _preview = null; // applied; nothing left to discard
      // On success the host has already replaced the whole provider scope
      // (this screen is gone) and the new shell shows the notice, so there is
      // nothing to navigate or invalidate here.
      if (!mounted) return;
      ref.read(restorePreviewProvider.notifier).state = null;
      ref.invalidate(backupOverviewProvider);
    } on RestoreException catch (e) {
      _preview = null; // the service already dropped the staged copy
      if (mounted) {
        setState(() => _error = e.userMessage);
      } else {
        host?.showNotice(e.userMessage);
      }
    } on Object {
      _preview = null;
      if (mounted) {
        setState(() => _error = RestoreFailure.unknown.message);
      } else {
        host?.showNotice(RestoreFailure.unknown.message);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel() async {
    final preview = _preview;
    _preview = null;
    if (preview != null) await _service.discard(preview);
    ref.read(restorePreviewProvider.notifier).state = null;
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final preview = _preview;
    final theme = Theme.of(context);
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: const Text('Xem trước khôi phục')),
        body: ListView(
          padding: const EdgeInsets.all(Space.l),
          children: [
            if (preview == null)
              Text(
                _error ??
                    'Không còn bản sao lưu nào đang chờ. Hãy chọn lại file từ '
                        'màn hình Sao lưu.',
              )
            else ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(Space.l),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bản sao lưu đã kiểm tra',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: Space.s),
                      Text('Tạo lúc ${formatLocal(preview.backupCreatedAt)}'),
                      Text('Phiên bản ứng dụng ${preview.manifest.appVersion}'),
                      const SizedBox(height: Space.s),
                      Text(
                        '${preview.manifest.counts.outfits} bộ đồ · '
                        '${preview.manifest.counts.products} món · '
                        '${preview.manifest.counts.media} ảnh '
                        '(${formatBytes(preview.totalBytes)})',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: Space.l),
              Card(
                color: theme.colorScheme.errorContainer,
                child: const Padding(
                  padding: EdgeInsets.all(Space.m),
                  child: Text(
                    'Dữ liệu hiện tại trên máy sẽ bị thay thế. Nếu chưa chắc, '
                    'hãy quay lại và tạo file sao lưu của dữ liệu hiện tại '
                    'trước.',
                  ),
                ),
              ),
              if (_busy) ...[
                const SizedBox(height: Space.l),
                const LinearProgressIndicator(),
                const SizedBox(height: Space.s),
                const Text('Đang khôi phục, vui lòng không đóng ứng dụng…'),
              ],
              const SizedBox(height: Space.l),
              FilledButton(
                onPressed: _busy ? null : _apply,
                child: const Text('Thay thế dữ liệu hiện tại'),
              ),
              const SizedBox(height: Space.m),
              OutlinedButton(
                onPressed: _busy ? null : _cancel,
                child: const Text('Hủy, giữ dữ liệu hiện tại'),
              ),
            ],
            if (_error != null && preview != null) ...[
              const SizedBox(height: Space.l),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
          ],
        ),
      ),
    );
  }
}
