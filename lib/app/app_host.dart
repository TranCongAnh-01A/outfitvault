import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/platform/document_bridge.dart';
import '../core/storage/dataset_paths.dart';
import '../core/storage/gc_controller.dart';
import '../features/backup/application/backup_providers.dart';
import '../features/backup/data/backup_service.dart';
import '../features/backup/data/backup_share_launcher.dart';
import '../features/backup/data/operation_mutex.dart';
import '../features/backup/data/restore_service.dart';
import 'app.dart';
import 'bootstrap.dart';
import 'recovery_error_app.dart';
import 'providers.dart';
import 'theme/theme_controller.dart';

/// Shown once after a restore (UX3-12: the old wording about "the latest
/// backup not made on this phone" puzzled people right after restoring).
const restoredNotice = 'Đã khôi phục xong.';

/// Owns the services of the active dataset and swaps them when a restore
/// changes the dataset. Sits **outside** every `ProviderScope`: a switch
/// removes the whole scope (so nothing keeps the old database), closes the
/// database, then builds a fresh scope for the new dataset.
class AppHost extends StatefulWidget {
  const AppHost({
    super.key,
    required this.paths,
    required this.initialDatasetId,
    required this.prefs,
  });

  final DatasetPaths paths;
  final String initialDatasetId;
  final SharedPreferences prefs;

  @override
  State<AppHost> createState() => AppHostState();
}

class AppHostState extends State<AppHost> implements DatasetSwitcher {
  final _gc = GcController();
  final _mutex = OperationMutex();
  AppServices? _services;
  BackupService? _backup;
  RestoreService? _restore;
  String? _activeId;
  String? _notice;
  var _generation = 0;
  var _failed = false;

  /// The services currently shown; null while switching.
  AppServices? get services => _services;

  @override
  void initState() {
    super.initState();
    _activeId = widget.initialDatasetId;
    _open(widget.initialDatasetId, notice: null)
        .then<void>((_) => unawaited(cleanTemporaryFilesAtStart()))
        .catchError((Object _) {
          if (mounted) setState(() => _failed = true);
        });
  }

  /// Leftover snapshots / unexported ZIPs from an earlier run can be tens of
  /// MB. Holds the shared mutex so a backup or restore started in the same
  /// moment cannot have its own temp files removed; when one already runs it
  /// skips (that operation cleans up itself). Errors are ignored.
  @visibleForTesting
  Future<void> cleanTemporaryFilesAtStart() async {
    final backup = _backup;
    if (backup == null || !_mutex.tryAcquire()) return;
    try {
      await backup.cleanTemporaryFiles();
    } on Object {
      // Best effort: a file that cannot be removed now goes next time.
    } finally {
      _mutex.release();
    }
  }

  /// The mutex shared by backup and restore (tests check it is not left held).
  @visibleForTesting
  OperationMutex get mutex => _mutex;

  Future<void> _open(String id, {required String? notice}) async {
    final s = await openServices(widget.paths, id, _gc);
    if (!mounted) {
      await s.db.close();
      return;
    }
    _backup = BackupService(
      paths: widget.paths,
      datasetId: id,
      db: s.db,
      gc: _gc,
      bridge: DocumentBridge(),
      shareLauncher: MethodChannelShareLauncher(),
      mutex: _mutex,
    );
    _restore = RestoreService(
      paths: widget.paths,
      gc: _gc,
      bridge: DocumentBridge(),
      switcher: this,
      mutex: _mutex,
    );
    setState(() {
      _failed = false;
      _services = s;
      _activeId = id;
      _notice = notice;
      _generation++;
    });
  }

  @override
  Future<void> closeActive() async {
    final s = _services;
    if (s == null) return;
    // Unmount the scope first so no provider or stream still uses the DB.
    setState(() => _services = null);
    await WidgetsBinding.instance.endOfFrame;
    await s.db.close();
  }

  @override
  Future<void> openDataset(String datasetId) async {
    final s = _services;
    if (s != null) await closeActive();
    final changed = datasetId != _activeId;
    // Throws when the dataset cannot be opened; the caller (RestoreService)
    // then rolls back and reopens the old one.
    try {
      await _open(datasetId, notice: changed ? restoredNotice : null);
    } on Object {
      // No scope is mounted now. Show the error screen instead of a spinner
      // that never ends; a later successful open (the rollback reopening the
      // old dataset) clears it.
      if (mounted) setState(() => _failed = true);
      rethrow;
    }
  }

  @override
  void dispose() {
    _services?.db.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = _services;
    if (s == null) {
      if (_failed) return const DataOpenErrorApp();
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }
    final backup = _backup!;
    final restore = _restore!;
    final notice = _notice;
    return ProviderScope(
      key: ValueKey('${s.datasetId}#$_generation'),
      overrides: [
        sharedPreferencesProvider.overrideWithValue(widget.prefs),
        servicesProvider.overrideWithValue(s),
        backupServiceProvider.overrideWithValue(backup),
        restoreServiceProvider.overrideWithValue(restore),
        appNoticeProvider.overrideWith((ref) => notice),
      ],
      child: _NoticeBridge(host: this, child: const OutfitVaultApp()),
    );
  }

  void Function(String)? _pushNotice;

  /// Shows [text] once in the running app's shell. Used when the screen that
  /// started a restore is already gone (the scope was rebuilt), e.g. to tell
  /// the user a failed restore left their data untouched.
  void showNotice(String text) {
    final push = _pushNotice;
    if (push != null) {
      push(text);
    } else {
      _notice = text;
    }
  }
}

/// Lives inside each scope and lets the host reach `appNoticeProvider`.
class _NoticeBridge extends ConsumerStatefulWidget {
  const _NoticeBridge({required this.host, required this.child});

  final AppHostState host;
  final Widget child;

  @override
  ConsumerState<_NoticeBridge> createState() => _NoticeBridgeState();
}

class _NoticeBridgeState extends ConsumerState<_NoticeBridge> {
  @override
  void initState() {
    super.initState();
    widget.host._pushNotice = (t) {
      if (mounted) ref.read(appNoticeProvider.notifier).state = t;
    };
  }

  @override
  void dispose() {
    widget.host._pushNotice = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
