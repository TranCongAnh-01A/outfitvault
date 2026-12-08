## Log mới nhất của file này là: Phiên 1 #L5-#L60

# Log Phiên Làm Việc — Ngày 2026-12-08 (phiên sửa lỗi điện thoại thật)

> Phiên phụ trên nhánh `claude/phone-fix-493a10` (worktree `app-3ce256`), giao bởi phiên chính. Báo cáo chi tiết: [outfitvault_phone_fix_20261208.md](../review/outfitvault_phone_fix_20261208.md).

---

## Phiên 1 — 10:40 → 11:45

### Tóm tắt công việc

> `fix` chia sẻ chỉ một bản app và quay về app nguồn, tên/giá Shopee, tiêu đề Chrome, nút Dùng tên, nút + không bị che, khôi phục xong không báo chưa sao lưu, Photo Picker một ảnh, Dùng ảnh này ~0,5 s, dọn ZIP chia sẻ cũ (PH-01…10)

- PH-02: manifest `singleTop` → `singleTask` (giữ `taskAffinity=""`). Lý do chọn: chỉ `singleTask` bảo đảm luôn một activity/engine, kể cả khi trên đỉnh task là bộ chọn ảnh/file; `documentLaunchMode="never"` + `singleTop` vẫn có thể tạo activity thứ hai trong trường hợp đó. Thử thật: 3 lần chia sẻ với cờ `0x18080000` → một `ActivityRecord`.
- PH-03: kênh share thêm `returnToSource` (toast + `moveTaskToBack`); Thêm nhanh mở từ chia sẻ gọi khi đóng (Lưu/Back). Mở từ nút trong app giữ như cũ.
- PH-04: "Cơ hội sở hữu", "với giá chỉ", tên gợi ý tới 150 ký tự; test chuỗi Shopee thật.
- PH-05: đọc `EXTRA_SUBJECT`/`EXTRA_TITLE` → `SharePayload.subject`; Chrome cho "Example Domain".
- PH-01: chip "Dùng tên/Dùng giá" → nút viền cao theo chữ.
- PH-06: nút "+" chuyển lên Scaffold của shell.
- PH-07: trạng thái `restoredUnchanged` dựa vào `restore_info.json` (không ghi marker, không đụng `lib/core/database/`). Lệch chữ spec 7.6/9.5 → ghi trong báo cáo để phiên chính duyệt.
- PH-08: Photo Picker hệ thống chế độ một ảnh (`ImagePickerAndroid.useAndroidPhotoPicker`); vẫn phải bấm "Xong" (giới hạn của Photo Picker Android 16, không đổi được bằng image_picker).
- PH-09: giải mã thu nhỏ + vẽ khung bằng engine, chỉ mã hoá JPEG trong isolate: 5,1 s → ~0,5 s (đo bằng bản tạm có in thời gian; bước vẽ bằng Dart thuần là chỗ chậm, 2,65 s).
- PH-10: xoá ZIP chia sẻ cũ trước khi tạo mới; câu báo trung tính.

### Trạng thái task
- ✅ PH-01, 02, 03, 04, 05, 06, 07, 09, 10 (đã thử trên Xiaomi 14T; PH-06/07/10 cả trên emulator)
- ⚠️ PH-08 một phần: chọn đúng một ảnh, nhưng vẫn phải bấm "Xong"
- ✅ `dart format` sạch, `flutter analyze` No issues, `flutter test` 370 pass
- ✅ Dọn điện thoại: khôi phục dữ liệu thật (12 · 32 · 44), xoá ảnh thử và `u.xml`, app ở Home

### File bị ảnh hưởng
- Chỉnh sửa: `android/app/src/main/AndroidManifest.xml` (chỉ `launchMode`), `android/app/src/main/kotlin/io/github/tranconganh01a/outfitvault/ShareIntentBridge.kt`, `lib/core/platform/share_bridge.dart`, `lib/features/quick_add/presentation/quick_add_screen.dart`, `lib/features/quick_add/domain/url_extraction.dart`, `lib/app/shell.dart`, `lib/features/outfits/presentation/outfits_screen.dart`, `lib/core/utils/photo_picker.dart`, `lib/core/utils/image_framing.dart`, `lib/core/widgets/image_adjust_screen.dart`, `lib/features/backup/data/export_marker.dart`, `lib/features/backup/data/backup_service.dart`, `lib/features/backup/domain/backup_reminder.dart`, `lib/features/backup/presentation/backup_screen.dart`, `pubspec.yaml`, `pubspec.lock`, `test/features/quick_add/quick_add_flow_test.dart`, `test/features/quick_add/quick_add_logic_test.dart`, `test/features/backup/backup_service_test.dart`
- Tạo mới: `test/core/utils/image_framing_fast_test.dart`, `test/features/phone_fix_test.dart`, `docs/review/outfitvault_phone_fix_20261208.md`, file log này

### Ghi chú tồn đọng cho phiên sau
- **Package:** `image_picker_android` (đã có sẵn, kéo theo bởi `image_picker`, bản 0.8.13+17) nay khai trực tiếp trong `pubspec.yaml` để bật Photo Picker. Không tải gì mới; `pubspec.lock` chỉ đổi `transitive` → `direct main`. Cần phiên chính ghi nhận vào danh sách thư viện (LOCAL_RULE B).
- Phiên chính duyệt PH-07 (3 lựa chọn trong báo cáo mục 2).
- PH-08: muốn "chạm là trả về" cần bộ chọn ảnh riêng hoặc package khác.
- `singleTask`: đang ở bộ chọn ảnh/file mà chia sẻ hoặc mở lại app từ biểu tượng thì bộ chọn bị đóng.
- Chia sẻ, bấm Home giữa chừng, rồi chia sẻ tiếp → các form Thêm nhanh chồng nhau.
- Chưa push. `INDEX.md`/`PROJECT_CONTEXT.md` chưa cập nhật (việc của phiên chính).
