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
  ProductSort _sort = ProductSort.recent;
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
        final items = sortProducts(
          filterProducts(
            all,
            ProductFilter(
              statuses: statuses,
              categoryId: _categoryId,
              price: _price,
              includeArchived: _showHidden,
            ),
          ),
          _sort,
        );
        final singleStatus = widget.statusOptions.length == 1;
        return Column(
          children: [
            _filters(categories),
            _summary(items),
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
                      itemBuilder: (_, i) =>
                          _Tile(item: items[i], showStatus: !singleStatus),
                    ),
            ),
          ],
        );
      },
    );
  }

  /// "N món" and, on the wishlist tab, the sums of what is listed: the
  /// line follows the filter, so "Đã đặt" shows its own total (UX2-05) and
  /// the Đã có tab gets a count (UX2-17).
  Widget _summary(List<ProductListItem> items) {
    String money(({int sumVnd, int unknownCount}) t) =>
        formatVnd(t.sumVnd) +
        (t.unknownCount > 0 ? ' (${t.unknownCount} món chưa có giá)' : '');
    final parts = <String>['${items.length} món'];
    if (widget.showTotal) {
      final statuses = items.map((e) => e.product.purchaseStatus).toSet();
      if (statuses.contains('wishlist')) {
        parts.add('Còn muốn mua: ${money(wishlistTotal(items))}');
      }
      if (statuses.contains('ordered')) {
        parts.add('Đã đặt: ${money(orderedTotal(items))}');
      }
    }
    if (_showHidden) parts.add('gồm cả món đã ẩn');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.l),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          parts.join(' · '),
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
              child: _FixedChip(
                label: _categoryId == null
                    ? 'Danh mục'
                    : categories.firstWhere((c) => c.id == _categoryId).name,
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
              child: _FixedChip(
                label: switch (_price) {
                  PriceFilter.any => 'Có giá?',
                  PriceFilter.known => 'Đã biết giá',
                  PriceFilter.unknown => 'Chưa có giá',
                },
              ),
            ),
            PopupMenuButton<ProductSort>(
              tooltip: 'Sắp xếp',
              onSelected: (v) => setState(() => _sort = v),
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: ProductSort.recent,
                  child: Text('Mới cập nhật trước'),
                ),
                PopupMenuItem(
                  value: ProductSort.priceAsc,
                  child: Text('Giá thấp đến cao'),
                ),
                PopupMenuItem(
                  value: ProductSort.priceDesc,
                  child: Text('Giá cao đến thấp'),
                ),
              ],
              child: _FixedChip(
                label: switch (_sort) {
                  ProductSort.recent => 'Sắp xếp',
                  ProductSort.priceAsc => 'Giá tăng dần',
                  ProductSort.priceDesc => 'Giá giảm dần',
                },
                icon: Icons.sort,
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

/// A menu chip whose width does not change with its label, so picking a
/// category does not move the chips after it under the finger (UX2-16).
class _FixedChip extends StatelessWidget {
  const _FixedChip({required this.label, this.icon = Icons.expand_more});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 132,
      child: Chip(
        avatar: Icon(icon, size: 18),
        label: SizedBox(
          width: double.infinity,
          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.item, this.showStatus = true});

  final ProductListItem item;

  /// Off on the Đã có tab, where every row has the same status (UX2-17).
  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    final p = item.product;
    final status = switch (p.purchaseStatus) {
      'ordered' => 'Đã đặt',
      'owned' => 'Đã có',
      _ => 'Muốn mua',
    };
    final price = displayPriceVnd(item);
    final parts = [
      if (showStatus) status,
      if (p.purchaseStatus != 'owned')
        formatVnd(price)
      else if (price != null)
        p.purchasePriceVnd != null
            ? 'Đã mua ${formatVnd(price)}'
            : formatVnd(price),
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
