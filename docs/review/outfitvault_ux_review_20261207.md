# 🧪 BÁO CÁO KIỂM THỬ UX: OutfitVault (tester khó tính)

> **Ngày:** 2026-12-07. **Thiết bị:** emulator `giank_shot` (1080x2400, 420dpi), bản đang cài trên máy, bộ dữ liệu thử 501 bộ đồ / 1501 món. **Cách làm:** dùng như người dùng thật (chạm, gõ, chia sẻ link, sao lưu/khôi phục tới màn xem trước rồi huỷ). **Không sửa code.** Dữ liệu thử `[UX] ...` đã xoá hết; dark mode/cỡ chữ đã trả lại như cũ (sáng, 1.0).
> Ảnh minh hoạ: [screens_ux](./screens_ux/) (6 ảnh, ~210 KB).

## 1. Tóm tắt: 5 vấn đề tệ nhất

1. **UX-01 (Nghiêm trọng)** – Màn "Xem trước khôi phục": nút nổi bật nhất là **"Thay thế dữ liệu hiện tại"**, nút an toàn "Hủy" lại mờ; màn không cho biết *sẽ mất bao nhiêu* (máy có 501 bộ đồ, file chỉ có 1).
2. **UX-02 (Khó chịu)** – Bấm Back khi đang nhập dở (Thêm nhanh, Thêm bộ đồ) **thoát ngay, mất sạch, không hỏi**.
3. **UX-03 (Khó chịu)** – Trong chi tiết Outfit, dòng từng món **không cho biết món nào đã có / còn muốn mua**; chỉ có tổng "Đã có 1/3". Muốn đánh dấu phải vào từng món.
4. **UX-04 (Khó chịu)** – Một khái niệm bị gọi **bốn tên**: Slot / vị trí / món / món đồ ("Thêm món" mở hộp hỏi "Tên vị trí"; Thêm nhanh hỏi "Slot").
5. **UX-05 (Khó chịu)** – Ảnh mẫu chiếm ~40% màn chi tiết Outfit; danh sách món (thứ người dùng cần nhất) bị đẩy xuống, với chữ lớn thì nút "Thêm món" đè lên thanh cử chỉ hệ thống.

Số liệu: **18 vấn đề** (1 nghiêm trọng, 9 khó chịu, 8 nhỏ). Không thấy lỗi treo/văng. Cuộn 500 bộ đồ mượt.

## 2. Bảng vấn đề

| Mã | Màn hình | Mô tả (góc nhìn người dùng) | Tái hiện | Mức | Gợi ý sửa | Ảnh |
|---|---|---|---|---|---|---|
| UX-01 | Cài đặt → Sao lưu & khôi phục → Xem trước khôi phục | "Mình chỉ muốn xem thử file này." Nút đen to nhất là *Thay thế dữ liệu hiện tại*; "Hủy" là nút viền nhạt. Màn chỉ kể file có 1 bộ đồ, không nói máy đang có 501 bộ sẽ biến mất. Người không rành dễ bấm nút nổi bật nhất. (Chưa bấm thử nút thay thế nên **chưa biết có hộp xác nhận thứ hai không**.) | Cài đặt → Sao lưu & khôi phục → Khôi phục từ file → chọn file ZIP | **Nghiêm trọng** | Hiện "Máy hiện có 501 bộ đồ → sau khôi phục còn 1". Nút chính (đậm) = "Hủy, giữ dữ liệu"; nút thay thế dạng viền/đỏ, kèm hộp xác nhận nói rõ số lượng mất. | [ảnh](./screens_ux/ux_restore_preview.jpg) |
| UX-02 | Thêm nhanh; Thêm bộ đồ (và form món) | Gõ tên/dán link, lỡ bấm Back (hoặc vuốt Back) → quay về Home, **dữ liệu nhập mất, không cảnh báo**. Với Thêm nhanh có cả link + bộ đồ đã chọn. | FAB → Thêm bộ đồ → gõ tên → Back (bấm 2 lần: lần 1 đóng bàn phím); hoặc Thêm nhanh → dán link → Back | Khó chịu | Hỏi "Bỏ nội dung đang nhập?" khi form đã sửa (PopScope). | – |
| UX-03 | Chi tiết Outfit (danh sách món) | Dòng món chỉ có tên slot, tên món, giá. Không biết món nào **đã có** (dòng tóm tắt "Đã có 1/3 món bắt buộc" không chỉ ra món nào). Đánh dấu "Đã có" tốn 4 thao tác: chạm dòng → chạm "Đã có" → Back → xem lại. | Mở bất kỳ Outfit có ≥2 món | Khó chịu | Chip/biểu tượng trạng thái trên mỗi dòng (✓ Đã có / Muốn mua / Đã đặt), cho đổi nhanh ngay tại dòng (hoặc trong menu ⋮). | – |
| UX-04 | Toàn app | **Slot / vị trí / món / món đồ** lẫn lộn: nút "Thêm món" → hộp "Thêm món" hỏi "Tên vị trí"; menu ⋮ có "Gỡ món khỏi vị trí này", "Xóa vị trí"; Thêm nhanh có ô "**Slot**"; dữ liệu mẫu đặt tên "Slot 0". Tab "Đã có" vs trạng thái "Đã có"/"Đã đặt" cũng dễ lẫn với "món bắt buộc". | Thêm món vào Outfit; Thêm nhanh → chọn bộ đồ | Khó chịu | Chọn **một** từ: ví dụ "Vị trí" (Áo, Quần, Giày) cho khung và "Món đồ" cho sản phẩm; bỏ hẳn từ "Slot". | [ảnh](./screens_ux/ux_quickadd_slot_term.jpg) |
| UX-05 | Chi tiết Outfit | Ảnh mẫu cao ~940px (≈40% màn). Với 5–8 món phải cuộn mới thấy hết. Ở chữ 160% nút "Thêm món" chồng lên thanh cử chỉ dưới. Chạm ảnh mới xem toàn màn hình (tốt) nhưng ảnh lớn mãi chiếm chỗ. | Mở Outfit (kể cả khi dữ liệu thật nhiều món) | Khó chịu | Giảm chiều cao ảnh (khoảng 30%) hoặc cho thu gọn khi cuộn (SliverAppBar); thêm đệm đáy cho nút cuối. | [ảnh](./screens_ux/ux_font16_detail_price_cut.jpg) |
| UX-06 | Tìm kiếm sau khi xoá | Xoá Outfit/món từ kết quả tìm kiếm rồi Back: danh sách kết quả **vẫn hiện món vừa xoá**; chạm vào thì ra "Không tìm thấy bộ đồ". Gây cảm giác "xoá chưa được". | Tìm "UX" → mở kết quả → ⋮ → Xóa → Back | Khó chịu | Làm mới kết quả khi quay lại (invalidate provider tìm kiếm sau khi ghi). | [ảnh](./screens_ux/ux_search_stale_after_delete.jpg) |
| UX-07 | Tìm kiếm | Chỉ khớp **chuỗi con liền mạch, đúng thứ tự**: "dau bo" không ra "Bo dau"; "ux bo" không ra "[UX] Bo dau" (dấu `[ ]` chen giữa). Người dùng thật hay gõ ngược/thiếu cách ("somi"). **Lưu ý:** trên dữ liệu mẫu, "ao so mi" và "dam" **không ra** "Áo sơ mi…"/"Đầm…" dù màn tìm kiếm hứa "gõ không dấu cũng được". Nhiều khả năng do dữ liệu mẫu có search_key chưa bỏ dấu (Phiên E đã ghi nhận), **tôi không gõ được tiếng Việt có dấu qua adb nên chưa kiểm chứng trên dữ liệu tạo trong app** – cần thử tay trên máy thật. | Tìm: `dau bo`, `ux bo`, `ao so mi`, `dam` | Khó chịu | Tách từ, khớp mọi từ (AND) không phụ thuộc thứ tự, bỏ ký tự đặc biệt khỏi search_key; thử tay "dam" với món đặt tên "Đầm" tạo trong app. | – |
| UX-08 | Chi tiết Outfit, chữ 160% | Giá bị cắt thành `1.357.0…`, `1.358.00…` – **thông tin quan trọng nhất của dòng bị mất**. (Chữ 200% phiên E chỉ kiểm cắt tên.) | Cài đặt hệ thống chữ 1.6 → mở Outfit có giá lớn | Khó chịu | Cho tên món xuống dòng/ellipsis trước, giá luôn đủ; hoặc giá nằm dòng riêng. | [ảnh](./screens_ux/ux_font16_detail_price_cut.jpg) |
| UX-09 | Sao lưu & khôi phục (lỗi) | Thông báo: "File sao lưu có nội dung **không an toàn** nên đã bị từ chối." Với người thường nghe như file chứa virus/nghi ngờ bị tấn công, trong khi thực tế chỉ là ZIP cũ/hỏng. Hộp lỗi chữ đen trên nền đỏ sậm, tương phản thấp. (Câu "Dữ liệu hiện tại không bị thay đổi" rất tốt.) | Khôi phục từ file → chọn `gianky_demo.zip` | Khó chịu | "Không đọc được file này (có thể bị hỏng hoặc không phải bản sao lưu của OutfitVault). Dữ liệu của bạn vẫn nguyên vẹn." Dùng màu chữ sáng/`onErrorContainer`. | [ảnh](./screens_ux/ux_restore_error_scary.jpg) |
| UX-10 | Chọn món đồ (khi Thêm món vào Outfit) | Danh sách không cho biết món nào **đã dùng ở bộ khác / đã có hay muốn mua**, thứ tự khó hiểu (1476, 0, 3, 6…), chỉ có ảnh nhỏ + giá. Tạo món mới từ Outfit: Thêm món → chip → Thêm → Món mới → (nhập) → Lưu = **6 lần chạm**, nhiều hơn mục tiêu UX-02 (≤ ~15 giây). | Outfit → Thêm món → Áo → Thêm | Khó chịu | Hiện trạng thái + "dùng trong N bộ" ở dòng; cho "Món mới" ngay ở bước đầu; gộp bước hỏi tên vị trí và chọn món. | – |
| UX-11 | Muốn mua / Đã có (hàng lọc) | Hàng chip lọc bị cắt ở mép phải ("Danh mục" mất chữ) mà không có gợi ý cuộn; ở tab **Đã có** hàng chip lại bắt đầu lệch (x≈91) so với tab khác. Người dùng không biết còn chip "Giá", "Xem món đã ẩn". | Tab Muốn mua; sau đó tab Đã có | Nhỏ | Cho hàng chip luôn bắt đầu sát lề, thêm fade/mép hint hoặc xuống 2 dòng. | [ảnh](./screens_ux/ux_wishlist_chip_cut.jpg) |
| UX-12 | Chi tiết món (không có ảnh) | Món chưa có ảnh hiện ô xám ~400px cao với **biểu tượng xích/link** (dễ hiểu nhầm là "lỗi tải ảnh"/nút); "Thêm ảnh" nằm ngay dưới, nhỏ. Ảnh thu nhỏ trong danh sách cũng là xích. | Tạo món chỉ có link → mở | Nhỏ | Dùng biểu tượng áo/hình ảnh mờ + nhãn "Chưa có ảnh – chạm để thêm"; thu nhỏ ô trống. | – |
| UX-13 | Thêm bộ đồ / Thêm món | Nút "Lưu" xuất hiện **hai lần** (thanh trên + nút to cuối form). "Lưu bộ đồ" xám khi chưa chọn ảnh nhưng **không nói cần làm gì**. | FAB → Thêm bộ đồ | Nhỏ | Giữ một nút; dòng gợi ý "Chọn một ảnh để lưu". | – |
| UX-14 | Thêm nhanh (chia sẻ link) | Tên gợi ý chỉ là `shopee.vn – 07/12` – nhiều món cùng ngày không phân biệt được (UX-05 trong spec). Đường link thường chứa tên (`ao-khoac`) mà không dùng. Chọn link trong danh sách nhiều link tốt, nhưng không ghi rõ link nào *không* được lưu. | Chia sẻ văn bản có 2 URL | Nhỏ | Gợi ý tên từ slug URL ("Ao khoac"); hiện "Link còn lại sẽ không lưu". | – |
| UX-15 | Cài đặt | Từ kỹ thuật: "Ảnh thu nhỏ tạm", "Phiên bản cấu trúc dữ liệu: 1". Dung lượng "106.5 MB" dùng dấu chấm thập phân trong khi giá dùng dấu chấm ngăn nghìn (lẫn kiểu số). | Cài đặt | Nhỏ | "Bộ nhớ đệm ảnh"; ẩn schema trong mục "Thông tin kỹ thuật"; dùng "106,5 MB". | – |
| UX-16 | Hộp xoá | "Xóa bộ đồ?" / "Xóa món đồ?" không nêu **tên** thứ sắp xoá, cũng không có "Hoàn tác" sau khi xoá. (Chưa kiểm hộp xoá món đang dùng ở nhiều bộ.) | ⋮ → Xóa | Nhỏ | Ghi tên trong tiêu đề; cân nhắc snackbar Hoàn tác vài giây. | – |
| UX-17 | Sao lưu | Màn nói "Chưa tạo bản sao lưu…" nhưng Home **không nhắc**; ba nút gần giống ("Tạo & lưu file", "Chia sẻ file", "Khôi phục"), khó biết khác nhau thế nào. | Cài đặt → Sao lưu | Nhỏ | Nhắc nhẹ trên Home sau N ngày chưa sao lưu; một dòng mô tả dưới mỗi nút. | – |
| UX-18 | Home – lưới Bộ đồ | Thẻ cao nên mỗi màn chỉ ~4 bộ; thẻ chỉ có ảnh + tên, không thấy bộ nào "Sẵn sàng để mặc" hay thiếu mấy món. | Mở Home | Nhỏ | Chip nhỏ "2/3" hoặc dấu ✓ trên góc ảnh; thu tỷ lệ thẻ (4:5). | – |

## 3. Điểm tốt

- Trạng thái trống rất rõ ("Chưa có bộ đồ nào" + nút *Tạo bộ đồ đầu tiên* / *Khôi phục bản sao lưu*); kết quả tìm kiếm trống có gợi ý.
- Tạo Outfit chỉ cần chọn ảnh rồi **Lưu** (tên tự đặt) – đúng cam kết UX-01; lưu xong vào luôn màn chi tiết.
- Quick Add từ chia sẻ: nhận cả khi app đang mở, **phát hiện nhiều link và cho chọn một**, tự điền host; lỗi "Hãy dán link mua hoặc chọn ảnh." hiện đúng chỗ.
- Thêm món mới từ Outfit tự gắn luôn vào vị trí; huy hiệu "Sẵn sàng để mặc" và tiến độ "Đã có 0/1" cập nhật ngay.
- Xoá có hộp xác nhận và nói rõ hệ quả ("món trong thư viện vẫn giữ lại"); lỗi sao lưu luôn nói "dữ liệu hiện tại không bị thay đổi".
- Vùng chạm ≥ 48dp ở mọi nút kiểm (icon thanh trên 126px, dòng slot 189px, chip 126px). Dark mode đọc tốt; chữ 160% hầu như không vỡ bố cục (trừ UX-08).
- Cuộn 500 bộ đồ mượt, ảnh hiện tức thì; xem ảnh toàn màn hình có nút Đóng rõ.

## 4. Chưa kiểm được / cần máy thật

- **Xoay màn hình:** manifest không khoá hướng (không có `screenOrientation`); tôi không đổi cài đặt xoay của emulator nên **chưa thử**. Nên thử chi tiết Outfit ở chế độ ngang (ảnh cố định cao có thể che hết danh sách).
- **Bàn phím:** emulator dùng bàn phím nổi nhỏ nên không đánh giá được việc bàn phím che ô nhập; thử trên máy thật (đặc biệt "Ghi chú", "Giá đã mua" ở cuối form).
- **Tiếng Việt có dấu trong ô tìm kiếm** (UX-07), **Mở link mua** sang app Shopee/trình duyệt, hộp xác nhận sau "Thay thế dữ liệu hiện tại", nút "Dọn ảnh thu nhỏ tạm", lần mở app đầu tiên thật (không xoá dữ liệu nên chỉ thấy gián tiếp qua ảnh chụp cũ).
- Không đo được khung hình (Flutter không hiện trong `gfxinfo`); cảm nhận bằng mắt: không giật.
