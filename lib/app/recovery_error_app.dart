import 'package:flutter/material.dart';

import 'theme/app_theme.dart';

/// Shown instead of the app when start-up recovery cannot tell which dataset
/// is the right one. Nothing is created or deleted in that state.
class RecoveryErrorApp extends StatelessWidget {
  const RecoveryErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OutfitVault',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      home: const Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shield_outlined, size: 48),
                  SizedBox(height: 16),
                  Text(
                    'Cần kiểm tra dữ liệu',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Lần khôi phục trước bị gián đoạn và ứng dụng chưa chắc '
                    'chắn nên dùng dữ liệu nào. Dữ liệu của bạn vẫn còn '
                    'nguyên trên máy, chưa có gì bị xóa. Hãy đóng ứng dụng và '
                    'mở lại; nếu vẫn thế, đừng gỡ ứng dụng và liên hệ người '
                    'hỗ trợ.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
