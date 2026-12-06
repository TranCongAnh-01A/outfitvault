import 'dart:async';

import 'package:path_provider/path_provider.dart';

import '../core/database/app_database.dart';
import '../core/database/connection.dart';
import '../core/database/media_dao.dart';
import '../core/storage/dataset_paths.dart';
import '../core/storage/gc_controller.dart';
import '../core/storage/media_gc.dart';
import '../core/storage/media_store.dart';
import '../core/storage/thumbnail_service.dart';
import '../features/backup/data/restore_journal.dart';

/// Per-dataset services shared by the whole app (one `GcController`, one
/// `MediaDao`; see lib/core/storage/CLAUDE.md).
class AppServices {
  AppServices({
    required this.paths,
    required this.datasetId,
    required this.db,
    GcController? gcController,
  }) : gcController = gcController ?? GcController() {
    mediaDao = MediaDao(db);
    mediaStore = MediaStore(paths: paths, datasetId: datasetId, dao: mediaDao);
    thumbnails = ThumbnailService(
      paths: paths,
      datasetId: datasetId,
      dao: mediaDao,
    );
    gc = MediaGarbageCollector(
      paths: paths,
      datasetId: datasetId,
      dao: mediaDao,
      controller: this.gcController,
      thumbnails: thumbnails,
    );
  }

  final DatasetPaths paths;
  final String datasetId;
  final AppDatabase db;
  final GcController gcController;
  late final MediaDao mediaDao;
  late final MediaStore mediaStore;
  late final ThumbnailService thumbnails;
  late final MediaGarbageCollector gc;
}

/// Opens [datasetId] and builds its services around the shared [gc]
/// controller. Runs one query first so a database that cannot be opened fails
/// here (the caller still holds its old state) rather than later in the UI.
/// The orphan sweep starts in the background and never blocks or fails.
Future<AppServices> openServices(
  DatasetPaths paths,
  String datasetId,
  GcController gc,
) async {
  final db = openDatasetDatabase(paths, datasetId);
  try {
    await db.currentRevision();
  } on Object {
    await db.close();
    rethrow;
  }
  final services = AppServices(
    paths: paths,
    datasetId: datasetId,
    db: db,
    gcController: gc,
  );
  unawaited(services.gc.collect().then<void>((_) {}, onError: (Object _) {}));
  return services;
}

/// Result of the start-up sequence.
class BootstrapResult {
  const BootstrapResult.ok(this.paths, this.datasetId) : needsAttention = false;
  const BootstrapResult.needsAttention(this.paths)
    : needsAttention = true,
      datasetId = null;

  final DatasetPaths paths;

  /// Active dataset id; null when [needsAttention].
  final String? datasetId;

  /// The restore journal or pointer cannot be trusted: the app must not open
  /// or create any dataset (see lib/features/backup/CLAUDE.md).
  final bool needsAttention;
}

/// Start-up order required by backup/restore: finish or undo an interrupted
/// restore, clean old datasets, then read (or create) the active one.
Future<BootstrapResult> bootstrap({DatasetPaths? paths}) async {
  final p =
      paths ?? DatasetPaths((await getApplicationSupportDirectory()).path);
  final outcome = await recoverInterruptedRestore(p);
  if (outcome == RecoveryOutcome.needsAttention) {
    return BootstrapResult.needsAttention(p);
  }
  try {
    await DatasetCleaner(p).cleanup();
  } on Object {
    // Cleaning is best effort; leftovers are retried at the next start.
  }
  final id = await ActiveDatasetStore(p).readOrCreate();
  return BootstrapResult.ok(p, id);
}
