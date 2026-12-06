import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/backup/presentation/backup_screen.dart'; // D
import '../features/backup/presentation/restore_preview_screen.dart'; // D
import '../core/platform/share_bridge.dart'; // C
import '../features/outfits/presentation/outfits_screen.dart';
import '../features/quick_add/presentation/quick_add_screen.dart'; // C
import '../features/settings/presentation/settings_screen.dart';
import '../features/wardrobe/presentation/wardrobe_screen.dart';
import '../features/wishlist/presentation/wishlist_screen.dart';
import '../features/outfits/presentation/outfit_create_screen.dart';
import '../features/outfits/presentation/outfit_detail_screen.dart';
import '../features/outfits/presentation/outfit_edit_screen.dart';
import '../features/products/presentation/product_detail_screen.dart';
import '../features/products/presentation/product_form_screen.dart';
import '../features/products/presentation/product_picker_screen.dart';
import '../features/search/presentation/search_screen.dart';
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
    GoRoute(
      path: '/outfits/new',
      builder: (_, _) => const OutfitCreateScreen(),
    ),
    GoRoute(
      path: '/outfits/:id',
      builder: (_, s) => OutfitDetailScreen(outfitId: s.pathParameters['id']!),
    ),
    GoRoute(
      path: '/outfits/:id/edit',
      builder: (_, s) => OutfitEditScreen(outfitId: s.pathParameters['id']!),
    ),
    GoRoute(
      path: '/products/pick',
      builder: (_, s) => ProductPickerScreen(slotLabel: s.extra as String?),
    ),
    GoRoute(
      path: '/products/new',
      builder: (_, s) => ProductFormScreen(suggestionLabel: s.extra as String?),
    ),
    GoRoute(
      path: '/products/:id',
      builder: (_, s) =>
          ProductDetailScreen(productId: s.pathParameters['id']!),
    ),
    GoRoute(
      path: '/products/:id/edit',
      builder: (_, s) => ProductFormScreen(productId: s.pathParameters['id']!),
    ),
    GoRoute(path: '/search', builder: (_, _) => const SearchScreen()),
    // routes: C
    GoRoute(
      path: '/quick-add',
      builder: (_, s) => QuickAddScreen(share: s.extra as SharePayload?),
    ),
    // end routes: C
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
