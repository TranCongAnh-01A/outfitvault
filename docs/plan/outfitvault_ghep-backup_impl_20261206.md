# 🛠️ KẾ HOẠCH TRIỂN KHAI: Ghép Backup & Restore vào app (bootstrap, đổi dataset, recovery)

> **Ngày:** 2026-12-06 20:30 · **Phiên chính:** Claude Opus 5.5 · **Triển khai bằng:** Phiên B (phiên phụ), Sonnet, effort medium
> **Nhánh git:** nhánh riêng tách từ `main` mới (sau commit `merge: Phiên D Backup & Restore (D1–D3)`), ví dụ `feat/ghep-backup` · **Bật:** skill (kho) `flutter-apply-architecture-best-practices`, `flutter-add-widget-test`, `dart-add-unit-test`, `dart-run-static-analysis`; plugin `mattpocock-skills`
> Người triển khai làm đúng file này. Chỗ nào không làm được hoặc phải làm khác: ghi vào báo cáo, không tự đổi hướng.

## 1. Mục tiêu
- **Xong khi:**
  - Mở `Cài đặt → Sao lưu & khôi phục` không lỗi.
  - Xuất ZIP và khôi phục từ ZIP chạy trọn trong app thật (không phải debug entry).
  - Khôi phục xong thì app tự mở dữ liệu mới ở tab Bộ đồ, có thông báo ngắn. Khôi phục lỗi thì app vẫn ở dữ liệu cũ, có thông báo lỗi tiếng Việt.
  - Khởi động app luôn chạy recovery trước khi mở DB; trường hợp `needsAttention` hiện màn hình báo lỗi và không tạo dataset mới.
  - `flutter analyze` sạch, `flutter test` xanh, có test mới cho các mục ở mục 5.
- **Không làm:** không đổi schema, không sửa `lib/core/database/`, `lib/core/storage/`; không đổi logic backup/restore (ngoài 2 sửa nhỏ ở bước 6–7); không làm Quick Add; không đổi giao diện các màn hình tính năng.

## 2. Quyết định đã chốt
- **Một `AppHost` (StatefulWidget) ở trên cùng, nằm ngoài ProviderScope**, sống suốt vòng đời app. Nó giữ những thứ phải tồn tại qua lần đổi dataset: `DatasetPaths`, `SharedPreferences`, **một `GcController` dùng chung**, **một `OperationMutex` dùng chung**, **một `RestoreService`**, và `AppServices?` hiện tại. `AppHost` implements `DatasetSwitcher`.
  - Lý do: `RestoreService.apply()` gọi `switcher.closeActive()` / `openDataset()` giữa chừng, nên service và mutex không được nằm trong ProviderScope sẽ bị huỷ.
- **Mỗi dataset một ProviderScope** với `key: ValueKey(datasetId)` và overrides: `sharedPreferencesProvider`, `servicesProvider`, `backupServiceProvider` (BackupService mới cho dataset đó, dùng **mutex và GcController chung**), `restoreServiceProvider` (instance chung của host), `appNoticeProvider` (thông báo một lần). Đổi dataset = dựng ProviderScope mới, router mới, quay về `/outfits`. Không cố giữ vị trí điều hướng.
- **`closeActive()`**: `setState` cho `_services = null` (host hiện màn hình chờ "Đang khôi phục dữ liệu…", ProviderScope cũ bị gỡ, mọi stream Drift bị huỷ) → chờ 1 frame (`await WidgetsBinding.instance.endOfFrame`) → `await services.db.close()`. Không xoá file nào.
- **`openDataset(id)`**: `openDatasetDatabase(paths, id)` → tạo `AppServices(paths, datasetId: id, db, gcController: <chung>)` → chạy một truy vấn nhẹ để chắc DB mở được (ví dụ `db.currentRevision()`); lỗi thì đóng DB và ném lại (RestoreService tự rollback) → `setState(_services = mới)` → chạy `gc.collect()` không chặn như bootstrap hiện tại.
- **Thông báo sau khôi phục** (thành công hoặc thất bại sau khi đã đóng DB cũ): `RestorePreviewScreen` có thể đã bị gỡ khi `apply` trả về, nên host đặt thông báo vào `appNoticeProvider` (override giá trị ban đầu của scope mới). `AppShell` hiện SnackBar một lần rồi xoá. Lỗi xảy ra **trước** `closeActive` vẫn hiện tại màn preview như bây giờ.
- **Khởi động** (`bootstrap.dart`): `getApplicationSupportDirectory()` → `DatasetPaths` → `recoverInterruptedRestore(paths)` → nếu `needsAttention`: chạy `RecoveryErrorApp` (một màn hình, tiếng Việt: dữ liệu chưa bị xoá, hãy cập nhật/liên hệ, hiển thị phiên bản app) và **dừng**, không gọi `readOrCreate` → ngược lại `DatasetCleaner(paths).cleanup()` (bỏ qua lỗi) → `ActiveDatasetStore(paths).readOrCreate()` → mở như cũ. Recovery/cleanup chạy trước `runApp` của app chính (chấp nhận màn splash lâu hơn một chút).
- Phiên bản app cho `BackupService`: lấy từ `lib/app/app_info.dart` (đã có).

## 3. File được sửa
| File | Việc | Ghi chú |
|---|---|---|
| `lib/main.dart` | sửa | chỉ gọi bootstrap + `runApp(AppHost(...))` hoặc `RecoveryErrorApp` |
| `lib/app/bootstrap.dart` | sửa | recovery, cleaner, `AppServices` nhận `GcController` chung; tách hàm `openServices(paths, id, gc)` |
| `lib/app/app_host.dart` | tạo | `AppHost` + `DatasetSwitcher` + màn chờ + dựng ProviderScope theo dataset |
| `lib/app/recovery_error_app.dart` | tạo | màn hình `needsAttention` |
| `lib/app/providers.dart` | sửa | thêm `appNoticeProvider` |
| `lib/app/app.dart` | sửa | nếu cần (router tạo mới theo scope) |
| `lib/app/shell.dart` | sửa | hiện SnackBar từ `appNoticeProvider` một lần |
| `lib/features/backup/application/backup_providers.dart` | sửa | chỉ sửa chú thích cho khớp cách override mới (nếu cần) |
| `lib/features/backup/presentation/restore_preview_screen.dart` | sửa | sau `apply` không dùng `context` nếu đã unmounted; bỏ `context.go` nếu host đã dựng lại |
| `lib/features/backup/data/restore_journal.dart` | sửa | 2 sửa nhỏ ở bước 6–7 |
| `lib/features/backup/CLAUDE.md` | sửa | ghi cách bootstrap đã nối |
| `test/app/` | tạo | test AppHost / bootstrap |
| `test/support/` | sửa | harness dùng cách override mới nếu cần |
| `test/features/backup/` | sửa | test cho bước 6–7 |
| `docs/log/` | tạo/sửa | log phiên |
| `docs/plan/outfitvault_ghep-backup_impl_20261206.md` | sửa | chỉ đánh dấu ✅ |

> Chỉ sửa các file trong bảng: mỗi dòng ghi **một** đường dẫn trong dấu backtick ở **cột đầu** (được dùng `*`, `**` và thư mục kết thúc bằng `/`). Giữ nguyên tiêu đề "## 3. File được sửa". GateGuard chốt danh sách lúc bật cổng và hỏi trước khi sửa file ngoài bảng (kể cả sửa bằng lệnh shell); khi đó nhắn phiên chính. Khi cổng bật, sửa file bằng Edit/Write.

## 4. Các bước
1. [x] ✅ Tạo nhánh mới từ `main` mới nhất, `flutter pub get`. Đọc `lib/features/backup/CLAUDE.md` (mục Restore, Recovery, Share) và `lib/features/backup/debug/backup_debug_main.dart` (mẫu `DatasetSwitcher`).
2. [x] ✅ `bootstrap.dart`: thêm `GcController` chung, hàm `openServices`, và trình tự khởi động ở mục 2 (recovery → cleaner → readOrCreate). Trả về một kết quả kiểu `BootstrapResult` (ok + paths + services, hoặc needsAttention).
3. [x] ✅ `app_host.dart`: `AppHost` giữ paths, prefs, gc, mutex, `RestoreService` (bridge `DocumentBridge()`, switcher = `this`), `AppServices?`. `build`: nếu `_services == null` → màn chờ đơn giản (MaterialApp riêng, theme theo prefs); ngược lại → `ProviderScope(key: ValueKey(datasetId), overrides: [...], child: OutfitVaultApp())`. Implement `closeActive` / `openDataset` đúng mục 2.
4. [x] ✅ `providers.dart` + `shell.dart`: `appNoticeProvider` (`StateProvider<String?>`), shell hiện SnackBar một lần rồi đặt về null. Host truyền thông báo: thành công "Đã khôi phục dữ liệu từ bản sao lưu ngày dd/MM/yyyy"; thất bại sau khi đã đóng DB cũ thì dùng `RestoreException.userMessage`.
5. [x] ✅ `restore_preview_screen.dart`: sau `await apply` chỉ chạm `context` khi `mounted`; khi thành công không cần điều hướng (host đã dựng lại về `/outfits`).
6. [x] ✅ `restore_journal.dart` — **dọn chỉ khi cần**: trong `DatasetCleaner.cleanup()`, nếu thư mục `datasets/` chỉ có dataset active (không có thư mục nào khác) thì trả về ngay, **không** gọi `isDatasetIntact` (tránh integrity_check toàn DB + stat mọi ảnh ở mỗi lần mở app, NFR-02).
7. [x] ✅ `restore_journal.dart` — **WAL sót lại**: trong `isDatasetIntact`, nếu có file `<db>-wal` thì trước khi `inspectSnapshot` mở DB bằng `sqlite3.open(path)` (đọc-ghi), chạy `PRAGMA wal_checkpoint(TRUNCATE)`, đóng lại; lỗi thì coi như không nguyên vẹn. Lý do: app bị kill sau khi đã mở dataset mới để lại WAL, kiểm tra read-only có thể báo hỏng và recovery quay về dữ liệu cũ dù khôi phục đã xong.
8. [x] ✅ `main.dart`: dùng `BootstrapResult` → `runApp(RecoveryErrorApp(...))` hoặc `runApp(AppHost(...))`.
9. [x] ✅ Cập nhật `lib/features/backup/CLAUDE.md` (mục "Đã nối vào app").
10. [x] ✅ Chạy kiểm tra mục 5, thử trên emulator, ghi log, commit trên nhánh của bạn.

## 5. Kiểm tra trước khi báo xong
- [x] ✅ `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze` (No issues), `flutter test` (tất cả xanh, gồm test cũ của backup).
- [x] ✅ Test mới:
  - AppHost: `closeActive` gỡ scope và đóng DB; `openDataset` dựng scope mới với dataset id mới; `openDataset` lỗi thì ném lại và scope cũ không bị dựng sai.
  - Bootstrap: journal `needsAttention` → trả về needsAttention, **không** tạo dataset mới; journal `prepared` → rollback rồi mở dataset cũ.
  - Cleaner: chỉ có dataset active → không gọi kiểm tra toàn vẹn (có thể đếm bằng hook/clock giả hoặc kiểm tra không có file nào bị đụng); có dataset cũ quá 7 ngày → bị xoá như trước.
  - `isDatasetIntact` với DB có `-wal` (mở bằng drift, ghi, không đóng sạch) → trả true.
  - Widget: mở `/settings/backup` trong harness không lỗi.
- [x] ✅ `flutter build apk --debug` xanh.
- [x] ✅ Trên emulator `giank_shot` (app chính, applicationId thật): tạo 1 bộ đồ có ảnh → Sao lưu → xuất ZIP vào Downloads → thêm 1 bộ đồ nữa → Khôi phục từ ZIP → app quay về tab Bộ đồ với 1 bộ đồ, có SnackBar; mở lại app vẫn đúng dữ liệu. Chụp màn hình vào `docs/log/`.

## 6. Báo cáo
- Recap của wrap_up **bắt đầu bằng** dòng này, tối đa ~280 ký tự (phiên chính chỉ nhận ~400 ký tự):
  `XONG: <việc> | <n> file | KT: <ok/lỗi gì> | Khác KH: <không/có> | Còn: <không/gì> | Log: docs/log/<file>`
- Danh sách file đã đổi, lệnh đã chạy và kết quả, chỗ khác kế hoạch: ghi vào `docs/log/log_YYYYMMDD_<phiên>.md`.
