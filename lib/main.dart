import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  runApp(const ProviderScope(child: OutfitVaultApp()));
}

/// Khung app tối thiểu của Phiên 0. Giao diện thật do Phiên B làm.
class OutfitVaultApp extends StatelessWidget {
  const OutfitVaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OutfitVault',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const Scaffold(body: Center(child: Text('OutfitVault'))),
    );
  }
}
