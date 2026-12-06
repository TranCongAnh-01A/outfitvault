import 'package:flutter/material.dart';

import '../../../core/widgets/empty_state.dart';

class OutfitsScreen extends StatelessWidget {
  const OutfitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.checkroom_outlined,
      title: 'Chưa có bộ đồ nào',
      message:
          'Lưu ảnh bộ đồ bạn thích, rồi gắn các món đồ và link mua vào đó.',
      actions: [
        FilledButton(
          onPressed: () => showComingSoon(context),
          child: const Text('Tạo bộ đồ đầu tiên'),
        ),
        OutlinedButton(
          onPressed: () => showComingSoon(context),
          child: const Text('Khôi phục bản sao lưu'),
        ),
      ],
    );
  }
}
