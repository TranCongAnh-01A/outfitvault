# Log — Ghép Backup & Restore vào app (Phiên B)

Nhánh: `feat/ghep-backup` (từ `origin/main`). Kế hoạch: `docs/plan/outfitvault_ghep-backup_impl_20261206.md`.

## Đã làm
- `lib/app/bootstrap.dart`: `openServices(paths, id, gc)` (một `GcController` chung, chạy thử truy vấn, GC nền), `BootstrapResult`, `bootstrap()` = recovery → cleaner → `readOrCreate`. `needsAttention` thì không tạo dataset.
- `lib/app/app_host.dart` (`AppHost`, `DatasetSwitcher`), `lib/app/recovery_error_app.dart`, `lib/main.dart`.
- `appNoticeProvider` (providers.dart) + shell hiện SnackBar một lần.
- `restore_preview_screen.dart`: không điều hướng sau khi thành công; chỉ chạm `context` khi `mounted`.
- `restore_journal.dart`: cleaner bỏ qua kiểm tra khi chỉ có dataset active; `isDatasetIntact` checkpoint `-wal` trước khi kiểm tra.
- `backup_providers.dart` (chỉ comment), `lib/features/backup/CLAUDE.md` (mục "Đã nối vào app").
- Test mới: `test/app/{app_host,bootstrap,backup_route}_test.dart`; harness thêm override `backupServiceProvider`.

## Khác kế hoạch (nhỏ)
- SnackBar thành công dùng nguyên văn của phiên D ("Đã khôi phục dữ liệu. Bản sao lưu mới nhất chưa được tạo trên máy này."), không kèm ngày bản sao lưu.
- Lỗi sau khi đã đóng DB cũ: màn xem trước đã bị gỡ khi scope dựng lại, nên màn gọi `AppHostState.showNotice(userMessage)` (thêm `_NoticeBridge` trong app_host.dart). `app.dart` không cần sửa.
- Thông báo khôi phục chỉ hiện khi dataset id đổi; rollback mở lại dataset cũ thì không có SnackBar thành công.

## Kiểm tra
- `dart format` sạch, `flutter analyze` No issues, `flutter test` xanh (tất cả, gồm test cũ của backup), `flutter build apk --debug` xanh.
- Emulator `giank_shot`, app thật (applicationId thật, cài mới): tạo bộ đồ + ảnh → Sao lưu → xuất ZIP vào Downloads (`OutfitVault_2026-12-06_233105_*.zip`) → thêm bộ đồ thứ hai (2 bộ) → Khôi phục từ ZIP → về tab Bộ đồ với 1 bộ đồ + SnackBar → force-stop, mở lại: vẫn 1 bộ đồ; `files/datasets` có 2 thư mục (dataset cũ giữ 7 ngày). Ảnh: `docs/log/screens_ghep/01…12`.
- Cũng xác nhận luồng lưu bộ đồ có ảnh trên máy thật (chạy tay được; chưa đo UX-01).
