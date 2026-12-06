import 'package:flutter/material.dart';

import '../../../core/widgets/empty_state.dart';

class WardrobeScreen extends StatelessWidget {
  const WardrobeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      icon: Icons.inventory_2_outlined,
      title: 'Chưa có món đã sở hữu',
      message: 'Các món bạn đánh dấu "Đã có" sẽ xuất hiện ở đây.',
    );
  }
}
