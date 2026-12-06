# Log Phiên E — Kiểm chứng và phát hành MVP — 2026-12-07

Nhánh thật: `claude/release-109659` (worktree `backup-7a18f8`), không phải `main`. Skill bật: `flutter-add-integration-test`, `flutter-add-widget-test`, `dart-run-static-analysis` (đã bật sẵn), `writing-guidelines`.

## Phiên 1

### Tóm tắt công việc

> `fix: màn hình lỗi khi không mở được dữ liệu; chore: dọn PoC; build: signing release đọc key.properties; docs: review MVP, README, hướng dẫn`

- **Sửa ca treo (E1):** `AppHostState.openDataset` bật `_failed` khi mở lỗi, hiện `DataOpenErrorApp` (trong `recovery_error_app.dart`, cùng khuôn `RecoveryErrorApp`) thay vì vòng quay vô hạn khi khôi phục lỗi và rollback mở lại dataset cũ cũng lỗi; mở thành công xóa cờ. Test mới trong `test/app/app_host_test.dart`.
- **Dọn temp:** `AppHost` gọi `BackupService.cleanTemporaryFiles()` sau lần mở đầu tiên (lỗi bỏ qua); test mới.
- **Dọn mã thử:** xóa `lib/core/storage/poc/`, `test/core/storage/poc/`, `lib/features/backup/debug/` (không còn tham chiếu; chỉ xóa, không sửa code khác trong `lib/core/`); sửa hai `CLAUDE.md` liên quan. Lý do: tránh mã thử lẫn vào cây nguồn phát hành; kill giữa chừng vẫn được phủ bằng `SimulatedKill`.
- **Kiểm chứng (E1):** bảng T01–T54 + thủ công emulator (T14, T20, T23, T34, T35, T54) + đo NFR-02/03 với bộ 500/1500/2000 (script tạm `tool/seed_bench/make_seed_zip_test.dart`, không có dữ liệu thật) + checklist máy thật + cách đo UX-01..05 → [review](../review/outfitvault_mvp_review_20261207.md). Rà NFR-11 đạt.
- **Release (E2):** `android/app/build.gradle.kts` đọc `android/key.properties` (có thì ký bằng khóa đó; thiếu thì ký debug và in `WARNING`). `.gitignore` đã chặn `key.properties`, `*.jks`, `*.keystore` (đã kiểm). `flutter build apk --release` (63,9 MB) đạt: không INTERNET, `allowBackup=0x0`, nhãn app đổi thành `OutfitVault`. Cài đè release lên dữ liệu có sẵn giữ nguyên.
- **Tài liệu:** `README.md` (portfolio), `docs/misc/ban_be_huong_dan_cai_dat.md` (bạn bè: cài đặt, Play Protect, SHA-256, sao lưu, chuyển máy), `docs/outfitvault_setup.md` mục 10 (keystore, build, kiểm tra, SHA-256, cài đè).

### Thay đổi ngoài vùng nêu trong nhiệm vụ (nhỏ, có lý do)
- `android/app/src/main/AndroidManifest.xml`: `android:label` `outfitvault` → `OutfitVault` (hiển thị dưới biểu tượng app).
- `lib/app/app_host.dart`, `recovery_error_app.dart`: sửa lỗi nhỏ nêu trên. Không đổi schema, không thêm quyền/package.

### Kiểm tra
- `dart format` sạch, `flutter analyze` No issues, `flutter test` 257 pass (−PoC +2 test mới +1 test dọn tạm so với 257 trước đó), `flutter build apk --debug` và `--release` OK.
- SHA-256 bản release thử (ký khóa debug, **không phát hành**): `ef20840c2794b23cecf26b278668c71c0dff84fcf9f0909337f4e68ff1eac638`. Bản phát hành thật sẽ có SHA khác sau khi ký bằng keystore.

### Trạng thái task
- ✅ E1 phần tự động và emulator; ✅ E2 cấu hình, build, kiểm tra manifest, tài liệu
- 🔄 Cần người dùng: keystore + build ký thật; máy thật (Drive trong picker T21/T53, T15, chia sẻ Chrome/Shopee cold/warm/Recents, khôi phục sau cài mới); đo UX-01..05; thử cài đè với khóa thật
- ⏸️ T28 (migration thật) chờ schema v2

### File bị ảnh hưởng
- Tạo mới: `docs/review/outfitvault_mvp_review_20261207.md`, `docs/review/screens_phienE/`, `docs/misc/ban_be_huong_dan_cai_dat.md`, `tool/seed_bench/make_seed_zip_test.dart`, `docs/log/log_20261207_phienE.md`
- Chỉnh sửa: `README.md`, `docs/outfitvault_setup.md`, `docs/plan/outfitvault_analysis_20261206.md` (đánh dấu E1/E2), `android/app/build.gradle.kts`, `AndroidManifest.xml`, `lib/app/app_host.dart`, `lib/app/recovery_error_app.dart`, `test/app/app_host_test.dart`, hai `CLAUDE.md`
- Xoá: `lib/core/storage/poc/*`, `test/core/storage/poc/*`, `lib/features/backup/debug/*`

### Ghi chú tồn đọng cho phiên sau
- Phiên chính: thêm vào `INDEX.md`/`PROJECT_CONTEXT.md` các file mới ở trên; xóa dòng "màn hình lỗi khi mở lại dataset cũ thất bại" khỏi mục treo.
- Nhánh Gradle với `key.properties` thật chưa được chạy (không tạo keystore theo luật); lần build đầu có khóa thật cần xem `apksigner verify`.
- Emulator `giank_shot` đang chứa dataset thử 500 bộ đồ; xóa dữ liệu app nếu muốn sạch.
- Chưa push.
