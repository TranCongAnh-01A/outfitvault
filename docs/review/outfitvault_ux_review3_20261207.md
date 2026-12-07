# 🧪 BÁO CÁO KIỂM THỬ UX VÒNG 3: OutfitVault

> **Ngày:** 2026-12-07. **Thiết bị:** emulator `giank_shot` (1080x2400, 420dpi, máy đặt tiếng Anh, Android 16), **bản release** đang cài. **Dữ liệu:** thật từ Shopee, 12 bộ đồ · 32 món · 44 ảnh (`OutfitVault_du_lieu_that.zip`). **Cách làm:** dùng như người dùng qua adb (chạm, gõ không dấu, chia sẻ chữ/link, sao lưu và khôi phục thật). **Không sửa code**; chỉ đọc code để xác nhận nguyên nhân UX3-01 và UX3-02.
> **Dọn dẹp:** đã khôi phục `OutfitVault_du_lieu_that.zip` (12 · 32 · 44), xoá file sao lưu và 4 ảnh thử tự tạo, cỡ chữ 1.0, xoay tự động bật, giao diện app để "Tối" như lúc nhận máy (bản khôi phục trên máy ở trạng thái "chưa sao lưu").
> Ảnh minh hoạ (tên `ux3_*` trong bảng): **không đưa vào git** vì có hình sản phẩm Shopee. Xem tạm bằng `git show claude/ux-3-2d41bf:docs/review/screens_ux3/<tên>.jpg` khi nhánh còn.

## 1. Tóm tắt

### 5 vấn đề tệ nhất

1. **UX3-01 (Nghiêm trọng)** – Sửa bộ đồ → "Đổi ảnh" **ghi ngay**, chưa bấm Lưu. Back không hỏi, ảnh cũ mất.
2. **UX3-02 (Khó chịu)** – Sau "Dọn bộ nhớ đệm ảnh", một số ảnh nhỏ **biến thành biểu tượng móc áo** cho tới khi đóng mở lại app. Người dùng tưởng mất ảnh, trong khi nút này hứa "ảnh của bạn không bị ảnh hưởng".
3. **UX3-03 (Khó chịu)** – Bấm "Giữ nguyên ảnh gốc" xong, form lại hiện ảnh **bị cắt** hai bên. Người dùng tưởng app không nghe lời.
4. **UX3-04 (Khó chịu)** – Tên món Shopee rất dài: danh sách cắt còn 1 dòng (khó phân biệt hai đôi giày), tìm kiếm lại xổ 4 dòng mỗi món.
5. **UX3-05 (Khó chịu)** – Nút lọc bị cắt chữ: "Giá giảm d…" ngay ở cỡ chữ thường; "Danh…", "Có gi…", "Sắp …" ở chữ 160%.

**Số liệu:** 18 vấn đề mới (1 nghiêm trọng, 10 khó chịu, 7 nhỏ). Không gặp treo hay văng.

### Kiểm lại vòng 2: **20/21 đạt** (UX2-01…21), UX2-22 cũng đạt

| Mã | Kết quả | Ghi chú |
|---|---|---|
| UX2-01 | ✅ Đạt | Thêm và xoá dữ liệu sau khi xuất: số liệu đổi ngay, báo "Có thay đổi chưa sao lưu". |
| UX2-02 | ✅ Đạt | Chọn vị trí Giày rồi Back: không tạo gì. Xem thêm UX3-09. |
| UX2-03 | ✅ Đạt | Chi tiết bộ đồ, chi tiết món hiện trọn ảnh. |
| UX2-04 | ✅ Đạt | Tự chọn vị trí trống; chưa chọn thì báo lỗi tại ô; thông báo có "Xem" và tự tắt. |
| UX2-05 | ✅ Đạt | "2 món · Đã đặt: 505.120đ". |
| UX2-06 | ✅ Đạt | Hỏi trước, nêu tên món, nút đỏ. |
| UX2-07 | ✅ Đạt | Vị trí "Giày": 5 đôi giày đứng đầu. |
| UX2-08 | ✅ Đạt | Back ở Muốn mua về tab Bộ đồ, giữ bộ lọc. |
| UX2-09 | ✅ Đạt | Cắt / Sao chép / Dán / Chia sẻ. Còn "Read aloud" (Android thêm) và tên "Outfit – …" (đã quyết giữ). |
| UX2-10 | ✅ Đạt | Xoay máy, app vẫn dọc. |
| UX2-11 | ✅ Đạt | Liệt kê bộ đồ, chạm mở được. Không thử lại hộp xoá món. |
| UX2-12 | ✅ Đạt | Chạm "Giá đã mua" mở hộp nhập. |
| UX2-13 | ✅ Đạt | `1234567` thành `1.234.567`. |
| UX2-14 | ✅ Đạt | Có trạng thái, nút ✕, "Có món: …", "giay" ra cả sandal. Xem thêm UX3-07. |
| UX2-15 | ✅ Đạt (một phần chưa kiểm) | Hàng chip cuộn theo lưới. Thẻ nhắc sao lưu không hiện trong lần thử này nên chưa kiểm. |
| UX2-16 | ✅ Đạt, ⚠️ sinh **UX3-05** | Chip không nhảy chỗ, sắp xếp theo giá chạy đúng; bề rộng cố định làm cắt chữ. |
| UX2-17 | ✅ Đạt | "Đã mua X", "N món". Món chỉ có giá tham khảo hiện số trơn, không nhãn. |
| UX2-18 | ✅ Đạt | Ô "Chọn ảnh", dòng gợi ý trên nút Lưu. |
| UX2-19 | ✅ Đạt | Báo link trùng kèm "Xem"; chia sẻ chữ không link có giải thích. Xem thêm UX3-10. |
| UX2-20 | ✅ Đạt | Có "Đổi tên vị trí". |
| UX2-21 | ❌ **Chưa đạt** | Tên thẻ 2 dòng và nhãn giá đã ổn; nhưng ở chữ 160% ô "Không gắn, lưu riêng vào thư viện" mất chữ "viện", chân chữ bị xén, ba chip lọc bị cắt (`ux3_10_them_nhanh`, `ux3_05_chip_loc_cat`). |
| UX2-22 | ✅ Đạt | "Ao thun NASA form rong … mem mai": cắt đúng từ, giữ chữ hoa. |

## 2. Vấn đề mới

| Mã | Màn hình | Mô tả (góc nhìn người dùng) | Tái hiện | Mức | Gợi ý sửa | Ảnh |
|---|---|---|---|---|---|---|
| UX3-01 | Sửa bộ đồ | "Đổi ảnh" → "Dùng ảnh này" là ảnh đã đổi thật, dù màn hình vẫn có nút "Lưu". Back không hỏi, không thông báo, không hoàn tác. Form Sửa món thì ngược lại: Back có hỏi "Bỏ nội dung đang nhập?". | Mở bộ đồ → ⋮ → Sửa → Đổi ảnh → chọn ảnh → Back | **Nghiêm trọng** | Giữ ảnh mới ở trạng thái nháp, chỉ ghi khi bấm Lưu; tính vào "dirty" của `DiscardGuard`. Nguyên nhân: `outfit_edit_screen.dart:66-84` gọi `replaceImage` ngay. | `ux3_01_doi_anh_luu_ngay` (cũ · mới, chưa Lưu · sau Back) |
| UX3-02 | Cài đặt → Dọn bộ nhớ đệm ảnh | Ảnh nhỏ từng xem trước đó hiện biểu tượng móc áo, đóng mở app mới trở lại. | Mở một món có "Đang dùng trong 2 bộ đồ" → Cài đặt → Dọn → mở lại món. Trên emulator tôi ép giải phóng bộ nhớ ảnh (`am send-trim-memory`) để tái hiện chắc chắn; lần đầu gặp thì xảy ra tự nhiên sau khi xem nhiều ảnh. | Khó chịu | Sau khi dọn, `invalidate(thumbnailProvider)`. Suy đoán từ code: provider không `autoDispose` còn giữ đường dẫn file đã xoá (`lib/app/providers.dart:69`). | `ux3_02_don_dem_mat_anh` |
| UX3-03 | Thêm bộ đồ sau "Giữ nguyên ảnh gốc" | Ảnh ngang hiện trong form bị cắt hai bên (mất chữ ở bốn góc); chi tiết lại hiện đủ, Home lại cắt. Ba nơi ba kiểu. | Thêm bộ đồ → ảnh ngang → Giữ nguyên ảnh gốc | Khó chịu | Form Thêm dùng `contain` như form Sửa. | `ux3_03_giu_nguyen_bi_cat` |
| UX3-04 | Muốn mua, Đã có, Chọn món, Tìm kiếm, Chi tiết món | Danh sách cắt tên còn 1 dòng ("Giày Penny loafer Da Bò Công Sở đế c…"). Tìm kiếm không giới hạn dòng, 3 món kín màn hình. Chi tiết món: tên chữ to 4 dòng, lặp lại (bị cắt) trên thanh trên, đẩy nút trạng thái xuống. | Tab Muốn mua; tìm "jean"; mở Áo khoác bò | Khó chịu | Thống nhất tối đa 2 dòng; chi tiết dùng cỡ chữ nhỏ hơn, bỏ tên trên thanh trên. | `ux3_04_ten_dai` |
| UX3-05 | Muốn mua / Đã có | "Giá giảm d…" ở cỡ chữ 1.0; chữ 160% còn "Danh…", "Có gi…", "Sắp …", không đoán được nút gì. | Sắp xếp → Giá cao đến thấp; chỉnh cỡ chữ 1.6 | Khó chịu | Bề rộng tối thiểu thay vì cố định, hoặc tính theo cỡ chữ; nhãn ngắn ("Giá ↓"). | `ux3_05_chip_loc_cat` |
| UX3-06 | Chỉnh ảnh | Thu về 50% rồi kéo ra góc: lưu được ảnh **gần như trắng toàn bộ**, không cảnh báo. Ảnh nhỏ trong danh sách thành ô trắng. | Thêm món → ảnh → thanh trượt hết trái → kéo vào góc → Dùng ảnh này | Khó chịu | Chặn để ảnh luôn phủ tâm khung (hoặc ít nhất nửa mỗi chiều). | `ux3_06_luu_anh_trang` |
| UX3-07 | Tìm kiếm | "giay" ra 10 bộ đồ rồi mới tới phần "Món đồ": muốn tìm đôi giày phải cuộn hết. Tìm "sneaker trang", bộ "Basic trắng đen" ghi "Có món: Áo thun…" (đôi sneaker bị cắt mất sau dấu "…"), nhìn như kết quả sai. | Tìm "giay", "sneaker trang" | Khó chịu | Thu gọn phần Bộ đồ (3 dòng + "Xem thêm") hoặc đổi thành tab; "Có món:" nêu món khớp nhiều từ nhất, 1 dòng. | `ux3_07_tim_kiem` |
| UX3-08 | Chi tiết món | "Chưa dùng trong bộ đồ nào" nhưng **không có nút gắn vào bộ**. Món lưu riêng từ Thêm nhanh phải tự vào từng bộ → Thêm món đồ → chọn vị trí → tìm lại món. | Mở món chưa gắn | Khó chịu | Nút "Gắn vào bộ đồ" (chọn bộ → vị trí). | – |
| UX3-09 | Chi tiết bộ đồ → Thêm món đồ | Nút đậm "Chọn món đồ" bấm được khi chưa chọn gì → tạo vị trí tên **"Món đồ"**, danh sách chọn không ưu tiên danh mục nào. Người mới dễ bấm nút to nhất trước. | Thêm món đồ → Chọn món đồ → chọn một đôi giày | Khó chịu | Mờ nút cho tới khi gõ tên vị trí (các chip đã đi thẳng). | `ux3_09_vi_tri_mon_do` |
| UX3-10 | Thêm nhanh | Chữ chia sẻ kiểu Shopee "Xem … với giá ₫129.000. Mua ngay trên Shopee!": tên gợi ý dính chữ **"Xem"** và cụt ở "…Form"; giá có sẵn trong chữ không được điền. Form không có **Danh mục**, nên món lưu từ đây khó lọc và không được ưu tiên khi chọn. (Đoạn chữ do tôi soạn theo kiểu Shopee, cần đối chiếu máy thật.) | Chia sẻ đoạn chữ trên | Khó chịu | Bỏ "Xem " và đuôi "với giá…/Mua ngay…"; gợi ý giá; thêm ô Danh mục (hoặc lấy theo vị trí được gắn). | `ux3_10_them_nhanh` (trái) |
| UX3-11 | Danh mục (form món, bộ lọc, chọn vị trí) | Chỉ có Áo, Áo khoác, Quần, Giày, Phụ kiện, Túi, Khác. Dữ liệu thật có đầm, chân váy, mũ nhưng **không có Váy/Đầm, Mũ**; bạn bè nữ phải dồn vào "Khác" hoặc "Quần". | Thêm món đồ → Danh mục | Khó chịu | Thêm "Váy/Đầm" (và "Mũ"). Cần phiên chính quyết vì đụng dữ liệu seed/migration. | – |
| UX3-12 | Khôi phục | Đang đọc file để khôi phục mà hiện **"Đang chuẩn bị file sao lưu…"**. Xong lại báo "Bản sao lưu mới nhất chưa được tạo trên máy này", khó hiểu ngay sau khi vừa khôi phục. | Khôi phục từ file | Nhỏ | "Đang kiểm tra file…"; "Đã khôi phục xong." | `ux3_12_khoi_phuc_chu_sai` |
| UX3-13 | Form Thêm/Sửa | Chọn nhầm hay chỉnh lệch: ô ảnh không ghi "Đổi ảnh" (trừ Sửa bộ đồ), không có "Chỉnh lại"; phải chọn lại ảnh từ máy. Back trong màn Chỉnh ảnh bỏ luôn ảnh vừa chọn. Ô ảnh form món là khung đứng trong khi khung chỉnh là vuông. | Thêm món → chọn ảnh | Nhỏ | Nhãn "Đổi ảnh" dưới ô; ô xem trước vuông. | – |
| UX3-14 | Chỉnh ảnh | Mặc định "Vừa khung" nên ảnh chụp màn hình/ảnh ngang có dải trắng nếu bấm "Dùng ảnh này" ngay. Hai nút "Vừa khung/Lấp đầy" không cho biết đang chọn gì. Hai kính lúp trông như nút nhưng chạm không có gì. Chế độ tối: "Đang xử lý..." rất mờ, không có vòng xoay, phần còn lại của thanh trượt gần như vô hình. | Chọn ảnh ngang | Nhỏ | Kính lúp bấm được hoặc làm nhạt; thêm vòng xoay; tăng tương phản. Cân nhắc mặc định "Lấp đầy" cho khung món. | `ux3_14_chinh_anh_toi` |
| UX3-15 | Home | Thẻ bộ đồ không đúng tỷ lệ 3:4 nên xén thêm hai bên ảnh đã căn trong khung. Ảnh ghép của dữ liệu thật cũng bị xén chữ. | So thẻ Home với màn chi tiết | Nhỏ | Thẻ ảnh đúng 3:4. | – |
| UX3-16 | Muốn mua / Đã có | 3 hàng chip + dòng tổng **đứng yên khi cuộn**, chiếm ~1/3 màn hình. Đổi sắp xếp thì danh sách giữ vị trí cuộn cũ, tưởng chưa đổi. Lọc ra "0 món" không có nút xoá bộ lọc. | Cuộn tab Muốn mua; đổi sắp xếp; lọc Giày + Đã đặt | Nhỏ | Cho hàng lọc cuộn theo như Home; cuộn về đầu khi đổi lọc/sắp xếp; nút "Bỏ lọc". | – |
| UX3-17 | Chi tiết món → Tạo bản sao | Bản sao được tạo ngay, màn hình gần như không đổi (chỉ thêm "(bản sao)"), không thông báo; bấm thử vài lần là có món rác. | ⋮ → Tạo bản sao | Nhỏ | Thông báo "Đã tạo bản sao" hoặc mở thẳng form sửa. | – |
| UX3-18 | Toàn app | Chữ chưa thống nhất: "liên kết" / "link"; "Giá tham khảo (đ)" / "Giá (không bắt buộc)"; "Chưa thiết lập món bắt buộc" khó hiểu với bộ mới (nên là "Chưa có món nào"); "shopee.vn" lặp trên mọi dòng ở Chọn món, đẩy thông tin xuống 2 dòng. | – | Nhỏ | Chuẩn hoá từ; bỏ tên miền ở dòng chọn món. | – |

**Nên sửa trước khi chia cho bạn bè:** UX3-01, 02, 03, 05, 06, 09; sau đó UX3-04, 07, 11.

## 3. Điểm tốt

- Dữ liệu thật vẫn chạy mượt: giá lẻ (154.176đ) hiện đúng, tổng tiền cộng tay khớp, tìm không dấu ra đúng "blazer", "linen", "loafer", "jean", "dam", "sneaker trang".
- Đi từ bộ mới tới "Sẵn sàng để mặc" gọn: Thêm món đồ → chip Giày → chọn món → chip trạng thái → Đã có. Món dùng chung cập nhật ngay ở bộ khác.
- Chỉnh ảnh: mở nhanh cả với ảnh 12 MP (3000x4000), xử lý khoảng 1–3 giây trên emulator; kéo và thanh trượt phản hồi tốt; chữ 160% không vỡ; ảnh đã căn hiện đúng ở chi tiết.
- Chạm ảnh ở chi tiết món mở toàn màn hình, đọc được bảng size trên ảnh quảng cáo.
- Thêm nhanh: báo link trùng, bắt chọn vị trí, ghi rõ "(sẽ thay món hiện có)".
- Khôi phục rất an toàn: số trước/sau đúng, hai lớp xác nhận, nút an toàn nổi bật; đọc tốt ở chế độ tối.
- Trạng thái trống (yêu thích, lọc, tìm kiếm, chia sẻ không link) có hướng dẫn. "Xem món đã ẩn" đánh dấu "Đã ẩn" rõ.

## 4. Chưa kiểm được / cần máy thật

- **Trang đích của link mua:** app chuyển đúng sang Chrome, nhưng Chrome trên emulator đang ở màn thiết lập lần đầu (tôi không đồng ý điều khoản). Chưa thử mở app Shopee.
- Chụm hai ngón khi chỉnh ảnh (adb không giả lập được); ảnh chụp thật có xoay EXIF; thời gian xử lý trên máy yếu.
- Chuỗi chia sẻ thật từ app Shopee/Chrome; gõ tiếng Việt có dấu; bàn phím che form (bàn phím emulator ở dạng thanh nổi).
- Google Drive trong hộp chọn file; "Chia sẻ file sao lưu"; file sao lưu hỏng (đã đạt vòng trước); lần cài đầu tiên.
- Thẻ nhắc sao lưu trên Home (không hiện trong lần thử); hộp xoá món dùng chung.
- Đo UX-01..05 của spec bằng thời gian người thật (adb không phản ánh được).
