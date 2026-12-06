import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_info.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/theme_controller.dart';
import '../../../core/database/app_database.dart';
import '../../../core/widgets/feedback.dart';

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

String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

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
            Text('${stats.outfits} bộ đồ · ${stats.products} món'),
            Text('Ảnh đã lưu: ${formatBytes(stats.mediaBytes)}'),
            Text('Ảnh thu nhỏ tạm: ${formatBytes(stats.cacheBytes)}'),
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
            title: const Text('Dọn ảnh thu nhỏ tạm'),
            subtitle: const Text('Ảnh gốc và dữ liệu không bị ảnh hưởng.'),
            onTap: () async {
              await guarded(
                context,
                () => ref.read(servicesProvider).thumbnails.clear(),
              );
              ref.invalidate(_statsProvider);
              ref.invalidate(thumbnailProvider);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã dọn ảnh thu nhỏ tạm.')),
                );
              }
            },
          ),
          const SizedBox(height: Space.xl),
          Text('Thông tin', style: theme.textTheme.titleMedium),
          const SizedBox(height: Space.s),
          Text('Phiên bản ứng dụng: $appVersion'),
          Text(
            'Phiên bản cấu trúc dữ liệu: ${AppDatabase.currentSchemaVersion}',
          ),
          const Text('Tiền tệ: VND · Ngôn ngữ: Tiếng Việt'),
        ],
      ),
    );
  }
}
