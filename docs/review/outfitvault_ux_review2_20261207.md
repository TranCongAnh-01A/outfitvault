# 🧪 BÁO CÁO KIỂM THỬ UX VÒNG 2: OutfitVault

> **Ngày:** 2026-12-07. **Thiết bị:** emulator `giank_shot` (1080x2400, 420dpi, máy đặt tiếng Anh), **bản release** đang cài, dữ liệu mẫu 10 bộ đồ / 24 món. **Cách làm:** dùng như người dùng thật qua adb (chạm, gõ không dấu, chia sẻ link, sao lưu/khôi phục thật). **Không sửa code**; chỉ đọc code ở 3 chỗ để xác nhận nguyên nhân (UX2-01, UX2-02, UX2-09).
> **Dọn dẹp:** đã khôi phục `OutfitVault_du_lieu_mau.zip` (10 bộ đồ · 24 món), xoá file sao lưu tự tạo, trả cỡ chữ 1.0, xoay tự động, giao diện "Theo máy". Lưu ý: khi thử bàn phím tôi có chuyển Gboard của emulator sang bàn phím nổi, có thể còn nhớ trạng thái này.
> Ảnh minh hoạ: [screens_ux2](./screens_ux2/) (11 ảnh, ~440 KB).

## 1. Tóm tắt

### 5 vấn đề tệ nhất

1. **UX2-01 (Nghiêm trọng)** – Màn Sao lưu hiện **số liệu cũ** và báo "Đã sao lưu, chưa có thay đổi mới" trong khi người dùng vừa xoá/sửa dữ liệu. Người dùng tin là đã an toàn nên không sao lưu lại.
2. **UX2-02 (Nghiêm trọng)** – "Thêm món đồ" → chạm "Giày" → đổi ý bấm Back: **vẫn tạo một vị trí rỗng**, kể cả khi đã có sẵn vị trí Giày trống. Tiến độ đổi từ 1/3 thành 1/4.
3. **UX2-03 (Nghiêm trọng)** – Ảnh bộ đồ ở màn chi tiết bị **cắt mất đầu và chân** (ảnh dọc bị cắt giữa). Đúng thứ người dùng cần nhìn: cả bộ phối.
4. **UX2-04 (Khó chịu)** – Thêm nhanh: đã chọn bộ đồ nhưng quên chọn vị trí → bấm Lưu thì **âm thầm không gắn vào bộ nào**.
5. **UX2-05 (Khó chịu)** – Tab Muốn mua, lọc "Đã đặt": danh sách có 2 món (980.000đ + 159.000đ) mà tổng ghi **"Còn muốn mua: 0đ"**.

**Số liệu:** 21 vấn đề mới (3 nghiêm trọng, 8 khó chịu, 10 nhỏ). Không gặp treo/văng.

### Kiểm lại 18 mục vòng 1: **18/18 đạt**, trong đó 3 mục sinh vấn đề mới

| Mã | Kết quả | Ghi chú |
|---|---|---|
| UX-01 | ✅ Đạt | Xem trước nêu số trước/sau, nút chính là "Hủy, giữ dữ liệu hiện tại", có xác nhận lần hai; dark mode đọc tốt ([ảnh](./screens_ux2/ux01_restore_preview_dark.jpg)). |
| UX-02 | ✅ Đạt | Thêm nhanh và Thêm món đồ đều hỏi "Bỏ nội dung đang nhập?"; chia sẻ chưa sửa gì thì thoát ngay. Chưa thử lại form Sửa bộ đồ/Sửa món. |
| UX-03 | ✅ Đạt | Chip trạng thái từng dòng, đổi tại chỗ; bộ khác dùng chung món cập nhật đúng. |
| UX-04 | ✅ Đạt | Không còn chữ "Slot". Tên tự đặt vẫn là "Outfit – …" (theo spec 4.1, xem UX2-09). |
| UX-05 | ✅ Đạt, ⚠️ sinh **UX2-03** | Danh sách món hiện sớm hơn, nhưng ảnh bị cắt. |
| UX-06 | ✅ Đạt | Xoá bộ đồ từ kết quả tìm rồi Back: kết quả đã biến mất. |
| UX-07 | ✅ Đạt | "ao so mi", "di bien", "somi" ra đúng. Ô tìm trong Chọn món đồ cũng khớp theo từ ("trang somi" ra "Áo sơ mi trắng oxford"). Chưa gõ được chữ có dấu. |
| UX-08 | ✅ Đạt | Chữ 160%: giá hiện đủ. |
| UX-09 | ✅ Đạt | Câu lỗi dễ hiểu; hộp lỗi đọc tốt cả sáng và tối. |
| UX-10 | ✅ Đạt, ⚠️ sinh **UX2-02** | Có trạng thái + "dùng trong N bộ", "Tạo món đồ mới" đứng đầu. |
| UX-11 | ✅ Đạt | Hàng lọc xuống dòng, không cắt (xem thêm UX2-16). |
| UX-12 | ✅ Đạt | "Chưa có ảnh – chạm để thêm". |
| UX-13 | ✅ Đạt | Một nút Lưu; Thêm bộ đồ nói rõ cần chọn ảnh (form món thì chưa, UX2-18). |
| UX-14 | ✅ Đạt | Gợi ý tên từ link, báo link còn lại không lưu. |
| UX-15 | ✅ Đạt | "Bộ nhớ đệm ảnh", "1,3 MB", mục kỹ thuật thu gọn. |
| UX-16 | ✅ Đạt (một phần theo quyết định) | Hộp xoá nêu tên; xoá món dùng chung nói rõ "đang dùng trong 3 bộ đồ". Không có Hoàn tác (đã quyết định). |
| UX-17 | ✅ Đạt, ⚠️ sinh **UX2-01** | Thẻ nhắc hiện đúng và ẩn sau khi sao lưu. |
| UX-18 | ✅ Đạt | Chip "1/3 đã có" / "✓ Sẵn sàng" rõ. |

## 2. Vấn đề mới

| Mã | Màn hình | Mô tả (góc nhìn người dùng) | Tái hiện | Mức | Gợi ý sửa | Ảnh |
|---|---|---|---|---|---|---|
| UX2-01 | Sao lưu & khôi phục | Cài đặt ghi "9 bộ đồ", bấm vào Sao lưu lại ghi "**10 bộ đồ** … **Đã sao lưu, chưa có thay đổi mới**". Đóng mở app mới ra "9 bộ đồ … Có thay đổi chưa sao lưu". Cũng gặp trước lần xuất đầu: 24 món trong khi thực có 25. | Mở app → xuất file → xoá 1 bộ đồ → Cài đặt → Sao lưu & khôi phục | **Nghiêm trọng** | `outfits_screen.dart:287` luôn watch `backupOverviewProvider` nên `autoDispose` không bao giờ huỷ, chỉ làm mới sau xuất/khôi phục. Cho provider theo dõi `data_revision` (stream) hoặc invalidate khi mở màn Sao lưu. Thẻ nhắc trên Home dùng cùng provider. | [ảnh](./screens_ux2/ux2_01_backup_stale.jpg) (Cài đặt · số cũ · sau khi mở lại) |
| UX2-02 | Chi tiết bộ đồ → Thêm món đồ | Chạm một chip vị trí là vị trí được tạo ngay; Back ở màn chọn món vẫn để lại dòng rỗng **bắt buộc**. Bộ đang "Sẵn sàng" sẽ mất trạng thái này. Hộp cũng không cho biết vị trí nào đã có. | Dự tiệc cưới (đã có Giày trống) → Thêm món đồ → Giày → Back → thành 2 dòng Giày | **Nghiêm trọng** | Chỉ tạo vị trí khi đã chọn/tạo món (Back = huỷ; muốn vị trí trống thì có lựa chọn riêng). Chạm tên vị trí đang trống thì dùng lại nó. | [ảnh](./screens_ux2/ux2_02_phantom_slot.jpg) |
| UX2-03 | Chi tiết bộ đồ | Ảnh toàn thân chỉ còn khúc giữa (mất đầu, mũ, một phần giày). Phải chạm xem toàn màn hình mỗi lần mới thấy cách phối. Ảnh nhỏ trong Tìm kiếm cũng bị cắt đầu. | Mở bất kỳ bộ đồ nào | **Nghiêm trọng** | Hiện ảnh dạng `contain` trên nền mờ (cao ~35–40%), hoặc ảnh cao hơn và thu gọn khi cuộn. | [ảnh](./screens_ux2/ux2_03_detail_crop.jpg) (chi tiết · toàn màn hình) |
| UX2-04 | Thêm nhanh | Chọn "Gắn vào bộ đồ: Dự tiệc cưới", ô vị trí mặc định "Chưa chọn vị trí (lưu riêng)". Bấm Lưu → "Đã lưu vào thư viện.", bộ đồ không đổi. App còn **nhớ bộ đồ lần trước** nên người dùng càng tưởng đã gắn. Không thêm được vị trí mới tại đây; thông báo không có nút "Xem". | Chia sẻ link → chọn bộ đồ → Lưu | Khó chịu | Chọn bộ đồ rồi thì bắt chọn vị trí (hoặc tự chọn vị trí trống đầu tiên); thông báo nói rõ "Đã lưu, chưa gắn vào bộ nào" + nút Xem. | [ảnh](./screens_ux2/ux2_04_quickadd_not_attached.jpg) |
| UX2-05 | Muốn mua | Tổng "Còn muốn mua" không gồm món Đã đặt nhưng danh sách lại có. Lọc "Đã đặt" → "0đ" trong khi có 2 món 1.139.000đ. Màn chi tiết bộ đồ thì có dòng "Đã đặt: …" riêng. | Muốn mua → chip Đã đặt | Khó chịu | Hiện "Còn muốn mua: X · Đã đặt: Y" như ở chi tiết; dòng tổng đổi theo bộ lọc. | [ảnh](./screens_ux2/ux2_05_ordered_total_zero.jpg) |
| UX2-06 | Chi tiết bộ đồ → ⋮ của dòng | "Xóa vị trí" của vị trí **đang có món** xoá ngay, không hỏi, không hoàn tác. Mục này nằm cuối menu, sát "Chuyển xuống". | ⋮ dòng Quần → Xóa vị trí | Khó chịu | Hỏi xác nhận khi vị trí có món (nêu tên, nói món vẫn còn trong thư viện); tô đỏ mục xoá. | – |
| UX2-07 | Chọn món đồ | Chọn cho vị trí "Giày" nhưng danh sách là cả 24 món (khăn, kính, đầm…), giày nằm tít dưới. Nút nổi "Món mới" che dòng và trùng với dòng "Tạo món đồ mới". | Chạm vị trí Giày trống | Khó chịu | Đưa món cùng danh mục lên đầu / chip lọc chọn sẵn danh mục; bỏ một trong hai nút tạo mới. | [ảnh](./screens_ux2/ux2_07_picker_no_filter.jpg) |
| UX2-08 | Tab Muốn mua / Đã có | Bấm Back (vuốt Back) là **thoát hẳn app**, bộ lọc mất. Người dùng chờ quay về tab Bộ đồ. | Sang tab Muốn mua → Back | Khó chịu | Back ở tab phụ → về tab Bộ đồ, Back lần nữa mới thoát. | – |
| UX2-09 | Toàn app | Lẫn tiếng Anh: menu bôi chữ **Cut / Copy / Paste / Select all**, nhãn trợ năng/nhấn giữ "Back", "Show menu", "Close", "Scrim"; tên tự đặt "**Outfit** – 07/12/2026 12:56" giữa app toàn gọi "Bộ đồ". `pubspec`/`app.dart` không có `flutter_localizations`/`localizationsDelegates`, nên máy đặt tiếng Việt vẫn ra tiếng Anh. | Nhấn giữ chữ trong ô nhập; tạo bộ đồ không đặt tên | Khó chịu | Thêm `flutter_localizations` (SDK, ghi vào log) và locale `vi`; đổi tên mặc định thành "Bộ đồ – …" (spec 4.1 đang ghi "Outfit", cần phiên chính quyết). | [ảnh](./screens_ux2/ux2_09_english_toolbar.jpg) |
| UX2-10 | Xoay ngang | Home chỉ thấy 2 thẻ khổng lồ bị cắt (không thấy tên, không thấy tiến độ). Thêm bộ đồ: ô chọn ảnh trống trơn, chữ "Chọn ảnh bộ đồ" nằm khuất. Chi tiết bộ đồ còn dùng được. | Bật xoay, xoay ngang | Khó chịu | Cách nhanh nhất: khoá hướng dọc. Hoặc lưới tính số cột theo bề rộng. | [ảnh](./screens_ux2/ux2_10_landscape.jpg) |
| UX2-11 | Chi tiết món | "Đang dùng trong 2 bộ đồ" chỉ là chữ: **không biết bộ nào**, không bấm sang được. Hộp xoá món cũng không kể tên bộ. | Mở món Giày loafer | Khó chịu | Liệt kê các bộ (ảnh nhỏ + tên), chạm để mở. | – |
| UX2-12 | Chi tiết món (Đã có) | "Giá đã mua: chưa nhập" không bấm được; phải ⋮ → Sửa → cuộn → "Thông tin bổ sung". Đổi sang Đã có còn làm hàng 3 nút trạng thái nhảy xuống một dòng (dễ chạm trượt lần hai). | Mở món → Đã có | Nhỏ | Chạm dòng này mở hộp nhập giá; chừa sẵn chỗ để nút không nhảy. | – |
| UX2-13 | Ô giá | Gõ/sửa thấy "480000", "1100000" không có dấu chấm, dễ thừa thiếu một số 0. Gõ "1.5tr" báo "Giá phải là số không âm" (khó hiểu; "480.000" thì nhận đúng). | ⋮ → Sửa món | Nhỏ | Tự chèn dấu chấm khi gõ; lỗi: "Chỉ nhập số, ví dụ 1500000". | – |
| UX2-14 | Tìm kiếm | Dòng món không có trạng thái Đã có/Muốn mua (khó tránh mua trùng); không có nút ✕ xoá nhanh; "be" ra cả "Áo bomber"; bộ đồ hiện ra do món bên trong nhưng không nói vì sao; "giay" không ra "Sandal" dù cùng danh mục Giày. | Tìm "be", "giay" | Nhỏ | Thêm trạng thái + ✕; ưu tiên khớp đầu từ; ghi "có món: …". | – |
| UX2-15 | Home | Thẻ nhắc sao lưu và hàng chip **đứng yên khi cuộn**, chiếm ~1/4 màn hình; chỉ còn khoảng 1,5 hàng thẻ. | Home khi chưa sao lưu, cuộn | Nhỏ | Cho thẻ nhắc cuộn theo lưới. | – |
| UX2-16 | Muốn mua / Đã có (lọc) | Chọn danh mục xong chip đổi bề rộng, **các chip khác nhảy chỗ** (chạm "Giá" thành chạm "Xem món đã ẩn"). Lọc "Giá" chỉ có Đã biết giá/Chưa có giá; không sắp xếp được theo giá. | Chọn danh mục Giày rồi chạm Giá | Nhỏ | Giữ vị trí chip; đổi tên "Có giá?" hoặc thêm sắp xếp theo giá. | – |
| UX2-17 | Đã có | Không hiện giá từng món, không có tổng số món; chữ "Đã có" lặp trên mọi dòng, vô ích. | Tab Đã có | Nhỏ | Thay "Đã có" bằng giá; thêm "8 món". | – |
| UX2-18 | Thêm món đồ | Ô ảnh chỉ có biểu tượng, không chữ; không báo trước "cần ảnh hoặc link"; bấm Lưu thì thông báo **che luôn nút Lưu**. Dòng giải thích "Giá đã mua" bị cắt "…tổng dự kiến vẫn d…". | FAB → Thêm món đồ → Lưu; mở Thông tin bổ sung | Nhỏ | Nhãn "Chọn ảnh"; dòng gợi ý trên nút như form bộ đồ; `helperMaxLines: 3`. | [ảnh](./screens_ux2/ux2_18_product_form.jpg) |
| UX2-19 | Thêm nhanh | Chia sẻ lại đúng link đã lưu: không cảnh báo trùng. Chữ đi kèm khi chia sẻ (thường là tên sản phẩm) bị bỏ; chia sẻ chữ không có link thì mở form trống, không giải thích. | Chia sẻ cùng link 2 lần; chia sẻ "ao dep qua" | Nhỏ | "Link này đã có ở món …"; gợi ý tên từ chữ chia sẻ; "Không thấy link trong nội dung được chia sẻ". | – |
| UX2-20 | Chi tiết bộ đồ | Không đổi tên được vị trí (gõ sai "Giay" thì phải xoá rồi tạo lại). | ⋮ của dòng | Nhỏ | Thêm "Đổi tên vị trí". | – |
| UX2-21 | Chữ 160% | Tên bộ đồ trên thẻ bị cắt ("Thể thao nhẹ n…"); nhãn "Giá tham khảo (đ, không bắt buộ…" bị cắt; chữ trong ô chọn vị trí hơi xén chân; bộ lọc Muốn mua chiếm 3 hàng. | Cỡ chữ hệ thống 1.6 | Nhỏ | Tên thẻ 2 dòng; rút nhãn "Giá (không bắt buộc)"; dropdown không cố định chiều cao. | [ảnh](./screens_ux2/ux2_21_font160.jpg) |

**Nên sửa trước khi chia cho bạn bè:** UX2-01, 02, 03, 04, 05, 06, 08, 09.

## 3. Điểm tốt

- Dữ liệu mẫu thật hơn vẫn rõ: tiến độ, "Sẵn sàng", tổng giá đúng khi cộng tay; món không bắt buộc ghi "(không bắt buộc)"; món thiếu giá ghi "1 món chưa có giá".
- Món dùng chung: đánh dấu "Đã có" ở một món, tiến độ các bộ và tổng tiền đổi ngay.
- Mở link mua từ chi tiết bộ đồ chỉ 1 chạm (đạt mục tiêu UX-03 của spec); một lần Back về đúng chỗ cũ.
- Khôi phục rất an toàn: số trước/sau đúng, xác nhận hai lớp; file hỏng báo dễ hiểu; xuất file báo tên file và nhắc kiểm tra Drive.
- Nút Lưu ghim đáy, vẫn nằm trên bàn phím (kiểm ở Thêm nhanh); thông báo sao chép link rõ.
- Dark mode đọc tốt (Home, chi tiết, Muốn mua, Sao lưu, xem trước khôi phục). Trạng thái trống (yêu thích, lọc, tìm kiếm) có hướng dẫn. Chuyển màn mượt theo cảm nhận.

## 4. Chưa kiểm được

- **Trang đích của link mua:** Chrome trên emulator hiện màn thiết lập lần đầu (tôi không đồng ý điều khoản), nên chỉ biết app chuyển sang trình duyệt đúng; chưa thử máy không có trình duyệt hay mở app Shopee/Lazada.
- **Bàn phím che ô Ghi chú / Giá đã mua ở cuối form:** bàn phím emulator tự chuyển sang thanh nhỏ/nổi khi điều khiển qua adb; chỉ xác nhận được bàn phím gắn đáy ở Thêm nhanh. Cần thử máy thật.
- Gõ tiếng Việt có dấu; Google Drive trong hộp chọn file; "Chia sẻ file sao lưu"; "Tạo bản sao" món; "Dọn bộ nhớ đệm ảnh"; "Đổi ảnh"; form Sửa với hộp bỏ nội dung; lần cài đầu tiên.
- Ảnh thật chụp từ điện thoại (dữ liệu mẫu là hình vẽ) và đo hiệu năng.

## 5. Bổ sung: thử dữ liệu thật (áo thun NASA, link Shopee dài) và thêm chức năng chỉnh ảnh

> Người dùng yêu cầu trực tiếp trong phiên này, sau báo cáo ở trên.

### 5.1. Thử dữ liệu thật (bản release)

**Không lỗi:** link dài có `%`, `&` nhận qua chia sẻ và lưu được; gắn vào vị trí; tổng tiền đúng; "Sao chép", "Mở link mua" (chuyển sang trình duyệt); tìm "meo con", "nasa ao thun"; dùng ảnh làm ảnh món và ảnh bộ đồ; link làm "nguồn cảm hứng"; sao lưu rồi khôi phục giữ đủ dữ liệu mới (11 bộ đồ · 25 món · 34 ảnh).

**Thấy thêm:**

| Mã | Mô tả | Mức | Gợi ý | Ảnh |
|---|---|---|---|---|
| UX2-22 | Tên gợi ý từ link bị **cắt giữa chữ** ("…mèo con đang ch") và hạ chữ hoa ("NASA" thành "Nasa"). | Nhỏ | Cắt ở ranh giới từ (`nameFromUrlSlug`, giới hạn 60); giữ chữ hoa của link. | – |
| (UX2-03) | Ảnh sản phẩm có chữ/logo sát mép bị cắt ở cả form, chi tiết bộ đồ và **chi tiết món**. | – | Đã sửa ở mục 5.2. | [trước](./screens_ux2/nasa_before_crop.jpg) |
| (UX2-01) | Tái hiện lần nữa: sau khi thêm dữ liệu, màn Sao lưu vẫn đếm số cũ. | – | Chưa sửa. | – |

### 5.2. Chức năng "Chỉnh ảnh" (đã làm trên nhánh này)

- Sau khi chọn ảnh từ máy (Thêm bộ đồ, Đổi ảnh bộ đồ, Thêm/Sửa món đồ, Thêm nhanh) hiện màn **Chỉnh ảnh**: kéo đổi vị trí; thanh trượt hoặc hai ngón để phóng to/thu nhỏ; "Vừa khung", "Lấp đầy khung", "Dùng ảnh này", "Giữ nguyên ảnh gốc"; Back = không chọn ảnh.
- Khung bộ đồ 3:4, khung món đồ vuông. Phần trống nền trắng.
- Màn chi tiết bộ đồ và chi tiết món hiện **trọn ảnh** (sửa UX2-03). Ảnh thu nhỏ vuông trong danh sách vẫn cắt giữa.
- Ảnh: [bộ đồ: vừa khung → phóng to → đã lưu](./screens_ux2/crop_outfit_adjust.jpg), [món đồ: thu nhỏ và dời ảnh](./screens_ux2/crop_product_shrink.jpg).

**Đã kiểm:** `flutter analyze` sạch, 290 test qua (thêm 7); thử tay bằng bản debug cài riêng (đã gỡ): ảnh NASA, ảnh rất nhỏ 120x80, cỡ chữ 160%, xoay ngang.

**Giới hạn / chưa kiểm:** chụm hai ngón (adb không giả lập được); ảnh lớn 12 MP trở lên chưa đo thời gian xử lý trên máy thật; ảnh chụp xoay (EXIF) chưa thử trên máy; chỉ chỉnh lúc chọn ảnh (ảnh đã lưu muốn chỉnh phải "Đổi ảnh"); ảnh đã chỉnh được lưu dạng JPEG (PNG trong suốt sẽ có nền trắng). Bản release trên emulator **chưa** có chức năng này.
