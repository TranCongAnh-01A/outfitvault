import 'app_locale.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/platform/share_bridge.dart';
import '../features/quick_add/application/quick_add_providers.dart';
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
  late final ShareBridge _share;

  @override
  void initState() {
    super.initState();
    // Phiên C: share intent. Cold start is read after the first frame; a warm
    // one arrives as a hint and is read the same way. A share that lands while
    // the scope is being rebuilt (restore) stays pending natively and is taken
    // by the next instance.
    _share = ref.read(shareBridgeProvider);
    _share.listen(_takeShare);
    WidgetsBinding.instance.addPostFrameCallback((_) => _takeShare());
  }

  Future<void> _takeShare() async {
    final payload = await _share.takePending();
    if (payload != null && mounted) {
      unawaited(_router.push<void>('/quick-add', extra: payload));
    }
  }

  @override
  void dispose() {
    _share.listen(null);
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'OutfitVault',
      debugShowCheckedModeBanner: false,
      locale: appLocale,
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ref.watch(themeModeProvider),
      routerConfig: _router,
    );
  }
}
