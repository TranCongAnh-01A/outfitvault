import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/link_actions.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/url_utils.dart';
import '../../../core/utils/vnd_input_formatter.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/media_image.dart';
import '../../outfits/domain/slot_reuse.dart';
import '../../outfits/presentation/outfit_detail_screen.dart';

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

/// UX3-08: puts a product into an outfit from its own screen — pick the
/// outfit, then the position (an empty one with the same name is filled).
Future<void> _attachToOutfit(
  BuildContext context,
  WidgetRef ref,
  String productId,
  Set<String> usedIn, {
  String? categoryId,
}) async {
  final outfits = await ref.read(outfitListProvider.future);
  if (!context.mounted) return;
  if (outfits.isEmpty) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Chưa có bộ đồ nào. Hãy tạo bộ đồ trước.'),
        ),
      );
    return;
  }
  final outfitId = await showDialog<String>(
    context: context,
    builder: (ctx) => SimpleDialog(
      title: const Text('Gắn vào bộ đồ nào?'),
      children: [
        for (final o in outfits)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, o.outfit.id),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    o.outfit.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (usedIn.contains(o.outfit.id))
                  Padding(
                    padding: const EdgeInsets.only(left: Space.s),
                    child: Text(
                      'đã gắn',
                      style: TextStyle(
                        color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    ),
  );
  if (outfitId == null || !context.mounted) return;
  final detail = await ref.read(outfitDetailProvider(outfitId).future);
  if (detail == null || !context.mounted) return;
  // UX4-01: the same item twice in one outfit is almost always a slip.
  final already = [
    for (final s in detail.slots)
      if (s.productId == productId) s.label,
  ];
  if (already.isNotEmpty) {
    final again = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Món này đã có trong “${detail.outfit.title}”'),
        content: Text(
          'Đang ở vị trí “${already.first}”. Gắn thêm thì một món sẽ nằm '
          'ở hai vị trí của cùng bộ đồ.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Vẫn gắn thêm'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Thôi'),
          ),
        ],
      ),
    );
    if (again != true || !context.mounted) return;
  }
  final picked = await showDialog<SlotChoice>(
    context: context,
    builder: (_) => AddSlotDialog(
      existing: detail.slots,
      prompt: 'Chạm vị trí để gắn món vào “${detail.outfit.title}”:',
      confirmLabel: 'Gắn vào đây',
      allowEmpty: false,
      suggestedCategoryId: categoryId,
    ),
  );
  if (picked == null || !context.mounted) return;
  final label = picked.label.trim();
  final repo = ref.read(outfitRepositoryProvider);
  final reuse = reusableEmptySlot(detail.slots, label);
  // UX4-01: a position that already holds something is never doubled
  // silently: replace it, or add a second one on purpose.
  final filled = reuse == null ? filledSlotNamed(detail.slots, label) : null;
  var replace = false;
  if (filled != null) {
    if (filled.productId == productId) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Món này đã ở vị trí “${filled.label}”.')),
        );
      return;
    }
    final choice = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Vị trí “${filled.label}” đã có món'),
        content: Text(
          'Đang là “${filled.productTitle ?? 'một món khác'}”. '
          'Thay bằng món này, hay thêm một vị trí “${filled.label}” nữa?',
        ),
        // The safe choice is the prominent one: whoever tapped the chip by
        // mistake should not replace the item there with one more tap.
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Thay món'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Thêm vị trí ${filled.label} nữa'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
        ],
      ),
    );
    if (choice == null || !context.mounted) return;
    replace = choice;
  }
  final ok = await guarded(context, () async {
    if (reuse != null) {
      await repo.setSlotProduct(reuse.slotId, productId);
    } else if (replace) {
      await repo.setSlotProduct(filled!.slotId, productId);
    } else {
      await repo.addSlot(
        outfitId,
        label: label,
        categoryId: picked.categoryId,
        productId: productId,
      );
    }
    return true;
  });
  if (ok != true || !context.mounted) return;
  final router = GoRouter.of(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text('Đã gắn vào “${detail.outfit.title}”.'),
        persist: false,
        action: SnackBarAction(
          label: 'Xem',
          onPressed: () => router.push<void>('/outfits/$outfitId'),
        ),
      ),
    );
}

/// Outfits using a product (UX2-11).
final _outfitsUsingProvider = StreamProvider.autoDispose
    .family<List<({String id, String title, String? coverMediaId})>, String>(
      (ref, id) => ref.watch(outfitRepositoryProvider).watchUsingProduct(id),
    );

/// Asks what was paid (UX2-12). Returns null when cancelled, and
/// `(vnd: null)` when the field was cleared.
Future<({int? vnd})?> _askPaidPrice(BuildContext context, int? current) {
  return showDialog<({int? vnd})>(
    context: context,
    builder: (_) => _PaidPriceDialog(initial: current),
  );
}

class _PaidPriceDialog extends StatefulWidget {
  const _PaidPriceDialog({this.initial});
  final int? initial;

  @override
  State<_PaidPriceDialog> createState() => _PaidPriceDialogState();
}

class _PaidPriceDialogState extends State<_PaidPriceDialog> {
  late final _c = TextEditingController(
    text: groupVndDigits(widget.initial?.toString() ?? ''),
  );
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _submit() {
    final v = parseVnd(_c.text);
    if (v == -1) {
      setState(() => _error = priceErrorText);
      return;
    }
    Navigator.pop(context, (vnd: v));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Giá đã mua'),
    content: TextField(
      controller: _c,
      autofocus: true,
      keyboardType: TextInputType.number,
      inputFormatters: const [VndInputFormatter()],
      decoration: InputDecoration(
        labelText: 'Số tiền đã trả (đ)',
        helperText: 'Để trống nếu không nhớ.',
        errorText: _error,
      ),
      onSubmitted: (_) => _submit(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Hủy'),
      ),
      FilledButton(onPressed: _submit, child: const Text('Lưu')),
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
    final usedIn =
        ref.watch(_outfitsUsingProvider(productId)).valueOrNull ?? const [];
    return Scaffold(
      // The name is right below the picture; repeating it cut off in the bar
      // only took room (UX3-04).
      appBar: AppBar(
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
                    // Say what happened: the copy looks almost the same
                    // (UX3-17).
                    final router = GoRouter.of(context);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: const Text(
                            'Đã tạo bản sao. Bạn đang xem bản sao.',
                          ),
                          persist: false,
                          action: SnackBarAction(
                            label: 'Sửa',
                            onPressed: () =>
                                router.push<void>('/products/$id/edit'),
                          ),
                        ),
                      );
                    await context.push('/products/$id');
                  }
                case 'archive':
                  await guarded(
                    context,
                    () => repo.setArchived(productId, !p.isArchived),
                  );
                case 'delete':
                  final n = item.outfitCount;
                  // UX2-11: name the outfits that lose this item.
                  final names = usedIn.take(3).map((o) => '“${o.title}”');
                  final more = usedIn.length > 3
                      ? ' và ${usedIn.length - 3} bộ khác'
                      : '';
                  final ok = await confirm(
                    context,
                    title: 'Xóa món đồ “${p.title}”?',
                    message: n > 0
                        ? 'Món này đang dùng trong $n bộ đồ'
                              '${names.isEmpty ? '' : ': ${names.join(', ')}$more'}. '
                              'Xóa xong, các vị trí đó sẽ để trống để bạn chọn lại.'
                        : 'Món này sẽ bị xóa khỏi thư viện.',
                    action: 'Xóa',
                    destructive: true,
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
                  // Long shop names: a smaller size and at most four lines
                  // keep the status buttons in view (UX3-04).
                  child: Text(
                    p.title,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge,
                  ),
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
          // Below the status buttons, so they never move when the line
          // appears (UX2-12); tapping it edits the price in place.
          if (p.purchasePriceVnd != null || p.purchaseStatus != 'wishlist')
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                p.purchasePriceVnd == null
                    ? 'Giá đã mua: chưa nhập'
                    : 'Giá đã mua: ${formatVnd(p.purchasePriceVnd)}',
              ),
              subtitle: p.purchasePriceVnd == null
                  ? const Text('Chạm để nhập số tiền đã trả')
                  : null,
              trailing: const Icon(Icons.edit_outlined, size: 18),
              onTap: () async {
                final r = await _askPaidPrice(context, p.purchasePriceVnd);
                if (r != null && context.mounted) {
                  await guarded(
                    context,
                    () => repo.setPurchasePrice(productId, r.vnd),
                  );
                }
              },
            ),
          const SizedBox(height: Space.l),
          if (host == null) ...[
            Text('Chưa có link mua', style: theme.textTheme.bodyMedium),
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
          // UX4-13: the attach button sits on the header line, so it stays in
          // view however many outfits are listed below.
          Row(
            children: [
              Expanded(
                child: Text(
                  item.outfitCount == 0
                      ? 'Chưa dùng trong bộ đồ nào'
                      : 'Đang dùng trong ${item.outfitCount} bộ đồ',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              TextButton.icon(
                onPressed: () => _attachToOutfit(context, ref, productId, {
                  for (final o in usedIn) o.id,
                }, categoryId: p.categoryId),
                icon: const Icon(Icons.playlist_add),
                label: const Text('Gắn vào bộ đồ'),
              ),
            ],
          ),
          // UX2-11: which outfits, one tap away.
          for (final o in usedIn)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: SizedBox(
                width: 48,
                height: 48,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: MediaThumb(
                    mediaId: o.coverMediaId,
                    placeholderIcon: Icons.checkroom_outlined,
                  ),
                ),
              ),
              title: Text(
                o.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/outfits/${o.id}'),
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
