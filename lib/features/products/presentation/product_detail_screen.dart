import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/link_actions.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/url_utils.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/media_image.dart';

Future<void> _rename(
  BuildContext context,
  WidgetRef ref,
  String id,
  String current,
) async {
  final name = await showDialog<String>(
    context: context,
    builder: (_) => _RenameDialog(initial: current),
  );
  if (name != null && context.mounted) {
    await guarded(
      context,
      () => ref.read(productRepositoryProvider).rename(id, name),
    );
  }
}

class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.initial});
  final String initial;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _c = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Sửa tên'),
    content: TextField(controller: _c, autofocus: true),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Hủy'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _c.text),
        child: const Text('Lưu'),
      ),
    ],
  );
}

class ProductDetailScreen extends ConsumerWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(productDetailProvider(productId));
    final item = async.valueOrNull;
    if (item == null) {
      return Scaffold(
        appBar: AppBar(),
        body: async.isLoading
            ? const Center(child: CircularProgressIndicator())
            : const EmptyState(
                icon: Icons.search_off,
                title: 'Không tìm thấy món đồ',
                message: 'Món này có thể đã bị xóa.',
              ),
      );
    }
    final repo = ref.read(productRepositoryProvider);
    final p = item.product;
    final theme = Theme.of(context);
    final host = item.url == null ? null : parseHttpUrl(item.url!);
    return Scaffold(
      appBar: AppBar(
        title: Text(p.title, overflow: TextOverflow.ellipsis),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) async {
              switch (v) {
                case 'edit':
                  await context.push('/products/$productId/edit');
                case 'copy':
                  final id = await guarded(
                    context,
                    () => repo.duplicate(productId),
                  );
                  if (id != null && context.mounted) {
                    await context.push('/products/$id');
                  }
                case 'archive':
                  await guarded(
                    context,
                    () => repo.setArchived(productId, !p.isArchived),
                  );
                case 'delete':
                  final n = item.outfitCount;
                  final ok = await confirm(
                    context,
                    title: 'Xóa món đồ “${p.title}”?',
                    message: n > 0
                        ? 'Món này đang dùng trong $n bộ đồ. Xóa xong, các vị trí đó sẽ để trống để bạn chọn lại.'
                        : 'Món này sẽ bị xóa khỏi thư viện.',
                    action: 'Xóa',
                  );
                  if (ok && context.mounted) {
                    await guarded(context, () => repo.delete(productId));
                    if (context.mounted) context.pop();
                  }
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'edit', child: Text('Sửa')),
              const PopupMenuItem(value: 'copy', child: Text('Tạo bản sao')),
              PopupMenuItem(
                value: 'archive',
                child: Text(p.isArchived ? 'Hiện lại' : 'Ẩn món này'),
              ),
              const PopupMenuItem(value: 'delete', child: Text('Xóa món')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(Space.l),
        children: [
          if (item.mediaId != null)
            GestureDetector(
              onTap: () => openImageViewer(context, item.mediaId!),
              child: SizedBox(
                height: 280,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: MediaThumb(mediaId: item.mediaId, fit: BoxFit.contain),
                ),
              ),
            )
          else
            // Compact, clearly an action rather than a failed image (UX-12).
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => context.push('/products/$productId/edit'),
              child: Container(
                height: 120,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: theme.colorScheme.outline),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 36,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: Space.s),
                    Text(
                      'Chưa có ảnh – chạm để thêm',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: Space.l),
          InkWell(
            onTap: () => _rename(context, ref, productId, p.title),
            child: Row(
              children: [
                Expanded(
                  child: Text(p.title, style: theme.textTheme.headlineSmall),
                ),
                const Icon(Icons.edit_outlined, size: 18),
              ],
            ),
          ),
          const SizedBox(height: Space.s),
          Text(
            formatVnd(p.referencePriceVnd),
            style: theme.textTheme.titleMedium,
          ),
          if (p.purchasePriceVnd != null || p.purchaseStatus != 'wishlist')
            Padding(
              padding: const EdgeInsets.only(top: Space.xs),
              child: Text(
                p.purchasePriceVnd == null
                    ? 'Giá đã mua: chưa nhập'
                    : 'Giá đã mua: ${formatVnd(p.purchasePriceVnd)}',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          if (p.isArchived)
            Padding(
              padding: const EdgeInsets.only(top: Space.s),
              child: Text(
                'Đang ẩn khỏi danh sách',
                style: theme.textTheme.bodySmall,
              ),
            ),
          const SizedBox(height: Space.l),
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 'wishlist', label: Text('Muốn mua')),
              ButtonSegment(value: 'ordered', label: Text('Đã đặt')),
              ButtonSegment(value: 'owned', label: Text('Đã có')),
            ],
            selected: {p.purchaseStatus},
            onSelectionChanged: (s) => guarded(
              context,
              () => repo.setPurchaseStatus(productId, s.first),
            ),
          ),
          const SizedBox(height: Space.l),
          if (host == null) ...[
            Text('Chưa thêm liên kết', style: theme.textTheme.bodyMedium),
            TextButton(
              onPressed: () => context.push('/products/$productId/edit'),
              child: const Text('Thêm link mua'),
            ),
          ] else ...[
            Text(hostLabel(host), style: theme.textTheme.bodySmall),
            const SizedBox(height: Space.s),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => openLink(context, item.url!),
                    icon: const Icon(Icons.open_in_new),
                    label: const Text('Mở link mua'),
                  ),
                ),
                const SizedBox(width: Space.s),
                OutlinedButton(
                  onPressed: () => copyLink(context, item.url!),
                  child: const Text('Sao chép'),
                ),
              ],
            ),
          ],
          const SizedBox(height: Space.l),
          Text(
            item.outfitCount == 0
                ? 'Chưa dùng trong bộ đồ nào'
                : 'Đang dùng trong ${item.outfitCount} bộ đồ',
            style: theme.textTheme.bodyMedium,
          ),
          if (p.notes != null) ...[
            const SizedBox(height: Space.l),
            Text(p.notes!),
          ],
        ],
      ),
    );
  }
}
