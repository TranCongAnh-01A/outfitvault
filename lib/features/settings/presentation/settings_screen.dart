import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_info.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/theme_controller.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/number_format.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/media_image.dart';

class _DataStats {
  const _DataStats(
    this.outfits,
    this.products,
    this.mediaBytes,
    this.cacheBytes,
  );
  final int outfits;
  final int products;
  final int mediaBytes;
  final int cacheBytes;
}

Future<int> _dirBytes(String path) async {
  final dir = Directory(path);
  if (!await dir.exists()) return 0;
  var total = 0;
  await for (final e in dir.list()) {
    if (e is File) total += await e.length();
  }
  return total;
}

final _statsProvider = FutureProvider.autoDispose<_DataStats>((ref) async {
  final s = ref.watch(servicesProvider);
  Future<int> count(String table) async =>
      (await s.db.customSelect('SELECT COUNT(*) AS c FROM $table').getSingle())
          .read<int>('c');
  return _DataStats(
    await count('outfits'),
    await count('products'),
    await s.mediaDao.totalBytes(),
    await _dirBytes(s.paths.thumbnailsDir),
  );
});

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final stats = ref.watch(_statsProvider).valueOrNull;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: ListView(
        padding: const EdgeInsets.all(Space.l),
        children: [
          Text('Giao diện', style: theme.textTheme.titleMedium),
          const SizedBox(height: Space.m),
          SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: ThemeMode.light, label: Text('Sáng')),
              ButtonSegment(value: ThemeMode.dark, label: Text('Tối')),
              ButtonSegment(value: ThemeMode.system, label: Text('Theo máy')),
            ],
            selected: {mode},
            onSelectionChanged: (s) =>
                ref.read(themeModeProvider.notifier).set(s.first),
          ),
          const SizedBox(height: Space.xl),
          Text('Dữ liệu', style: theme.textTheme.titleMedium),
          const SizedBox(height: Space.s),
          if (stats != null) ...[
            Text(
              '${formatCount(stats.outfits)} bộ đồ · '
              '${formatCount(stats.products)} món',
            ),
            Text('Ảnh đã lưu: ${formatBytes(stats.mediaBytes)}'),
            Text('Bộ nhớ đệm ảnh: ${formatBytes(stats.cacheBytes)}'),
          ],
          const SizedBox(height: Space.s),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.backup_outlined),
            title: const Text('Sao lưu & khôi phục'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/backup'),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.cleaning_services_outlined),
            title: const Text('Dọn bộ nhớ đệm ảnh'),
            subtitle: const Text(
              'Giải phóng dung lượng. Ảnh của bạn và dữ liệu không bị ảnh '
              'hưởng; ảnh xem trước sẽ được tạo lại khi cần.',
            ),
            onTap: () async {
              await guarded(
                context,
                () => ref.read(servicesProvider).thumbnails.clear(),
              );
              ref.invalidate(_statsProvider);
              forgetThumbnails(ref);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã dọn bộ nhớ đệm ảnh.')),
                );
              }
            },
          ),
          const SizedBox(height: Space.xl),
          Text('Thông tin', style: theme.textTheme.titleMedium),
          const SizedBox(height: Space.s),
          Text('Phiên bản ứng dụng: $appVersion'),
          const Text('Tiền tệ: VND · Ngôn ngữ: Tiếng Việt'),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: EdgeInsets.zero,
            expandedAlignment: Alignment.centerLeft,
            title: Text(
              'Thông tin kỹ thuật',
              style: theme.textTheme.bodyMedium,
            ),
            children: [
              Text(
                'Phiên bản cấu trúc dữ liệu: '
                '${AppDatabase.currentSchemaVersion}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
