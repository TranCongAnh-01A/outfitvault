import 'package:flutter/material.dart';

import 'app_locale.dart';
import 'theme/app_theme.dart';

/// Shown instead of the app when start-up recovery cannot tell which dataset
/// is the right one. Nothing is created or deleted in that state.
class RecoveryErrorApp extends StatelessWidget {
  const RecoveryErrorApp({super.key});

  @override
  Widget build(BuildContext context) => const _ErrorScreen(
    title: 'Cần kiểm tra dữ liệu',
    message:
        'Lần khôi phục trước bị gián đoạn và ứng dụng chưa chắc '
        'chắn nên dùng dữ liệu nào. Dữ liệu của bạn vẫn còn '
        'nguyên trên máy, chưa có gì bị xóa. Hãy đóng ứng dụng và '
        'mở lại; nếu vẫn thế, đừng gỡ ứng dụng và liên hệ người '
        'hỗ trợ.',
  );
}

/// Shown when a dataset cannot be opened (at start-up, or after a failed
/// restore whose rollback could not reopen the old data either).
class DataOpenErrorApp extends StatelessWidget {
  const DataOpenErrorApp({super.key});

  @override
  Widget build(BuildContext context) => const _ErrorScreen(
    title: 'Chưa mở được dữ liệu',
    message:
        'Ứng dụng không mở được dữ liệu lúc này. Dữ liệu của bạn vẫn còn '
        'nguyên trên máy, chưa có gì bị xóa. Hãy đóng hẳn ứng dụng rồi mở '
        'lại; nếu vẫn thế, đừng gỡ ứng dụng (gỡ sẽ mất dữ liệu) và liên hệ '
        'người hỗ trợ.',
  );
}

class _ErrorScreen extends StatelessWidget {
  const _ErrorScreen({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OutfitVault',
      debugShowCheckedModeBanner: false,
      locale: appLocale,
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.shield_outlined, size: 48),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(message, textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
