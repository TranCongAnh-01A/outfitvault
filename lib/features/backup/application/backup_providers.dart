import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/backup_service.dart';
import '../data/restore_service.dart';

/// The one [BackupService] of the running dataset (it owns the operation
/// mutex, so backup and restore must share this instance).
///
/// `AppHost` (lib/app/app_host.dart) overrides it for each dataset scope:
/// ```dart
/// backupServiceProvider.overrideWithValue(BackupService(
///   paths: paths, datasetId: id, db: db, gc: gcController,
///   bridge: DocumentBridge(), shareLauncher: MethodChannelShareLauncher(),
/// ))
/// ```
final backupServiceProvider = Provider<BackupService>(
  (ref) => throw UnimplementedError(
    'backupServiceProvider must be overridden by bootstrap',
  ),
);

/// Numbers and status for the Backup screen. Invalidate after an export.
final backupOverviewProvider = FutureProvider.autoDispose<BackupOverview>(
  (ref) => ref.watch(backupServiceProvider).loadOverview(),
);

/// The restore side. Bootstrap overrides it with a [RestoreService] built on
/// the same `OperationMutex` as [backupServiceProvider]'s service and a
/// `DatasetSwitcher` that reopens the app on another dataset.
final restoreServiceProvider = Provider<RestoreService>(
  (ref) => throw UnimplementedError(
    'restoreServiceProvider must be overridden by bootstrap',
  ),
);

/// The verified backup the preview screen shows; null when none is staged.
final restorePreviewProvider = StateProvider<RestorePreview?>((ref) => null);
