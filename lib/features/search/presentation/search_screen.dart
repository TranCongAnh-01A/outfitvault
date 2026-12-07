import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/media_image.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  String _query = '';
  final _controller = TextEditingController();

  /// Outfits shown before "Xem thêm" when items were found too (UX3-07).
  static const _outfitPreview = 3;
  bool _allOutfits = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = _query.trim().isEmpty
        ? null
        : ref.watch(searchResultsProvider(_query));
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          onChanged: (v) => setState(() {
            _query = v;
            _allOutfits = false;
          }),
          decoration: InputDecoration(
            hintText: 'Tìm bộ đồ hoặc món đồ',
            border: InputBorder.none,
            // UX2-14: clear in one tap.
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Xóa nội dung tìm',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _controller.clear();
                      setState(() => _query = '');
                    },
                  ),
          ),
        ),
      ),
      body: results == null
          ? const EmptyState(
              icon: Icons.search,
              title: 'Tìm theo tên, ghi chú',
              message: 'Gõ không dấu cũng được, ví dụ "dam" ra "Đầm".',
            )
          : results.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const EmptyState(
                icon: Icons.error_outline,
                title: 'Chưa tìm được',
                message: 'Dữ liệu của bạn vẫn an toàn. Hãy thử lại.',
              ),
              data: (r) {
                if (r.isEmpty) {
                  return const EmptyState(
                    icon: Icons.search_off,
                    title: 'Không có kết quả',
                    message: 'Thử một từ khóa ngắn hơn.',
                  );
                }
                // Many outfits would push the items off screen: show a few
                // and let the user open the rest (UX3-07).
                final collapse =
                    !_allOutfits &&
                    r.products.isNotEmpty &&
                    r.outfits.length > _outfitPreview + 1;
                final outfits = collapse
                    ? r.outfits.take(_outfitPreview)
                    : r.outfits;
                return ListView(
                  children: [
                    if (r.outfits.isNotEmpty)
                      _Header('Bộ đồ (${r.outfits.length})'),
                    for (final o in outfits)
                      ListTile(
                        leading: _thumb(o.coverMediaId),
                        title: Text(
                          o.outfit.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: r.outfitMatchedBy[o.outfit.id] == null
                            ? null
                            : Text(
                                'Có món: ${r.outfitMatchedBy[o.outfit.id]}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                        onTap: () => context.push('/outfits/${o.outfit.id}'),
                      ),
                    if (collapse)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Space.s,
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () => setState(() => _allOutfits = true),
                            icon: const Icon(Icons.expand_more),
                            label: Text(
                              'Xem thêm ${r.outfits.length - _outfitPreview} '
                              'bộ đồ',
                            ),
                          ),
                        ),
                      ),
                    if (r.products.isNotEmpty)
                      _Header('Món đồ (${r.products.length})'),
                    for (final p in r.products)
                      ListTile(
                        leading: _thumb(p.mediaId),
                        // Two lines at most, like the lists (UX3-04).
                        title: Text(
                          p.product.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          [
                            // UX2-14: status helps avoid buying twice.
                            switch (p.product.purchaseStatus) {
                              'owned' => 'Đã có',
                              'ordered' => 'Đã đặt',
                              _ => 'Muốn mua',
                            },
                            formatVnd(p.product.referencePriceVnd),
                            if (p.product.isArchived) 'Đã ẩn',
                          ].join('  ·  '),
                        ),
                        onTap: () => context.push('/products/${p.product.id}'),
                      ),
                  ],
                );
              },
            ),
    );
  }

  Widget _thumb(String? mediaId) => SizedBox(
    width: 48,
    height: 48,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: MediaThumb(mediaId: mediaId),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Space.l, Space.l, Space.l, Space.s),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );
}
