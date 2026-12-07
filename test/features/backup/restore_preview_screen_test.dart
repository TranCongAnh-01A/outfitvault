import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/platform/document_bridge.dart';
import 'package:outfitvault/core/storage/dataset_paths.dart';
import 'package:outfitvault/core/storage/gc_controller.dart';
import 'package:outfitvault/features/backup/application/backup_providers.dart';
import 'package:outfitvault/features/backup/data/operation_mutex.dart';
import 'package:outfitvault/features/backup/data/restore_service.dart';
import 'package:outfitvault/features/backup/domain/backup_manifest.dart';
import 'package:outfitvault/features/backup/presentation/restore_preview_screen.dart';

import 'backup_screen_test.dart' show StubBackupService;

class _NoSwitch implements DatasetSwitcher {
  @override
  Future<void> closeActive() async {}
  @override
  Future<void> openDataset(String datasetId) async {}
}

/// Records what the screen asks for; never touches the disk.
class _StubRestore extends RestoreService {
  _StubRestore()
    : super(
        paths: DatasetPaths('unused'),
        gc: GcController(),
        bridge: DocumentBridge(),
        switcher: _NoSwitch(),
        mutex: OperationMutex(),
      );

  int applied = 0;
  int discarded = 0;

  @override
  Future<void> discard(RestorePreview preview) async => discarded++;

  @override
  Future<RestoreResult> apply(RestorePreview preview) async {
    applied++;
    return const RestoreResult(newDatasetId: 'n', oldDatasetId: 'o');
  }
}

RestorePreview _preview() => RestorePreview(
  token: 't',
  manifest: BackupManifest(
    formatVersion: 1,
    databaseSchemaVersion: 1,
    appVersion: '1.0.0',
    minAppVersion: '1.0.0',
    sourceDatasetId: 'src',
    dataRevision: 3,
    backupId: 'b',
    createdAtUtc: DateTime.utc(2026, 12, 1, 8),
    counts: const BackupCounts(outfits: 1, products: 2, media: 1),
    files: const [],
  ),
  totalBytes: 4096,
  stagingRoot: Directory('unused'),
  payloadDir: Directory('unused'),
);

void main() {
  late _StubRestore restore;
  late StubBackupService backup;

  setUp(() {
    restore = _StubRestore();
    backup = StubBackupService(); // device has 1 outfit, 2 products, 3 images
  });
  tearDown(() => backup.db.close());

  Future<void> pump(WidgetTester t) async {
    t.view.physicalSize = const Size(1080, 2400);
    t.view.devicePixelRatio = 2.6;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          backupServiceProvider.overrideWithValue(backup),
          restoreServiceProvider.overrideWithValue(restore),
          restorePreviewProvider.overrideWith((ref) => _preview()),
        ],
        child: const MaterialApp(home: RestorePreviewScreen()),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('UX-01: nói rõ dữ liệu đang có và còn lại sau khôi phục', (
    t,
  ) async {
    await pump(t);
    expect(find.text('Máy đang có: 1 bộ đồ · 2 món · 3 ảnh'), findsOneWidget);
    expect(
      find.text('Sau khi khôi phục chỉ còn: 1 bộ đồ · 2 món · 1 ảnh'),
      findsOneWidget,
    );
  });

  testWidgets('UX-01: nút an toàn là nút chính, thay thế là nút viền', (
    t,
  ) async {
    await pump(t);
    expect(
      find.widgetWithText(FilledButton, 'Hủy, giữ dữ liệu hiện tại'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(OutlinedButton, 'Thay thế dữ liệu hiện tại…'),
      findsOneWidget,
    );
  });

  testWidgets('UX-01: hộp xác nhận nêu số lượng, "Không" không thay gì', (
    t,
  ) async {
    await pump(t);
    await t.tap(find.text('Thay thế dữ liệu hiện tại…'));
    await t.pumpAndSettle();
    expect(find.text('Thay thế dữ liệu hiện tại?'), findsOneWidget);
    expect(
      find.textContaining('Toàn bộ 1 bộ đồ · 2 món · 3 ảnh đang có'),
      findsOneWidget,
    );
    // The prominent dialog button keeps the data.
    await t.tap(find.widgetWithText(FilledButton, 'Không, giữ lại'));
    await t.pumpAndSettle();
    expect(restore.applied, 0);

    await t.tap(find.text('Thay thế dữ liệu hiện tại…'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(TextButton, 'Thay thế'));
    await t.pumpAndSettle();
    expect(restore.applied, 1);
  });

  testWidgets('UX-01: số lượng trên máy được đếm lại khi mở xem trước', (
    t,
  ) async {
    // Counts already cached by the Backup screen (kept alive by a listener).
    final container = ProviderContainer(
      overrides: [
        backupServiceProvider.overrideWithValue(backup),
        restoreServiceProvider.overrideWithValue(restore),
        restorePreviewProvider.overrideWith((ref) => _preview()),
      ],
    );
    addTearDown(container.dispose);
    final sub = container.listen(backupOverviewProvider, (_, _) {});
    addTearDown(sub.close);
    await t.runAsync(() => container.read(backupOverviewProvider.future));
    expect(backup.overviewLoads, 1);

    await t.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: RestorePreviewScreen()),
      ),
    );
    await t.pumpAndSettle();
    expect(backup.overviewLoads, 2);
  });
}
