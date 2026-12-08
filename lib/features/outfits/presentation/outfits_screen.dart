import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/theme_controller.dart';
import '../../backup/application/backup_providers.dart';
import '../../backup/domain/backup_reminder.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/image_adjust_screen.dart';
import '../../../core/widgets/media_image.dart';
import '../data/outfit_repository.dart';

/// The Home "+" menu: new outfit or new item. PH-06: the button lives in the
/// shell's Scaffold (see `AppShell`), the one that shows SnackBars, so a
/// SnackBar lifts it instead of covering it.
Future<void> showAddMenu(BuildContext context) async {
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
  if (!context.mounted || choice == null) return;
  if (choice == 'outfit') {
    await context.push('/outfits/new');
  } else {
    final id = await context.push<String>('/products/new');
    if (context.mounted && id != null) await context.push('/products/$id');
  }
}

class OutfitsScreen extends ConsumerStatefulWidget {
  const OutfitsScreen({super.key});

  @override
  ConsumerState<OutfitsScreen> createState() => _OutfitsScreenState();
}

class _OutfitsScreenState extends ConsumerState<OutfitsScreen> {
  bool _onlyFavorites = false;

  @override
  Widget build(BuildContext context) {
    final outfits = ref.watch(outfitListProvider);
    return Scaffold(
      backgroundColor: Colors.transparent,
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
                  onPressed: () => context.push('/settings/backup'),
                  child: const Text('Khôi phục bản sao lưu'),
                ),
              ],
            );
          }
          final shown = _onlyFavorites
              ? items.where((e) => e.outfit.favorite).toList()
              : items;
          // One scroll view: the reminder and the chips scroll away with the
          // grid instead of holding a quarter of the screen (UX2-15).
          final theme = Theme.of(context);
          final tileWidth =
              (MediaQuery.sizeOf(context).width - 3 * Space.l) / 2;
          // Two title lines at the user's text size (UX2-21).
          final titleStyle = theme.textTheme.titleSmall!;
          // UX4-08: measured, not estimated — Vietnamese marks above and
          // below make two real lines taller than fontSize × height, and at
          // 160 % the title touched the card below.
          final titlePainter = TextPainter(
            text: TextSpan(text: 'Ẩy\nẨy', style: titleStyle),
            textDirection: TextDirection.ltr,
            textScaler: MediaQuery.textScalerOf(context),
            maxLines: 2,
          )..layout();
          final titleHeight = titlePainter.height + 4;
          titlePainter.dispose();
          return CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: BackupReminderBanner()),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Space.l,
                    vertical: Space.s,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: Space.s,
                      runSpacing: Space.xs,
                      children: [
                        ChoiceChip(
                          label: const Text('Tất cả'),
                          selected: !_onlyFavorites,
                          onSelected: (_) =>
                              setState(() => _onlyFavorites = false),
                        ),
                        ChoiceChip(
                          label: const Text('Yêu thích'),
                          selected: _onlyFavorites,
                          onSelected: (_) =>
                              setState(() => _onlyFavorites = true),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (shown.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.favorite_border,
                    title: 'Chưa có bộ đồ yêu thích',
                    message: 'Chạm hình trái tim trong bộ đồ để đánh dấu.',
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.l,
                    Space.s,
                    Space.l,
                    88,
                  ),
                  sliver: SliverGrid.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: Space.l,
                      crossAxisSpacing: Space.l,
                      // The picture is exactly 3:4, like the frame it was
                      // adjusted in (UX3-15).
                      mainAxisExtent:
                          tileWidth / outfitImageAspect + Space.s + titleHeight,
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
          AspectRatio(
            aspectRatio: outfitImageAspect,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  // UX4-07: the whole picture, like the detail screen. A
                  // picture adjusted in the 3:4 frame fills the card exactly;
                  // one kept as the original (landscape) is not cut to its
                  // middle 40 %.
                  child: ColoredBox(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: MediaThumb(
                      mediaId: item.coverMediaId,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                if (item.outfit.favorite)
                  const Positioned(
                    top: 8,
                    right: 8,
                    child: Icon(Icons.favorite, color: Colors.white, size: 22),
                  ),
                if (item.requiredTotal > 0)
                  Positioned(
                    left: 8,
                    bottom: 8,
                    child: _ProgressBadge(item: item),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Space.s),
          Text(
            item.outfit.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall,
          ),
        ],
      ),
    );
  }
}

/// `✓ Sẵn sàng` or `2/3 đã có` on the card (UX-18).
class _ProgressBadge extends StatelessWidget {
  const _ProgressBadge({required this.item});

  final OutfitListItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ready = item.readyToWear;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ready
            ? theme.colorScheme.tertiary
            : Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.s, vertical: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (ready) ...[
              const Icon(Icons.check, size: 14, color: Colors.white),
              const SizedBox(width: 2),
            ],
            Text(
              ready
                  ? 'Sẵn sàng'
                  : '${item.requiredOwned}/${item.requiredTotal} đã có',
              style: theme.textTheme.labelSmall?.copyWith(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

const _snoozeKey = 'backup_reminder_snoozed_until';

/// Light, dismissible reminder to back up (UX-17). Shown only when
/// [shouldRemindBackup] says so; "Để sau" hides it for a week.
class BackupReminderBanner extends ConsumerStatefulWidget {
  const BackupReminderBanner({super.key});

  @override
  ConsumerState<BackupReminderBanner> createState() =>
      _BackupReminderBannerState();
}

class _BackupReminderBannerState extends ConsumerState<BackupReminderBanner> {
  bool _hidden = false;

  DateTime? _snoozedUntil() {
    try {
      final ms = ref.read(sharedPreferencesProvider).getInt(_snoozeKey);
      return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
    } on Object {
      return null; // preferences unavailable: behave as not snoozed
    }
  }

  Future<void> _snooze() async {
    setState(() => _hidden = true);
    try {
      await ref
          .read(sharedPreferencesProvider)
          .setInt(
            _snoozeKey,
            DateTime.now().add(backupReminderSnooze).millisecondsSinceEpoch,
          );
    } on Object {
      // Hidden for this session anyway.
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_hidden) return const SizedBox.shrink();
    final overview = ref.watch(backupOverviewProvider).valueOrNull;
    if (overview == null) return const SizedBox.shrink();
    final show = shouldRemindBackup(
      status: overview.status,
      itemCount: overview.outfits + overview.products,
      now: DateTime.now(),
      snoozedUntil: _snoozedUntil(),
    );
    if (!show) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final never = overview.status.marker == null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.l, Space.s, Space.l, 0),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.m, Space.m, Space.s, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.cloud_upload_outlined,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: Space.s),
                  Expanded(
                    child: Text(
                      never
                          ? 'Dữ liệu chỉ nằm trên máy này và chưa được sao '
                                'lưu. Lưu một bản vào Drive để không mất khi '
                                'đổi máy hay gỡ app.'
                          : 'Có thay đổi chưa sao lưu từ lần trước. Lưu bản '
                                'mới để không mất dữ liệu.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(onPressed: _snooze, child: const Text('Để sau')),
                  TextButton(
                    onPressed: () async {
                      await context.push('/settings/backup');
                      if (mounted) ref.invalidate(backupOverviewProvider);
                    },
                    child: const Text('Sao lưu ngay'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
