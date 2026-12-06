// Debug-only entry point for trying the Backup screen on a device before the
// real bootstrap wires it: `flutter run -t lib/features/backup/debug/backup_debug_main.dart`.
// Uses the debug app's own data folder (build it under a different applicationId so it never touches real app data), and
// is not referenced by main.dart, so it is not part of a release build.
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/database/connection.dart';
import '../../../core/platform/document_bridge.dart';
import '../../../core/storage/dataset_paths.dart';
import '../../../core/storage/gc_controller.dart';
import '../application/backup_providers.dart';
import '../data/backup_service.dart';
import '../data/backup_share_launcher.dart';
import '../presentation/backup_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final base = await getApplicationSupportDirectory();
  final paths = DatasetPaths(base.path);
  final id = await ActiveDatasetStore(paths).readOrCreate();
  final db = openDatasetDatabase(paths, id);

  // A little sample data on first run so there is something to back up.
  final existing = await db
      .customSelect('SELECT count(*) AS c FROM outfits')
      .getSingle();
  if (existing.read<int>('c') == 0) {
    await db.customStatement(
      'INSERT INTO outfits (id, title, search_key, created_at, updated_at) '
      "VALUES ('o1', 'Bộ thử', 'bo thu', 1, 1)",
    );
    for (var i = 0; i < 3; i++) {
      final bytes = Uint8List.fromList(
        List.generate(300000 + i, (k) => (k * 31 + i) & 255),
      );
      final rel = 'media/dbg$i.jpg';
      File(paths.resolveMedia(id, rel)).writeAsBytesSync(bytes);
      await db.customStatement(
        'INSERT INTO media_assets (id, relative_path, mime, byte_size, '
        'sha256, width, height, created_at) VALUES (?, ?, ?, ?, ?, 10, 10, 1)',
        [
          'dbg$i',
          rel,
          'image/jpeg',
          bytes.length,
          sha256.convert(bytes).toString(),
        ],
      );
      await db.customStatement(
        "INSERT INTO outfit_images VALUES ('i$i', 'o1', 'dbg$i', $i)",
      );
    }
  }

  final service = BackupService(
    paths: paths,
    datasetId: id,
    db: db,
    gc: GcController(),
    bridge: DocumentBridge(),
    shareLauncher: MethodChannelShareLauncher(),
  );
  runApp(
    ProviderScope(
      overrides: [backupServiceProvider.overrideWithValue(service)],
      child: MaterialApp(
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        home: const BackupScreen(),
      ),
    ),
  );
}
