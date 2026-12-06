import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'providers.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Show a one-shot notice (e.g. after a restore) once, then clear it.
    ref.listen<String?>(
      appNoticeProvider,
      (_, next) => _showNotice(context, ref, next),
    );
    final pending = ref.read(appNoticeProvider);
    if (pending != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        _showNotice(context, ref, ref.read(appNoticeProvider));
      });
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('OutfitVault'),
        actions: [
          IconButton(
            tooltip: 'Thêm nhanh bằng link',
            icon: const Icon(Icons.add_link),
            onPressed: () => context.push('/quick-add'),
          ),
          IconButton(
            tooltip: 'Tìm kiếm',
            icon: const Icon(Icons.search),
            onPressed: () => context.push('/search'),
          ),
          IconButton(
            tooltip: 'Cài đặt',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.checkroom_outlined),
            selectedIcon: Icon(Icons.checkroom),
            label: 'Bộ đồ',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Muốn mua',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Đã có',
          ),
        ],
      ),
    );
  }

  void _showNotice(BuildContext context, WidgetRef ref, String? text) {
    if (text == null) return;
    ref.read(appNoticeProvider.notifier).state = null;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}
