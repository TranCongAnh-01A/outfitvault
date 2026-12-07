import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/app/app.dart';
import 'package:outfitvault/app/providers.dart';
import 'package:outfitvault/app/theme/theme_controller.dart';
import 'package:outfitvault/core/platform/document_bridge.dart';
import 'package:outfitvault/core/platform/share_bridge.dart';
import 'package:outfitvault/features/quick_add/application/quick_add_providers.dart';
import 'package:outfitvault/core/utils/photo_picker.dart';
import 'package:outfitvault/features/backup/application/backup_providers.dart';
import 'package:outfitvault/features/backup/data/backup_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixture.dart';

class FakePhotoPicker implements PhotoPicker {
  FakePhotoPicker(this.paths);
  final List<String> paths;
  @override
  Future<String?> pickImage() async => paths.isEmpty ? null : paths.removeAt(0);
}

/// Widget test with the full app on an in-memory dataset.
/// Real file I/O runs through `tester.runAsync` (FakeAsync never completes it).
void appTest(
  String name,
  Future<void> Function(WidgetTester tester, Fixture f) body, {
  Map<String, Object> prefs = const {},
  List<String> pickedImages = const [],
  ShareBridge? shareBridge,
  Future<void> Function(Fixture f)? seed,
}) {
  testWidgets(name, (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final f = (await tester.runAsync(Fixture.create))!;
    addTearDown(() => tester.runAsync(f.dispose));
    // Data written before the app starts watching the database (writes from
    // `runAsync` while the app holds drift's lock in FakeAsync never finish).
    if (seed != null) await tester.runAsync(() => seed(f));
    SharedPreferences.setMockInitialValues(prefs);
    final sp = (await tester.runAsync(SharedPreferences.getInstance))!;
    final picker = FakePhotoPicker([...pickedImages.map((_) => f.newImage())]);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sp),
          servicesProvider.overrideWithValue(f.services),
          photoPickerProvider.overrideWithValue(picker),
          // The adjust screen is tested on its own; keep the picked file.
          imageAdjusterProvider.overrideWithValue((_, path, _) async => path),
          if (shareBridge != null)
            shareBridgeProvider.overrideWithValue(shareBridge),
          backupServiceProvider.overrideWithValue(
            BackupService(
              paths: f.services.paths,
              datasetId: f.services.datasetId,
              db: f.services.db,
              gc: f.services.gcController,
              bridge: DocumentBridge(),
            ),
          ),
        ],
        child: const OutfitVaultApp(),
      ),
    );
    await tester.pumpAndSettle();
    await body(tester, f);
    // Unmount so drift's stream-cleanup timers fire before invariants run.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
  });
}

/// Lets real isolates/IO finish (up to ~10 s), pumping between waits, until
/// [until] holds (default: nothing is saving).
Future<void> settleReal(WidgetTester tester, {bool Function()? until}) async {
  final done = until ?? () => find.text('Đang lưu...').evaluate().isEmpty;
  for (var i = 0; i < 100; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    if (done()) return;
  }
}
