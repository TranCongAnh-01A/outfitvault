import 'package:flutter/material.dart';

import '../../../core/widgets/empty_state.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      icon: Icons.favorite_border,
      title: 'Chưa có món muốn mua',
      message:
          'Các món bạn đánh dấu "Muốn mua" trong bộ đồ sẽ xuất hiện ở đây.',
    );
  }
}
