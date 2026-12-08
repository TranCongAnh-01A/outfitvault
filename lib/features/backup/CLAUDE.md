# lib/features/backup — hướng dẫn (Phiên D)

Sao lưu & khôi phục (spec 9). Review bắt buộc bởi Opus phiên chính trước khi merge (LOCAL_RULE A). Đây là nơi dễ mất dữ liệu nhất: mọi lỗi phải để lại **đúng một dataset nguyên vẹn**.

## Cấu trúc
- `domain/` `backup_manifest.dart` (manifest v1 + `BackupPaths` whitelist), `backup_failure.dart` (lỗi + thông báo tiếng Việt, NFR-11).
- `data/` `backup_service.dart` (tạo ZIP, export, share, overview), `operation_mutex.dart`, `export_marker.dart`, `backup_share_launcher.dart` (MethodChannel `outfitvault/backup_share` ↔ `BackupShareBridge.kt`).
- `application/backup_providers.dart`: `backupServiceProvider` **phải được bootstrap override** (một instance duy nhất, giữ mutex dùng chung với restore).
- `presentation/backup_screen.dart`: route `/settings/backup`. Lối vào từ Settings do Phiên B thêm (chỉ `context.push('/settings/backup')`).
- (Đã xoá ở Phiên E) lối vào debug `debug/backup_debug_main.dart`; kill giữa chừng được phủ bằng `SimulatedKill` trong test.

## Bất biến (đừng phá)
- Một thao tác một lúc (`OperationMutex.tryAcquire`, không xếp hàng). Người gọi thứ hai nhận `BackupFailure.busy`.
- `gc.pause()` trước snapshot, `gc.resume()` trong `finally` ở **mọi** nhánh.
- Snapshot chỉ bằng `AppDatabase.snapshotTo`; revision R, danh sách media lấy từ **chính snapshot**.
- Media phải tồn tại và khớp `byte_size`/`sha256` trong DB, nếu không từ chối backup.
- Marker `export_marker.json` chỉ ghi **sau khi** `copyFileToUri` thành công và số byte khớp, với revision R của snapshot. Share Sheet không bao giờ ghi marker. Hủy/lỗi giữ nguyên marker cũ.
- ZIP: `manifest.json` + `database/outfitvault.sqlite` (DEFLATE) + `media/<id>.<jpg|png>` (STORE). Không WAL, thumbnail, marker, restore_info, đường dẫn tuyệt đối.
- Thông báo cho người dùng không nêu chi tiết kỹ thuật, luôn nói dữ liệu có an toàn không.

## Restore (D2)
- `data/backup_archive_reader.dart`: giải nén vào staging có giới hạn (`ArchiveLimits`), whitelist `BackupPaths`, chặn trùng tên/`..`/tuyệt đối, SHA-256, so schema với schema hiện hành, không chạy SQL/trigger lạ. `recheck` kiểm lại bytes staging trước khi áp dụng.
- `data/restore_service.dart`: `pickAndInspect` → `RestorePreview` (token) → `apply`. Chỉ chế độ **Replace**: dataset mới (UUID mới) → staging → verify → move vào `datasets/<newId>` → đóng DB cũ → đổi `active_dataset.json` atomic → mở DB mới; lỗi ở bất kỳ pha nào thì rollback, dataset cũ giữ nguyên. `DatasetSwitcher` do bootstrap (Phiên B) cài; `phaseHook` dành cho journal/fault injection (D3).
- `presentation/restore_preview_screen.dart`: `/settings/restore-preview`, dispose thì `discard`.
- Schema mới nhất là v2 (UX3-11, chỉ thêm 2 danh mục mặc định, DDL giống v1). Nhận bản sao lưu có schema trong `AppDatabase.restorableSchemaVersions` ({1, 2}); file được migrate khi dataset mới mở. Schema mới hơn app → `needsAppUpdate`; schema khác (không có trong tập) → `unsupportedVersion`. Đổi DDL lần sau thì phải có schema mong đợi theo từng version cũ trước khi giữ chúng trong tập này.

## Recovery (D3)
- `data/restore_journal.dart`: `operation_journal.json` (stage `preparing` → `prepared` → `switching`, ghi atomic, xoá khi restore xong hoặc rollback xong). `recoverInterruptedRestore(paths)` **bootstrap phải gọi trước khi mở DB** (trước `readOrCreate`): pointer = dataset mới và nó nguyên vẹn → hoàn tất; ngược lại → pointer về dataset cũ, xoá dataset dở; journal/pointer không đọc được hoặc pointer trỏ dataset thứ ba → `needsAttention`, không xoá gì.
- `DatasetCleaner(paths).cleanup()` gọi sau recovery: giữ dataset trước đó (ghi trong `restore_info.previousDatasetId`) 7 ngày để quay lại, xoá dataset không-active còn lại; không làm gì nếu còn journal hoặc dataset active không nguyên vẹn.
- `SimulatedKill` (ném từ `phaseHook`) giả lập process bị kill: `apply` không rollback. Lối vào debug đọc `debug_stop_phase` đã bị xoá.

## Share (FileProvider)
ZIP chia sẻ nằm ở `<root>/export_tmp/share/` và FileProvider (`${applicationId}.backupshare`) chỉ lộ đúng thư mục đó. `<root>` phải là `getApplicationSupportDirectory()` (= `filesDir` trên Android); nếu bootstrap dùng thư mục gốc khác thì share sẽ báo `ERR_BAD_PATH`. File share quá 24 giờ bị dọn ở lần thao tác kế tiếp.

## Test
`test/features/backup/` (manifest, service, màn hình) và `integration_test/backup_device_test.dart` (chạy trên emulator/máy thật: `flutter test integration_test/backup_device_test.dart -d <id>`). Picker SAF cần thao tác tay (ghi vào log phiên D).

## Đã nối vào app (nhánh `feat/ghep-backup`)
- `lib/main.dart` → `bootstrap()` (`lib/app/bootstrap.dart`): `recoverInterruptedRestore` → `DatasetCleaner.cleanup()` (lỗi bị bỏ qua) → `ActiveDatasetStore.readOrCreate()`. `needsAttention` → `RecoveryErrorApp`, không mở/tạo dataset nào.
- `AppHost` (`lib/app/app_host.dart`) đứng **ngoài** `ProviderScope`, giữ một `GcController` + một `OperationMutex` dùng chung, và là `DatasetSwitcher`: `closeActive` gỡ scope → `endOfFrame` → đóng DB; `openDataset` mở DB mới (`openServices` chạy thử một truy vấn), dựng scope mới `ValueKey('<id>#<gen>')` với override `servicesProvider`, `backupServiceProvider`, `restoreServiceProvider`, `appNoticeProvider`.
- Khôi phục thành công: scope mới bắt đầu ở `/outfits`, shell hiện SnackBar một lần từ `appNoticeProvider`. Lỗi sau khi đã đóng DB cũ: `restore_preview_screen` đã bị gỡ, nên gọi `AppHostState.showNotice(userMessage)`.
- `DatasetCleaner` bỏ qua kiểm tra toàn vẹn khi `datasets/` chỉ có dataset active; `isDatasetIntact` checkpoint `-wal` còn sót trước khi kiểm tra.
- Test: `test/app/` (host, bootstrap, cleaner, wal, route `/settings/backup`).
