import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/link_actions.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/media_image.dart';
import '../data/outfit_repository.dart';
import '../domain/outfit_metrics.dart';
import '../domain/slot_reuse.dart';

class OutfitDetailScreen extends ConsumerWidget {
  const OutfitDetailScreen({super.key, required this.outfitId});

  final String outfitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(outfitDetailProvider(outfitId));
    final detail = async.valueOrNull;
    if (detail == null) {
      return Scaffold(
        appBar: AppBar(),
        body: async.isLoading
            ? const Center(child: CircularProgressIndicator())
            : const EmptyState(
                icon: Icons.search_off,
                title: 'Không tìm thấy bộ đồ',
                message: 'Bộ đồ này có thể đã bị xóa.',
              ),
      );
    }
    final repo = ref.read(outfitRepositoryProvider);
    final outfit = detail.outfit;
    return Scaffold(
      appBar: AppBar(
        title: Text(outfit.title, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: outfit.favorite ? 'Bỏ yêu thích' : 'Yêu thích',
            icon: Icon(
              outfit.favorite ? Icons.favorite : Icons.favorite_border,
            ),
            onPressed: () => guarded(
              context,
              () => repo.setFavorite(outfitId, !outfit.favorite),
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'edit') {
                await context.push('/outfits/$outfitId/edit');
              } else if (v == 'delete') {
                final ok = await confirm(
                  context,
                  title: 'Xóa bộ đồ “${outfit.title}”?',
                  message:
                      'Các món đồ trong thư viện vẫn được giữ lại. Ảnh bộ đồ sẽ bị xóa khi không còn nơi nào dùng.',
                  action: 'Xóa',
                  destructive: true,
                );
                if (ok && context.mounted) {
                  await guarded(context, () => repo.delete(outfitId));
                  if (context.mounted) context.pop();
                }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Sửa')),
              PopupMenuItem(value: 'delete', child: Text('Xóa bộ đồ')),
            ],
          ),
        ],
      ),
      body: ListView(
        // Keep the last button clear of the gesture bar (UX-05).
        padding: EdgeInsets.only(
          bottom: Space.xxl + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          if (detail.coverMediaId != null)
            GestureDetector(
              onTap: () => openImageViewer(context, detail.coverMediaId!),
              child: SizedBox(
                // ~30% of the screen so the item list stays in view (UX-05).
                height: (MediaQuery.sizeOf(context).height * 0.3).clamp(
                  140.0,
                  320.0,
                ),
                child: MediaThumb(
                  mediaId: detail.coverMediaId,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          _MetricsBlock(
            metrics: OutfitMetrics.fromSlots(detail.slots),
            hasSlots: detail.slots.isNotEmpty,
          ),
          if (outfit.notes != null || outfit.sourceUrl != null)
            Padding(
              padding: const EdgeInsets.all(Space.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (outfit.notes != null) Text(outfit.notes!),
                  if (outfit.sourceUrl != null)
                    TextButton.icon(
                      onPressed: () => openLink(context, outfit.sourceUrl!),
                      icon: const Icon(Icons.open_in_new, size: 18),
                      label: const Text('Mở nguồn cảm hứng'),
                    ),
                ],
              ),
            ),
          const Divider(height: 1),
          for (var i = 0; i < detail.slots.length; i++)
            _SlotTile(
              outfitId: outfitId,
              slot: detail.slots[i],
              isFirst: i == 0,
              isLast: i == detail.slots.length - 1,
            ),
          Padding(
            padding: const EdgeInsets.all(Space.l),
            child: OutlinedButton.icon(
              onPressed: () => _addSlot(context, ref, detail.slots),
              icon: const Icon(Icons.add),
              label: const Text('Thêm món đồ'),
            ),
          ),
        ],
      ),
    );
  }

  /// UX2-02: nothing is created until the user picks a product (Back in the
  /// picker cancels), or explicitly asks for an empty position. An empty
  /// position with the same name is filled instead of adding a second one.
  Future<void> _addSlot(
    BuildContext context,
    WidgetRef ref,
    List<SlotView> slots,
  ) async {
    final picked = await showDialog<SlotChoice>(
      context: context,
      builder: (_) => AddSlotDialog(existing: slots),
    );
    if (picked == null || !context.mounted) return;
    final label = picked.label.trim().isEmpty ? 'Món đồ' : picked.label.trim();
    final repo = ref.read(outfitRepositoryProvider);
    final reuse = reusableEmptySlot(slots, label);
    if (picked.emptyOnly) {
      if (reuse != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('Đã có vị trí “${reuse.label}” đang trống.'),
            ),
          );
        return;
      }
      await guarded(
        context,
        () =>
            repo.addSlot(outfitId, label: label, categoryId: picked.categoryId),
      );
      return;
    }
    if (reuse != null) {
      await pickProductForSlot(context, ref, reuse.slotId, reuse.label);
      return;
    }
    final productId = await context.push<String>(
      '/products/pick',
      extra: label,
    );
    if (productId == null || !context.mounted) return;
    await guarded(
      context,
      () => repo.addSlot(
        outfitId,
        label: label,
        categoryId: picked.categoryId,
        productId: productId,
      ),
    );
  }
}

/// What the "Thêm món đồ" dialog returns.
typedef SlotChoice = ({String label, String? categoryId, bool emptyOnly});

class AddSlotDialog extends ConsumerStatefulWidget {
  const AddSlotDialog({
    super.key,
    this.existing = const [],
    this.prompt = 'Chạm một vị trí để chọn món đồ ngay:',
    this.confirmLabel = 'Chọn món đồ',
    this.allowEmpty = true,
    this.suggestedCategoryId,
  });

  /// Category of the item being placed: its chip is shown first and marked
  /// (UX4-01).
  final String? suggestedCategoryId;

  /// Positions the outfit already has, marked on the chips (UX2-02).
  final List<SlotView> existing;

  /// Line above the chips and the main button; the product detail screen
  /// uses this dialog to attach a product it already has (UX3-08).
  final String prompt;
  final String confirmLabel;

  /// Shows "Chỉ tạo vị trí trống".
  final bool allowEmpty;

  @override
  ConsumerState<AddSlotDialog> createState() => _AddSlotDialogState();
}

class _AddSlotDialogState extends ConsumerState<AddSlotDialog> {
  final _controller = TextEditingController();

  /// The buttons below the field need a typed name; the chips above already
  /// go straight to the picker (UX3-09: no position called "Món đồ").
  bool get _named => _controller.text.trim().isNotEmpty;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// "đã có món" / "đang trống" for a category already used as a position.
  String? _hint(String name) {
    final same = [
      for (final s in widget.existing)
        if (sameSlotLabel(s.label, name)) s,
    ];
    if (same.isEmpty) return null;
    return same.any((s) => !s.hasProduct) ? 'đang trống' : 'đã có món';
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider).valueOrNull ?? const [];
    // The item's own category goes first (UX4-01).
    final ordered = [
      ...categories.where((c) => c.id == widget.suggestedCategoryId),
      ...categories.where((c) => c.id != widget.suggestedCategoryId),
    ];
    return AlertDialog(
      title: const Text('Món đồ ở vị trí nào?'),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.prompt),
          const SizedBox(height: Space.s),
          Wrap(
            spacing: Space.s,
            children: [
              for (final c in ordered)
                ActionChip(
                  // UX4-01: a filled position is a dot, not a check mark —
                  // a check read as "already selected".
                  avatar: c.id == widget.suggestedCategoryId
                      ? const Icon(Icons.auto_awesome, size: 18)
                      : _hint(c.name) == null
                      ? null
                      : Icon(
                          _hint(c.name) == 'đang trống'
                              ? Icons.radio_button_unchecked
                              : Icons.lens,
                          size: 14,
                        ),
                  backgroundColor: c.id == widget.suggestedCategoryId
                      ? Theme.of(context).colorScheme.secondaryContainer
                      : null,
                  label: Text(
                    _hint(c.name) == null
                        ? c.name
                        : '${c.name} (${_hint(c.name)})',
                  ),
                  onPressed: () => Navigator.pop(context, (
                    label: c.name,
                    categoryId: c.id,
                    emptyOnly: false,
                  )),
                ),
            ],
          ),
          const SizedBox(height: Space.m),
          TextField(
            controller: _controller,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Hoặc gõ tên vị trí khác',
              hintText: 'Ví dụ: Áo ngoài, Túi',
              helperText: 'Gõ tên rồi bấm ${widget.confirmLabel}.',
            ),
          ),
          if (widget.allowEmpty) ...[
            const SizedBox(height: Space.s),
            // A separate, explicit choice: Back in the picker never leaves an
            // empty row behind (UX2-02).
            TextButton.icon(
              onPressed: !_named
                  ? null
                  : () => Navigator.pop(context, (
                      label: _controller.text,
                      categoryId: null,
                      emptyOnly: true,
                    )),
              icon: const Icon(Icons.add_box_outlined, size: 18),
              label: const Text('Chỉ tạo vị trí trống'),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: !_named
              ? null
              : () => Navigator.pop(context, (
                  label: _controller.text,
                  categoryId: null,
                  emptyOnly: false,
                )),
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

/// Opens the product picker and stores the choice in [slotId].
Future<void> pickProductForSlot(
  BuildContext context,
  WidgetRef ref,
  String slotId,
  String slotLabel,
) async {
  final productId = await context.push<String>(
    '/products/pick',
    extra: slotLabel,
  );
  if (productId != null && context.mounted) {
    await guarded(
      context,
      () =>
          ref.read(outfitRepositoryProvider).setSlotProduct(slotId, productId),
    );
  }
}

class _MetricsBlock extends StatelessWidget {
  const _MetricsBlock({required this.metrics, required this.hasSlots});

  final OutfitMetrics metrics;

  /// A new outfit has no items yet: say that plainly (UX3-18).
  final bool hasSlots;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final m = metrics;
    final lines = <String>[
      if (m.wishlistVnd > 0) 'Còn muốn mua: ${formatVnd(m.wishlistVnd)}',
      if (m.orderedVnd > 0) 'Đã đặt: ${formatVnd(m.orderedVnd)}',
      if (m.totalReferenceVnd > 0 || m.unknownPriceCount > 0)
        'Tổng giá tham khảo: ${formatVnd(m.totalReferenceVnd)}'
            '${m.unknownPriceCount > 0 ? ' · ${m.unknownPriceCount} món chưa có giá' : ''}',
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.l, Space.l, Space.l, Space.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final l in lines) Text(l, style: theme.textTheme.bodyMedium),
          const SizedBox(height: Space.xs),
          if (!m.hasRequired)
            Text(
              hasSlots
                  ? 'Chưa có món bắt buộc'
                  : 'Chưa có món nào. Bấm Thêm món đồ ở dưới.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else ...[
            Text(
              'Đã có ${m.requiredOwned}/${m.requiredTotal} món đồ bắt buộc',
              style: theme.textTheme.bodyMedium,
            ),
            if (m.readyToWear)
              Padding(
                padding: const EdgeInsets.only(top: Space.s),
                child: Chip(
                  avatar: Icon(
                    Icons.check_circle,
                    color: theme.colorScheme.tertiary,
                  ),
                  label: const Text('Sẵn sàng để mặc'),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _SlotTile extends ConsumerWidget {
  const _SlotTile({
    required this.outfitId,
    required this.slot,
    required this.isFirst,
    required this.isLast,
  });

  final String outfitId;
  final SlotView slot;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(outfitRepositoryProvider);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final onTap = slot.hasProduct
        ? () => context.push('/products/${slot.productId}')
        : () => pickProductForSlot(context, ref, slot.slotId, slot.label);
    // Name may be cut; the price never is (UX-08): it sits on its own row,
    // full width, with the status chip that changes in place (UX-03).
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.l, Space.m, Space.xs, Space.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 48,
                  height: 48,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: MediaThumb(
                      mediaId: slot.mediaId,
                      placeholderIcon: slot.hasProduct
                          ? Icons.checkroom_outlined
                          : Icons.add,
                    ),
                  ),
                ),
                const SizedBox(width: Space.l),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        slot.isRequired
                            ? slot.label
                            : '${slot.label} (không bắt buộc)',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: muted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        slot.hasProduct
                            ? slot.productTitle ?? ''
                            : 'Chưa chọn món đồ, chạm để chọn',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: slot.hasProduct
                            ? theme.textTheme.bodyLarge
                            : theme.textTheme.bodyMedium?.copyWith(
                                color: muted,
                              ),
                      ),
                    ],
                  ),
                ),
                _trailing(context, ref, repo),
              ],
            ),
            if (slot.hasProduct)
              Padding(
                padding: const EdgeInsets.only(
                  left: 48 + Space.l,
                  right: Space.m,
                  top: Space.xs,
                ),
                child: Wrap(
                  spacing: Space.m,
                  runSpacing: Space.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      formatVnd(slot.referencePriceVnd),
                      softWrap: false,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    StatusChip(
                      productId: slot.productId!,
                      status: slot.purchaseStatus ?? 'wishlist',
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _trailing(BuildContext context, WidgetRef ref, OutfitRepository repo) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (slot.url != null)
          IconButton(
            tooltip: 'Mở link mua',
            icon: const Icon(Icons.open_in_new),
            onPressed: () => openLink(context, slot.url!),
          ),
        PopupMenuButton<String>(
          tooltip: 'Tùy chọn',
          onSelected: (v) async {
            switch (v) {
              case 'pick':
                await pickProductForSlot(context, ref, slot.slotId, slot.label);
              case 'clear':
                await guarded(
                  context,
                  () => repo.setSlotProduct(slot.slotId, null),
                );
              case 'required':
                await guarded(
                  context,
                  () => repo.setRequired(slot.slotId, !slot.isRequired),
                );
              case 'up':
                await guarded(
                  context,
                  () => repo.moveSlot(outfitId, slot.slotId, -1),
                );
              case 'down':
                await guarded(
                  context,
                  () => repo.moveSlot(outfitId, slot.slotId, 1),
                );
              case 'rename':
                final name = await _askSlotName(context, slot.label);
                if (name != null && context.mounted) {
                  await guarded(
                    context,
                    () => repo.renameSlot(slot.slotId, name),
                  );
                }
              case 'delete':
                // UX2-06: a position with an item asks first.
                if (slot.hasProduct) {
                  final ok = await confirm(
                    context,
                    title: 'Xóa vị trí “${slot.label}”?',
                    message:
                        'Món “${slot.productTitle ?? ''}” chỉ được bỏ khỏi bộ đồ '
                        'này, vẫn còn trong thư viện.',
                    action: 'Xóa vị trí',
                    destructive: true,
                  );
                  if (!ok || !context.mounted) return;
                }
                await guarded(context, () => repo.deleteSlot(slot.slotId));
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(
              value: 'pick',
              child: Text(slot.hasProduct ? 'Đổi món đồ' : 'Chọn món đồ'),
            ),
            if (slot.hasProduct)
              const PopupMenuItem(
                value: 'clear',
                child: Text('Bỏ món đồ khỏi vị trí này'),
              ),
            PopupMenuItem(
              value: 'required',
              child: Text(
                slot.isRequired ? 'Đặt là không bắt buộc' : 'Đặt là bắt buộc',
              ),
            ),
            const PopupMenuItem(value: 'rename', child: Text('Đổi tên vị trí')),
            if (!isFirst)
              const PopupMenuItem(value: 'up', child: Text('Chuyển lên')),
            if (!isLast)
              const PopupMenuItem(value: 'down', child: Text('Chuyển xuống')),
            const PopupMenuDivider(),
            PopupMenuItem(
              value: 'delete',
              child: Text(
                'Xóa vị trí',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Purchase status of a product as a small chip; tapping it changes the
/// status in place (UX-03). Shared product: the change shows in every outfit.
class StatusChip extends ConsumerWidget {
  const StatusChip({super.key, required this.productId, required this.status});

  final String productId;
  final String status;

  static const labels = {
    'wishlist': 'Muốn mua',
    'ordered': 'Đã đặt',
    'owned': 'Đã có',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final owned = status == 'owned';
    final color = owned
        ? theme.colorScheme.tertiary
        : theme.colorScheme.onSurfaceVariant;
    return PopupMenuButton<String>(
      tooltip: 'Đổi trạng thái',
      initialValue: status,
      onSelected: (v) => guarded(
        context,
        () =>
            ref.read(productRepositoryProvider).setPurchaseStatus(productId, v),
      ),
      itemBuilder: (_) => [
        for (final e in labels.entries)
          PopupMenuItem(value: e.key, child: Text(e.value)),
      ],
      child: ConstrainedBox(
        // 48dp touch target around a compact chip.
        constraints: const BoxConstraints(minHeight: 40),
        child: Center(
          widthFactor: 1,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.s,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: color),
              color: owned ? color.withValues(alpha: 0.12) : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  owned ? Icons.check_circle : Icons.shopping_bag_outlined,
                  size: 16,
                  color: color,
                ),
                const SizedBox(width: Space.xs),
                Flexible(
                  child: Text(
                    labels[status] ?? 'Muốn mua',
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(color: color),
                  ),
                ),
                Icon(Icons.arrow_drop_down, size: 18, color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Asks for a new position name (UX2-20); null when cancelled.
Future<String?> _askSlotName(BuildContext context, String current) {
  final controller = TextEditingController(text: current);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Đổi tên vị trí'),
      content: TextField(
        controller: controller,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Tên vị trí'),
        onSubmitted: (v) => Navigator.pop(ctx, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, controller.text),
          child: const Text('Lưu'),
        ),
      ],
    ),
  );
  // The controller is left to GC: disposing it here would race the
  // dialog's exit animation, which still reads it.
}
