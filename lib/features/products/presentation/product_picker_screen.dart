import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/search_key.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/media_image.dart';
import '../data/product_repository.dart';
import '../domain/product_filter.dart';

/// Chooses an existing product (or creates one) for a slot. Pops the product id.
class ProductPickerScreen extends ConsumerStatefulWidget {
  const ProductPickerScreen({super.key, this.slotLabel});

  final String? slotLabel;

  @override
  ConsumerState<ProductPickerScreen> createState() =>
      _ProductPickerScreenState();
}

class _ProductPickerScreenState extends ConsumerState<ProductPickerScreen> {
  String _query = '';

  Future<void> _createNew() async {
    final id = await context.push<String>(
      '/products/new',
      extra: widget.slotLabel,
    );
    if (id != null && mounted) context.pop(id);
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productListProvider);
    final tokens = searchTokens(_query);
    // UX2-07: the category named like the position ("Giày") goes first.
    final categories = ref.watch(categoriesProvider).valueOrNull ?? const [];
    final label = widget.slotLabel;
    final categoryId = label == null
        ? null
        : categories
              .where(
                (c) => normalizeSearchKey(c.name) == normalizeSearchKey(label),
              )
              .map((c) => c.id)
              .firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chọn món đồ'),
        bottom: widget.slotLabel == null
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(24),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: Space.s),
                  child: Text('Cho vị trí: ${widget.slotLabel}'),
                ),
              ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(Space.l),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Tìm món đã lưu',
              ),
            ),
          ),
          Expanded(
            child: products.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const EmptyState(
                icon: Icons.error_outline,
                title: 'Chưa đọc được danh sách món',
                message: 'Dữ liệu của bạn vẫn an toàn.',
              ),
              data: (all) {
                final filtered = tokens.isEmpty
                    ? all
                    : all
                          .where((e) => matchesSearch(e.product.title, tokens))
                          .toList();
                final ranked = rankForCategory(filtered, categoryId);
                final items = ranked.items;
                final matching = ranked.matching;
                // One "create" row only (the floating button that covered
                // rows is gone, UX2-07); it also stays when nothing matches.
                final newTile = ListTile(
                  leading: const SizedBox(
                    width: 48,
                    height: 48,
                    child: Icon(Icons.add_circle_outline),
                  ),
                  title: const Text('Tạo món đồ mới'),
                  subtitle: const Text('Bằng ảnh hoặc link mua'),
                  onTap: _createNew,
                );
                if (items.isEmpty) {
                  return ListView(
                    children: [
                      newTile,
                      EmptyState(
                        icon: Icons.checkroom_outlined,
                        title: all.isEmpty
                            ? 'Chưa có món nào'
                            : 'Không có món phù hợp',
                        message:
                            'Chạm "Tạo món đồ mới" để thêm bằng ảnh '
                            'hoặc link.',
                      ),
                    ],
                  );
                }
                Widget header(String text) => Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.l,
                    Space.m,
                    Space.l,
                    Space.xs,
                  ),
                  child: Text(
                    text,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                );
                final rows = <Widget>[
                  newTile,
                  if (matching > 0) header('Danh mục $label'),
                  for (var i = 0; i < items.length; i++) ...[
                    if (matching > 0 && i == matching) header('Món khác'),
                    _PickerTile(
                      item: items[i],
                      onTap: () => context.pop(items[i].product.id),
                    ),
                  ],
                ];
                return ListView(
                  padding: EdgeInsets.only(
                    bottom: Space.xl + MediaQuery.paddingOf(context).bottom,
                  ),
                  children: rows,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({required this.item, required this.onTap});

  final ProductListItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = item.product;
    final sub = [
      switch (p.purchaseStatus) {
        'owned' => 'Đã có',
        'ordered' => 'Đã đặt',
        _ => 'Muốn mua',
      },
      formatVnd(p.referencePriceVnd),
      if (item.outfitCount > 0) 'dùng trong ${item.outfitCount} bộ',
      // The shop name repeated on every row pushed the facts to a second
      // line (UX3-18); it is shown on the item's own screen.
    ].join('  ·  ');
    return ListTile(
      leading: SizedBox(
        width: 48,
        height: 48,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: MediaThumb(
            mediaId: item.mediaId,
            placeholderIcon: Icons.checkroom_outlined,
          ),
        ),
      ),
      // Two lines tell long shop names apart (UX3-04).
      title: Text(
        item.product.title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(sub),
      onTap: onTap,
    );
  }
}
