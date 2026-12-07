import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/media_image.dart';
import '../data/product_repository.dart';
import '../domain/product_filter.dart';

/// Shared list for the `Muốn mua` and `Đã có` tabs: a status filter, category
/// and price filters, a switch for hidden items and an optional total.
class ProductCollectionView extends ConsumerStatefulWidget {
  const ProductCollectionView({
    super.key,
    required this.statusOptions,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptyMessage,
    this.showTotal = false,
  });

  /// Selectable status chips as (status, label); the first is the default
  /// "all" group when there are several.
  final List<({Set<String> statuses, String label})> statusOptions;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptyMessage;
  final bool showTotal;

  @override
  ConsumerState<ProductCollectionView> createState() =>
      _ProductCollectionViewState();
}

class _ProductCollectionViewState extends ConsumerState<ProductCollectionView> {
  int _statusIndex = 0;
  String? _categoryId;
  PriceFilter _price = PriceFilter.any;
  bool _showHidden = false;

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(allProductsProvider);
    final categories = ref.watch(categoriesProvider).valueOrNull ?? const [];
    final statuses = widget.statusOptions[_statusIndex].statuses;
    return products.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => const EmptyState(
        icon: Icons.error_outline,
        title: 'Chưa đọc được danh sách',
        message: 'Dữ liệu của bạn vẫn an toàn.',
      ),
      data: (all) {
        final base = ProductFilter(statuses: statuses, includeArchived: true);
        final anyInGroup = filterProducts(all, base).isNotEmpty;
        if (!anyInGroup && _statusIndex == 0 && !_showHidden) {
          return EmptyState(
            icon: widget.emptyIcon,
            title: widget.emptyTitle,
            message: widget.emptyMessage,
          );
        }
        final items = filterProducts(
          all,
          ProductFilter(
            statuses: statuses,
            categoryId: _categoryId,
            price: _price,
            includeArchived: _showHidden,
          ),
        );
        return Column(
          children: [
            _filters(categories),
            if (widget.showTotal) _total(items),
            Expanded(
              child: items.isEmpty
                  ? const EmptyState(
                      icon: Icons.filter_alt_off_outlined,
                      title: 'Không có món phù hợp',
                      message: 'Thử bỏ bớt bộ lọc.',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: Space.xxl),
                      itemCount: items.length,
                      itemBuilder: (_, i) => _Tile(item: items[i]),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _total(List<ProductListItem> items) {
    final t = wishlistTotal(items);
    final scope = _showHidden ? 'gồm cả món đã ẩn' : 'không gồm món đã ẩn';
    final unknown = t.unknownCount > 0
        ? ' · ${t.unknownCount} món chưa có giá'
        : '';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.l),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'Còn muốn mua: ${formatVnd(t.sumVnd)} ($scope)$unknown',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    );
  }

  Widget _filters(List<Category> categories) {
    // Wrap instead of a horizontal scroll: every filter stays visible and the
    // row always starts at the left margin (UX-11).
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.l,
        vertical: Space.s,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Wrap(
          spacing: Space.s,
          runSpacing: Space.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (widget.statusOptions.length > 1)
              for (var i = 0; i < widget.statusOptions.length; i++) ...[
                ChoiceChip(
                  label: Text(widget.statusOptions[i].label),
                  selected: _statusIndex == i,
                  onSelected: (_) => setState(() => _statusIndex = i),
                ),
              ],
            PopupMenuButton<String?>(
              tooltip: 'Lọc danh mục',
              onSelected: (v) =>
                  setState(() => _categoryId = v == '' ? null : v),
              itemBuilder: (_) => [
                const PopupMenuItem(value: '', child: Text('Mọi danh mục')),
                for (final c in categories)
                  PopupMenuItem<String?>(value: c.id, child: Text(c.name)),
              ],
              child: Chip(
                label: Text(
                  _categoryId == null
                      ? 'Danh mục'
                      : categories.firstWhere((c) => c.id == _categoryId).name,
                ),
                avatar: const Icon(Icons.expand_more, size: 18),
              ),
            ),
            PopupMenuButton<PriceFilter>(
              tooltip: 'Lọc giá',
              onSelected: (v) => setState(() => _price = v),
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: PriceFilter.any,
                  child: Text('Mọi mức giá'),
                ),
                PopupMenuItem(
                  value: PriceFilter.known,
                  child: Text('Đã biết giá'),
                ),
                PopupMenuItem(
                  value: PriceFilter.unknown,
                  child: Text('Chưa có giá'),
                ),
              ],
              child: Chip(
                label: Text(switch (_price) {
                  PriceFilter.any => 'Giá',
                  PriceFilter.known => 'Đã biết giá',
                  PriceFilter.unknown => 'Chưa có giá',
                }),
                avatar: const Icon(Icons.expand_more, size: 18),
              ),
            ),
            FilterChip(
              label: const Text('Xem món đã ẩn'),
              selected: _showHidden,
              onSelected: (v) => setState(() => _showHidden = v),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.item});

  final ProductListItem item;

  @override
  Widget build(BuildContext context) {
    final p = item.product;
    final status = switch (p.purchaseStatus) {
      'ordered' => 'Đã đặt',
      'owned' => 'Đã có',
      _ => 'Muốn mua',
    };
    final parts = [
      status,
      if (p.purchaseStatus != 'owned') formatVnd(p.referencePriceVnd),
      if (p.isArchived) 'Đã ẩn',
      if (item.outfitCount > 0) '${item.outfitCount} bộ đồ',
    ];
    return ListTile(
      leading: SizedBox(
        width: 56,
        height: 56,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: MediaThumb(
            mediaId: item.mediaId,
            placeholderIcon: Icons.checkroom_outlined,
          ),
        ),
      ),
      title: Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(parts.join('  ·  ')),
      onTap: () => context.push('/products/${p.id}'),
    );
  }
}
