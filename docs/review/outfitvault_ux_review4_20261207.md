# 🧪 BÁO CÁO KIỂM THỬ UX VÒNG 4: OutfitVault

> **Ngày:** 2026-12-07. **Thiết bị:** emulator `giank_shot` (1080x2400, 420dpi, máy đặt tiếng Anh, Android 16), **bản release** đang cài (có bản sửa vòng 3, commit 8183563). **Dữ liệu:** thật từ Shopee, 12 bộ đồ · 32 món · 44 ảnh. **Cách làm:** dùng như người dùng qua adb (chạm, kéo, gõ không dấu, chia sẻ chữ kiểu Shopee bằng intent `SEND`, khôi phục thật), ở giao diện Tối và Sáng, cỡ chữ 1.0 và 1.6. **Không sửa code**; chỉ đọc code để xác nhận nguyên nhân UX4-01, 04, 06.
> **Lúc nhận máy:** hộp "System UI isn't responding" lặp lại; bấm Wait không hết nên đã `adb emu kill` và khởi động lại bằng `-no-snapshot-load`. Dữ liệu app còn nguyên.
> **Dọn dẹp:** đã khôi phục `OutfitVault_du_lieu_that.zip` (về 12 · 32 · 44), xoá 2 ảnh thử `Pictures/ux4test_*.jpg` (cả bản ghi MediaStore). Không tạo file sao lưu nào. Cỡ chữ 1.0, xoay tự động bật, app ở giao diện "Tối".
> Ảnh minh hoạ **không đưa vào git** (có hình sản phẩm Shopee hoặc ảnh thử). Tên ảnh trong bảng nằm ở thư mục scratchpad của phiên, sẽ mất khi máy dọn thư mục tạm.

## 1. Tóm tắt

### 5 vấn đề tệ nhất

1. **UX4-01 (Khó chịu)** – "Gắn vào bộ đồ" từ chi tiết món: chạm chip "Áo (đã có món)" là **gắn ngay**, tạo vị trí "Áo" thứ hai chứa… cái kính. Bộ đã gắn vẫn gắn thêm được, nên cùng một món nằm 2 vị trí trong 1 bộ.
2. **UX4-03 (Khó chịu)** – Thêm nhanh, chọn bộ đồ: app **tự chọn vị trí trống đầu tiên** bất kể món là gì. Quần jean bị gắn vào vị trí "Giày" mà người dùng không để ý.
3. **UX4-02 (Khó chịu)** – Thêm nhanh từ chữ Shopee: app đã đọc được tên và giá (chip "Dùng tên", "Dùng giá") nhưng nếu bấm **Lưu** ngay thì món tên "s.shopee.vn – 07/12", **không giá**.
4. **UX4-04 (Khó chịu)** – Tạo món mới từ vị trí "Giày" (Chọn món đồ → Tạo món đồ mới): Danh mục để "Chưa chọn", món lưu xong **không thuộc danh mục Giày**, lọc Giày không thấy.
5. **UX4-05 (Khó chịu)** – Dán nguyên đoạn chữ chia sẻ Shopee vào ô "Link mua" (Thêm nhanh từ nút trên Home): báo lỗi "Link phải bắt đầu bằng http://", không tự tách link/tên/giá như khi chia sẻ vào app.

**Số liệu:** 13 vấn đề mới (0 nghiêm trọng, 5 khó chịu, 8 nhỏ). Không gặp treo hay văng.

### Kiểm lại vòng 3: **17/18 đạt** (UX3-01…18 trừ UX3-11, cộng UX2-21); UX3-12 đạt một phần (chưa thấy thông báo cuối)

| Mã | Kết quả | Ghi chú |
|---|---|---|
| UX3-01 | ✅ Đạt | Sửa bộ đồ → Đổi ảnh → Dùng ảnh này: form hiện ảnh mới + "Ảnh mới sẽ được dùng khi bạn bấm Lưu.". Back → hỏi "Bỏ nội dung đang nhập?" → Bỏ: ảnh cũ còn nguyên (chi tiết, Home). Làm lại rồi **Lưu**: ảnh đổi ở chi tiết và Home. Ảnh bìa cũ được dọn (số ảnh 44 → 45 sau khi thêm 1 món có ảnh + đổi 1 bìa). Xem thêm UX4-11. |
| UX3-02 | ✅ Đạt | Xem Muốn mua/chi tiết bộ → Cài đặt → Dọn (2,0 MB → 320 KB) → về nền → `am send-trim-memory … COMPLETE` → mở lại: Muốn mua, chi tiết bộ, chi tiết món đều có ảnh nhỏ, không có móc áo. (Gửi `RUNNING_CRITICAL` khi app đang mở bị Android từ chối, nên ép ở nền.) |
| UX3-03 | ✅ Đạt | Thêm bộ đồ → ảnh ngang → Giữ nguyên ảnh gốc: form hiện trọn ảnh như chi tiết. Thẻ Home vẫn cắt mạnh: xem UX4-07. |
| UX3-04 | ✅ Đạt | Tên tối đa 2 dòng ở Muốn mua, Chọn món, Tìm kiếm. Chi tiết món: không còn tên trên thanh trên, tên cỡ vừa (3 dòng với tên kính dài). |
| UX3-05 | ✅ Đạt | Cỡ 1.0: "Danh mục", "Có giá?", "Sắp xếp" đủ chữ. Cỡ 1.6: chip giãn, xuống 3 hàng, không cắt chữ nào. |
| UX3-06 | ✅ Đạt | Thu về 50%, kéo hết về góc trên trái rồi dưới phải: góc ảnh dừng đúng ở tâm khung, không kéo ra ngoài được. Vẫn có thể lưu ảnh chiếm 1/4 khung (theo đúng thiết kế "phủ tâm"). |
| UX3-07 | ✅ Đạt | "giay": "Bộ đồ (11)" chỉ 3 dòng + "Xem thêm 8 bộ đồ", "Món đồ (6)" ngay dưới; "Có món:" nêu đúng món giày. |
| UX3-08 | ✅ Đạt | Nút "Gắn vào bộ đồ" có, chọn bộ (ghi "đã gắn") → chọn vị trí → "Đã gắn vào “…”" + Xem. Nhưng hộp chọn vị trí dễ bấm nhầm: xem **UX4-01**. |
| UX3-09 | ✅ Đạt | Hộp "Thêm món đồ": "Chọn món đồ" và "Chỉ tạo vị trí trống" mờ cho tới khi gõ tên, có dòng gợi ý. |
| UX3-10 | ✅ Đạt | Chia sẻ "Xem Áo Thun … với giá ₫129.000. Mua ngay trên Shopee! https://s.shopee.vn/…": chip "Dùng tên: Áo Thun Nam Nữ Form Rộng Cotton 100% Basic Unisex" (sạch), "Dùng giá: 129.000đ"; khoảng giá "₫189.000 - ₫259.000" lấy 189.000; có ô Danh mục. Nhưng bấm Lưu ngay thì mất cả hai: xem **UX4-02**. |
| UX3-11 | ⏸️ Chờ quyết | Chưa làm (Váy/Đầm, Mũ). Dữ liệu thật đã có vị trí "Mũ (không bắt buộc)" tự gõ trong bộ "Bụi bặm cuối tuần" nhưng hộp chọn vị trí không có chip Mũ. |
| UX3-12 | 🟡 Đạt một phần | Đang đọc file: "Đang kiểm tra file sao lưu…" ✅. Sau khi Thay thế, app về Home ngay; tôi không bắt kịp thông báo "Đã khôi phục xong." (code có, `app_host.dart:23`) nên chưa xác nhận bằng mắt. Màn sao lưu sau đó: "Chưa tạo bản sao lưu cho dữ liệu hiện tại" (dễ hiểu hơn câu cũ). |
| UX3-13 | ✅ Đạt | "Đổi ảnh" + "Chỉnh lại" dưới ảnh ở Thêm/Sửa bộ đồ, Thêm món; ô ảnh món vuông. Back trong màn Chỉnh lại giữ ảnh đã chỉnh trước. Nhưng Chỉnh lại không nhớ cách chỉnh cũ: xem UX4-06. |
| UX3-14 | ✅ Đạt | Kính lúp bấm được; chip "Vừa khung"/"Lấp đầy khung" có dấu ✓; lúc xử lý có vòng xoay + "Đang xử lý...", các nút mờ đi. Sáng và tối đều rõ. |
| UX3-15 | ✅ Đạt | Thẻ Home đúng 3:4, ảnh đã căn khung 3:4 hiện đủ. |
| UX3-16 | ✅ Đạt | Hàng lọc cuộn theo danh sách; Đã đặt + Giày → "0 món", "Không có món phù hợp", nút "Bỏ lọc" trả về đủ 25 món. |
| UX3-17 | ✅ Đạt | Tạo bản sao → mở bản sao, "Đã tạo bản sao. Bạn đang xem bản sao." + nút Sửa. |
| UX3-18 | ✅ Đạt | "Mở link mua", "Chưa có món nào. Bấm Thêm món đồ ở dưới." cho bộ mới; Chọn món không còn "shopee.vn". Tên tự đặt còn lệch nhau: UX4-10. |
| UX2-21 | ✅ Đạt | Cỡ 1.6, Thêm nhanh: "Không gắn, lưu riêng vào thư viện" xuống 2 dòng trọn chữ; "Tiệc công ty", "Giày" ở ô vị trí không xén. |

## 2. Vấn đề mới

| Mã | Màn hình | Mô tả (góc nhìn người dùng) | Tái hiện | Mức | Gợi ý sửa | Ảnh (scratchpad) |
|---|---|---|---|---|---|---|
| UX4-01 | Chi tiết món → Gắn vào bộ đồ | (a) Chip "Áo (đã có món)" có dấu ✓ trông như "đã chọn"; chạm vào là **gắn ngay**, không hỏi, tạo vị trí "Áo" thứ hai chứa cái kính ("Đã có 0/4" thành "0/5"). (b) Chip đúng danh mục của món (Phụ kiện) không được làm nổi. (c) Bộ ghi "đã gắn" vẫn gắn thêm được: kính nằm ở cả "Áo" và "Phụ kiện" trong cùng bộ, "Đã có 1/6". Code: `product_detail_screen.dart:130-143` chỉ tái dùng vị trí **trống** cùng tên, còn lại luôn `addSlot`. | Mở "Kính đổi màu…" → Gắn vào bộ đồ → Bụi bặm cuối tuần → chạm "Áo (đã có món)". Làm lại, chọn bộ "đã gắn" → Phụ kiện. | Khó chịu | Đánh dấu sẵn chip theo danh mục của món; chip "đã có món" hỏi "Thay món đang có / Thêm vị trí Áo thứ hai?" (hoặc ghi rõ "+ thêm Áo nữa"); bộ "đã gắn" mờ đi hoặc hỏi lại. Dấu ✓ đổi thành biểu tượng khác (ví dụ chấm đầy) để không giống "đã chọn". | `g2.jpg`, `g4` (ui dump) |
| UX4-02 | Thêm nhanh (chia sẻ chữ) | Tên và giá đọc được chỉ nằm ở chip gợi ý. Người dùng điển hình chia sẻ xong bấm **Lưu** luôn → món tên "s.shopee.vn – 07/12", "Chưa có giá"; danh sách Muốn mua đầy tên vô nghĩa. Dòng phụ "Để trống thì app đặt: s.shopee.vn – 07/12" cũng gợi ý điều này. | Chia sẻ chữ Shopee → Lưu ngay | Khó chịu | Khi lưu mà ô Tên/Giá trống thì dùng giá trị gợi ý (giữ chip để người dùng thấy trước); dòng phụ đổi thành "Để trống thì dùng: <tên gợi ý>". Back vẫn không cần hỏi vì người dùng chưa gõ gì. | `q1.jpg`, `q2.jpg` |
| UX4-03 | Thêm nhanh → Gắn vào bộ đồ | Chọn bộ "Tiệc công ty" thì ô "Vị trí trong bộ đồ" tự điền **"Giày"** (vị trí trống duy nhất) cho món "Quần Jean Nam Ống Suông…". Hai lựa chọn còn lại "(sẽ thay món hiện có)", không có "Thêm vị trí mới". Lưu xong quần jean nằm ở vị trí Giày. | Chia sẻ chữ quần jean → Gắn vào bộ đồ: Tiệc công ty → Lưu | Khó chịu | Chỉ tự chọn khi vị trí trống khớp danh mục (hoặc tên gợi ý chứa tên vị trí); không thì để "Chọn vị trí…" bắt chọn. Thêm lựa chọn "Vị trí mới…" (dùng `AddSlotDialog`). | `L6.jpg`, `L8.jpg` |
| UX4-04 | Chọn món đồ (cho vị trí) → Tạo món đồ mới | Màn chọn món biết rõ "Cho vị trí: Giày", "Danh mục Giày", nhưng form Thêm món để Danh mục "Chưa chọn". Lưu xong món không thuộc Giày: lọc Giày ở Muốn mua chỉ ra 3 món cũ; lần sau chọn giày không được ưu tiên. Tên tự đặt "Giày – 07/12". Code: `ProductFormScreen` chỉ nhận `suggestionLabel` (dùng cho tên), không nhận danh mục (`router.dart:69`). | Bộ đồ → Giày (Chưa chọn món) → Tạo món đồ mới → ảnh + giá → Lưu → Muốn mua lọc Giày | Khó chịu | Truyền danh mục của vị trí sang form và điền sẵn (vẫn sửa được). Nếu vị trí không có danh mục, đoán theo tên vị trí khớp tên danh mục. | `n1.jpg` |
| UX4-05 | Thêm nhanh (nút trên Home) | Nhiều người bấm "Sao chép" trong Shopee rồi dán, được cả đoạn "Xem … với giá … https://s.shopee.vn/…". Dán vào ô Link mua: không gợi ý tên/giá, bấm Lưu báo "Link phải bắt đầu bằng http:// hoặc https://". Chia sẻ thẳng vào app thì xử lý được đoạn này. | Thêm nhanh → dán đoạn chữ có link → Lưu | Khó chịu | Khi ô Link có chữ không phải link: tách link đầu tiên vào ô, đưa phần còn lại qua `sharedTextName`/`sharedTextPrice` như luồng chia sẻ. Áp dụng cả ô Link ở form Thêm món. | `Q3` (ui dump) |
| UX4-06 | Chỉnh ảnh (nút "Chỉnh lại") | Chỉnh lại mở về mặc định (Vừa khung, 100%, giữa), mất cách chỉnh vừa làm (đã chọn "Lấp đầy khung" hoặc kéo lệch). Muốn sửa chút xíu phải làm lại từ đầu. Code: `image_adjust_screen.dart:81` luôn bắt đầu `Framing()`. | Thêm món → ảnh → kéo lệch/thu 50% → Dùng ảnh này → Chỉnh lại | Nhỏ | Lưu `Framing` cuối cùng cùng `_source`, mở lại với giá trị đó. | `c34.jpg`, `f4.jpg` |
| UX4-07 | Home (bộ đồ "Giữ nguyên ảnh gốc") | Ảnh ngang giữ nguyên gốc: form và chi tiết hiện trọn, thẻ Home chỉ thấy khoảng 40% giữa ảnh (mất cả bốn góc). Với ảnh ghép Shopee là mất nửa số món. Nút "Giữ nguyên ảnh gốc" không nói trước điều này. | Thêm bộ đồ → ảnh ngang → Giữ nguyên ảnh gốc → Lưu → Home | Nhỏ | Thẻ Home dùng `contain` trên nền xám cho ảnh không đúng 3:4; hoặc ghi dưới nút "Trang chủ sẽ cắt phần thừa". | `N45.jpg` |
| UX4-08 | Home, cỡ chữ 160% | Tên bộ 2 dòng ("Công sở thanh / lịch") dính sát mép thẻ hàng dưới, chân chữ "lịch" chạm ảnh. | Cỡ chữ 1.6 → Home | Nhỏ | Cộng khoảng cách dưới tên theo `textScaler` khi tính chiều cao ô lưới. | `crop1.png` |
| UX4-09 | Thêm nhanh, cỡ chữ 160% | Chip "Dùng tên: Quần Jean Nam Ố…" bị cắt, không đọc được tên sẽ dùng. Dòng "Để trống thì app đặt: s.shopee.vn – 07/12" vẫn hiện sau khi ô Tên đã có chữ. | Chia sẻ chữ dài, cỡ chữ 1.6 | Nhỏ | Chip cho phép 2 dòng; ẩn dòng phụ khi ô đã có chữ. | `L3.jpg` |
| UX4-10 | Toàn app (tên tự đặt) | Bốn kiểu tên tự đặt: "Món đồ – 07/12 20:38" (Thêm nhanh không link), "s.shopee.vn – 07/12" (có link), "Giày – 07/12" (từ vị trí), "Outfit – 07/12/2026 20:36" (bộ đồ). Hai món tạo cùng ngày từ cùng nguồn trùng tên. | Tạo món/bộ không gõ tên | Nhỏ | Một mẫu chung có giờ ("Món đồ 07/12 20:38", "Bộ đồ 07/12 20:36"); ưu tiên tên gợi ý (UX4-02). | – |
| UX4-11 | Sửa bộ đồ → Back sau Đổi ảnh | Hộp hỏi ghi "Những gì bạn vừa nhập sẽ không được lưu." trong khi người dùng chỉ đổi ảnh, không nhập gì. Hiểu được nhưng hơi lạ. | Đổi ảnh → Dùng ảnh này → Back | Nhỏ | "Ảnh mới và thay đổi chưa lưu sẽ bị bỏ." khi có ảnh nháp. | – |
| UX4-12 | Bộ chọn ảnh hệ thống | Chạm một ảnh không trả về ngay mà chuyển sang chế độ chọn (ô ✓, thanh "1 · Preview · Done"), phải bấm **Done**. App gọi `pickImage` (một ảnh, `photo_picker.dart:14`) nên có thể là hành vi của Android 16/emulator. | Bất kỳ "Chọn ảnh" | Nhỏ | Cần đối chiếu máy thật Android 13–15. Nếu máy thật cũng vậy, xem lại bản `image_picker_android` hoặc dùng `PickVisualMedia` một ảnh. | `p1.jpg`, `c1` (ui dump) |
| UX4-13 | Chi tiết món | Món dùng trong ≥3 bộ đồ: nút "Gắn vào bộ đồ" bị đẩy xuống mép dưới, phải cuộn mới thấy; không có gợi ý là còn nội dung bên dưới. | Mở "Kính đổi màu…" sau khi gắn vào bộ thứ 3 | Nhỏ | Đưa "Gắn vào bộ đồ" lên ngang tiêu đề "Đang dùng trong N bộ đồ" (nút chữ nhỏ bên phải). | `g3b.jpg` |

**Nên sửa trước khi chia cho bạn bè:** UX4-01, 02, 03, 04 (đều làm sai dữ liệu một cách lặng lẽ: món vào nhầm vị trí/danh mục, tên vô nghĩa); sau đó UX4-05, 06.

## 3. Điểm tốt

- Bản sửa vòng 3 chắc chắn: 17/18 mục kiểm được đều đạt trên máy, kể cả hai mục khó (UX3-01 ảnh nháp, UX3-02 ảnh nhỏ sau Dọn + giải phóng bộ nhớ).
- Đổi ảnh bộ đồ giờ an toàn: ảnh nháp xem trước rõ, câu "Ảnh mới sẽ được dùng khi bạn bấm Lưu." đúng chỗ, ảnh cũ được dọn khi lưu (không để file mồ côi).
- Chỉnh ảnh rõ ràng ở cả Sáng và Tối: chip có ✓, vòng xoay lúc xử lý, không còn kéo ra được ảnh trắng.
- Thêm nhanh đọc chữ Shopee tốt: bỏ "Xem"/"với giá…/Mua ngay…", lấy giá thấp của khoảng giá, báo "Đã lưu và gắn vào “Tiệc công ty”." + Xem.
- Hộp xoá món dùng chung (chưa kiểm vòng 3) rất tốt: nêu tên 3 bộ đồ, nói rõ "các vị trí đó sẽ để trống để bạn chọn lại", nút Xóa đỏ.
- Cỡ chữ 160%: chip lọc, Thêm nhanh, Tìm kiếm, chi tiết bộ đồ đều không cắt chữ, không tràn.
- Khôi phục vẫn an toàn: số trước/sau đúng (13·36·46 → 12·32·44), hai lớp xác nhận, nút an toàn nổi bật.

## 4. Chưa kiểm được / cần máy thật

- Thông báo "Đã khôi phục xong." (UX3-12) chưa bắt được bằng mắt.
- Chuỗi chia sẻ thật từ app Shopee (chữ dùng trong thử là tôi soạn theo kiểu Shopee); gõ tiếng Việt có dấu (adb chỉ gõ được không dấu; chữ có dấu chỉ thử qua intent).
- Bộ chọn ảnh trên máy thật (UX4-12); chụm hai ngón khi chỉnh ảnh; ảnh chụp thật có EXIF xoay.
- Trang đích của link mua (Chrome trên emulator chưa thiết lập, không đồng ý điều khoản); Google Drive trong hộp chọn file; Tạo/Chia sẻ file sao lưu (không tạo để khỏi phải dọn).
- Thẻ nhắc sao lưu trên Home (không hiện trong lần thử).
- Tạo bản sao ở chế độ cỡ chữ lớn; xoay máy (không thử lại vòng này).

XONG: commit d409583 | 13 vấn đề mới (0 nghiêm trọng) | Kiểm lại vòng 3: 17/18 đạt | Còn: UX3-11 chờ quyết, UX3-12 chưa thấy thông báo cuối, UX4-12 cần máy thật
