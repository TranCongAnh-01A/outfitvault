// Debug-only entry point for trying backup and restore on a device before the
// real bootstrap wires them: build it under a DIFFERENT applicationId (see
// lib/features/backup/CLAUDE.md) so it never touches the real app's data:
//   flutter build apk --debug -t lib/features/backup/debug/backup_debug_main.dart
// Not referenced by main.dart, so it is not part of a release build.
//
// It also shows how bootstrap should implement `DatasetSwitcher`.
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/connection.dart';
import '../../../core/platform/document_bridge.dart';
import '../../../core/storage/dataset_paths.dart';
import '../../../core/storage/gc_controller.dart';
import '../application/backup_providers.dart';
import '../data/backup_service.dart';
import '../data/backup_share_launcher.dart';
import '../data/operation_mutex.dart';
import '../data/restore_journal.dart';
import '../data/restore_service.dart';
import '../presentation/backup_screen.dart';
import '../presentation/restore_preview_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final base = await getApplicationSupportDirectory();
  final paths = DatasetPaths(base.path);
  // Same order bootstrap must use: finish or undo an interrupted restore
  // first, then clean old datasets, then open the active one.
  final outcome = await recoverInterruptedRestore(paths);
  final removed = await DatasetCleaner(paths).cleanup();
  File('${base.path}/debug_recovery.log').writeAsStringSync(
    'recovery=${outcome.name} removed=${removed.length}\n',
    mode: FileMode.append,
  );
  final id = await ActiveDatasetStore(paths).readOrCreate();
  runApp(_DebugHost(paths: paths, initialId: id));
}

class _DebugHost extends StatefulWidget {
  const _DebugHost({required this.paths, required this.initialId});

  final DatasetPaths paths;
  final String initialId;

  @override
  State<_DebugHost> createState() => _DebugHostState();
}

class _DebugHostState extends State<_DebugHost> implements DatasetSwitcher {
  final _mutex = OperationMutex();
  late AppDatabase _db;
  late BackupService _backup;
  late RestoreService _restore;
  var _generation = 0;
  var _ready = false;
  late final GoRouter _router = GoRouter(
    initialLocation: '/outfits',
    routes: [
      GoRoute(
        path: '/outfits',
        builder: (_, _) => _Home(db: _db),
      ),
      GoRoute(
        path: '/settings/backup',
        builder: (_, _) => const BackupScreen(),
      ),
      GoRoute(
        path: '/settings/restore-preview',
        builder: (_, _) => const RestorePreviewScreen(),
      ),
    ],
  );

  @override
  void initState() {
    super.initState();
    _open(widget.initialId).then((_) => setState(() => _ready = true));
  }

  Future<void> _open(String id) async {
    final paths = widget.paths;
    _db = openDatasetDatabase(paths, id);
    // Sample data on a brand-new dataset so there is something to back up.
    final existing = await _db
        .customSelect('SELECT count(*) AS c FROM outfits')
        .getSingle();
    if (existing.read<int>('c') == 0 &&
        !File(paths.restoreInfoFile(id)).existsSync()) {
      await _seed(paths, id);
    }
    final gc = GcController();
    _backup = BackupService(
      paths: paths,
      datasetId: id,
      db: _db,
      gc: gc,
      bridge: DocumentBridge(),
      shareLauncher: MethodChannelShareLauncher(),
      mutex: _mutex,
    );
    _restore = RestoreService(
      paths: paths,
      gc: gc,
      bridge: DocumentBridge(),
      switcher: this,
      mutex: _mutex,
      phaseHook: _killHook(paths),
    );
  }

  /// Manual kill test: when `<root>/debug_stop_phase` names a RestorePhase the
  /// process dies right there, like a force-stop, with nothing rolled back.
  Future<void> Function(RestorePhase)? _killHook(DatasetPaths paths) {
    final f = File('${paths.root}/debug_stop_phase');
    return (phase) async {
      if (f.existsSync() && f.readAsStringSync().trim() == phase.name) {
        f.deleteSync();
        exit(9);
      }
    };
  }

  Future<void> _seed(DatasetPaths paths, String id) async {
    await _db.customStatement(
      'INSERT INTO outfits (id, title, search_key, created_at, updated_at) '
      "VALUES ('o1', 'Bộ thử', 'bo thu', 1, 1)",
    );
    for (var i = 0; i < 3; i++) {
      final bytes = Uint8List.fromList(
        List.generate(300000 + i, (k) => (k * 31 + i) & 255),
      );
      final rel = 'media/dbg$i.jpg';
      File(paths.resolveMedia(id, rel)).writeAsBytesSync(bytes);
      await _db.customStatement(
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
      await _db.customStatement(
        "INSERT INTO outfit_images VALUES ('i$i', 'o1', 'dbg$i', $i)",
      );
    }
  }

  // DatasetSwitcher: closes the open database, or opens another dataset and
  // rebuilds the provider scope (closing first makes a rollback reopen safe).

  @override
  Future<void> closeActive() => _db.close();

  @override
  Future<void> openDataset(String datasetId) async {
    await _db.close();
    await _open(datasetId);
    if (mounted) setState(() => _generation++);
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const MaterialApp(
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }
    return ProviderScope(
      key: ValueKey(_generation),
      overrides: [
        backupServiceProvider.overrideWithValue(_backup),
        restoreServiceProvider.overrideWithValue(_restore),
      ],
      child: MaterialApp.router(
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        routerConfig: _router,
      ),
    );
  }
}

class _Home extends StatelessWidget {
  const _Home({required this.db});

  final AppDatabase db;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Debug: dữ liệu hiện tại')),
      body: Center(
        child: FutureBuilder(
          future: db
              .customSelect(
                'SELECT (SELECT count(*) FROM outfits) AS o, '
                '(SELECT count(*) FROM media_assets) AS m, '
                '(SELECT group_concat("key") FROM app_settings) AS s',
              )
              .getSingle(),
          builder: (context, snap) {
            final r = snap.data;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  r == null
                      ? '…'
                      : 'HOME ${r.read<int>('o')} bộ đồ, ${r.read<int>('m')} '
                            'ảnh, cài đặt: ${r.read<String?>('s') ?? '-'}',
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => context.push('/settings/backup'),
                  child: const Text('Sao lưu & khôi phục'),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () async {
                    await db.customStatement(
                      'INSERT OR REPLACE INTO app_settings VALUES '
                      "('edited', '1')",
                    );
                    if (context.mounted) context.go('/outfits');
                  },
                  child: const Text('Sửa dữ liệu (thêm cài đặt)'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
