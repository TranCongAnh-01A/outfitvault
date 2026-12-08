# LOCAL RULE — Rule Cục bộ của Dự án

> ⚠️ File nằm trong danh sách file tên cố định (WORKING_RULES 1.3) — **luôn ghi đè/cập nhật trực tiếp**, không đính kèm ngày tháng.
> Theo `~/.claude/CLAUDE.md`, rule trong file này **được ưu tiên cao nhất**, ghi đè quy tắc chung (`WORKING_RULES.md`, CLAUDE.md chung) khi có xung đột
> (trừ các nguyên tắc an toàn/bảo mật cốt lõi vẫn giữ nguyên).

**Cập nhật lần cuối:** 2026-12-06 17:40

---

## A. Ngoại lệ / Ghi đè so với quy tắc chung
> Liệt kê rõ những điểm dự án này làm khác đi so với quy tắc chung, để AI biết đây là chủ đích chứ không phải lỗi.

| Mục quy tắc chung | Nội dung quy tắc chung | Ngoại lệ áp dụng cho dự án này | Lý do |
|---|---|---|---|
| WORKING_RULES 2.2 (phiên Giao diện) | Bật `hallmark` hoặc `impeccable` | Không bật hai skill/plugin này | Chúng dành cho web; dự án là app Flutter Android |
| WORKING_RULES 2.2 (phiên Backend) | Backend + API | Không có backend/API; "backend" là lớp dữ liệu local (Drift, ảnh, dataset) | Kiến trúc local-first, không máy chủ |
| WORKING_RULES 2.2 (Review) | Review trước khi gộp nhánh | Bắt buộc Opus review cho `feat/backup` và mọi thay đổi schema DB; các nhánh khác review khi phiên chính thấy cần | Backup/restore và migration là nơi dễ mất dữ liệu nhất |

## B. Quy tắc Riêng của Dự án
- **Giao tiếp:** trả lời người dùng và viết `docs/` bằng tiếng Việt. Giao diện app tiếng Việt. Mã nguồn, tên entity, tên bảng/cột và comment code bằng tiếng Anh.
- **Đặc tả là chuẩn:** [spec](./spec/outfitvault_spec_20261206.md) quyết định hành vi. Thấy sai, thiếu hoặc mâu thuẫn thì nhắn phiên chính, không tự đổi thiết kế.
- **Phạm vi:** chỉ làm P0 (MVP, PR-01 → PR-08). Không tạo bảng, route, tab, nút cho tính năng P1/P2 khi chưa bắt đầu tính năng đó.
- **Thư viện:**
  - Dùng: flutter_riverpod, go_router, drift + sqlite3, image_picker, image, url_launcher, uuid, crypto, archive, path_provider, shared_preferences, flutter_localizations (thuộc Flutter SDK, kéo theo `intl`; thêm 2026-12-07 để chuỗi Material/Cupertino hiện tiếng Việt). `image_picker_android` (vốn đi kèm image_picker, cùng phiên bản; khai trực tiếp 2026-12-08 chỉ để bật Photo Picker hệ thống, PH-08).
  - **Cấm:** SDK quảng cáo, analytics/telemetry/crash reporting gửi ra ngoài, Firebase, SDK AI, Google Drive REST API / Google Sign-In, WebView bắt buộc để mua hàng.
  - Thêm package mới ngoài danh sách: ghi lý do trong log và báo phiên chính.
- **Database:**
  - Chỉ Phiên A (hoặc phiên chính duyệt) sửa `lib/core/database/` và `drift_schemas/`.
  - Mỗi thay đổi schema: tăng schema version, có migration, schema dump mới, test migration, và kiểm tra backup/restore với schema mới.
  - Không tăng `data_revision` bằng tay; luôn bằng trigger.
- **Kiểm tra trước khi báo xong:** `dart format --set-exit-if-changed .`, `flutter analyze` sạch, `flutter test` pass. Việc chạm Android native, share, SAF, ảnh hoặc backup phải thử thêm trên điện thoại thật và ghi kết quả vào log.
- **Nhánh:** theo bản phân tích (`feat/data`, `feat/app`, `feat/quick-add`, `feat/backup`); Phiên 0 và E trên `main`. Commit `<loại>: <mô tả tiếng Việt>`. Hỏi trước khi push; merge khi người dùng đồng ý.
- **File dùng chung** (`pubspec.yaml`, `lib/app/router.dart`, `AndroidManifest.xml`, `MainActivity.kt`): chỉ sửa khối của phiên mình, đúng như mục 3 bản phân tích.

## C. Ràng buộc Bảo mật Đặc thù (nếu có)
- **Không commit:** keystore (`*.jks`, `*.keystore`), `key.properties`, mật khẩu, ảnh cá nhân, DB thật, file backup thật. Claude không nhập hay lưu mật khẩu keystore: người dùng tự tạo.
- **Quyền Android:** manifest release không có `INTERNET`; không xin `MANAGE_EXTERNAL_STORAGE` hay quyền đọc toàn bộ ảnh; `allowBackup="false"`.
- **Link:** chỉ mở `http`/`https`; chặn `intent:`, `javascript:`, `file:` và deep link tùy ý; hiển thị hostname.
- **File backup nhập vào là không tin cậy:** whitelist đường dẫn, chặn `..`/absolute/symlink/trùng tên, giới hạn kích thước và số entry, kiểm tra SHA-256, so schema với schema dump, không chạy SQL/trigger lạ, tắt extension loading.
- **Share intent:** kiểm tra MIME, URI, kích thước; coi mọi dữ liệu nhận được là không tin cậy.
- **Log:** không ghi nội dung ảnh, link, ghi chú của người dùng.
- **Dữ liệu người dùng:** không bao giờ ghi đè dataset đang dùng khi restore; mọi lỗi phải để lại đúng một dataset nguyên vẹn.

## D. Rule Con theo Module
> Rule riêng của từng module đặt trong `CLAUDE.md` của thư mục module đó (xem `docs/ARCHITECTURE.md`); mục lục tài liệu ở [INDEX.md](./INDEX.md).

## E. Ghi chú
- Ngoài các điểm trên, áp dụng đầy đủ [WORKING_RULES.md](./WORKING_RULES.md).
