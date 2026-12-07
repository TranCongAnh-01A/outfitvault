import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_host.dart' show AppHostState;
import '../../../app/theme/app_colors.dart';
import '../application/backup_providers.dart';
import '../data/restore_service.dart';
import '../domain/restore_failure.dart';
import '../../../core/utils/number_format.dart';
import 'backup_screen.dart' show formatLocal;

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
    // The Backup screen may hold counts from before the data last changed;
    // the warning must show what is on the device now (UX-01).
    Future.microtask(() {
      if (mounted) ref.invalidate(backupOverviewProvider);
    });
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
    final current = ref.read(backupOverviewProvider).valueOrNull;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => _ConfirmReplaceDialog(
        current: current == null
            ? null
            : (
                outfits: current.outfits,
                products: current.products,
                images: current.images,
              ),
        incoming: (
          outfits: preview.manifest.counts.outfits,
          products: preview.manifest.counts.products,
          images: preview.manifest.counts.media,
        ),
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
    final scheme = theme.colorScheme;
    final current = ref.watch(backupOverviewProvider);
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
                color: scheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(Space.l),
                  child: DefaultTextStyle.merge(
                    style: TextStyle(color: scheme.onErrorContainer),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              color: scheme.onErrorContainer,
                            ),
                            const SizedBox(width: Space.s),
                            Expanded(
                              child: Text(
                                'Khôi phục sẽ xóa dữ liệu đang có',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: scheme.onErrorContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: Space.m),
                        Text(
                          current.when(
                            data: (o) =>
                                'Máy đang có: ${countsText(o.outfits, o.products, o.images)}',
                            loading: () => 'Đang đếm dữ liệu trên máy…',
                            error: (_, _) =>
                                'Máy đang có: không đếm được (dữ liệu vẫn an toàn)',
                          ),
                          key: const Key('restore-current-counts'),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: Space.xs),
                        Text(
                          'Sau khi khôi phục chỉ còn: ${countsText(preview.manifest.counts.outfits, preview.manifest.counts.products, preview.manifest.counts.media)}',
                          key: const Key('restore-after-counts'),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: Space.m),
                        const Text(
                          'Dữ liệu trong file không được gộp thêm vào mà thay '
                          'hẳn dữ liệu hiện tại. Nếu chưa chắc, hãy bấm Hủy và '
                          'tạo file sao lưu của dữ liệu hiện tại trước.',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Space.l),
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
                        '${countsText(preview.manifest.counts.outfits, preview.manifest.counts.products, preview.manifest.counts.media)} '
                        '(${formatBytes(preview.totalBytes)})',
                      ),
                    ],
                  ),
                ),
              ),
              if (_busy) ...[
                const SizedBox(height: Space.l),
                const LinearProgressIndicator(),
                const SizedBox(height: Space.s),
                const Text('Đang khôi phục, vui lòng không đóng ứng dụng…'),
              ],
              const SizedBox(height: Space.xl),
              // The safe choice is the prominent one (UX-01).
              FilledButton(
                onPressed: _busy ? null : _cancel,
                child: const Text('Hủy, giữ dữ liệu hiện tại'),
              ),
              const SizedBox(height: Space.m),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: scheme.error,
                  side: BorderSide(color: scheme.error),
                ),
                onPressed: _busy ? null : _apply,
                child: const Text('Thay thế dữ liệu hiện tại…'),
              ),
            ],
            if (_error != null && preview != null) ...[
              const SizedBox(height: Space.l),
              Text(_error!, style: TextStyle(color: scheme.error)),
            ],
          ],
        ),
      ),
    );
  }
}

typedef DataCounts = ({int outfits, int products, int images});

/// `501 bộ đồ · 1.501 món · 30 ảnh`.
String countsText(int outfits, int products, int images) =>
    '${formatCount(outfits)} bộ đồ · ${formatCount(products)} món · '
    '${formatCount(images)} ảnh';

/// Second, explicit confirmation that names what will be lost. "Keep" is the
/// prominent default; "Replace" is a red text button.
class _ConfirmReplaceDialog extends StatelessWidget {
  const _ConfirmReplaceDialog({required this.current, required this.incoming});

  final DataCounts? current;
  final DataCounts incoming;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final c = current;
    final lost = c == null
        ? 'Toàn bộ bộ đồ, món và ảnh đang có trên máy'
        : 'Toàn bộ ${countsText(c.outfits, c.products, c.images)} đang có trên máy';
    return AlertDialog(
      title: const Text('Thay thế dữ liệu hiện tại?'),
      content: Text(
        '$lost sẽ bị thay bằng '
        '${countsText(incoming.outfits, incoming.products, incoming.images)} '
        'của bản sao lưu.\n\n'
        'Ứng dụng chỉ giữ tạm dữ liệu cũ để tự quay lại nếu khôi phục gặp '
        'lỗi; bạn không mở lại được nó sau khi khôi phục xong.',
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(foregroundColor: scheme.error),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Thay thế'),
        ),
        FilledButton(
          autofocus: true,
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Không, giữ lại'),
        ),
      ],
    );
  }
}
