import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';

class OutfitVaultApp extends ConsumerStatefulWidget {
  const OutfitVaultApp({super.key});

  @override
  ConsumerState<OutfitVaultApp> createState() => _OutfitVaultAppState();
}

class _OutfitVaultAppState extends ConsumerState<OutfitVaultApp> {
  final _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'OutfitVault',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ref.watch(themeModeProvider),
      routerConfig: _router,
    );
  }
}
