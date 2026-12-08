import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/utils/number_format.dart';
import '../application/backup_providers.dart';
import '../data/backup_service.dart';
import '../data/export_marker.dart';
import '../domain/backup_failure.dart';
import '../domain/restore_failure.dart';

/// `/settings/backup` (spec 5.7): counts, last export, unsaved-changes state
/// and the export / share actions.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _busy = false;
  bool _writing = false;

  /// Reading a file picked for restore (UX3-12: not "preparing a backup").
  bool _reading = false;
  String? _message;
  bool _messageIsError = false;

  Future<void> _export() async {
    final service = ref.read(backupServiceProvider);
    setState(() {
      _busy = true;
      _writing = true;
      _message = null;
    });
    try {
      final result = await service.exportWithPicker();
      if (!mounted) return;
      if (result == null) {
        _show('Đã hủy. Chưa có file nào được tính là sao lưu.');
      } else {
        _show(
          result.markerWritten
              ? 'Đã xuất file ${result.fileName}. Nếu bạn chọn Google Drive, '
                    'hãy mở Drive để kiểm tra file đã tải lên xong.'
              : 'Đã xuất file ${result.fileName}, nhưng máy chưa ghi nhớ được '
                    'lần sao lưu này nên vẫn báo có thay đổi chưa sao lưu.',
        );
      }
    } on BackupException catch (e) {
      if (mounted) _show(e.userMessage, error: true);
    } on Object {
      if (mounted) _show(BackupFailure.unknown.message, error: true);
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _writing = false;
        });
        ref.invalidate(backupOverviewProvider);
      }
    }
  }

  Future<void> _share() async {
    final service = ref.read(backupServiceProvider);
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await service.shareBackup();
      if (mounted) {
        _show(
          // PH-10: the sheet says nothing back (sent, or closed), so the
          // words do not claim either.
          'Nếu bạn đã gửi file sao lưu đi, hãy kiểm tra nó ở nơi nhận. '
          'OutfitVault không biết việc gửi có xong hay không, nên chưa tính '
          'là đã sao lưu.',
        );
      }
    } on BackupException catch (e) {
      if (mounted) _show(e.userMessage, error: true);
    } on Object {
      if (mounted) _show(BackupFailure.unknown.message, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    final service = ref.read(restoreServiceProvider);
    setState(() {
      _busy = true;
      _reading = true;
      _message = null;
    });
    try {
      final preview = await service.pickAndInspect();
      if (!mounted) return;
      if (preview == null) {
        _show('Đã hủy. Dữ liệu hiện tại không thay đổi.');
      } else {
        ref.read(restorePreviewProvider.notifier).state = preview;
        await context.push('/settings/restore-preview');
        ref.invalidate(backupOverviewProvider);
      }
    } on RestoreException catch (e) {
      if (mounted) _show(e.userMessage, error: true);
    } on Object {
      if (mounted) _show(RestoreFailure.unknown.message, error: true);
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _reading = false;
        });
      }
    }
  }

  void _show(String text, {bool error = false}) {
    setState(() {
      _message = text;
      _messageIsError = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final overview = ref.watch(backupOverviewProvider);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Sao lưu & khôi phục')),
      body: ListView(
        padding: const EdgeInsets.all(Space.l),
        children: [
          overview.when(
            data: (o) => _Summary(overview: o),
            loading: () => const Padding(
              padding: EdgeInsets.all(Space.l),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, _) => const Text(
              'Chưa đọc được dữ liệu trên máy. Dữ liệu của bạn không bị thay '
              'đổi, hãy thử mở lại màn hình này.',
            ),
          ),
          const SizedBox(height: Space.l),
          if (_busy) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: Space.s),
            Text(
              _writing
                  ? 'Đang tạo và ghi file sao lưu…'
                  : _reading
                  ? 'Đang kiểm tra file sao lưu…'
                  : 'Đang chuẩn bị file sao lưu…',
              style: theme.textTheme.bodySmall,
            ),
            if (_writing)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () =>
                      ref.read(backupServiceProvider).cancelExport(),
                  child: const Text('Hủy'),
                ),
              ),
            const SizedBox(height: Space.m),
          ],
          FilledButton.icon(
            onPressed: _busy ? null : _export,
            icon: const Icon(Icons.save_alt),
            label: const Text('Tạo & lưu file sao lưu'),
          ),
          const _ActionHint(
            'Nên dùng: lưu file ZIP vào Google Drive hoặc Tải xuống. Ứng dụng '
            'ghi nhớ lần sao lưu này.',
          ),
          const SizedBox(height: Space.m),
          OutlinedButton.icon(
            onPressed: _busy ? null : _share,
            icon: const Icon(Icons.share),
            label: const Text('Chia sẻ file sao lưu'),
          ),
          const _ActionHint(
            'Gửi file qua Zalo, Gmail… Ứng dụng không biết gửi xong chưa nên '
            'không tính là đã sao lưu.',
          ),
          const SizedBox(height: Space.m),
          OutlinedButton.icon(
            onPressed: _busy ? null : _restore,
            icon: const Icon(Icons.restore),
            label: const Text('Khôi phục từ file'),
          ),
          const _ActionHint(
            'Mở một file sao lưu để xem trước. Chưa có gì bị thay đổi cho tới '
            'khi bạn xác nhận.',
          ),
          if (_message != null) ...[
            const SizedBox(height: Space.l),
            _MessageCard(text: _message!, isError: _messageIsError),
          ],
          const SizedBox(height: Space.xl),
          Text(
            'Có thể chọn Google Drive nếu hệ thống hỗ trợ. Nếu không thấy '
            'Drive, hãy lưu vào Tải xuống rồi tự tải file lên Drive.\n\n'
            'File ZIP gồm dữ liệu và ảnh, có cả link, ghi chú và giá. Hãy giữ '
            'trong Drive riêng tư, đừng chia sẻ công khai.',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.overview});

  final BackupOverview overview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = overview.status;
    final String last;
    final String state;
    switch (status.state) {
      case BackupState.neverBackedUp:
        last = 'Chưa tạo bản sao lưu cho dữ liệu hiện tại';
        state = '';
      case BackupState.upToDate:
        last = 'Lần xuất gần nhất: ${formatLocal(status.marker!.exportedAt)}';
        state = 'Đã sao lưu, chưa có thay đổi mới';
      case BackupState.changedSinceBackup:
        last = 'Lần xuất gần nhất: ${formatLocal(status.marker!.exportedAt)}';
        state = 'Có thay đổi chưa sao lưu';
      case BackupState.restoredUnchanged:
        // PH-07: the file just restored from still holds all of this data.
        last =
            'Dữ liệu được khôi phục từ bản sao lưu tạo lúc '
            '${formatLocal(status.restoredFrom!.backupCreatedAt)}';
        state = 'Đã có trong file sao lưu đó, chưa có thay đổi mới';
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Space.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dữ liệu lưu trên thiết bị',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: Space.s),
            Text(
              '${formatCount(overview.outfits)} bộ đồ · '
              '${formatCount(overview.products)} món · '
              '${formatCount(overview.images)} ảnh '
              '(${formatBytes(overview.mediaBytes)})',
            ),
            const SizedBox(height: Space.s),
            Text(last),
            if (state.isNotEmpty) ...[
              const SizedBox(height: Space.xs),
              Text(
                state,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color:
                      status.state == BackupState.upToDate ||
                          status.state == BackupState.restoredUnchanged
                      ? AppColors.light.success
                      : theme.colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActionHint extends StatelessWidget {
  const _ActionHint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.xs, Space.xs, Space.xs, 0),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.text, required this.isError});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: isError ? scheme.errorContainer : scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(Space.m),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: isError ? scheme.onErrorContainer : null,
            ),
            const SizedBox(width: Space.s),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  color: isError ? scheme.onErrorContainer : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// `dd/MM/yyyy HH:mm` in local time.
String formatLocal(DateTime utc) {
  final t = utc.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(t.day)}/${two(t.month)}/${t.year} ${two(t.hour)}:${two(t.minute)}';
}
