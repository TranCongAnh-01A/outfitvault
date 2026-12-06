import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/app/app.dart';
import 'package:outfitvault/app/app_host.dart';
import 'package:outfitvault/core/database/connection.dart';
import 'package:outfitvault/core/storage/dataset_paths.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late Directory tmp;
  late DatasetPaths paths;
  late SharedPreferences prefs;

  /// Pumps a bounded number of frames with real time in between (real DB
  /// reads keep a spinner animating, so pumpAndSettle would never return).
  Future<void> frames(WidgetTester t, int n) async {
    for (var i = 0; i < n; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  AppHostState host(WidgetTester t) =>
      t.state<AppHostState>(find.byType(AppHost));

  /// Runs a host operation that needs frames (closeActive waits for the end
  /// of a frame) and returns the error it threw, if any.
  Future<Object?> run(WidgetTester t, Future<void> Function() op) async {
    Object? error;
    var done = false;
    unawaited(
      op().then<void>(
        (_) => done = true,
        onError: (Object e) {
          error = e;
          done = true;
        },
      ),
    );
    for (var i = 0; i < 100 && !done; i++) {
      await frames(t, 1);
    }
    expect(done, isTrue, reason: 'operation did not finish');
    return error;
  }

  Future<void> pumpHost(WidgetTester t) async {
    t.view.physicalSize = const Size(1080, 2400);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.runAsync(() async {
      tmp = Directory.systemTemp.createTempSync('ov_host');
      paths = DatasetPaths(tmp.path);
      await paths.ensureBaseDirs();
      await ActiveDatasetStore(paths).write('one');
      for (final id in ['one', 'two']) {
        await paths.ensureDatasetDirs(id);
        final db = openDatasetDatabase(paths, id);
        await db.customSelect('SELECT 1').get();
        await db.close();
      }
      File(p.join(paths.exportTmpDir, 'stale.zip'))
        ..createSync(recursive: true)
        ..writeAsBytesSync([1, 2, 3]);
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });
    await t.pumpWidget(
      AppHost(paths: paths, initialDatasetId: 'one', prefs: prefs),
    );
    for (var i = 0; i < 100; i++) {
      await frames(t, 1);
      if (host(t).services != null) break;
    }
    await frames(t, 5);
  }

  Future<void> finish(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(milliseconds: 10));
    await t.runAsync(() async => tmp.deleteSync(recursive: true));
  }

  testWidgets('closeActive removes the scope and closes the database', (
    t,
  ) async {
    await pumpHost(t);
    expect(find.byType(OutfitVaultApp), findsOneWidget);
    final db = host(t).services!.db;
    expect(await run(t, () => host(t).closeActive()), isNull);
    expect(find.byType(OutfitVaultApp), findsNothing);
    expect(host(t).services, isNull);
    Object? error;
    await t.runAsync(() async {
      try {
        await db.customSelect('SELECT 1').get();
      } on Object catch (e) {
        error = e;
      }
    });
    expect(error, isNotNull);
    await finish(t);
  });

  testWidgets('openDataset builds a new scope for the new id and notifies', (
    t,
  ) async {
    await pumpHost(t);
    expect(host(t).services!.datasetId, 'one');
    expect(await run(t, () => host(t).openDataset('two')), isNull);
    await frames(t, 5);
    expect(find.byType(OutfitVaultApp), findsOneWidget);
    expect(host(t).services!.datasetId, 'two');
    expect(find.text(restoredNotice), findsOneWidget);
    await finish(t);
  });

  testWidgets('openDataset failure rethrows and leaves no stale scope', (
    t,
  ) async {
    await pumpHost(t);
    expect(await run(t, () => host(t).openDataset('bad/id')), isNotNull);
    // The old database was closed first; nothing shows a scope that points at
    // a closed database.
    expect(find.byType(OutfitVaultApp), findsNothing);
    expect(host(t).services, isNull);
    // The restore service then reopens the old dataset (rollback).
    expect(await run(t, () => host(t).openDataset('one')), isNull);
    await frames(t, 5);
    expect(find.byType(OutfitVaultApp), findsOneWidget);
    expect(find.text(restoredNotice), findsNothing);
    await finish(t);
  });

  testWidgets('shows an error screen, not a spinner, when no dataset opens', (
    t,
  ) async {
    await pumpHost(t);
    // Restore failed and the rollback could not reopen the old dataset either.
    expect(await run(t, () => host(t).openDataset('bad/id')), isNotNull);
    await frames(t, 3);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Chưa mở được dữ liệu'), findsOneWidget);
    expect(find.textContaining('vẫn còn'), findsOneWidget);
    // A later successful open clears the error screen.
    expect(await run(t, () => host(t).openDataset('one')), isNull);
    await frames(t, 5);
    expect(find.text('Chưa mở được dữ liệu'), findsNothing);
    expect(find.byType(OutfitVaultApp), findsOneWidget);
    await finish(t);
  });

  testWidgets('start-up removes leftover export temp files', (t) async {
    await pumpHost(t);
    await frames(t, 5);
    expect(File(p.join(paths.exportTmpDir, 'stale.zip')).existsSync(), isFalse);
    // The clean-up held the shared lock and gave it back.
    expect(host(t).mutex.isHeld, isFalse);
    await finish(t);
  });

  testWidgets('start-up clean-up skips while a backup or restore runs', (
    t,
  ) async {
    await pumpHost(t);
    final mutex = host(t).mutex;
    // Simulate an operation already holding the lock, then a leftover file.
    expect(mutex.tryAcquire(), isTrue);
    final stale = File(p.join(paths.exportTmpDir, 'in_use.zip'));
    await t.runAsync(() async => stale.writeAsBytes([1]));
    expect(await run(t, () => host(t).cleanTemporaryFilesAtStart()), isNull);
    expect(stale.existsSync(), isTrue);
    expect(mutex.isHeld, isTrue);
    mutex.release();
    await finish(t);
  });
}
