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
- Hộp "Vị trí “…” đã có món": nút nổi bật là **Thay món**. Người bấm nhầm chip dễ bấm tiếp nút to nhất và thay mất món cũ (ví dụ thay áo thun bằng cái kính). Nên để "Hủy" hoặc "Thêm vị trí" làm nút chính, hoặc làm nổi "Thay món" chỉ khi danh mục món khớp vị trí.
- Hộp "Vị trí mới…" ở Thêm nhanh chưa làm nổi chip "Quần" khi chưa chọn danh mục (chỉ làm nổi theo danh mục, chưa theo tên món). Có thể dùng cùng cách khớp tên như `suggestedEmptySlot`.

**Dọn máy sau khi thử:** khôi phục `OutfitVault_du_lieu_that.zip` (12 · 32 · 44), cỡ chữ 1.0, xoay tự động bật, giao diện Tối. App trên emulator giờ là bản release có sửa UX4-01…04 (commit 64d5204).
