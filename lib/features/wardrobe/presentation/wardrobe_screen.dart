import 'package:flutter/material.dart';

import '../../products/presentation/product_collection_view.dart';

class WardrobeScreen extends StatelessWidget {
  const WardrobeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProductCollectionView(
      statusOptions: [
        (statuses: {'owned'}, label: 'Đã có'),
      ],
      emptyIcon: Icons.inventory_2_outlined,
      emptyTitle: 'Chưa có món đã sở hữu',
      emptyMessage: 'Các món bạn đánh dấu "Đã có" sẽ xuất hiện ở đây.',
    );
  }
}
