import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/database/connection.dart';
import 'package:outfitvault/core/platform/document_bridge.dart';
import 'package:outfitvault/core/storage/dataset_paths.dart';
import 'package:outfitvault/core/storage/gc_controller.dart';
import 'package:outfitvault/features/backup/application/backup_providers.dart';
import 'package:outfitvault/features/backup/data/backup_service.dart';
import 'package:outfitvault/features/backup/data/export_marker.dart';
import 'package:outfitvault/features/backup/domain/backup_failure.dart';
import 'package:outfitvault/features/backup/presentation/backup_screen.dart';

/// A service with scripted answers: the screen logic is tested without real
/// IO (service behaviour has its own tests in backup_service_test.dart).
class StubBackupService extends BackupService {
  StubBackupService()
    : super(
        paths: DatasetPaths('unused'),
        datasetId: 'stub',
        db: openInMemoryDatabase(),
        gc: GcController(),
        bridge: DocumentBridge(),
      );

  BackupState state = BackupState.neverBackedUp;
  Object? error;
  bool cancelled = false;

  int overviewLoads = 0;

  @override
  Future<BackupOverview> loadOverview() async => _overview(++overviewLoads);

  BackupOverview _overview(int _) => BackupOverview(
    outfits: 1,
    products: 2,
    images: 3,
    mediaBytes: 2048,
    revision: 7,
    status: BackupStatus(
      state: state,
      marker: state == BackupState.neverBackedUp
          ? null
          : ExportMarker(
              revision: 7,
              exportedAt: DateTime.utc(2026, 12, 6, 8, 30),
              filename: 'x.zip',
            ),
    ),
  );

  @override
  Future<ExportResult?> exportWithPicker() async {
    final e = error;
    if (e != null) throw e;
    if (cancelled) return null;
    state = BackupState.upToDate;
    return const ExportResult(
      fileName: 'OutfitVault_test.zip',
      revision: 7,
      bytes: 10,
      markerWritten: true,
    );
  }
}

void main() {
  late StubBackupService service;

  Future<void> pump(WidgetTester t) async {
    t.view.physicalSize = const Size(800, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [backupServiceProvider.overrideWithValue(service)],
        child: const MaterialApp(home: BackupScreen()),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> tapExport(WidgetTester t) async {
    await t.tap(find.text('Tạo & lưu file sao lưu'));
    await t.pumpAndSettle();
  }

  setUp(() => service = StubBackupService());
  tearDown(() => service.db.close());

  testWidgets('shows counts and the never-backed-up state (T42)', (t) async {
    await pump(t);
    expect(find.text('Sao lưu & khôi phục'), findsOneWidget);
    expect(find.textContaining('1 bộ đồ · 2 món · 3 ảnh'), findsOneWidget);
    expect(
      find.text('Chưa tạo bản sao lưu cho dữ liệu hiện tại'),
      findsOneWidget,
    );
  });

  testWidgets('shows "changes not backed up" when the marker is older', (
    t,
  ) async {
    service.state = BackupState.changedSinceBackup;
    await pump(t);
    expect(find.text('Có thay đổi chưa sao lưu'), findsOneWidget);
    expect(
      find.textContaining('Lần xuất gần nhất: 06/12/2026'),
      findsOneWidget,
    );
  });

  testWidgets('export success is honest about Drive and refreshes state', (
    t,
  ) async {
    await pump(t);
    await tapExport(t);
    expect(
      find.textContaining('Đã xuất file OutfitVault_test.zip'),
      findsOneWidget,
    );
    expect(
      find.textContaining('kiểm tra file đã tải lên xong'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Đã sao lưu, chưa có thay đổi mới'),
      findsOneWidget,
    );
  });

  testWidgets('a failed export is explained and nothing is marked saved', (
    t,
  ) async {
    service.error = const BackupException(BackupFailure.writeFailed);
    await pump(t);
    await tapExport(t);
    expect(find.textContaining('chưa được tính là đã sao lưu'), findsOneWidget);
    expect(
      find.text('Chưa tạo bản sao lưu cho dữ liệu hiện tại'),
      findsOneWidget,
    );
  });

  testWidgets('an unexpected error shows the generic friendly message', (
    t,
  ) async {
    service.error = StateError('boom');
    await pump(t);
    await tapExport(t);
    expect(find.text(BackupFailure.unknown.message), findsOneWidget);
    expect(find.textContaining('StateError'), findsNothing);
  });

  testWidgets('cancelling leaves the state unchanged', (t) async {
    service.cancelled = true;
    await pump(t);
    await tapExport(t);
    expect(find.textContaining('Đã hủy'), findsOneWidget);
    expect(
      find.text('Chưa tạo bản sao lưu cho dữ liệu hiện tại'),
      findsOneWidget,
    );
  });
}
