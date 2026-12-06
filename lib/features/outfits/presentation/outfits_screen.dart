import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/media_image.dart';
import '../data/outfit_repository.dart';

class OutfitsScreen extends ConsumerStatefulWidget {
  const OutfitsScreen({super.key});

  @override
  ConsumerState<OutfitsScreen> createState() => _OutfitsScreenState();
}

class _OutfitsScreenState extends ConsumerState<OutfitsScreen> {
  bool _onlyFavorites = false;

  Future<void> _showAddMenu() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.checkroom_outlined),
              title: const Text('Thêm bộ đồ'),
              onTap: () => Navigator.pop(ctx, 'outfit'),
            ),
            ListTile(
              leading: const Icon(Icons.add_shopping_cart_outlined),
              title: const Text('Thêm món đồ'),
              onTap: () => Navigator.pop(ctx, 'product'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;
    if (choice == 'outfit') {
      await context.push('/outfits/new');
    } else {
      final id = await context.push<String>('/products/new');
      if (mounted && id != null) await context.push('/products/$id');
    }
  }

  @override
  Widget build(BuildContext context) {
    final outfits = ref.watch(outfitListProvider);
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        tooltip: 'Thêm',
        onPressed: _showAddMenu,
        child: const Icon(Icons.add),
      ),
      body: outfits.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const EmptyState(
          icon: Icons.error_outline,
          title: 'Chưa đọc được dữ liệu',
          message:
              'Dữ liệu của bạn vẫn an toàn trên máy. Hãy đóng và mở lại ứng dụng.',
        ),
        data: (items) {
          if (items.isEmpty) {
            return EmptyState(
              icon: Icons.checkroom_outlined,
              title: 'Chưa có bộ đồ nào',
              message:
                  'Lưu ảnh bộ đồ bạn thích, rồi gắn các món đồ và link mua vào đó.',
              actions: [
                FilledButton(
                  onPressed: () => context.push('/outfits/new'),
                  child: const Text('Tạo bộ đồ đầu tiên'),
                ),
                OutlinedButton(
                  onPressed: () => showComingSoon(context),
                  child: const Text('Khôi phục bản sao lưu'),
                ),
              ],
            );
          }
          final shown = _onlyFavorites
              ? items.where((e) => e.outfit.favorite).toList()
              : items;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Space.l,
                  vertical: Space.s,
                ),
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Tất cả'),
                      selected: !_onlyFavorites,
                      onSelected: (_) => setState(() => _onlyFavorites = false),
                    ),
                    const SizedBox(width: Space.s),
                    ChoiceChip(
                      label: const Text('Yêu thích'),
                      selected: _onlyFavorites,
                      onSelected: (_) => setState(() => _onlyFavorites = true),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: shown.isEmpty
                    ? const EmptyState(
                        icon: Icons.favorite_border,
                        title: 'Chưa có bộ đồ yêu thích',
                        message: 'Chạm hình trái tim trong bộ đồ để đánh dấu.',
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(
                          Space.l,
                          Space.s,
                          Space.l,
                          88,
                        ),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: Space.l,
                              crossAxisSpacing: Space.l,
                              childAspectRatio: 0.66,
                            ),
                        itemCount: shown.length,
                        itemBuilder: (_, i) => _OutfitCard(item: shown[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _OutfitCard extends StatelessWidget {
  const _OutfitCard({required this.item});

  final OutfitListItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => context.push('/outfits/${item.outfit.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: MediaThumb(mediaId: item.coverMediaId),
                ),
                if (item.outfit.favorite)
                  const Positioned(
                    top: 8,
                    right: 8,
                    child: Icon(Icons.favorite, color: Colors.white, size: 22),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Space.s),
          Text(
            item.outfit.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall,
          ),
        ],
      ),
    );
  }
}
