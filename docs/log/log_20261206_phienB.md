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

---

## Phiên B2 — Outfit, Product, Slot (nhánh `claude/app-3ce256`, đã merge `origin/main` có Phiên A)

### Tóm tắt công việc

> `feat: B2 repository Outfit/Product/Slot, thư viện lưới, tạo Outfit từ ảnh, chi tiết, Product và chọn món cho Slot`

- `app/bootstrap.dart`: `AppServices` (một `GcController`, một `MediaDao`, `MediaStore`, `ThumbnailService`, `MediaGarbageCollector`), mở dataset đang dùng và chạy `gc.collect()` không chặn lúc khởi động; `app/providers.dart` (Riverpod).
- `OutfitRepository` / `ProductRepository` (feature `outfits/data`, `products/data`): ghi qua Drift, ảnh chỉ qua `MediaStore`; giới hạn MVP 1 ảnh/Outfit, 1 ảnh + 1 link/Product, 1 món chính/Slot. Xóa Outfit không xóa Product; xóa Product làm Slot trống (FK cascade chỉ xóa `slot_options`); `Tạo bản sao` chia sẻ media bằng tham chiếu.
- Màn hình: lưới 2 cột + lọc Yêu thích + nút `+` (Thêm bộ đồ / Thêm món đồ); tạo Outfit từ 1 ảnh (tên tùy chọn); chi tiết (ảnh toàn màn hình phóng to, Slot, yêu thích, sửa/xóa); thêm/xóa/đổi thứ tự Slot, menu `Bắt buộc/Không bắt buộc`; chọn Product có sẵn (tìm không dấu) hoặc tạo mới; form + chi tiết Product (trạng thái Muốn mua/Đã đặt/Đã có, mở/sao chép link, `Đang dùng trong N bộ đồ`, ẩn/hiện, xóa có xác nhận).
- Tiện ích: `formatVnd`/`parseVnd` (null ≠ 0, T09), `normalizeUrl`, `openLink`/`copyLink` (chỉ http/https), `PhotoPicker` (có thể thay trong test), widget `MediaThumb`/`ImageViewerScreen`.

### Kiểm tra
- `dart format`, `flutter analyze` (No issues), `flutter test` (115 test) xanh; `flutter build apk --debug` xanh.
- Test mới phủ T01, T02, T03, T05, T06, T07, T08, T09, T38, T40, T50 + luồng widget (tạo Outfit → thêm Slot → tạo Product từ link → gắn vào Slot) + link sai báo lỗi tại trường. Test bắt được 1 lỗi thật (`parseVnd('-5')`) và 1 lỗi giao diện (danh mục không tải ở hộp thoại thêm Slot), đã sửa.
- Emulator: app khởi động với dataset thật, màn `Thêm bộ đồ` và picker ảnh hoạt động (ảnh `screens_phienB/b2_them_bo_do.png`). **Chưa thử tay trọn luồng lưu Outfit trên emulator**: giữa chừng emulator dùng chung bị phiên khác cài bản app khác (cùng applicationId) nên các lần chạm sau rơi vào app của họ. Cần thử lại trên máy thật/emulator khi không ai dùng.

### Khác kế hoạch / lưu ý
- Chưa đo UX-01 (30 giây, không bắt nhập tên). Luồng đã được thiết kế để chỉ cần chọn ảnh rồi lưu; cần người dùng đo thật rồi quyết định cắt ảnh. Chưa đưa crop vào.
- Chọn món cho Slot dùng route `/products/pick` trả về id (không nằm trong bảng route của spec); `/products/new` và `/products/:id` theo spec. Tab Muốn mua/Đã có vẫn là empty state (B3).
- Hộp thoại thêm Slot gợi ý nhãn bằng danh mục mặc định (chip).
- Trạng thái sở hữu đổi được ở chi tiết Product (cần để thử dùng chung); danh sách Muốn mua/Đã có, công tắc món ẩn, tổng tiền, tiến độ là B3.
- GC chỉ chạy lúc khởi động (ảnh cũ bị thay/xóa sẽ dọn ở lần mở app sau, sau 10 phút ân hạn).
- Không đụng `lib/core/database/`, `lib/core/storage/`, `android/`, `lib/features/backup/`. Không thêm package mới.

### File bị ảnh hưởng
- Tạo mới: `lib/app/{bootstrap,providers}.dart`, `lib/core/utils/{money,photo_picker,link_actions}.dart`, `lib/core/widgets/{media_image,feedback}.dart`, `lib/features/outfits/{data,presentation}/*`, `lib/features/products/{data,presentation}/*`, `test/support/*`, `test/features/**`, `test/core/utils/money_test.dart`
- Chỉnh sửa: `lib/main.dart`, `lib/app/router.dart` (chỉ thêm route B), `lib/core/utils/url_utils.dart`, `test/smoke_test.dart`, `docs/plan/outfitvault_analysis_20261206.md`

### Ghi chú tồn đọng
- Thử tay trên máy thật: lưu Outfit, thêm Slot, mở link, xóa ảnh nguồn không mất ảnh.
- Phiên D đang chạy: route backup và mục Settings `Sao lưu` do D gắn; B3 chừa chỗ.

---

## Phiên B3 — Sở hữu, chi phí, tìm kiếm, Settings

### Tóm tắt công việc

> `feat: B3 Muốn mua/Đã có, chi phí và tiến độ Outfit, tìm kiếm không dấu, Settings`

- `outfits/domain/outfit_metrics.dart` (thuần, test trước): tổng giá tham khảo, còn muốn mua, đã đặt, số món chưa có giá (null ≠ 0), khử trùng Product ID, tiến độ Slot bắt buộc owned, Ready to Wear (cần ≥ 1 Slot bắt buộc). Hiển thị ở chi tiết Outfit: `Chưa thiết lập món bắt buộc` khi không có Slot bắt buộc.
- `products/domain/product_filter.dart` + `ProductCollectionView`: tab `Muốn mua` (Tất cả/Muốn mua/Đã đặt) và `Đã có`, lọc danh mục, giá đã biết/chưa biết, công tắc `Xem món đã ẩn`, tổng `Còn muốn mua` nêu rõ phạm vi (có/không gồm món ẩn). Ẩn món (is_archived) tách khỏi trạng thái sở hữu.
- `SearchRepository` + `/search` (icon trên AppBar): tìm Outfit theo tên, ghi chú, tên món liên quan; Product theo tên/thương hiệu/cửa hàng/ghi chú/màu, gồm cả món ẩn. So khớp trên chuỗi đã chuẩn hóa trong Dart, input không vào SQL. Sửa tên nhanh ở chi tiết Product.
- Settings: theme, số bộ đồ/món, dung lượng ảnh, dung lượng ảnh thu nhỏ + nút dọn, phiên bản app (`app/app_info.dart`, hằng số khớp pubspec) và schema, mục `Sao lưu & khôi phục` → `/settings/backup` (màn hình do Phiên D gắn ở khối `// routes: D`; khi chưa merge D thì hiện "Không tìm thấy trang").

### Kiểm tra
- `dart format`, `flutter analyze` (No issues), `flutter test` (~130 test) xanh. Test mới: T09, T11, T12, T14, T37, T43 + lọc/tổng + tìm kiếm + luồng đổi sở hữu qua widget (Muốn mua → Đã có → ẩn/hiện).
- **Thử tay trên emulator: chưa làm được.** Phiên D vẫn đang dùng emulator `giank_shot` với bản `.backup` (picker ảnh của họ đang mở khi tôi quay lại), nên tôi không chạm tiếp để khỏi phá luồng của họ. **UX-01 chưa đo.** Cần thử trên máy thật hoặc khi emulator rảnh: mở app, Thêm bộ đồ, chọn ảnh, Lưu (mục tiêu ~30 giây, không bắt nhập tên); luồng được thiết kế đúng 3 thao tác.

### Chưa làm / lưu ý
- Không có `ThumbnailService.totalBytes`; Settings tự đếm thư mục thumbnails (không sửa `core/storage`).
- Giá đã mua (`purchase_price_vnd`, T47): ô nhập tùy chọn trong "Thông tin bổ sung" của form Product, hiển thị riêng ở chi tiết; tổng dự kiến vẫn chỉ dùng giá tham khảo; null ≠ 0.
- Chưa có thao tác sao lưu/khôi phục trong Settings (Phiên D).

### File bị ảnh hưởng
- Tạo mới: `lib/app/app_info.dart`, `lib/features/outfits/domain/*`, `lib/features/products/domain/*`, `lib/features/products/presentation/product_collection_view.dart`, `lib/features/search/**`, `test/features/{search,outfits/outfit_metrics_test,products/product_filter_test,ownership_flow_test}*`
- Chỉnh sửa: `lib/app/{providers,router,shell}.dart`, các màn hình wishlist/wardrobe/settings/outfit detail/product detail, `ProductRepository` (thêm `rename`), file phân tích (✅ B3)
