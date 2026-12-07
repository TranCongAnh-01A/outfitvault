# Sửa UX vòng 4 (đợt 1): OutfitVault — UX4-01…04

> **Ngày:** 2026-12-07. **Nhánh:** `claude/ux-4-8b5f21`. **Báo cáo gốc:** [outfitvault_ux_review4_20261207.md](./outfitvault_ux_review4_20261207.md).
> **Phạm vi:** 4 vấn đề làm sai dữ liệu một cách lặng lẽ (UX4-01, 02, 03, 04), theo yêu cầu người dùng "sửa UX4-01 đến UX4-04 trước". UX4-05…13 chưa làm.
> Không đổi schema, không sửa `lib/core/database/`, không thêm package, không đổi manifest.
> **Kiểm tra:** `dart format lib test` sạch, `flutter analyze` No issues, `flutter test` **349 pass** (trước 337, thêm 12 test). `flutter build apk --release` OK, cài đè lên emulator (giữ dữ liệu) và thử tay: 4/4 đạt (mục 3).

## 1. Bảng các mục

| Mã | Kết quả | Cách sửa | Test |
|---|---|---|---|
| UX4-01 | ✅ Đã sửa | Chi tiết món → Gắn vào bộ đồ (`product_detail_screen.dart`): (1) Chọn bộ **đã có món này** → hỏi "Món này đã có trong “…”" (Đang ở vị trí “…”), mặc định **Thôi**, phải chọn "Vẫn gắn thêm". (2) Chọn vị trí trùng tên một vị trí **đã có món** → hỏi "Vị trí “Áo” đã có món — Đang là “…”": **Thay món** (thay đúng món ở vị trí đó, không thêm vị trí), "Thêm vị trí Áo nữa", Hủy. Nếu chính món này đã ở vị trí đó → báo "Món này đã ở vị trí “…”." (3) Hộp chọn vị trí (`AddSlotDialog`, thêm tham số `suggestedCategoryId`): chip **đúng danh mục của món** đứng đầu, có biểu tượng ✨ và nền nhấn. Vị trí "đã có món" đổi dấu ✓ thành chấm đặc (dấu ✓ trông như "đã chọn"); áp dụng cả hộp "Thêm món đồ" ở chi tiết bộ đồ. Chữ "đã gắn" trong danh sách bộ đồ nhạt màu. Hàm mới `filledSlotNamed` (`outfits/domain/slot_reuse.dart`). | `ux4_flows_test.dart` (chip Phụ kiện đứng đầu, không còn dấu ✓; chạm "Áo (đã có món)" → hỏi → Thay món: số vị trí không đổi, vị trí Áo là Kính râm; gắn lại bộ đã gắn → hỏi → Thôi: không đổi gì; "Thêm vị trí Áo nữa" → thêm 1 vị trí); `slot_reuse_test.dart` |
| UX4-02 | ✅ Đã sửa | Thêm nhanh (`quick_add_screen.dart`): bấm Lưu khi ô Tên trống thì dùng **tên gợi ý** (từ chữ chia sẻ, hoặc từ đường dẫn — đúng chữ trên chip "Dùng tên"); ô Giá trống thì dùng **giá trong tin chia sẻ**. Dòng phụ nói trước điều đó: "Để trống thì app đặt: Áo thun NASA form rộng", "Để trống thì dùng giá trong tin chia sẻ: 129.000đ" (dòng phụ tên ẩn khi đã gõ tên). Chip "Dùng tên/Dùng giá" giữ nguyên để điền vào ô và sửa tiếp. Back vẫn không hỏi khi chưa gõ gì. | `ux4_flows_test.dart` (chia sẻ chữ Shopee → Lưu ngay → tên "Áo thun NASA form rộng", giá 129000) |
| UX4-03 | ✅ Đã sửa | Thêm nhanh → chọn bộ đồ: chỉ **tự chọn vị trí trống khớp món** (`suggestedEmptySlot` trong `slot_reuse.dart`): cùng danh mục đã chọn (theo id hoặc tên vị trí = tên danh mục), hoặc tên vị trí nằm nguyên cụm trong tên món, không dấu ("Giày" trong "Giày sneaker trắng"; tên dài thắng nên "Áo khoác bò" vào "Áo khoác" chứ không vào "Áo"; "Bao tay" không khớp "Áo"). Không khớp → để "Chọn vị trí…", bấm Lưu báo "Chọn vị trí để gắn món vào bộ đồ" như UX2-04. Vị trí đoán tự đổi theo tên/danh mục cho tới khi người dùng tự chọn. Bộ đồ nhớ từ lần trước chỉ giữ khi có vị trí khớp. Thêm lựa chọn **"Vị trí mới…"** trong ô vị trí (dùng lại `AddSlotDialog`, chip danh mục của món đứng đầu): vị trí trống cùng tên thì điền vào, không thì tạo vị trí lúc bấm Lưu; món lấy danh mục của vị trí mới nếu chưa chọn danh mục. Bộ đồ chưa có vị trí giờ cũng gắn được qua "Vị trí mới…". | `ux4_flows_test.dart` (quần jean + bộ chỉ có "Giày" trống: không chọn sẵn, Lưu bị chặn, "Vị trí mới…" → Quần → lưu: vị trí Quần chứa quần jean, danh mục cat-bottom, Giày vẫn trống; giày sneaker → tự chọn Giày); `slot_reuse_test.dart` (5 test); test UX2-04 cũ vẫn đạt (link `giay-1` khớp vị trí Giày) |
| UX4-04 | ✅ Đã sửa | Form Thêm món mở từ màn Chọn món cho vị trí (`product_form_screen.dart`): Danh mục **điền sẵn** theo tên vị trí ("Giày" → Giày), sửa được; tính là giá trị ban đầu nên Back không hỏi. Vị trí tên tự gõ không khớp danh mục nào thì vẫn "Chưa chọn". Không đổi router. | `ux4_flows_test.dart` (bộ đồ → Giày trống → Tạo món đồ mới → Danh mục hiện "Giày" → lưu: `category_id = cat-shoes`) |

## 2. Ghi chú cho phiên chính

- "Vị trí mới…" ở Thêm nhanh tạo vị trí ngay trước khi lưu món (2 bước ghi, không chung một transaction vì `QuickAddService.save` nhận `slotId` có sẵn). Nếu lưu món lỗi thì còn một vị trí trống — vô hại, nhưng có thể gộp vào service sau.
- Hộp "Thêm món đồ" ở chi tiết bộ đồ vẫn cho chạm chip "đã có món" để thêm vị trí thứ hai (đúng ý "thêm món đồ"), chỉ đổi biểu tượng. Chỉ luồng "Gắn vào bộ đồ" từ chi tiết món mới hỏi Thay/Thêm.
- **Bản release cần `android/key.properties`** (chỉ có ở thư mục chính, đã gitignore). Bản build trong worktree thiếu file này bị ký bằng khoá debug → `INSTALL_FAILED_UPDATE_INCOMPATIBLE`. Đã chép tạm sang worktree để build rồi xoá; không commit.

## 3. Thử tay trên emulator (giank_shot, dữ liệu thật, bản release mới)

| Mã | Kết quả | Ghi chú |
|---|---|---|
| UX4-01 | ✅ Đạt | Kính → Gắn vào bộ đồ → Bụi bặm cuối tuần: chip "✨ Phụ kiện" đứng đầu, nền nhấn; "Áo/Áo khoác/Quần (đã có món)" có chấm đặc, "Giày (đang trống)" vòng rỗng. Chạm "Áo (đã có món)" → "Vị trí “Áo” đã có món — Đang là “MIDMX 230G Áo thun…”" → Hủy: không đổi gì. Chạm Phụ kiện → gắn, "Đang dùng trong 3 bộ đồ". Gắn lại bộ đó → "Món này đã có trong “Bụi bặm cuối tuần” — Đang ở vị trí “Phụ kiện”" → Thôi: không đổi. "Vẫn gắn thêm" → Phụ kiện → "Món này đã ở vị trí “Phụ kiện”.". Cỡ chữ 160%: hộp 3 nút vừa màn hình, nút xếp dọc, không cắt chữ. |
| UX4-02 | ✅ Đạt | Chia sẻ chữ Shopee: dòng phụ "Để trống thì app đặt: Áo Thun Nam Nữ Form Rộng Cotton 100% Basic Unisex", "Để trống thì dùng giá trong tin chia sẻ: 129.000đ" → Lưu ngay → Muốn mua có đúng tên đó, 129.000đ. |
| UX4-03 | ✅ Đạt | Chia sẻ quần jean → Gắn vào "Tiệc công ty": ô vị trí để "Chọn vị trí…" (không còn tự chọn Giày). Ô vị trí có "Vị trí mới…" → hộp chọn → Quần → "Vị trí mới: Quần" → Lưu. Bộ đồ có thêm vị trí "Quần" chứa quần jean, "Giày" vẫn trống. |
| UX4-04 | ✅ Đạt | Tiệc công ty → Giày (trống) → Tạo món đồ mới: Danh mục hiện "Giày". Back không hỏi. |
| UX3-12 | ✅ Đạt (bổ sung) | Lúc khôi phục dọn máy lần này đã thấy thông báo "Đã khôi phục xong.". |

**Nhận xét thêm (chưa sửa):**
- ~~Hộp "Vị trí “…” đã có món": nút nổi bật là **Thay món**, dễ thay nhầm.~~ **Đã sửa** theo yêu cầu người dùng: nút chính là **Hủy**; "Thay món" và "Thêm vị trí … nữa" là nút chữ (test kiểm nút chính).
- Hộp "Vị trí mới…" ở Thêm nhanh chưa làm nổi chip "Quần" khi chưa chọn danh mục (chỉ làm nổi theo danh mục, chưa theo tên món). Có thể dùng cùng cách khớp tên như `suggestedEmptySlot`.

**Dọn máy sau khi thử:** khôi phục `OutfitVault_du_lieu_that.zip` (12 · 32 · 44), cỡ chữ 1.0, xoay tự động bật, giao diện Tối. App trên emulator giờ là bản release có sửa UX4-01…04 (commit 64d5204).

## 4. Đợt 2: UX4-05 … UX4-13

| Mã | Kết quả | Cách sửa | Test |
|---|---|---|---|
| UX4-05 | ✅ Đã sửa | Dán **cả đoạn chữ chia sẻ** ("Xem … với giá ₫189.000 … https://s.shopee.vn/…") vào ô Link mua: ô chỉ còn lại link, ô Tên/Giá đang trống được điền từ đoạn chữ, dòng phụ báo "Đã lấy link, tên và giá từ đoạn chữ vừa dán." (form món đồ) / "Đã lấy link từ đoạn chữ vừa dán · host" (Thêm nhanh). Hàm mới `splitPastedShare` trong `quick_add/domain/url_extraction.dart`, dùng lại `extractHttpUrls`, `sharedTextName`, `sharedTextPrice`. Link trơn thì không đổi gì. | `ux4_flows_test.dart` (2 test đơn vị + form món đồ: dán đoạn chữ → ô Link chỉ còn link, lưu ra tên và giá 189000) |
| UX4-06 | ✅ Đã sửa | Màn Chỉnh ảnh (`image_adjust_screen.dart`) nhớ khung đã chỉnh (thu/phóng, vị trí) theo cặp ảnh gốc + tỉ lệ khung, tối đa 8 ảnh gần nhất, chỉ trong lúc app đang mở. Mở lại cùng ảnh thì về đúng khung lần trước thay vì về giữa. | Thử tay (cần ảnh thật để giải mã) |
| UX4-07 | ✅ Đã sửa | Thẻ bộ đồ ở Home: ảnh **không cắt** (`BoxFit.contain` trên nền `surfaceContainerHighest`), ảnh ngang hiện trọn như ở chi tiết. | Test Home cũ vẫn đạt |
| UX4-08 | ✅ Đã sửa | Chiều cao phần tên dưới thẻ Home **đo theo cỡ chữ thật** (TextPainter 2 dòng có dấu), không còn hở lớn ở cỡ 1.0 hay cắt ở cỡ lớn. | Test Home cũ vẫn đạt |
| UX4-09 | ✅ Đã sửa | Chip "Dùng tên: …" ở Thêm nhanh hiện tối đa 2 dòng thay vì 1 dòng bị cắt. | – |
| UX4-10 | ✅ Đã sửa | Mọi tên món tự đặt cùng một mẫu **có giờ**: "Giày – 07/12 20:38", "s.shopee.vn – 07/12 20:38", "Món đồ – 07/12 20:38" (`suggest_product_name.dart`). Tên bộ đồ giữ "Outfit – dd/MM/yyyy HH:mm" như đã quyết ở UX2-09. Thêm nhanh vẫn ưu tiên tên gợi ý (UX4-02), nên mẫu này chỉ còn dùng khi không đọc được tên. | `suggest_product_name_test.dart` (cập nhật 3 test) |
| UX4-11 | ✅ Đã sửa | `DiscardGuard`/`confirmDiscard` nhận `title`, `message` tuỳ chọn. Sửa bộ đồ: chỉ đổi ảnh → "Bỏ ảnh mới?" / "Ảnh mới chưa được lưu. Bộ đồ sẽ giữ ảnh cũ."; đổi ảnh và sửa chữ → "Bỏ nội dung đang nhập?" / "Ảnh mới và những gì bạn vừa sửa sẽ không được lưu."; chỉ sửa chữ như cũ. | `outfit_edit_draft_test.dart` (cập nhật), `discard_guard_test.dart` vẫn đạt |
| UX4-12 | ⏸ Chưa sửa | App gọi `pickImage` một ảnh; bộ chọn chuyển sang chế độ chọn nhiều là hành vi của Photo Picker trên Android 16/emulator. Cần thử máy thật Android 13–15 trước khi đổi cách gọi. | – |
| UX4-13 | ✅ Đã sửa | Chi tiết món: nút "Gắn vào bộ đồ" nằm **ngang dòng "Đang dùng trong N bộ đồ"** (nút chữ bên phải), không còn bị danh sách bộ đồ đẩy xuống. | `ux4_flows_test.dart` (món dùng trong 4 bộ: nút cùng hàng với tiêu đề) |

Toàn bộ: `flutter analyze` No issues found, `flutter test` 353/353 đạt.

## 5. Thử tay đợt 2 trên emulator (giank_shot, bản release commit 106637a)

| Mã | Kết quả | Ghi chú |
|---|---|---|
| UX4-05 | ✅ Đạt | Thêm nhanh (nút trên Home) → dán "Xem Quần Jean Nam Ống Suông với giá ₫189.000. Mua ngay trên Shopee! https://s.shopee.vn/…" vào ô Link: ô chỉ còn link, dòng phụ "Đã lấy link từ đoạn chữ vừa dán · s.shopee.vn", gợi ý tên "Quần Jean Nam Ống Suông" và giá 189.000đ. Lưu ngay → Muốn mua có "Quần Jean Nam Ống Suông · 189.000đ". Form món đồ: chỉ kiểm bằng widget test. |
| UX4-06 | ✅ Đạt | Sửa bộ đồ → Đổi ảnh → Lấp đầy khung + phóng to 156% → Dùng ảnh này → Chỉnh lại: mở lại đúng 156%, không về 100%. |
| UX4-07 | ✅ Đạt | Bộ đồ mới với ảnh ngang 2:1, Giữ nguyên ảnh gốc: thẻ Home hiện trọn ảnh (cả 4 cột màu) trên nền xám. |
| UX4-08 | ✅ Đạt | Cỡ chữ 1.6: "Công sở thanh / lịch" 2 dòng, cách thẻ hàng dưới rõ ràng, không chạm ảnh. Cỡ 1.0 vẫn gọn. |
| UX4-09 | ✅ Đạt | Cỡ 1.6, chia sẻ chữ tên dài: chip "Dùng tên: Quần Jean Nam Ống Suông Rộng Phong C…" 2 dòng; dòng phụ phía trên hiện trọn tên. |
| UX4-10 | ✅ Đạt | Thêm nhanh không link: "Để trống thì app đặt: Món đồ – 07/12 22:24". Bộ đồ không đặt tên: "Outfit – 07/12/2026 22:28" (giữ như UX2-09). |
| UX4-11 | ✅ Đạt | Chỉ đổi ảnh → Back: "Bỏ ảnh mới?" / "Ảnh mới chưa được lưu. Bộ đồ sẽ giữ ảnh cũ.". Đổi ảnh + sửa tên → "Bỏ nội dung đang nhập?" / "Ảnh mới và những gì bạn vừa sửa sẽ không được lưu.". Bỏ → tên và ảnh cũ còn nguyên. |
| UX4-13 | ✅ Đạt | Chi tiết "Kính đổi màu…": "Gắn vào bộ đồ" là nút chữ bên phải dòng "Đang dùng trong 2 bộ đồ". |
| UX4-12 | ⏸ | Bộ chọn ảnh vẫn phải bấm Done (như báo cáo), cần máy thật. |

**Nhận xét nhỏ (chưa sửa):** hộp "Bỏ ảnh mới?" vẫn dùng nút "Tiếp tục nhập"; khi chỉ đổi ảnh có thể đổi thành "Giữ lại".

**Dọn máy:** khôi phục `OutfitVault_du_lieu_that.zip` (12 · 32 · 44), xoá ảnh thử `ux4_land.jpg` và `ui.xml`, cỡ chữ 1.0, xoay tự động bật, giao diện Tối. App trên emulator là bản release commit 106637a.
