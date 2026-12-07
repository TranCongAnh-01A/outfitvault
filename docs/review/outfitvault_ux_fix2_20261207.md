# Sửa UX vòng 2: OutfitVault (theo báo cáo kiểm thử UX vòng 2 ngày 2026-12-07)

> **Ngày:** 2026-12-07. **Nhánh:** `claude/ux-2-5c1d71` (phiên Sửa UX vòng 2). **Báo cáo gốc:** [outfitvault_ux_review2_20261207.md](./outfitvault_ux_review2_20261207.md) (ảnh "trước": [screens_ux2](./screens_ux2/)). **Ảnh "sau":** [screens_uxfix2](./screens_uxfix2/) (13 ảnh, ~400 KB), chụp trên emulator `giank_shot` bằng bản thử `…outfitvault.uxfix2` với dữ liệu mẫu (đã gỡ sau khi thử).
> **Kết quả:** 22/22 mục đã xử lý (UX2-03 đã sửa từ trước, kiểm lại). Một số mục làm bản gọn hơn gợi ý (cột "Khác gợi ý"). Không đổi schema, trigger, `lib/core/database/`, logic ghi backup/restore; không thêm quyền. Thêm `flutter_localizations` (thuộc Flutter SDK, không phải package ngoài) cho UX2-09.
> **Kiểm tra:** `dart format` sạch, `flutter analyze` No issues, `flutter test` 316 pass (trước 291), `flutter build apk --debug` OK, thử tay trên emulator.

## 1. Bảng các mục

| Mã | Mức | Đã sửa | Cách sửa | Khác gợi ý | Test / ảnh |
|---|---|---|---|---|---|
| UX2-01 | Nghiêm trọng | ✅ | `backupOverviewProvider` thành stream: `BackupService.watchOverview()` đọc lại số liệu + trạng thái mỗi khi DB có thay đổi (`tableUpdates`), nên màn Sao lưu và thẻ nhắc trên Home luôn so `data_revision` hiện tại với revision R trong export marker. Đăng ký nghe trước lần đọc đầu để không lỡ lần ghi nào. Cách ghi marker không đổi; sau khi xuất vẫn `invalidate` (marker là file, không phải DB). | – | `backup_service_test.dart` (xuất → xoá bộ đồ → số và trạng thái đổi); thử tay: xuất, xoá 1 bộ đồ → "9 bộ đồ … Có thay đổi chưa sao lưu" ([ảnh](./screens_uxfix2/uxfix2_01_after.jpg)) |
| UX2-02 | Nghiêm trọng | ✅ | "Thêm món đồ" không tạo vị trí ngay: chọn vị trí → màn chọn món; **chỉ khi chọn xong món** mới tạo vị trí và gắn món trong một transaction (`addSlot(productId:)`). Back = không tạo gì. Vị trí cùng tên đang trống (so không dấu) thì dùng lại. Hộp ghi rõ "Giày (đang trống)", "Quần (đã có món)". Muốn vị trí trống: nút riêng "Chỉ tạo vị trí trống". | – | `outfit_detail_ux_test.dart` (4 test UX2-02); [ảnh](./screens_uxfix2/uxfix2_02_dialog.jpg) |
| UX2-03 | Nghiêm trọng | ✅ (đã sửa trước) | Kiểm lại: chi tiết bộ đồ/món hiện trọn ảnh (`BoxFit.contain`) và có màn Chỉnh ảnh khi nhập. | Ảnh thu nhỏ vuông trong danh sách/Tìm kiếm vẫn cắt giữa (như báo cáo 5.2). | – |
| UX2-04 | Khó chịu | ✅ | Chọn bộ đồ thì tự chọn vị trí trống đầu tiên; bộ đồ có vị trí mà chưa chọn thì Lưu báo tại ô "Chọn vị trí để gắn món vào bộ đồ". Bộ đồ nhớ từ lần trước chỉ được chọn sẵn khi còn vị trí trống. Thông báo: "Đã lưu và gắn vào “…”" hoặc "Đã lưu vào thư viện, chưa gắn vào bộ đồ nào", kèm nút **Xem** (tự tắt như thông báo thường). Bộ đồ chưa có vị trí: dòng gợi ý nói rõ chỉ lưu vào thư viện. | Không thêm vị trí mới ngay trong Thêm nhanh (sẽ phải tạo vị trí trước khi bấm Lưu, trái quy tắc "chỉ ghi khi Lưu"); hướng dẫn thêm ở màn chi tiết bộ đồ. | `quick_add_flow_test.dart` (2 test UX2-04); [ảnh](./screens_uxfix2/uxfix2_04_saved.jpg) |
| UX2-05 | Khó chịu | ✅ | Dòng tổng đổi theo bộ lọc: "N món · Còn muốn mua: X · Đã đặt: Y" (chỉ hiện phần có món). Lọc "Đã đặt" → "2 món · Đã đặt: 1.139.000đ". | – | `product_filter_test.dart` (`orderedTotal`); [ảnh](./screens_uxfix2/uxfix2_05_ordered.jpg) |
| UX2-06 | Khó chịu | ✅ | Xoá vị trí đang có món hỏi "Xóa vị trí “Quần”?", nói món vẫn còn trong thư viện, nút xoá màu đỏ. Trong menu, "Xóa vị trí" chữ đỏ, tách bằng đường kẻ. Hộp xoá bộ đồ/món cũng dùng nút đỏ. | Vị trí trống xoá ngay (không mất gì). | test UX2-06; [ảnh](./screens_uxfix2/uxfix2_06_confirm.jpg) |
| UX2-07 | Khó chịu | ✅ | Màn Chọn món: món cùng danh mục với tên vị trí (Giày) lên đầu dưới tiêu đề "Danh mục Giày", phần còn lại dưới "Món khác". Bỏ nút nổi "Món mới" (trùng dòng "Tạo món đồ mới" và che dòng). | Xếp lên đầu thay vì chip lọc (vẫn thấy món khác danh mục). | `product_filter_test.dart` (`rankForCategory`); [ảnh](./screens_uxfix2/uxfix2_07_picker.jpg) |
| UX2-08 | Khó chịu | ✅ | Back ở tab Muốn mua/Đã có về tab Bộ đồ (bộ lọc giữ nguyên); Back ở Bộ đồ mới thoát. `PopScope` đặt **trong** màn của tab: bản đặt ở shell đạt test nhưng trên Android 16 (predictive back) vẫn thoát app, vì navigator của tab báo "không xử lý Back". | – | `ux2_shell_test.dart`; thử tay: Back → tab Bộ đồ, Back lần nữa → thoát |
| UX2-09 | Khó chịu | ✅ (phần app) | Thêm `flutter_localizations` (Flutter SDK) và cố định locale `vi` cho `MaterialApp` (cả màn lỗi khôi phục): Cắt / Sao chép / Dán / Chia sẻ, "Quay lại", "Hiển thị menu", "Tab 1 trong tổng số 3"… tiếng Việt kể cả khi máy đặt tiếng Anh. | **Tên mặc định "Outfit – …" giữ theo spec 4.1** (quyết định đã có). Mục "Read aloud" trên thanh công cụ do Android thêm, app không đổi được. | `ux2_shell_test.dart`; [ảnh](./screens_uxfix2/uxfix2_09_toolbar.jpg) |
| UX2-10 | Khó chịu | ✅ | Khoá hướng dọc (`SystemChrome.setPreferredOrientations` trong `main.dart`). | Cách nhanh nhất trong gợi ý; không làm lưới theo bề rộng. Không sửa manifest. | thử tay (bản thử không xoay) |
| UX2-11 | Khó chịu | ✅ | Chi tiết món liệt kê các bộ đồ đang dùng (ảnh nhỏ + tên), chạm để mở. Hộp xoá món kể tên tối đa 3 bộ ("… và N bộ khác"). | – | `product_detail_ux2_test.dart`; [ảnh](./screens_uxfix2/uxfix2_11_product.jpg) |
| UX2-12 | Nhỏ | ✅ | Dòng "Giá đã mua" chạm được, mở hộp nhập giá (để trống = xoá). Dòng này nằm **dưới** 3 nút trạng thái nên nút không nhảy khi đổi sang Đã có. | – | `product_detail_ux2_test.dart` |
| UX2-13 | Nhỏ | ✅ | Ô giá (Thêm/Sửa món, Giá đã mua, Thêm nhanh) tự chèn dấu chấm khi gõ (`1500000` → `1.500.000`), con trỏ giữ đúng chỗ. Lỗi: "Chỉ nhập số, ví dụ 1500000". | Không hiểu "1.5tr" (ô chỉ nhận chữ số). | `money_test.dart` (`groupVndDigits`, `VndInputFormatter`); [ảnh](./screens_uxfix2/uxfix2_13_price.jpg) |
| UX2-14 | Nhỏ | ✅ | Dòng món có trạng thái (Đã có/Muốn mua/Đã đặt); nút ✕ xoá nhanh ô tìm; khớp đầu từ xếp trước ("be": "Áo màu be" trước "Áo bomber"); bộ đồ hiện ra nhờ món ghi "Có món: …"; tìm theo **tên danh mục** (spec M06) nên "giay" ra Sandal thuộc Giày. | Không bỏ kết quả khớp giữa từ (để "somi" vẫn ra "Sơ mi"), chỉ xếp sau. | `search_test.dart` (3 test UX2-14); [ảnh](./screens_uxfix2/uxfix2_14_search.jpg) |
| UX2-15 | Nhỏ | ✅ | Home dùng một `CustomScrollView`: thẻ nhắc sao lưu và hàng chip cuộn theo lưới. | – | thử tay |
| UX2-16 | Nhỏ | ✅ | Chip "Danh mục", "Có giá?" (đổi tên từ "Giá"), "Sắp xếp" có bề rộng cố định nên chọn xong không làm chip khác nhảy. Thêm sắp xếp: Mới cập nhật / Giá thấp→cao / Giá cao→thấp (món chưa có giá ở cuối). | – | `product_filter_test.dart` (`sortProducts`) |
| UX2-17 | Nhỏ | ✅ | Tab Đã có: bỏ chữ "Đã có" lặp; hiện "Đã mua X" (giá đã trả) hoặc giá tham khảo; dòng đầu "N món". | – | – |
| UX2-18 | Nhỏ | ✅ | Ô ảnh có chữ "Chọn ảnh"; dòng gợi ý trên nút Lưu "Chọn ảnh hoặc dán link mua để lưu món đồ." (nút Lưu mờ cho tới khi có ảnh/link, như form bộ đồ) thay cho thông báo che nút; `helperMaxLines: 3` cho "Giá đã mua". | – | [ảnh](./screens_uxfix2/uxfix2_18_form.jpg) |
| UX2-19 | Nhỏ | ✅ | Thêm nhanh: link đã lưu → "Link này đã có ở món “…”" + nút Xem (không chặn lưu, theo quy tắc biến thể của Phiên C). Chữ đi kèm link thành gợi ý tên ("Dùng tên: …", ưu tiên hơn tên từ đường link). Chia sẻ chữ không có link → "Không thấy link trong nội dung được chia sẻ…". | So link theo `normalized_url` có sẵn. | `quick_add_flow_test.dart` (2 test), `quick_add_logic_test.dart`; [ảnh](./screens_uxfix2/uxfix2_19_dupe.jpg) |
| UX2-20 | Nhỏ | ✅ | ⋮ của dòng → "Đổi tên vị trí". | – | test UX2-20 |
| UX2-21 | Nhỏ | ✅ | Tên bộ đồ trên thẻ 2 dòng, chiều cao thẻ tính theo cỡ chữ; nhãn "Giá (không bắt buộc)" + dòng phụ "Giá tham khảo, đơn vị đồng"; ô chọn bộ đồ/vị trí không cố định chiều cao (`itemHeight: null`). | Hàng lọc Muốn mua vẫn xuống nhiều dòng ở chữ 160% (Wrap, không bị cắt). | [ảnh](./screens_uxfix2/uxfix2_21_font160.jpg) |
| UX2-22 | Nhỏ | ✅ | Tên gợi ý từ link cắt ở ranh giới từ (≤ 60 ký tự) và giữ chữ hoa của link ("NASA"). | – | `suggest_product_name_test.dart` |

## 2. Phát hiện thêm khi thử tay (đã sửa)

- Thông báo có nút "Xem" (UX2-04) **không tự tắt** trên Flutter 3.41 (SnackBar có action mặc định `persist`) → đặt `persist: false`.
- Hộp "Thêm món đồ" với 3 nút bị xếp dọc → chuyển "Chỉ tạo vị trí trống" vào nội dung hộp.
- UX2-08 bản đầu (PopScope ở shell) đạt test nhưng trên máy vẫn thoát app → đổi chỗ đặt (xem bảng).

## 3. Chưa kiểm được / còn lại

- Máy thật: bàn phím che form, gõ tiếng Việt có dấu, predictive back trên Android cũ hơn (đã thử Android 16 emulator).
- "Read aloud" trên thanh công cụ chữ do hệ thống thêm.
- Thêm vị trí mới ngay trong Thêm nhanh (xem UX2-04).
- Thử tay bản thử chưa gồm chỉnh "bộ đồ nhớ từ lần trước chỉ chọn sẵn khi còn vị trí trống" (sửa sau khi thử; chỉ chạy test).
