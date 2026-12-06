import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../app/providers.dart';
import '../../../core/platform/share_bridge.dart';
import '../data/quick_add_draft_store.dart';
import '../data/quick_add_service.dart';

final shareBridgeProvider = Provider<ShareBridge>((ref) => ShareBridge());

/// Device metadata next to `control/`, outside every dataset.
final quickAddStoreProvider = Provider<QuickAddDraftStore>((ref) {
  final paths = ref.watch(servicesProvider).paths;
  return QuickAddDraftStore(p.join(paths.controlDir, 'quick_add.json'));
});

final quickAddServiceProvider = Provider<QuickAddService>(
  (ref) => QuickAddService(
    products: ref.watch(productRepositoryProvider),
    store: ref.watch(quickAddStoreProvider),
  ),
);
