import 'package:flutter/material.dart';

import '../../../app/shell.dart';
import '../../products/presentation/product_collection_view.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const BackToFirstTab(
      child: ProductCollectionView(
        statusOptions: [
          (statuses: {'wishlist', 'ordered'}, label: 'Tất cả'),
          (statuses: {'wishlist'}, label: 'Muốn mua'),
          (statuses: {'ordered'}, label: 'Đã đặt'),
        ],
        emptyIcon: Icons.favorite_border,
        emptyTitle: 'Chưa có món muốn mua',
        emptyMessage:
            'Các món bạn đánh dấu "Muốn mua" trong bộ đồ sẽ xuất hiện ở đây.',
        showTotal: true,
      ),
    );
  }
}
