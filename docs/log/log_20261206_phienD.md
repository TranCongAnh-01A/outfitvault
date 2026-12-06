## Log mới nhất của file này là: Phiên D — Phase D1

# Log Phiên D (Backup & Restore) — Ngày 2026-12-06

> Nhánh làm việc thật: `claude/backup-7a18f8` (worktree `backup-7a18f8`), không phải `feat/backup`. Skill bật: `dart-add-unit-test`, `dart-run-static-analysis`, `flutter-add-integration-test` (đã bật sẵn); plugin `mattpocock-skills` đã bật ở cấp dự án (chưa gọi được `tdd` trong phiên này, vẫn viết test trước/cùng lúc).

---

## Phiên 1 — Phase D1: Tạo bản sao lưu (PR-06)

### Tóm tắt công việc

> `feat: tạo bản sao lưu ZIP, xuất qua SAF, chia sẻ qua FileProvider, màn hình /settings/backup (Phase D1)`

- `BackupService` mới (không dùng lại mã PoC): mutex không xếp hàng, `gc.pause()` + `resume()` trong `finally`, `snapshotTo` → đọc revision R, đếm, danh sách media từ chính snapshot → băm SHA-256 streaming (từ chối nếu media thiếu/khác `byte_size`/`sha256` trong DB) → `manifest.json` v1 → ZIP `.partial` (SQLite DEFLATE, media STORE) → mở lại ZIP, giải từng entry ra thư mục tạm, kiểm tra tên/size/hash → rename.
- Xuất: `pickCreateDocument` → `copyFileToUri`; chỉ khi copy xong **và** số byte đích bằng số byte ZIP mới ghi `export_marker.json` (atomic, revision R của snapshot). Hủy picker/hủy copy trả `null`, lỗi provider ném `BackupException` với thông báo thân thiện; không có trường hợp nào ghi marker.
- Chia sẻ: ZIP vào `export_tmp/share/`, `BackupShareBridge.kt` (channel `outfitvault/backup_share`) mở Share Sheet qua FileProvider chỉ lộ thư mục đó; không ghi marker; file quá 24 giờ bị dọn.
- Màn hình `/settings/backup`: số lượng, lần xuất gần nhất, trạng thái (chưa sao lưu / đã sao lưu / có thay đổi chưa sao lưu), nút Tạo & lưu, Chia sẻ, Hủy khi đang ghi; thông báo không khẳng định đã upload Drive.
- `backupServiceProvider` cần được bootstrap override (xem `lib/features/backup/CLAUDE.md`).

### Quyết định / lệch so với kế hoạch (cần phiên chính biết)
- **Sửa `MainActivity.kt`** (3 dòng: khai báo, đăng ký, dispose `BackupShareBridge`) và thêm file `BackupShareBridge.kt`. Bản phân tích chỉ cho D sửa khối FileProvider của manifest, nhưng Share Sheet cần mã Kotlin; không thêm package ngoài danh sách (`share_plus`). Cần phiên chính duyệt.
- Share chỉ hoạt động khi `DatasetPaths.root` = `getApplicationSupportDirectory()` (= `filesDir`), vì FileProvider chỉ lộ `filesDir/export_tmp/share/`. Phiên B cần dùng đúng root này ở bootstrap.
- Phiên B cần: override `backupServiceProvider` (một instance, `BackupService(paths, datasetId, db, gc, bridge: DocumentBridge(), shareLauncher: MethodChannelShareLauncher())`), thêm tile Settings → `/settings/backup`, và gọi lại cùng instance khi D2 thêm restore (chia sẻ mutex).
- `appVersion`/`minAppVersion` trong manifest hiện là hằng `1.0.0` (không có package_info). Phiên chính cần nhớ đồng bộ với `pubspec.yaml` khi tăng version.
- Router: `/settings/backup` nằm giữa `// routes: D` và `// end routes: D` (thêm dòng kết thúc khối, và import có chú thích `// D`).
- Chưa dùng `tdd` plugin (chưa có hiệu lực trong phiên này).
- Dọn tạm: mỗi lần tạo backup xoá mọi thứ trong `export_tmp/` ngoài `share/` (an toàn nhờ mutex); tạm thời chưa gọi lúc khởi động app (bootstrap của B có thể gọi `BackupService.cleanTemporaryFiles()`).

### Kiểm tra
- `dart format` sạch · `flutter analyze` No issues found · `flutter test` **142 test pass** (91 cũ + 51 mới).
- Test đã phủ: T19 (đã có ở A), T20 (553 media), T22 (fallback = xuất local qua picker), T33 (hủy picker, hủy copy, lỗi provider, byte lệch → không marker), T41 (sửa dữ liệu khi đang ghi → marker giữ R), T44 (ghi marker không đổi revision), T48 (xoá Outfit sau snapshot, GC bị pause, ảnh vẫn trong ZIP, GC chạy được sau khi xong), T49 (sửa khi đang tạo ZIP không chặn, ZIP giữ R cũ), mutex, dọn tạm, marker hỏng = "chưa sao lưu".
- `integration_test/backup_device_test.dart` trên **emulator `giank_shot`**: 20 ảnh ~4 MB, tạo + xác minh ZIP trong ~2,6 s, GC được bật lại.
- Thử tay trên emulator (app debug applicationId `….dbgd` cài song song, đã gỡ): picker `ACTION_CREATE_DOCUMENT` mở đúng tên `OutfitVault_2026-12-06_183856_a16e7432.zip`; SAVE → ghi 907 097 B vào Downloads; kéo về bằng adb: `testzip` OK, mọi SHA-256 khớp manifest, compression: SQLite deflate, ảnh store, manifest `dataRevision 7`, counts đúng; UI hiện "Lần xuất gần nhất" + "Đã sao lưu, chưa có thay đổi mới"; Back ở picker → "Đã hủy…", không tạo thêm file, không ghi marker; Chia sẻ → Share Sheet mở (có Drive, Gmail, Quick Share) với file trong `export_tmp/share/`. Đã xoá file ZIP thử trong Downloads và gỡ app thử; build.gradle.kts đã trả về nguyên bản.
- Lần thử đầu tiên Share lỗi do app thử đặt root ở `files/backup_debug` (ngoài thư mục FileProvider): đã đổi entry debug dùng root `filesDir`; ghi ở trên.

### Chưa làm / còn treo
- ⚠️ T21 và kiểm tra "Drive có trong picker không", tốc độ ghi qua Drive: cần điện thoại thật có tài khoản Google (emulator không có). Chưa cắm máy thật.
- ⚠️ T15 (xoá ảnh gốc trong Gallery) mà Phiên A còn treo: cần máy thật, chưa làm.
- Dùng chung emulator `giank_shot` với Phiên B: trong lúc thử D1 màn hình của B bị chiếm khoảng 3 phút; đã mở lại app của B (`monkey`) nhưng trạng thái màn hình của B có thể thay đổi.

### Trạng thái task
- ✅ Operation mutex + GC pause + snapshot + manifest + ZIP + verify
- ✅ Xuất qua SAF, marker đúng thời điểm, share qua FileProvider
- ✅ Màn hình `/settings/backup`, route
- ✅ Test host + integration test trên emulator + thử tay picker/share
- 🔄 T21/Drive thật, T15: chờ điện thoại thật

### File bị ảnh hưởng
- Tạo mới: `lib/features/backup/{CLAUDE.md,domain/backup_manifest.dart,domain/backup_failure.dart,data/backup_service.dart,data/operation_mutex.dart,data/export_marker.dart,data/backup_share_launcher.dart,application/backup_providers.dart,presentation/backup_screen.dart,debug/backup_debug_main.dart}`, `android/.../BackupShareBridge.kt`, `android/app/src/main/res/xml/backup_share_paths.xml`, `test/features/backup/*`, `integration_test/backup_device_test.dart`, `docs/log/log_20261206_phienD.md`
- Chỉnh sửa: `android/app/src/main/AndroidManifest.xml` (khối provider), `android/.../MainActivity.kt` (3 dòng), `lib/app/router.dart` (khối routes D), `docs/plan/outfitvault_analysis_20261206.md` (✅ D1)

### Ghi chú tồn đọng cho phiên sau
- D2 dùng lại `BackupPaths`, `BackupManifest.parse`, `OperationMutex` và cách giải từng entry trong `_verifyZip` (sẽ tách thành bộ giải nén có giới hạn).

---
