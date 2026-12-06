# lib/features/backup — hướng dẫn (Phiên D)

Sao lưu & khôi phục (spec 9). Review bắt buộc bởi Opus phiên chính trước khi merge (LOCAL_RULE A). Đây là nơi dễ mất dữ liệu nhất: mọi lỗi phải để lại **đúng một dataset nguyên vẹn**.

## Cấu trúc
- `domain/` `backup_manifest.dart` (manifest v1 + `BackupPaths` whitelist), `backup_failure.dart` (lỗi + thông báo tiếng Việt, NFR-11).
- `data/` `backup_service.dart` (tạo ZIP, export, share, overview), `operation_mutex.dart`, `export_marker.dart`, `backup_share_launcher.dart` (MethodChannel `outfitvault/backup_share` ↔ `BackupShareBridge.kt`).
- `application/backup_providers.dart`: `backupServiceProvider` **phải được bootstrap override** (một instance duy nhất, giữ mutex dùng chung với restore).
- `presentation/backup_screen.dart`: route `/settings/backup`. Lối vào từ Settings do Phiên B thêm (chỉ `context.push('/settings/backup')`).
- `debug/backup_debug_main.dart`: thử trên máy (`flutter build apk --debug -t …` với applicationId khác để không đè app thật).

## Bất biến (đừng phá)
- Một thao tác một lúc (`OperationMutex.tryAcquire`, không xếp hàng). Người gọi thứ hai nhận `BackupFailure.busy`.
- `gc.pause()` trước snapshot, `gc.resume()` trong `finally` ở **mọi** nhánh.
- Snapshot chỉ bằng `AppDatabase.snapshotTo`; revision R, danh sách media lấy từ **chính snapshot**.
- Media phải tồn tại và khớp `byte_size`/`sha256` trong DB, nếu không từ chối backup.
- Marker `export_marker.json` chỉ ghi **sau khi** `copyFileToUri` thành công và số byte khớp, với revision R của snapshot. Share Sheet không bao giờ ghi marker. Hủy/lỗi giữ nguyên marker cũ.
- ZIP: `manifest.json` + `database/outfitvault.sqlite` (DEFLATE) + `media/<id>.<jpg|png>` (STORE). Không WAL, thumbnail, marker, restore_info, đường dẫn tuyệt đối.
- Thông báo cho người dùng không nêu chi tiết kỹ thuật, luôn nói dữ liệu có an toàn không.

## Share (FileProvider)
ZIP chia sẻ nằm ở `<root>/export_tmp/share/` và FileProvider (`${applicationId}.backupshare`) chỉ lộ đúng thư mục đó. `<root>` phải là `getApplicationSupportDirectory()` (= `filesDir` trên Android); nếu bootstrap dùng thư mục gốc khác thì share sẽ báo `ERR_BAD_PATH`. File share quá 24 giờ bị dọn ở lần thao tác kế tiếp.

## Test
`test/features/backup/` (manifest, service, màn hình) và `integration_test/backup_device_test.dart` (chạy trên emulator/máy thật: `flutter test integration_test/backup_device_test.dart -d <id>`). Picker SAF cần thao tác tay (ghi vào log phiên D).
