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

/// Opens the active dataset (creating the first one on a clean install) and
/// starts the orphan sweep without blocking startup.
Future<AppServices> bootstrapServices() async {
  final dir = await getApplicationSupportDirectory();
  final paths = DatasetPaths(dir.path);
  final datasetId = await ActiveDatasetStore(paths).readOrCreate();
  final services = AppServices(
    paths: paths,
    datasetId: datasetId,
    db: openDatasetDatabase(paths, datasetId),
  );
  // Fire and forget: failures must not stop the app from opening.
  unawaited(services.gc.collect().then<void>((_) {}, onError: (Object _) {}));
  return services;
}
