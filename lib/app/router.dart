import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/backup/presentation/backup_screen.dart'; // D
import '../features/backup/presentation/restore_preview_screen.dart'; // D
import '../features/outfits/presentation/outfits_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/wardrobe/presentation/wardrobe_screen.dart';
import '../features/wishlist/presentation/wishlist_screen.dart';
import 'shell.dart';

GoRouter createRouter() => GoRouter(
  initialLocation: '/outfits',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/outfits', builder: (_, _) => const OutfitsScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/wishlist',
              builder: (_, _) => const WishlistScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/wardrobe',
              builder: (_, _) => const WardrobeScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
    // routes: C
    // routes: D
    GoRoute(path: '/settings/backup', builder: (_, _) => const BackupScreen()),
    GoRoute(
      path: '/settings/restore-preview',
      builder: (_, _) => const RestorePreviewScreen(),
    ),
    // end routes: D
  ],
  errorBuilder: (_, _) =>
      const Scaffold(body: Center(child: Text('Không tìm thấy trang'))),
);
