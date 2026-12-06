import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/backup_service.dart';

/// The one [BackupService] of the running dataset (it owns the operation
/// mutex, so backup and restore must share this instance).
///
/// Bootstrap overrides it once the dataset is open:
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
