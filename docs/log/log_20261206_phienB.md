# Log Phiên B — Ngày 2026-12-06

## Phiên B1 — App shell (nhánh `claude/app-3ce256`, tiền tố giữ nguyên thay vì `feat/app`)

### Tóm tắt công việc

> `feat: B1 app shell — theme Light/Dark, go_router 3 tab, empty state, utils và errors`

- Design tokens Light/Dark (spec 5.1), theme Material 3 (tiêu đề serif), chọn Sáng/Tối/Theo máy lưu `shared_preferences` (`lib/app/theme/`).
- `go_router` với `StatefulShellRoute` 3 tab `Bộ đồ | Muốn mua | Đã có`, Settings mở từ góc trên; chừa khối `// routes: C` và `// routes: D` trong `router.dart`.
- Empty state cho 3 tab (`Tạo bộ đồ đầu tiên` / `Khôi phục bản sao lưu`); hai nút hiện chỉ báo "sẽ có ở bản cập nhật tới" (B2 và Phiên D sẽ nối thật).
- `core/errors`: `AppErrorKind`/`AppException`/`userMessageFor` (thông báo tiếng Việt, nói dữ liệu có an toàn không + cần làm gì, không lộ chi tiết kỹ thuật).
- `core/utils`: `normalizeSearchKey` (đ→d, bỏ dấu tổ hợp và dựng sẵn), `parseHttpUrl`/`isValidHttpUrl`/`hostLabel` (chỉ http/https), `suggestProductName` (nhãn → hostname → "Món đồ").
- Test viết trước (T04, T14, T52) + widget test cho shell/chuyển tab/đổi theme.

### Kiểm tra
- `dart format`, `flutter analyze` (No issues), `flutter test` (20 test) đều xanh.
- Chạy trên emulator `giank_shot`: mở offline, chuyển tab, đổi sang Tối và lưu. Ảnh chụp: `screens_phienB/` (sáng, tối, cài đặt).

### Khác kế hoạch / quyết định
- `normalizeSearchKey` dùng bảng ký tự tiếng Việt thủ công thay vì NFD: Dart không có NFD sẵn và không được thêm package (unorm). Vẫn bỏ thêm dấu tổ hợp U+0300–U+036F.
- Chưa dùng skill/plugin mới trong phiên này: plugin `mattpocock-skills` và `ponytail` báo đã bật ở cấp local nhưng "có hiệu lực từ phiên mới"; làm theo tinh thần (test trước, code gọn, không tạo lớp rỗng).
- Tiêu đề serif dùng font hệ thống `serif` (không thêm package google_fonts).
- Chưa có nút `+` và tìm kiếm trên AppBar (chưa có màn hình đích; thêm ở B2/B3).
- Ảnh chụp màn hình nằm trong `docs/log/screens_phienB/`.

### File bị ảnh hưởng
- Tạo mới: `lib/app/{app,router,shell}.dart`, `lib/app/theme/*`, `lib/core/{errors,utils,widgets}/*`, `lib/features/{outfits,wishlist,wardrobe,settings}/presentation/*`, `test/core/**`, `docs/log/screens_phienB/*`
- Chỉnh sửa: `lib/main.dart`, `test/smoke_test.dart`, `docs/plan/outfitvault_analysis_20261206.md` (đánh dấu ✅ B1)

### Ghi chú tồn đọng cho phiên sau
- Chờ phiên chính báo Phiên A đã merge thì rebase và làm B2.
- Thư mục `features/{products,search}` chưa tạo (chưa cần lớp rỗng).
- Chưa push.
