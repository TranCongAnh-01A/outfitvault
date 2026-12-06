# OUTFITVAULT — ĐẶC TẢ THIẾT KẾ VÀ KẾ HOẠCH TRIỂN KHAI

> Personal Fashion Collection & Wishlist — Lưu cảm hứng, ghi nhớ cách phối đồ, quản lý sản phẩm muốn mua.
>
> Phiên bản tài liệu: 1.2 | Cập nhật: 06/12/2026 | Trạng thái: Đặc tả đã rà soát, chưa triển khai

## 0. Quyết định thiết kế

| Hạng mục | Quyết định |
|---|---|
| Đối tượng | Dùng cá nhân; có thể chia APK cho một nhóm nhỏ bạn bè. Mỗi thiết bị là một bộ dữ liệu riêng của người dùng máy đó, không chia sẻ hay đồng bộ dữ liệu giữa người dùng |
| Nền tảng | Android trước, Flutter/Dart; iOS không thuộc MVP |
| Kiến trúc | Local-first, offline-capable, feature-first, phân lớp tinh gọn |
| Dữ liệu | SQLite (Drift) và hình ảnh trong bộ nhớ riêng của ứng dụng |
| Sao lưu | Một file ZIP độc lập chứa dữ liệu và toàn bộ ảnh cần thiết; người dùng chọn lưu lên Google Drive qua trình chọn tệp Android hoặc chia sẻ/lưu thủ công |
| Khôi phục | Người dùng chọn bản sao lưu từ Drive hoặc bộ nhớ, kiểm tra rồi khôi phục toàn bộ dữ liệu local |
| Kết nối mạng | Chỉ cần khi mở link mua hàng hoặc thao tác với Drive; không đồng bộ realtime |
| Tài khoản | Không đăng nhập OutfitVault; tài khoản Google do ứng dụng Drive/hệ thống quản lý |
| Máy chủ | Không backend, không Firebase, không máy chủ riêng |
| Giao diện | Fashion Editorial Minimalism; tiếng Việt mặc định, Light/Dark/System |
| Phát hành | APK Android ký release, phân phối thủ công (GitHub Releases riêng tư hoặc link Drive) cho bản thân và bạn bè; không bắt buộc Play Store |

Các quyết định kỹ thuật, giới hạn và lộ trình là đề xuất cần xác minh khi triển khai. Đây là tài liệu thiết kế, chưa phải mã nguồn đã chạy hoặc được kiểm thử.

### 0.1. Điều chỉnh trong phiên bản 1.1

- Thu gọn MVP vào ảnh mẫu, món đồ dùng chung, link mua, trạng thái sở hữu, tìm kiếm và chuyển dữ liệu an toàn.
- Quick Add bằng link từ Android Share Sheet thuộc MVP; nhận ảnh chia sẻ, Collections, Tags, nhiều ảnh/link, Alternatives, Hotspots và Mix & Match thuộc P1.
- Thử luồng lưu ảnh → xuất ZIP → khôi phục ở PR-02; hoàn thiện độ an toàn ở PR-06/07.
- Tách tình trạng mua khỏi cờ ẩn sản phẩm; chốt ranh giới Product và nguồn giá tính chi phí.
- Định nghĩa data revision, phạm vi khóa ghi khi backup và trạng thái chưa sao lưu (phạm vi khóa ghi được thay bằng GC pause ở 1.2).
- Phát hành APK ký release và kiểm tra cập nhật tại PR-08, trước P1.
- Đo tốc độ lưu/tìm lại và dùng dữ liệu thật một tuần trước khi mở rộng.

### 0.2. Điều chỉnh trong phiên bản 1.2

**Đơn giản hóa backup/restore (cùng mức an toàn, ít cơ chế hơn):**

- Bỏ dataset write lock khi đóng gói backup. Snapshot DB bằng `VACUUM INTO` không cần chặn ghi; media bất biến theo UUID nên chỉ cần tạm dừng garbage collection (GC pause) trong lúc backup.
- Bỏ đường fallback "đóng connection, checkpoint WAL, copy file". Chỉ dùng một cách snapshot là `VACUUM INTO`, xác minh trên Drift thật ở PR-02.
- Marker export đặt trong thư mục của từng dataset (`datasets/<id>/export_marker.json`). Restore và rollback không còn phải reset/khôi phục marker; journal chỉ còn lưu dataset ID và giai đoạn.
- data_revision tăng bằng SQLite trigger trên các bảng nghiệp vụ. Yêu cầu chỉ còn là "đơn điệu tăng và thay đổi ở mọi lần ghi", không bắt buộc đúng +1 mỗi thao tác.
- Bỏ theme khỏi manifest backup. Media trong ZIP dùng chế độ STORE (không nén lại).

**Đơn giản hóa data model:**

- Bỏ `cover_image_id` ở `outfits` và `products` trong MVP. Ảnh bìa là dòng có `position = 0`; bỏ được vòng tham chiếu FK và thao tác insert hai bước.

**Sửa mâu thuẫn và bổ sung định nghĩa:**

- Wireframe chi tiết Outfit không còn vẽ Hotspots (P1) và vẽ đúng layout xếp dọc mặc định.
- Bỏ khái niệm "Product nháp"; "bản nháp" chỉ dùng cho form Quick Add chưa lưu.
- `is_required` của Slot mặc định `true`, có thể đổi trong menu Slot.
- Định nghĩa cơ chế chống lưu trùng khi Android giao lại Intent share.
- Tìm kiếm không dấu phải map `đ/Đ → d/D` thủ công.
- Tên gợi ý cho Product không có Slot/danh mục lấy theo hostname của link.
- Quy tắc lưu ảnh theo loại nguồn: ảnh chụp màn hình PNG không bị ép sang JPEG.

**Chia sẻ cho bạn bè:**

- applicationId dùng namespace riêng, chốt ở PR-01; quy định nơi lưu keystore.
- Bổ sung yêu cầu cho thiết bị đa dạng (OEM, phiên bản Android), thông báo lỗi dễ hiểu với người không phải lập trình viên, hiển thị phiên bản app và cách cập nhật.
- PR-07 tách thành PR-07A (restore cơ bản) và PR-07B (recovery, fault injection). Thêm bước thử trên thiết bị của bạn bè trước khi phát rộng.

## 1. Ý tưởng và vấn đề cần giải quyết

Khi nhìn thấy một bộ đồ đẹp trên mạng xã hội hoặc website, người dùng thường lưu ảnh mẫu và tìm các sản phẩm tương tự ở nhiều cửa hàng. Sau khi thêm hàng loạt áo, quần, giày và phụ kiện vào giỏ hàng, rất khó nhớ từng món được dùng trong bộ phối đồ nào. Giỏ hàng cũng không kết nối sản phẩm giữa các sàn, không lưu rõ ảnh cảm hứng và không quản lý được những món đã có.

OutfitVault lấy **Outfit (bộ phối đồ)** làm trung tâm: mỗi bộ có một ảnh mẫu trong MVP (nhiều ảnh ở P1), danh sách các món tương ứng, ảnh sản phẩm, liên kết mua và các thông tin tùy chọn. Một món đồ có thể được sử dụng trong nhiều Outfit. Khi đánh dấu đã sở hữu, trạng thái được phản ánh ở tất cả Outfit có chứa món đó.

### 1.1. Mục tiêu sản phẩm

- Lưu ảnh cảm hứng và nhớ cách phối trang phục, không chỉ lưu sản phẩm rời rạc.
- Từ ảnh mẫu truy cập nhanh tới từng món đồ và đường dẫn mua hàng.
- Giảm thao tác: tên, giá, màu, size, ghi chú đều không bắt buộc.
- Tận dụng những món đang có, tránh mua trùng và nhận biết bộ nào đã sẵn sàng để mặc.
- Hoạt động bình thường khi không có mạng; không yêu cầu tài khoản riêng.
- Chuyển điện thoại/cài lại ứng dụng vẫn có thể khôi phục bộ sưu tập từ file sao lưu trên Drive.

### 1.2. Không thuộc phạm vi

Không có mạng xã hội, marketplace, thanh toán, quảng cáo, chat, phân quyền, điều khoản cho dịch vụ công cộng, analytics gửi ra ngoài, tự động đặt hàng, đồng bộ giỏ hàng sàn TMĐT, scraping hoặc bắt buộc AI. Không theo dõi người mặc trong ảnh, không tự nhận diện danh tính, không đánh giá ngoại hình. Ảnh chỉ lưu riêng cho nhu cầu tham khảo cá nhân. Khi chia app cho bạn bè: không có tài khoản, không chia sẻ Outfit giữa người dùng, không đồng bộ giữa các máy; mỗi người tự quản lý dữ liệu và bản sao lưu của mình.

### 1.2.1. Người dùng và phân phối

- Người dùng chính là chủ dự án; nhóm nhỏ bạn bè (khoảng dưới 10 người) có thể nhận APK sau khi MVP đã qua một tuần dùng thật.
- Bạn bè không phải lập trình viên: thông báo lỗi phải nói việc cần làm (ví dụ "Bản sao lưu được tạo bởi phiên bản mới hơn, hãy cập nhật OutfitVault"), không hiển thị stack trace hay mã lỗi đơn thuần.
- Cập nhật phát hành thủ công: chủ dự án đăng APK mới kèm ghi chú thay đổi; người dùng tự cài đè. Settings hiển thị phiên bản app và phiên bản schema để đối chiếu khi hỗ trợ.
- Thiết bị đa dạng (OEM, Android version, có/không có Drive trong trình chọn tệp) là rủi ro chính của nhóm bạn bè; luôn giữ đường xuất file local làm phương án dự phòng.
- Không có telemetry. Khi cần hỗ trợ, người dùng tự chụp màn hình hoặc sao chép thông tin phiên bản trong Settings.

### 1.3. Thuật ngữ

- **Outfit:** một bộ phối đồ được lưu.
- **Ảnh mẫu:** ảnh tổng thể truyền cảm hứng, không nhất thiết là chính xác sản phẩm sẽ mua.
- **Product:** món đồ trong thư viện dùng chung.
- **Slot:** vị trí/món cần có trong một Outfit (áo ngoài, áo trong, quần, giày...).
- **Alternative:** sản phẩm thay thế cho một Slot; chỉ một lựa chọn chính được tính vào tổng chi phí.
- **Wishlist:** các sản phẩm đang cân nhắc hoặc muốn mua.
- **Wardrobe:** các sản phẩm đã sở hữu.
- **Hotspot:** điểm gắn vào ảnh mẫu để mở Slot tương ứng.
- **Backup:** bản chụp dữ liệu tại một thời điểm, không phải đồng bộ hai chiều.

## 2. Phạm vi và mức độ ưu tiên

| Mã | Module | Ưu tiên | Phạm vi |
|---|---|---|---|
| M01 | Foundation | P0 | Điều hướng, theme cơ bản, SQLite, quản lý ảnh, dataset |
| M02 | Outfits | P0 | CRUD, một ảnh mẫu/ảnh bìa, danh sách, chi tiết |
| M03 | Product Library | P0 | CRUD, một ảnh và/hoặc một link, thông tin tùy chọn |
| M04 | Outfit Slots | P0 | Một món chính mỗi Slot, sắp xếp, tái sử dụng Product |
| M05 | Wishlist/Wardrobe | P0 | Muốn mua/đã đặt/đã sở hữu, cờ ẩn riêng, chi phí cơ bản |
| M06 | Tìm kiếm cơ bản | P0 | Tên Outfit/Product, ghi chú, danh mục và trạng thái |
| M07 | Backup & Restore | P0 | ZIP đầy đủ, xuất/nhập qua hệ thống, xác minh, rollback |
| M08 | Quick Add bằng link | P0 | Nhận text/plain từ Android Share Sheet, chọn Outfit gần đây |
| M09 | Alternatives & nhiều link | P1 | Nhiều lựa chọn mỗi Slot, nhiều nơi bán cùng món |
| M10 | Hotspots | P1 | Điểm tương tác trên ảnh mẫu |
| M11 | Mix & Match | P1 | Tạo Outfit từ thư viện đồ đã có |
| M12 | Duplicate Detection | P1 | Cảnh báo link/ảnh trùng, gộp thủ công |
| M13 | Shopping Planning | P1 | Ưu tiên và lịch sử giá nhập tay |
| M14 | Collage & Palette | P2 | Bảng phối đồ, màu từ ảnh xử lý local |
| M15 | Settings | P0 | Light/Dark/System, dung lượng, sao lưu, khôi phục, phiên bản app/schema |
| M16 | Nâng cao | P2 | Cắt ảnh nâng cao, khóa ứng dụng tùy chọn (cắt ảnh cơ bản xem mục 2.1) |
| M17 | Tổ chức & nhập liệu mở rộng | P1 | Collections, Tags, nhiều ảnh, nhận ảnh chia sẻ |

P0 là điều kiện để dùng ứng dụng làm kho dữ liệu chính. P1 bắt đầu sau khi APK MVP đã phát hành và dùng thử với dữ liệu thật. P2 cần nhu cầu cụ thể.

### 2.1. Giới hạn MVP

- Một Outfit bắt đầu từ một ảnh mẫu; một Product có tối đa một ảnh và một link trong giao diện MVP. Database có thể dùng bảng quan hệ một-nhiều ngay từ đầu.
- Một Slot có 0 hoặc 1 Product chính. Giữ mô hình slot_options nhưng chưa có giao diện món thay thế. Slot mới mặc định là bắt buộc.
- Ảnh bìa là ảnh có `position = 0`; không có cột `cover_image_id` trong MVP.
- Cắt ảnh cơ bản (crop chữ nhật) chưa mặc định thuộc MVP. Quyết định sau khi đo UX-01 ở PR-03: nếu đa số ảnh mẫu là ảnh chụp màn hình cần bỏ thanh trạng thái/caption thì đưa vào MVP.
- Tìm kiếm cơ bản, lọc danh mục/trạng thái và yêu thích; chưa cần Collections, Tags, FTS5 hay bộ lọc nhiều tầng.
- Giá tham khảo tại Product là nguồn duy nhất cho tổng chi phí dự kiến.
- Khôi phục thay thế toàn bộ dữ liệu; chưa gộp hai bản backup hoặc đồng bộ nhiều máy.
- Quick Add nhận link từ text/plain; bổ sung ảnh bằng trình chọn ảnh. image/* và ACTION_SEND_MULTIPLE là P1.
- Light/Dark/System dùng theme gọn; animation và typography nâng cao không là điều kiện nghiệm thu.
- Chỉ tạo bảng/màn hình P1/P2 bằng migration khi bắt đầu tính năng tương ứng.

### 2.2. Mốc sử dụng

PR-02 có bản thử export/restore nhỏ để xác minh hướng lưu dữ liệu. PR-08 là APK MVP ký release, đã kiểm tra khôi phục và cập nhật. Sau đó dùng dữ liệu thật một tuần để quyết định thứ tự P1.

## 3. Luồng sử dụng thực tế

### 3.1. Lưu bộ phối đồ mới

1. Lưu ảnh tham khảo từ nguồn phù hợp hoặc chụp ảnh.
2. Mở OutfitVault, nhấn `+` → Bộ phối đồ.
3. Chọn ảnh mẫu bằng trình chọn ảnh hệ thống; ứng dụng sao chép vào bộ nhớ riêng.
4. Nhập tên nếu muốn; mặc định tạo tên `Outfit – dd/MM/yyyy HH:mm`.
5. Lưu ngay và mở màn hình chi tiết; ảnh và dữ liệu đã nằm trong bộ nhớ riêng.
6. Nhấn `Thêm món đồ` → chọn sản phẩm đã lưu hoặc thêm mới.
7. Chọn một ảnh sản phẩm và/hoặc dán một link. Có thể bỏ qua tên, giá hoặc phân loại.
8. Gắn vào Slot tương ứng, ví dụ Áo ngoài hoặc Quần.
9. Khi cần, mở chi tiết Outfit và nhấn món trong danh sách Slot để mở link mua. Nhấn trực tiếp lên ảnh mẫu (Hotspots) thuộc P1.

### 3.2. Lưu nhanh từ trang mua hàng

```mermaid
flowchart TD
 A[Đang xem sản phẩm] --> B[Chia sẻ bằng Android]
 B --> C[OutfitVault nhận link từ text/plain]
 C --> D[Form thêm nhanh]
 D --> E{Đã có sản phẩm phù hợp?}
 E -->|Có| F[Chọn sản phẩm có sẵn]
 E -->|Không| G[Lưu sản phẩm mới]
 F --> H[Chọn Outfit và Slot hoặc lưu riêng]
 G --> H
 H --> I[Hoàn tất]
```

MVP nhận link qua text/plain và cho lưu món chưa có ảnh. Ưu tiên Outfit vừa sử dụng, chọn Slot rồi lưu; có thể lưu riêng vào thư viện. Bổ sung ảnh sau bằng trình chọn ảnh. Không tự truy cập trang bán hàng lấy thông tin; nếu không hỗ trợ chia sẻ, dán link thủ công. Nhận image/* và nhiều nội dung là P1.

### 3.3. Mua và sử dụng sản phẩm

Khi mua một món, chuyển `Muốn mua` → `Đã đặt` → `Đã sở hữu`. Cho phép đổi trực tiếp và sửa lại nếu nhầm. purchase_status lưu tình trạng mua; is_archived lưu cờ ẩn riêng. Ẩn món đã sở hữu không làm mất trạng thái sở hữu hoặc giảm tiến độ Outfit. Không tự gửi đơn hàng hoặc kiểm tra vận chuyển.

### 3.4. Sao lưu và đổi điện thoại

- Điện thoại cũ: Cài đặt → Sao lưu & khôi phục → Tạo bản sao lưu → chọn Google Drive nếu xuất hiện trong trình chọn tệp, hoặc xuất file rồi tải lên bằng ứng dụng Drive.
- Kiểm tra file trên Drive đã tải lên hoàn tất; giữ ít nhất một bản cũ hoạt động.
- Điện thoại mới: cài APK → Khôi phục từ bản sao lưu → chọn file qua Drive hoặc tải file về máy và chọn từ bộ nhớ → xem thông tin → xác nhận → khôi phục.
- Sau khi hoàn tất, kiểm tra số lượng Outfit, sản phẩm và ảnh. Mọi dữ liệu sau thời điểm backup không tự xuất hiện.

## 4. Đặc tả chức năng

### 4.1. Outfits (FR-01)

**MVP:**

- Thư viện lưới 2 cột; ảnh mẫu là nội dung chính.
- Tạo nhanh với một ảnh mẫu (cũng là ảnh bìa, `position = 0`); tên tùy chọn, mặc định `Outfit – dd/MM/yyyy HH:mm`. Khi thay ảnh, commit ảnh mới rồi mới thu hồi ảnh cũ; MVP không cho lưu Outfit mất ảnh mẫu.
- Mô tả, nguồn cảm hứng URL và yêu thích đều tùy chọn.
- Mở ảnh toàn màn hình và phóng to.
- Chi tiết gồm ảnh mẫu và các Slot. Điện thoại nhỏ dùng ảnh trên, danh sách dưới; có thể so sánh song song nếu đủ diện tích.
- Thêm/xóa/sắp xếp Slot; chọn hoặc thay món chính bằng Product có sẵn hoặc mới.
- Xóa Outfit không xóa Product. Chỉ xóa media khi không còn tham chiếu.
- Tìm theo tên, ghi chú và tên món liên quan; sắp xếp mới nhất/yêu thích.

**P1:** nhiều ảnh mẫu, đổi/sắp xếp ảnh bìa, Tags, Collections, nhân bản Outfit và bộ lọc nâng cao. Nhân bản tạo Outfit/Slot mới, tái sử dụng Product/media bằng tham chiếu an toàn.

### 4.2. Product Library (FR-02)

| Trường | Bắt buộc | Quy tắc |
|---|---|---|
| id | Có, tự sinh | UUID |
| Ảnh | Không | Tối thiểu ảnh hoặc link khi tạo; một ảnh trong MVP. Product chưa có ảnh là trạng thái hợp lệ, không phải "bản nháp" |
| Tên | Không | Thứ tự gợi ý: nhãn Slot/danh mục (`Áo ngoài – 06/12`) → hostname của link (`shopee.vn – 06/12`) → `Món đồ – dd/MM HH:mm` |
| Link | Không | HTTP/HTTPS hợp lệ; một link trong MVP, nhiều link ở P1 |
| Giá tham khảo | Không | Số nguyên VND không âm; null = chưa biết; nguồn duy nhất cho tổng chi phí dự kiến |
| Giá đã mua | Không | Tách riêng khỏi giá tham khảo |
| Danh mục | Không | Áo, áo khoác, quần, giày, phụ kiện, túi, khác |
| Màu, size, thương hiệu, cửa hàng | Không | Dữ liệu thủ công |
| Ghi chú | Không | Ví dụ size định chọn, chất liệu |
| purchase_status | Có, mặc định Muốn mua | wishlist/ordered/owned |
| is_archived | Có, mặc định false | Ẩn khỏi danh sách mặc định, độc lập với sở hữu |
| Ưu tiên | Không, P1 | Normal/High/Low |
| Ngày tạo/cập nhật | Tự sinh | UTC |

MVP hỗ trợ sửa/xóa, ẩn/hiện lại, tìm kiếm và xem tất cả Outfit chứa món. Nhấn ảnh mở chi tiết; nút `Mở link mua` mở trình duyệt/ứng dụng phù hợp. Nhiều ảnh, nhiều link và tùy chọn chạm card mở link thuộc P1.

**Ranh giới Product:** mỗi Product là một món/biến thể cụ thể có trạng thái sở hữu riêng. Cùng mẫu áo nhưng khác màu hoặc size cần theo dõi riêng thì tạo hai Product. Áo đen size M và áo trắng size M là hai Product, dù dùng chung URL bán hàng. MVP chưa quản lý số lượng/tồn kho.

**Sửa món dùng chung:** hiển thị `Đang dùng trong N bộ đồ`. Sửa Product cập nhật mọi Outfit. Thao tác `Tạo bản sao` tạo Product ID mới, sao chép mô tả/link, tham chiếu ảnh an toàn, mặc định muốn mua và không bị ẩn; cho chọn thay vào Slot hiện tại. Không tự gắn bản sao vào các Outfit khác.

Tên gợi ý được tạo khi lưu lần đầu theo thứ tự ở bảng trên. Hostname giúp phân biệt các món thêm nhanh từ link mà chưa có ảnh/tên trong trình chọn Product (UX-05). Không tự đổi tên đã lưu khi đổi Slot; cho sửa tên nhanh ở chi tiết.

Nếu không có link, hiển thị `Chưa thêm liên kết` và hành động bổ sung. Không tự mở URL khi vừa nhận share intent. Không nhúng trang mua vào WebView bắt buộc.

### 4.3. Slot và sản phẩm dùng chung (FR-03)

- Slot là một món cần có trong Outfit; có nhãn tùy chọn như `Áo trong`, `Giày`.
- MVP: một Slot có 0 hoặc 1 Product chính. P1 mở rộng thành 0..n lựa chọn, tối đa một lựa chọn chính. Slot chưa chọn món là chưa hoàn thành.
- Slot mới có `is_required = true`. Menu `⋯` của Slot có tùy chọn `Không bắt buộc` / `Bắt buộc`; Slot không bắt buộc hiển thị nhãn phụ và không tính vào tiến độ.
- Một Product có thể được gắn vào nhiều Slot ở các Outfit khác nhau.
- Trạng thái sở hữu lưu ở Product qua purchase_status, không sao chép vào Outfit. is_archived chỉ điều khiển hiển thị mặc định.
- Xóa quan hệ khỏi Outfit không xóa Product; có xác nhận khi xóa Product đang được dùng, sau đó bỏ quan hệ và giữ Slot trống.
- Không tự chọn món thay thế khi món chính bị xóa; người dùng chọn lại.
- Giá Outfit chỉ tính theo sản phẩm chính của từng Slot, khử trùng theo Product ID nếu một món xuất hiện lặp; không cộng các lựa chọn thay thế.

### 4.4. Wishlist, Wardrobe và mua sắm (FR-04)

Wishlist gồm purchase_status=wishlist, có bộ lọc đã đặt (ordered); Wardrobe gồm owned. Mặc định ẩn is_archived=true; có công tắc xem món đã ẩn và thao tác hiện lại. Món đã ẩn vẫn truy cập từ Outfit, giữ tình trạng mua và tham gia phép tính của Outfit. Nếu không còn sở hữu, người dùng sửa purchase_status; MVP chưa quản lý bán lại/tặng/bỏ đồ.

MVP lọc danh mục, trạng thái và giá đã biết/chưa biết. Bộ sưu tập, ưu tiên và lịch sử giá thuộc P1.

**Nguồn giá:**

- reference_price_vnd tại Product là nguồn duy nhất cho chi phí dự kiến.
- purchase_price_vnd là số tiền đã trả, hiển thị riêng; không tự thay thế giá tham khảo.
- P1 thêm giá theo link/lịch sử ghi giá. Các số đó không tự ghi đè Product; người dùng chủ động cập nhật giá tham khảo.
- Product có giá tham khảo 250.000đ và link chính có giá 270.000đ thì tổng dự kiến dùng 250.000đ.

**Các chỉ số:**

- Tổng giá tham khảo Outfit: cộng reference_price_vnd đã biết của các Product chính duy nhất.
- Còn muốn mua: cùng cách cộng, chỉ lấy purchase_status=wishlist.
- Đã đặt: cùng cách cộng, chỉ lấy purchase_status=ordered.
- Tổng Outfit vẫn tính Product đã ẩn; ẩn không có nghĩa là bỏ khỏi bộ đồ.
- Số món chưa có giá hiển thị riêng; null không được trình bày như giá 0.
- Tiến độ = số Slot bắt buộc có Product chính owned / tổng Slot bắt buộc.
- Ready to Wear chỉ đúng khi có ít nhất một Slot bắt buộc và mọi Slot bắt buộc có Product chính owned. Slot tùy chọn không giảm tiến độ.
- Không có Slot hoặc không có Slot bắt buộc: hiển thị `Chưa thiết lập món bắt buộc`, không chia cho 0 hoặc báo hoàn thành.
- Tổng Wishlist toàn app khử trùng Product ID và mặc định không tính món đã ẩn. Nếu bật xem món ẩn, nhãn tổng nêu rõ phạm vi đang tính.
- Món đã đặt/đã sở hữu không nằm trong tổng `Còn muốn mua`.

Không suy đoán giá đang bán, phí vận chuyển hoặc mã giảm giá. Chi phí chỉ phản ánh dữ liệu nhập.

### 4.5. Collections và Tags (FR-05, P1)

- Tạo/sửa/xóa collection; đặt tên, ảnh bìa tùy chọn, sắp xếp.
- Một Outfit thuộc nhiều collection, hoặc không thuộc collection nào.
- Xóa collection chỉ xóa liên kết, không xóa Outfit.
- Tag linh hoạt: Minimalist, Streetwear, Đi học, Đi chơi, Mùa mưa...
- Chuẩn hóa khoảng trắng và so sánh không phân biệt hoa thường để tránh tag trùng.
- Bộ lọc kết hợp theo tag, collection, trạng thái và yêu thích.

### 4.6. Quick Add (FR-06, P0 cho link)

- MVP đăng ký ACTION_SEND cho text/plain; xử lý cold start và warm start.
- Tách URL http/https từ text và hiển thị để kiểm tra. Nếu có nhiều URL, cho chọn một; chưa tạo Product hàng loạt.
- Form gọn: link, ảnh bổ sung tùy chọn, Outfit gần đây và Slot. Thông tin khác nằm trong phần mở rộng.
- Lưu món chỉ có link; không chọn Outfit thì lưu riêng vào thư viện.
- "Bản nháp" ở đây là form Quick Add chưa lưu, không phải trạng thái của Product.
- Cơ chế nhận diện cùng một sự kiện share:
  1. Khi nhận Intent mới, sinh `draftId` (UUID) và lưu trong saved state của Activity cùng URL đã tách.
  2. Đọc xong thì đánh dấu Intent đã tiêu thụ (thay bằng Intent rỗng qua `setIntent`, kèm cờ trong `savedInstanceState`).
  3. Bỏ qua Intent có cờ `FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY` (người dùng mở lại app từ Recents, Android giao lại Intent share cũ).
  4. Khi nhấn Lưu, `draftId` là khóa idempotent: nếu `draftId` đã được lưu thành Product thì mở Product đó, không tạo mới. Lưu `draftId` đã dùng ngoài dataset (metadata thiết bị), có TTL.
- Không tự tạo Product hoặc mở URL khi nhận Intent.
- Chỉ ghi khi nhấn Lưu; vô hiệu hóa nút trong lúc ghi.
- Một lần chia sẻ mới cùng URL vẫn được phép tạo biến thể khác; không dùng URL làm khóa duy nhất toàn thư viện.
- Không cần Clipboard nền hoặc quyền đọc toàn bộ ảnh. Dán link thủ công luôn dùng được.
- P1 nhận image/* và ACTION_SEND_MULTIPLE. Với URI ảnh, sao chép ngay khi còn quyền đọc; không dùng đường dẫn nguồn làm bản duy nhất.

### 4.7. Product Hotspots (FR-07, P1)

- Chế độ chỉnh sửa: chạm giữ trên ảnh mẫu → chọn Slot → lưu điểm.
- Lưu `x`, `y` theo tỷ lệ 0..1 trên vùng ảnh thực, không theo kích thước màn hình.
- Tôn trọng tỷ lệ ảnh, EXIF orientation, padding/letterbox; bản Hotspots đầu tiên ưu tiên `contain` khi chỉnh điểm.
- Điểm gắn theo ảnh mẫu cụ thể, không dùng lại tọa độ khi đổi ảnh.
- Có thể kéo, xóa, bật/tắt hiển thị; chạm điểm để mở Slot và sản phẩm chính.
- Khi xóa ảnh hoặc Slot, xóa hotspot liên quan qua khóa ngoại.
- Giao diện không bắt buộc có hotspot; danh sách món đồ luôn dùng được.

### 4.8. Alternatives (FR-08, P1)

Một Slot có thể lưu nhiều Product tương tự nhưng khác mẫu, màu, cửa hàng hoặc giá. Đổi lựa chọn chính bằng một thao tác. Một Product cũng có nhiều link bán cùng món; phân biệt hai khái niệm: Product thay thế là món khác, ProductLink là nhiều nơi bán một món. Giá từng link là tùy chọn, nhập tay. Không tự chọn theo giá thấp nhất.

### 4.9. Mix & Match (FR-09, P1)

Tạo bộ phối mới từ thư viện đã lưu, chọn các món theo danh mục, xem preview dạng card/collage. Không yêu cầu ảnh người mẫu khi tạo từ đồ có sẵn; dùng ảnh bìa ghép hoặc placeholder, phân biệt với Outfit tạo từ ảnh mẫu. Lưu liên kết thay vì sao chép Product. Cho phép sửa thủ công. Không chấm điểm cơ thể hay ngoại hình.

### 4.10. Quản lý dữ liệu và cài đặt (FR-10)

MVP có Light/Dark/System, tiếng Việt, VND, phiên bản app và schema, dung lượng dữ liệu, lần xuất file gần nhất, trạng thái có thay đổi chưa sao lưu, xuất/nhập backup và dọn thumbnail. Không hiển thị số lượng thay đổi khi chưa có định nghĩa đếm; data_revision dùng để so sánh, không phải số món đã sửa.

P1/P2 mở rộng ngôn ngữ, kiểu lưới, tùy chọn mở link và cấu hình nén ảnh. Xóa toàn bộ dữ liệu cần xác nhận rõ và đề nghị backup trước; không xóa file Drive tự động.

## 5. UX/UI và Design System

### 5.1. Định hướng

Fashion Editorial Minimalism: hình ảnh lớn, không gian thoáng, typography rõ, màu trung tính. Tránh dashboard nhiều số liệu. Màn hình đầu tiên là thư viện Outfit chứ không phải trang thống kê. Chức năng cốt lõi chỉ cần 1–2 thao tác từ màn hình chính.

| Token | Light | Dark |
|---|---|---|
| background | #F7F6F2 | #121212 |
| surface | #FFFFFF | #1C1C1E |
| textPrimary | #252525 | #F2F0EB |
| textSecondary (đề xuất) | #5F5B54 | #B8B5AF |
| accent | #A89983 | #B9A78C |
| success | #70856D | #819B7D |
| error | #A94242 | #F08E8E |
| border | #DDD9D0 | #383838 |

Accent và success dùng làm điểm nhấn; kiểm tra contrast chữ thực tế, không dùng màu đơn độc để biểu thị trạng thái. Tiêu đề có thể dùng serif, nội dung dùng sans-serif hỗ trợ đầy đủ dấu tiếng Việt. Bán kính card 12–16dp; spacing 4/8/12/16/24/32dp; vùng chạm tối thiểu 48dp; hỗ trợ text scaling.

### 5.2. Điều hướng

MVP có ba tab: `Bộ đồ | Muốn mua | Đã có`. Nút `+` thêm bộ đồ hoặc món đồ; Settings mở từ góc trên. Thư viện tất cả Product mở khi thêm món hoặc từ tìm kiếm, không cần tab riêng.

Quick Add mở form ngắn từ Android Share Sheet, gợi ý Outfit vừa dùng và cho lưu riêng. P1 bổ sung Collections và điều chỉnh điều hướng nếu cần.

Lần đầu hiển thị `Tạo bộ đồ đầu tiên` hoặc `Khôi phục bản sao lưu`. Giao diện dùng tiếng Việt; tên entity tiếng Anh dùng trong tài liệu/mã nguồn.

### 5.3. Danh sách màn hình

| Route | Màn hình | Thành phần chính |
|---|---|---|
| /outfits | Thư viện Outfit | Lưới ảnh, yêu thích, tìm kiếm cơ bản |
| /outfits/new | Tạo Outfit | Chọn ảnh, tên tùy chọn, lưu |
| /outfits/:id | Chi tiết | Ảnh mẫu, Slot, link mua, tiến độ |
| /outfits/:id/edit | Sửa Outfit | Một ảnh, tên, ghi chú, nguồn; Tags/Collections ở P1 |
| /products | Thư viện | Danh mục, tìm kiếm, bộ lọc |
| /products/new | Thêm món | Ảnh/link, trường tùy chọn |
| /products/:id | Chi tiết món | Ảnh, link, trạng thái, Outfit liên quan |
| /wishlist | Muốn mua | Danh sách, giá đã biết, bộ lọc |
| /wardrobe | Đã sở hữu | Lưới ảnh, loại đồ |
| /collections | Bộ sưu tập (P1) | Card ảnh bìa |
| /collections/:id | Chi tiết bộ sưu tập (P1) | Outfit đã gắn |
| /search | Tìm kiếm | Kết quả Outfit/Product |
| /settings | Cài đặt | Theme, dữ liệu, dung lượng |
| /settings/backup | Sao lưu | Xuất/nhập file, trạng thái |
| /settings/restore-preview | Xem trước khôi phục | Ngày, số lượng, dung lượng, cảnh báo thay thế |
| /outfits/:id/hotspots | Chỉnh điểm | Ảnh mẫu, Slot liên kết (P1) |
| /mix-match | Phối đồ | Chọn Product (P1) |
| /quick-add | Thêm từ link chia sẻ | Form ngắn, chọn Outfit/Slot, lưu riêng |

Chỉ đăng ký màn hình thuộc giai đoạn đang làm; không tạo tab hoặc nút dẫn đến màn hình P1 rỗng.

### 5.4. Wireframe: thư viện

```text
┌──────────────────────────────┐
│ OutfitVault     Search  ⚙    │
│ [Tất cả] [Yêu thích] [Lọc]    │
│ ┌──────────┐ ┌──────────┐    │
│ │  Ảnh 01  │ │  Ảnh 02  │    │
│ │          │ │          │    │
│ └──────────┘ └──────────┘    │
│ Coffee        Street         │
│ 2/5 đã có     1/3 đã có       │
│ ┌──────────┐ ┌──────────┐    │
│ │  Ảnh 03  │ │  Ảnh 04  │    │
│ └──────────┘ └──────────┘    │
│                         [+]  │
│  Bộ đồ    Muốn mua    Đã có   │
└──────────────────────────────┘
```

### 5.5. Wireframe: chi tiết Outfit

Layout mặc định (MVP, điện thoại):

```text
┌──────────────────────────────┐
│ ‹ Coffee Date    So sánh ♡ ⋯ │
│ ┌──────────────────────────┐ │
│ │                          │ │
│ │         ẢNH MẪU          │ │
│ │     (chạm: toàn màn hình)│ │
│ └──────────────────────────┘ │
│ Còn muốn mua: 639.000đ       │
│ Đã có 1/3 món bắt buộc       │
│ ──────────────────────────── │
│ [ảnh] Áo ngoài   289k   ↗  ⋯ │
│ [ảnh] Quần       350k   ↗  ⋯ │
│ [ảnh] Giày       Đã có      ⋯ │
│ [ + Thêm món ]               │
└──────────────────────────────┘
```

Nút `So sánh` mở chế độ song song (ảnh mẫu trái, danh sách món phải) khi người dùng muốn đối chiếu. Khi mở ảnh toàn màn hình, danh sách có thể nằm ở bottom sheet. Điểm chạm trên ảnh mẫu (Hotspots) chỉ xuất hiện từ P1.

### 5.6. Wireframe: thêm món nhanh

```text
┌──────────────────────────────┐
│ ‹ Thêm sản phẩm       Lưu    │
│ [ Chọn ảnh / Camera ]        │
│ Link mua: [ Dán link      ]  │
│ Tên:      [ Không bắt buộc ] │
│ Giá:      [            đ  ]  │
│ [ Thông tin bổ sung ▾ ]      │
│ Gắn vào: [ Coffee Date    ]  │
│ Slot:    [ Áo ngoài       ]  │
│ [ Lưu ]                      │
└──────────────────────────────┘
```

### 5.7. Wireframe: sao lưu và khôi phục

```text
┌──────────────────────────────┐
│ ‹ Sao lưu & khôi phục        │
│ Dữ liệu lưu trên thiết bị    │
│ 24 bộ đồ · 43 món · 67 ảnh   │
│ Lần xuất gần nhất:  ...      │
│ Có thay đổi chưa sao lưu     │
│ [ Tạo & lưu file sao lưu ]   │
│ [ Khôi phục từ file ]        │
│ [ Chia sẻ file sao lưu ]     │
│                              │
│ Có thể chọn Google Drive     │
│ nếu hệ thống hỗ trợ.         │
│ File ZIP gồm dữ liệu + ảnh.  │
│ Kiểm tra Drive đã upload xong│
└──────────────────────────────┘
```

### 5.8. Trạng thái giao diện

Mỗi màn hình cần empty/loading/error/success. Ví dụ: chưa có Outfit → CTA tạo; ảnh thiếu → placeholder và nút bổ sung; link không hợp lệ → lỗi tại trường; giá chưa nhập → `Chưa có giá`; khôi phục đang chạy → progress theo bytes/giai đoạn; mất mạng khi chọn file Drive → giữ dữ liệu local, cho phép thử lại hoặc chọn file đã tải về. Không hiển thị loading mạng cho chức năng local.

## 6. Kiến trúc kỹ thuật

### 6.1. Tech stack

| Thành phần | Lựa chọn |
|---|---|
| UI | Flutter stable, Material 3 tùy biến |
| Language | Dart |
| State | flutter_riverpod |
| Navigation | go_router |
| Database | drift + SQLite (package sqlite3, cần hỗ trợ `VACUUM INTO`), codegen build_runner; drift_dev cho schema dump và test migration |
| Storage | path_provider, path |
| Media | image_picker, image, flutter_image_compress (nếu cần); image_cropper nếu cắt ảnh cơ bản vào MVP |
| Links | url_launcher |
| IDs / integrity | uuid, crypto (SHA-256) |
| ZIP | archive hoặc thư viện streaming ZIP tương thích |
| Android SAF | Native Kotlin qua MethodChannel, chỉ hai hàm streaming: `copyFileToUri(localPath, uri)` và `copyUriToFile(uri, localPath)`; ZIP/hash/validate xử lý ở Dart trên file local |
| Share | Android intent qua Kotlin hoặc plugin đã kiểm chứng |
| Layout | flutter_staggered_grid_view nếu thực sự cần |
| Preferences | shared_preferences cho theme/UI; cài đặt nghiệp vụ cần backup lưu trong DB |
| Test | flutter_test, integration_test; kiểm thử Android native cho SAF/intents |

Không khóa phiên bản thư viện vào số chưa kiểm tra. Khi bắt đầu dự án, kiểm tra pub.dev, Flutter stable, Android Gradle Plugin/JDK và hỗ trợ target SDK; pin dependencies bằng pubspec.lock. Không thêm SDK quảng cáo, telemetry hoặc AI.

### 6.2. Sơ đồ kiến trúc

```mermaid
flowchart TD
 UI[Flutter Screens / Widgets] --> VM[Riverpod Controllers]
 VM --> UC[Use Cases]
 UC --> RP[Repository Interfaces]
 RP --> SQL[Drift / SQLite]
 RP --> IMG[Local Image Store]
 UC --> B[Backup Service]
 B --> SNAP[Snapshot + ZIP + SHA256]
 B --> SAF[Android Storage Access Framework]
 SAF --> LOC[Local Files]
 SAF --> DR[Google Drive provider nếu có]
 B --> SH[Export/Share thủ công]
 UI --> URL[URL Launcher]
 URL --> SHOP[Browser / Shopping App]
```

Local DB là nguồn sự thật duy nhất. Drive chỉ chứa file tĩnh do người dùng xuất. Không có polling, cloud conflict resolution hay CRUD gọi mạng.

### 6.3. Tổ chức mã nguồn

```text
outfitvault/
├── android/app/src/main/kotlin/.../
│   ├── MainActivity.kt
│   ├── DocumentBridge.kt      # chỉ copy file local ↔ content URI
│   └── ShareIntentBridge.kt
├── lib/
│   ├── main.dart
│   ├── app/
│   │   ├── app.dart
│   │   ├── router.dart
│   │   ├── bootstrap.dart
│   │   └── theme/
│   ├── core/
│   │   ├── database/          # Drift tables, DAOs, migrations
│   │   ├── storage/           # dataset paths, media files, thumbnails
│   │   ├── platform/          # Android document picker, share bridge
│   │   ├── errors/
│   │   ├── utils/
│   │   └── widgets/
│   └── features/
│       ├── outfits/
│       ├── products/
│       ├── collections/     # P1, chỉ tạo khi triển khai
│       ├── wishlist/
│       ├── wardrobe/
│       ├── search/
│       ├── backup/
│       ├── settings/
│       ├── quick_add/
│       └── mix_match/       # P1, chỉ tạo khi triển khai
├── test/
├── integration_test/
├── docs/
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

Mỗi feature có thể chia `domain/`, `application/`, `data/`, `presentation/`; chỉ tạo lớp khi cần. Không ép mỗi thao tác CRUD thành nhiều lớp rỗng. Drift tables và migration tập trung. Wishlist/Wardrobe chỉ là read model/query trên Product, không tạo bảng trùng dữ liệu.

### 6.4. Contract chính (Dart minh họa)

```dart
abstract interface class OutfitRepository {
  Stream<List<OutfitSummary>> watchAll(OutfitFilter filter);
  Future<OutfitDetail?> getById(String id);
  Future<String> create(OutfitDraft draft);
  Future<void> update(OutfitDraft draft);
  Future<void> delete(String id);
}

abstract interface class ProductRepository {
  Stream<List<ProductSummary>> watchAll(ProductFilter filter);
  Future<String> create(ProductDraft draft);
  Future<void> setStatus(String id, PurchaseStatus status);
  Future<void> setArchived(String id, bool archived);
  Future<String> duplicateForVariant(String id);
  Future<void> delete(String id);
}

abstract interface class BackupService {
  Stream<BackupProgress> exportBackup();
  Future<RestorePreview> inspectBackup(BackupInput input);
  Stream<RestoreProgress> restore(RestorePreview preview);
}
```

Đây là contract định hướng, không phải đoạn mã compile độc lập. BackupInput dùng opaque token/path nội bộ hoặc content URI được đọc qua bridge; không chuyển URI thành đường dẫn filesystem giả.

## 7. Thiết kế cơ sở dữ liệu

### 7.1. Nguyên tắc

- UUID dạng TEXT cho khóa chính; INTEGER cho tiền VND, boolean và timestamps UTC epoch milliseconds.
- Bật `PRAGMA foreign_keys=ON` trên từng connection. Migration có version và test.
- Dùng transaction cho thay đổi nhiều bảng; media file và DB có cơ chế staging/recovery riêng.
- Đường dẫn media tương đối, không lưu tuyệt đối vì thiết bị mới có app sandbox khác.
- `NULL` cho trường chưa biết; không dùng chuỗi rỗng thay cho giá thiếu.
- Mọi trạng thái, tọa độ, thứ tự, giá cần validation ở domain và constraint DB phù hợp.

### 7.2. Danh sách bảng

**Bảng cần cho MVP:**

| Bảng | Cột chính (ngoài id/timestamp nếu phù hợp) |
|---|---|
| outfits | title, search_key, notes, source_url, favorite, created_at, updated_at |
| media_assets | relative_path UNIQUE, mime, byte_size, sha256, width, height, created_at |
| outfit_images | outfit_id FK, media_id FK, position |
| products | title, search_key, category_id, purchase_status, is_archived, reference_price_vnd, purchase_price_vnd, color, size_label, brand, shop_name, notes, created_at, updated_at |
| product_images | product_id FK, media_id FK, position |
| product_links | product_id FK, url, normalized_url, label, shop_name, is_primary, updated_at |
| outfit_slots | outfit_id FK, label, category_id, position, is_required (DEFAULT 1) |
| slot_options | slot_id FK, product_id FK, is_primary, position |
| categories | name, sort_order, archived |
| app_settings | key PK, value_json |
| dataset_meta | id INTEGER PK CHECK(id=1), data_revision INTEGER NOT NULL DEFAULT 0, updated_at; data_revision được tăng bởi trigger (mục 7.6) |

Các bảng ảnh/link/options có thể biểu diễn một-nhiều ngay từ đầu, nhưng repository MVP giới hạn một ảnh/Outfit, một ảnh và một link/Product, một option chính/Slot. Không để API nhập liệu bỏ qua giới hạn của phiên bản. P1 nới giới hạn bằng thay đổi có migration/test phù hợp; backup P1 chỉ khôi phục trên app có schema hỗ trợ.

Ảnh bìa là dòng `outfit_images`/`product_images` có `position = 0`; không lưu cột tham chiếu ảnh bìa riêng. Khi P1 cho đổi ảnh bìa hoặc xóa ảnh bìa, chỉ cần sắp xếp lại `position` trong một transaction. Outfit/Product cũng có cột `search_key` phục vụ tìm kiếm không dấu, cập nhật cùng transaction ghi. `media_assets` dùng chung, quản lý vòng đời theo mọi tham chiếu, bao gồm bản sao Product. Category.archived là cờ danh mục riêng, không liên quan tình trạng mua.

**Bảng/cột chỉ thêm khi triển khai P1:**

| Bảng/cột | Nội dung |
|---|---|
| hotspots | outfit_image_id FK, slot_id FK, x, y, label |
| collections | name, description, cover_media_id, sort_order |
| collection_outfits | collection_id FK, outfit_id FK (composite PK) |
| tags | name, normalized_name UNIQUE |
| outfit_tags | outfit_id FK, tag_id FK (composite PK) |
| price_history | product_id FK, price_vnd, recorded_at |
| products.priority | Normal/High/Low |
| product_links.price_vnd | Giá tại nơi bán, không tự dùng cho tổng chi phí |

Metadata thiết bị như URI, `draftId` Quick Add đã dùng, trạng thái công việc và marker lần xuất nằm ngoài database, không đóng gói vào backup. Marker export nằm trong thư mục của dataset tương ứng (mục 7.6, 8). data_revision nằm trong database, được snapshot cùng dữ liệu.

### 7.3. ERD cho MVP

```mermaid
erDiagram
 OUTFITS ||--o{ OUTFIT_IMAGES : contains
 MEDIA_ASSETS ||--o{ OUTFIT_IMAGES : stores
 PRODUCTS ||--o{ PRODUCT_IMAGES : contains
 MEDIA_ASSETS ||--o{ PRODUCT_IMAGES : stores
 OUTFITS ||--o{ OUTFIT_SLOTS : contains
 OUTFIT_SLOTS ||--o{ SLOT_OPTIONS : has
 PRODUCTS ||--o{ SLOT_OPTIONS : reused
 PRODUCTS ||--o{ PRODUCT_LINKS : sold_at
 CATEGORIES o|--o{ PRODUCTS : categorizes
 CATEGORIES o|--o{ OUTFIT_SLOTS : suggests
```

dataset_meta và app_settings là bảng singleton/key-value độc lập. ERD P1 bổ sung quan hệ Collections, Tags, Hotspots và lịch sử giá khi triển khai.

### 7.4. Constraints và indexes

- UNIQUE(slot_id, product_id); partial unique index cho slot_options(slot_id) WHERE is_primary=1.
- Partial unique index cho link chính theo product_id; UNIQUE(product_id, normalized_url) tránh link trùng trong cùng Product. Không unique URL trên toàn thư viện vì hai biến thể có thể dùng chung link.
- CHECK purchase_status thuộc wishlist/ordered/owned; is_archived/is_primary/is_required là 0 hoặc 1; giá null hoặc >=0; data_revision >=0.
- Index products(purchase_status, is_archived, updated_at), outfits(updated_at), slot_options(product_id), outfit_slots(outfit_id, position), product_links(normalized_url) và các FK thường join.
- Xóa Outfit/Slot/ảnh liên kết bằng cascade thích hợp; xóa Product bỏ options nhưng giữ Slot; category bị xóa set null. Media chỉ được garbage collection khi hết tham chiếu.
- UNIQUE(outfit_id, position) trên outfit_images và UNIQUE(product_id, position) trên product_images; ảnh bìa là position = 0. Không có vòng tham chiếu FK trong MVP.
- Tạo Product chỉ khi có ít nhất ảnh hoặc link; xác minh cả transaction nhiều bảng và dữ liệu khi restore.
- P1: CHECK tọa độ hotspot trong [0,1]; hotspot phải liên kết ảnh và Slot cùng Outfit, kiểm tra ở repository và restore.
- Mọi đường ghi, kể cả share, nhân bản và import, phải đi qua cùng validation/transaction rules.

### 7.5. Tìm kiếm và trùng lặp

MVP dùng query tham số hóa + cột `search_key` chuẩn hóa: lower-case, chuẩn hóa NFD, bỏ ký tự dấu (combining marks), rồi **map thủ công `đ → d`, `Đ → D`** vì NFD không tách chữ "đ". Áp dụng cùng hàm chuẩn hóa cho chuỗi người dùng nhập. Ví dụ "Đầm đen" → "dam den", gõ "dam" phải ra kết quả. Không nối trực tiếp SQL từ input. Khi dữ liệu lớn mới cân nhắc FTS5 và kiểm tra SQLite build hỗ trợ. Link chuẩn hóa thận trọng: lower-case scheme/host, bỏ fragment nếu phù hợp; không bỏ query tùy tiện vì có thể chứa ID sản phẩm. SHA-256 giúp phát hiện ảnh byte-identical, không coi ảnh tương tự là chắc chắn trùng. Chỉ đề xuất gộp, không tự xóa.

### 7.6. Data revision và trạng thái chưa sao lưu

**Data revision:**

- dataset_meta chỉ có một dòng id=1. data_revision bắt đầu từ 0.
- Quy tắc duy nhất: revision **đơn điệu tăng và thay đổi ở mọi lần ghi dữ liệu nghiệp vụ**. Không yêu cầu tăng đúng +1 mỗi thao tác; revision chỉ dùng để so sánh bằng/khác với marker.
- Cài đặt bằng SQLite trigger `AFTER INSERT/UPDATE/DELETE` trên mọi bảng nghiệp vụ (outfits, products, media_assets, outfit_images, product_images, product_links, outfit_slots, slot_options, categories, app_settings). Không gắn trigger lên dataset_meta để tránh đệ quy. Ví dụ:

```sql
CREATE TRIGGER trg_products_ai AFTER INSERT ON products
BEGIN
  UPDATE dataset_meta SET data_revision = data_revision + 1 WHERE id = 1;
END;
```

- Lý do dùng trigger thay vì tăng thủ công trong repository: không đường ghi nào (share, nhân bản, import, migration dữ liệu) có thể quên tăng revision. Quên tăng là lỗi âm thầm khiến app báo "đã sao lưu" khi dữ liệu đã khác.
- Trigger được định nghĩa trong schema của app, có trong schema dump của drift_dev và qua được bước kiểm tra schema khi restore (mục 9.6).
- Thumbnail/cache, tiến độ công việc và thiết lập UI không nằm trong DB nên không làm đổi revision.
- Media dùng file bất biến theo UUID; không sửa bytes của file media đang được tham chiếu.

**Dataset và marker export:**

- Tên thư mục dataset đang hoạt động là datasetId của phiên làm việc local. Restore luôn tạo datasetId mới; không dùng sourceDatasetId trong manifest làm tên thư mục đích.
- Marker export là file `datasets/<datasetId>/export_marker.json` gồm revision, exportedAt và filename. Marker nằm trong thư mục dataset nhưng ngoài DB nên không bị snapshot vào backup.
- Chỉ ghi marker sau khi stream đích đóng thành công. Marker ghi revision R đọc từ snapshot, không đọc revision live lúc export hoàn tất. Ghi marker không làm đổi revision.
- Có thay đổi chưa sao lưu khi revision trong marker khác revision hiện tại. Nếu dataset hiện tại chưa có marker, hiển thị `Chưa tạo bản sao lưu cho dữ liệu hiện tại`.
- Ví dụ: snapshot revision 100, sau khi đóng gói người dùng sửa thành 101, rồi export thành công. Marker vẫn ghi 100 và ứng dụng tiếp tục báo có thay đổi.
- Restore tạo dataset mới nên dataset đó tự nhiên chưa có marker; không cần bước xóa/reset marker. Rollback trỏ lại dataset cũ thì marker cũ vẫn nằm nguyên trong thư mục của nó; journal không cần lưu marker.
- Thông tin lần khôi phục (lastRestoredAt, sourceBackupId, ngày tạo backup) ghi vào `datasets/<datasetId>/restore_info.json`. Settings hiển thị `Dữ liệu khôi phục từ bản sao lưu ngày dd/MM/yyyy · Chưa tạo bản sao lưu mới trên máy này`.
- Revision chỉ dùng phát hiện dữ liệu khác snapshot trong cùng dataset local; không phải số mục đã sửa, lịch sử chỉnh sửa hoặc cơ chế đồng bộ.

## 8. Lưu trữ hình ảnh và hiệu năng

```text
app-private/
├── control/
│   ├── active_dataset.json
│   └── operation_journal.json
├── datasets/
│   └── <dataset-id>/
│       ├── database/outfitvault.sqlite
│       ├── media/<uuid>.jpg
│       ├── export_marker.json      # không đóng gói vào backup
│       └── restore_info.json       # chỉ có khi dataset được tạo từ restore
├── cache/thumbnails/
├── staging/
└── export_tmp/
```

- Dùng `getApplicationSupportDirectory()` hoặc thư mục nội bộ phù hợp; cache tách riêng.
- Ảnh đầu vào đọc qua Photo Picker/URI, kiểm tra kiểu file thực và kích thước, xoay đúng EXIF, bỏ GPS metadata nếu re-encode. Không cần quyền truy cập toàn bộ thư viện. Thử bằng ảnh chụp màn hình có chữ nhỏ và ảnh toàn thân; mặc định nén phải giữ chi tiết đủ để đối chiếu món đồ.
- Quy tắc lưu ảnh theo loại nguồn (mặc định đề xuất để kiểm chứng ở MVP):
  1. JPEG có cạnh dài ≤ 2048px và dung lượng dưới ngưỡng: giữ nguyên bytes ảnh, chỉ bỏ metadata EXIF nhạy cảm (GPS) sau khi đã áp dụng orientation.
  2. JPEG lớn hơn ngưỡng: resize cạnh dài 2048px, JPEG 85–90%.
  3. PNG (thường là ảnh chụp màn hình có chữ nhỏ, cạnh sắc): không ép sang JPEG vì làm nhòe chữ. Giữ PNG nếu dưới ngưỡng, hoặc chuyển WebP lossless khi cần giảm dung lượng.
  4. Ảnh có kênh trong suốt: giữ PNG/WebP.
- Tùy chọn đổi mức nén thuộc P1. Không tuyên bố ảnh đã nén là ảnh gốc nguyên vẹn.
- Thumbnail 320–480px được tạo theo nhu cầu, có thể tái tạo, không cần backup. Decode theo kích thước hiển thị để giảm RAM.
- File tên UUID, đường dẫn không chứa tên gốc từ người dùng; import vào staging, kiểm tra decode, rồi rename trong cùng filesystem và commit DB. Nếu lỗi, xóa file tạm; startup dọn file orphan sau đối chiếu DB và journal.
- Xử lý ảnh/nén/ZIP ngoài UI isolate hoặc native worker phù hợp; giới hạn concurrency, tránh giữ toàn bộ thư viện ảnh trong RAM.
- Xóa ảnh nguồn ở Gallery không ảnh hưởng ảnh đã import. Gỡ app/xóa dữ liệu app có thể xóa tất cả dữ liệu nội bộ.

## 9. Sao lưu Google Drive — thiết kế chi tiết

### 9.1. Phương án được chọn và lý do

**MVP sử dụng Android Storage Access Framework (SAF) để người dùng trực tiếp chọn nơi lưu hoặc chọn file nhập.** Đây là thao tác xuất/nhập tài liệu do người dùng chủ động, không phải ứng dụng tự gọi Drive API để backup nền. Không cần OAuth client, API key, token hoặc tài khoản OutfitVault.

Google Drive có thể xuất hiện như một document provider nếu thiết bị và ứng dụng Drive hỗ trợ thao tác tương ứng. Không đảm bảo mọi thiết bị đều có lựa chọn Drive trong picker, đặc biệt thao tác tạo file. Phương án dự phòng luôn có: xuất ZIP vào Downloads, sau đó người dùng tải file lên Drive bằng ứng dụng Drive; khi cần khôi phục, tải file về và chọn file đó trong OutfitVault. Có thể dùng Android Share Sheet để gửi ZIP sang Drive nếu Drive nhận loại file này.

**Không chọn Drive REST API/appDataFolder cho tính năng backup này.** Điều khoản Drive API hiện nêu hạn chế việc sao lưu nội dung từ ứng dụng của nhà phát triển nếu chưa có sự đồng ý bằng văn bản của Google. Phạm vi OAuth hẹp không tự loại bỏ hạn chế đó. Nếu tương lai cần tích hợp API tự động, phải đánh giá lại điều khoản và có chấp thuận cần thiết trước khi triển khai. `appDataFolder` cũng là vùng ẩn, không phù hợp mục tiêu người dùng nhìn thấy và tự quản lý file backup. Xem nguồn chính thức cuối tài liệu.

### 9.2. Trải nghiệm sao lưu

1. Người dùng nhấn `Tạo & lưu bản sao lưu`.
2. Ứng dụng hiển thị dung lượng ước tính và số Outfit/Product/ảnh; thông báo file có chứa ảnh, link, ghi chú và giá.
3. Tạo snapshot nhất quán và ZIP trong bộ nhớ tạm riêng.
4. Mở `ACTION_CREATE_DOCUMENT` với MIME `application/zip`, tên `OutfitVault_2026-12-06_155100_<id>.zip`.
5. Người dùng chọn Drive (nếu khả dụng) hoặc thư mục local và xác nhận.
6. Android native bridge ghi streaming qua ContentResolver, đóng stream, xử lý lỗi.
7. Hiển thị `Đã xuất file` khi việc ghi hoàn tất; không tự khẳng định đã upload lên máy chủ Drive. Nhắc kiểm tra trạng thái tải lên trong Drive.
8. Cho phép chia sẻ file hoặc chọn lại nơi lưu khi lỗi. Không xóa backup cũ.

Nếu chọn `Chia sẻ file`, dùng FileProvider URI và quyền đọc tạm thời; chỉ cung cấp file do app tạo. Không cấp quyền truy cập toàn bộ thư mục nội bộ.

### 9.3. Định dạng backup portable

```text
OutfitVault_<timestamp>_<backup-id>.zip
├── manifest.json
├── database/outfitvault.sqlite
└── media/
    ├── 1f3a....jpg
    └── b4c2....png
```

ZIP chứa bản snapshot SQLite độc lập và mọi file media được tham chiếu. Không chứa cache, thumbnail, temp, file WAL, đường dẫn tuyệt đối, token, URI permission, log, marker export, restore_info hoặc file export cũ. Cài đặt nghiệp vụ cần giữ lại nằm trong SQLite. Thiết lập UI như theme không được backup; người dùng chọn lại sau khi khôi phục.

Phương thức nén trong ZIP: file SQLite dùng DEFLATE; file media (JPEG/PNG/WebP vốn đã nén) dùng STORE để tiết kiệm CPU và thời gian đóng gói.

Ví dụ `manifest.json` (hash chỉ là placeholder, dữ liệu minh họa):

```json
{
  "format": "outfitvault.backup",
  "formatVersion": 1,
  "databaseSchemaVersion": 1,
  "appVersion": "1.0.0",
  "minAppVersion": "1.0.0",
  "sourceDatasetId": "local-dataset-uuid",
  "dataRevision": 100,
  "backupId": "1f13e5a8-9f3c-4a8a-9d34-7c003ca926ff",
  "createdAtUtc": "2026-12-06T08:51:00Z",
  "counts": {"outfits": 1, "products": 1, "media": 1},
  "files": [
    {"path": "database/outfitvault.sqlite", "bytes": 65536, "sha256": "<64 hex characters>"},
    {"path": "media/1f3a.jpg", "bytes": 241035, "sha256": "<64 hex characters>"}
  ]
}
```

minAppVersion là phiên bản app thấp nhất đọc được backup này (tương ứng databaseSchemaVersion); app cũ hơn hiển thị thông báo cần cập nhật lên phiên bản đó. sourceDatasetId là định danh local nơi tạo snapshot, chỉ dùng truy vết; restore tạo datasetId mới. dataRevision phải khớp dataset_meta trong DB snapshot. Đây là lần thiết kế trước khi phát hành nên formatVersion vẫn là 1; khi đã phát hành, thay đổi contract không tương thích phải tăng formatVersion.

Manifest liệt kê đầy đủ payload files; không hash chính nó. SHA-256 và ZIP CRC phát hiện lỗi/hỏng dữ liệu, không chứng minh người tạo đáng tin hay bảo mật nội dung. ZIP MVP không mã hóa; người dùng phải lưu trong Drive riêng tư, không chia sẻ công khai. Nếu cần mã hóa bằng mật khẩu, thêm phiên bản format mới dùng thư viện mật mã đã kiểm chứng, AEAD và KDF phù hợp; không tự chế mã hóa. Mất mật khẩu thì không thể khôi phục.

### 9.4. Tạo snapshot an toàn

**Vì sao không cần khóa ghi:**

- `VACUUM INTO` tạo bản sao DB nhất quán trong một read transaction. Ở chế độ WAL, các thao tác ghi khác vẫn chạy song song mà không ảnh hưởng snapshot.
- Media là file bất biến đặt tên theo UUID. Luồng import luôn ghi file xong rồi mới commit DB, nên mọi media mà snapshot tham chiếu chắc chắn đã có trên đĩa.
- Rủi ro duy nhất: garbage collection xóa một file mà snapshot cần (ví dụ người dùng xóa Outfit ngay sau thời điểm snapshot). Chỉ cần tạm dừng GC trong lúc backup.

**Hai cơ chế đồng bộ:**

- **Operation mutex:** không cho hai tác vụ backup/restore chạy chồng nhau trong toàn bộ công việc.
- **GC pause:** GC media không chạy từ lúc bắt đầu snapshot đến khi ZIP local đã tạo và kiểm tra xong. Người dùng vẫn xem và sửa dữ liệu bình thường trong suốt quá trình.

**Trình tự:**

1. Giữ operation mutex, bật GC pause.
2. Chạy `VACUUM INTO '<export_tmp>/snapshot.sqlite'` trên connection hiện tại. Đây là cách snapshot duy nhất; PR-02 xác minh nó chạy được với Drift và package sqlite3 trên thiết bị thật.
3. Mở snapshot ở chế độ chỉ đọc; đọc revision R từ dataset_meta, chốt sourceDatasetId và danh sách media tham chiếu từ chính snapshot.
4. Stream từng file media, tính bytes/SHA-256, ghi manifest, tạo ZIP `.partial` (SQLite dùng DEFLATE, media dùng STORE). Nếu thiếu ảnh hoặc có lỗi thì từ chối tạo backup.
5. Đóng ZIP, kiểm tra manifest/hash rồi rename thành file hoàn chỉnh. Tắt GC pause trong mọi nhánh, kể cả khi lỗi.
6. Mở picker và gọi `copyFileToUri` để stream ZIP ra đích.
7. Chỉ khi stream đích đóng thành công mới ghi `export_marker.json` của dataset hiện tại với revision R, exportedAt, filename. Không đọc revision live để thay R; không ghi trạng thái "đã upload cloud".
8. Hủy hoặc provider lỗi: không ghi marker. File đích dở dang có thể cần người dùng tự xóa; dữ liệu đang dùng không bị ảnh hưởng, cho phép thử lại.
9. Dọn file tạm và nhả operation mutex. Với file chia sẻ qua Share Sheet, giữ theo TTL; mở Share Sheet không có nghĩa Drive đã nhận file, không ghi marker khi không có tín hiệu ghi thành công.

```mermaid
flowchart TD
 A[Bắt đầu] --> B[Mutex + tạm dừng GC]
 B --> C[VACUUM INTO snapshot]
 C --> D[Chốt revision, đóng gói ảnh, kiểm tra ZIP]
 D --> E[Bật lại GC]
 E --> F[Chọn nơi lưu và ghi file]
 F --> G{Ghi thành công?}
 G -->|Có| H[Ghi marker theo revision snapshot]
 G -->|Không| I[Giữ marker cũ và báo lỗi]
```

### 9.5. Khôi phục toàn bộ dữ liệu

Khôi phục MVP là **Replace**, không phải Merge. Không tự động khôi phục lúc khởi động, không ghi đè âm thầm. Trình tự:

1. Người dùng nhấn `Khôi phục từ file` → `ACTION_OPEN_DOCUMENT`, chọn ZIP trong Drive hoặc local. Native bridge đọc qua ContentResolver; một provider cloud có thể cần thời gian tải xuống.
2. Stream vào staging trong sandbox; kiểm tra dung lượng còn trống và giới hạn. Không đọc toàn bộ ZIP vào RAM.
3. Xác nhận định dạng, version, manifest, danh sách file, hash, size. Kiểm tra đường dẫn và giới hạn giải nén trước và trong khi extract.
4. Giải nén vào **dataset mới**, tuyệt đối không ghi vào dataset đang hoạt động.
5. Mở DB staging, chạy `PRAGMA integrity_check` (hoặc quick_check ở bước sớm) và `foreign_key_check`; kiểm tra schema/version, constraints nghiệp vụ, file media và decode ảnh. Migration chỉ trên staging nếu backup cũ tương thích; backup mới hơn app phải yêu cầu nâng cấp app.
6. Hiển thị preview: ngày backup, version, số Outfit, Product, ảnh, dung lượng. Cảnh báo dữ liệu hiện tại sẽ bị thay thế; đề nghị xuất bản sao hiện tại trước.
7. Sau khi xác nhận, chặn thao tác ghi, tạo recovery journal chứa old/new dataset ID và giai đoạn công việc, đóng DB cũ và mọi worker liên quan, đảm bảo dataset mới đã được ghi hoàn chỉnh.
8. Cập nhật con trỏ `active_dataset.json` bằng file tạm và atomic rename trong cùng filesystem (kiểm tra hành vi thực tế; flush/fsync khi phù hợp). Mở DB mới, chạy kiểm tra nhanh, reload Riverpod state/router.
9. Nếu lỗi, trỏ lại dataset cũ và mở lại. Nếu app bị kill giữa chừng, startup đọc journal, kiểm tra dataset active và rollback hoặc hoàn tất có kiểm soát. Không giả định nhiều thao tác rename DB + media riêng lẻ là một transaction.
10. Khi thành công, giữ dataset cũ làm bản phục hồi tạm đến khi kiểm tra thành công; dọn theo chính sách rõ ràng sau đó. Thumbnail được tạo lại; không giữ lại absolute path/URI cũ.
11. Dataset đích luôn có ID local mới nên chưa có marker export; ghi `restore_info.json` vào thư mục dataset mới. Nếu rollback, marker cũ vẫn nằm trong thư mục dataset cũ, không cần khôi phục gì thêm (mục 7.6).

RestorePreview phải gắn với một operation token và file staging đã kiểm tra, không chỉ tên file hoặc URI có thể đổi nội dung. Giữ nguyên bytes đã xác minh đến khi người dùng xác nhận; không đọc lại một bản khác từ provider để áp dụng. Chỉ giải phóng staging khi hủy, hết hạn theo quy tắc rõ ràng hoặc hoàn tất.

```mermaid
flowchart TD
 A[Chọn ZIP từ Drive/local] --> B[Copy vào staging]
 B --> C{Manifest, hash, schema hợp lệ?}
 C -->|Không| Z[Báo lỗi, giữ nguyên dữ liệu]
 C -->|Có| D[Extract và validate dataset mới]
 D --> E{Người dùng xác nhận replace?}
 E -->|Không| Z
 E -->|Có| F[Đóng DB và ghi recovery journal]
 F --> G[Đổi active dataset pointer]
 G --> H{Mở và kiểm tra thành công?}
 H -->|Có| I[Reload UI, giữ bản cũ tạm]
 H -->|Không| J[Rollback dataset cũ]
```

### 9.6. Kiểm tra an toàn archive

- Chỉ chấp nhận manifest và payload paths được whitelist (`database/outfitvault.sqlite`, `media/<safe filename>`); từ chối `..`, absolute path, backslash traversal, symlink, hardlink, duplicate path, file lạ, path collision.
- Giới hạn đề xuất có thể điều chỉnh: ZIP tối đa 2 GiB, tổng giải nén tối đa 4 GiB, 20.000 entries, giới hạn từng media 30 MiB và kích thước pixel hợp lý; kiểm tra byte count thực tế, không chỉ header. Kiểm tra dung lượng staging + rollback + file nhập, báo thiếu chỗ trước khi thay dữ liệu.
- Kiểm tra SHA-256/size từng file và toàn bộ tham chiếu DB. Không thực thi SQL script, binary, URL hoặc nội dung trong backup. Backup không đáng tin phải bị từ chối nếu sai schema/format.
- Giữ SQLite extension loading tắt; không chạy trigger/view lạ từ database nhập. Xác minh schema bằng cách so `sqlite_master` (table/index/trigger, gồm cả trigger data_revision) với schema dump do drift_dev sinh cho đúng version đó; mỗi version đã phát hành giữ một file dump trong repo, dùng connection staging hạn chế và chỉ migration đã định nghĩa trong app. Tránh mở file DB tùy ý ngoài luồng backup.
- Không log nội dung ảnh, link, ghi chú. Xóa staging khi thất bại, trừ dữ liệu cần cho journal recovery.

### 9.7. Chính sách phiên bản và dung lượng

Tên file timestamp + UUID ngắn tránh ghi đè. Lưu tối thiểu vài bản gần nhất theo lựa chọn cá nhân, không tự xóa file Drive. Mỗi lần export là full snapshot vì đơn giản và dễ restore; nếu thư viện rất lớn, xem xét định dạng incremental sau khi có nhu cầu và test phục hồi. Không dùng Drive làm nơi lưu ảnh chính, không tải ảnh từ Drive mỗi khi mở Outfit.

Hiển thị nhắc nhẹ nếu có thay đổi theo data_revision và marker của dataset hiện tại; người dùng có thể bỏ qua. Không hiển thị số lượng thay đổi khi chưa định nghĩa cách đếm. Không có lịch upload ngầm. Bản local đã xuất không đảm bảo tồn tại sau uninstall nếu vẫn nằm trong app-private; hãy lưu vào Drive hoặc thư mục tài liệu ngoài sandbox do người dùng chọn.

## 10. Android platform integration và quyền riêng tư

- SAF: `ACTION_CREATE_DOCUMENT`, `ACTION_OPEN_DOCUMENT`, `CATEGORY_OPENABLE`; stream qua ContentResolver, xử lý cancel/null URI, provider không hỗ trợ ghi, offline, lỗi quyền, đầy dung lượng. Dùng URI grant tạm thời hoặc persistable permission nếu thực sự cần và provider cho phép; MVP không cần ghi nhớ URI.
- Photo Picker/ảnh chọn riêng lẻ; chỉ dùng camera khi người dùng chủ động, xin quyền nếu API được chọn yêu cầu. Không xin `MANAGE_EXTERNAL_STORAGE`.
- Share receiver xác thực MIME, URI và kích thước, xử lý input không tin cậy. Export URI qua FileProvider với quyền đọc giới hạn.
- Links chỉ cho phép http/https; hiển thị hostname để nhận biết đích, không tự chạy scheme `intent:`, `javascript:`, `file:` hoặc deep link tùy ý.
- Không thu thập analytics, không gửi ảnh đến AI, không tạo tài khoản, không lưu Google credentials. Manifest release không khai báo quyền `INTERNET` (template Flutter chỉ thêm quyền này ở manifest debug/profile; `url_launcher` không cần nó). Kiểm chứng trên APK release bằng `aapt dump permissions` hoặc công cụ tương đương.
- Tắt Android Auto Backup (`android:allowBackup="false"` và data extraction rules loại trừ toàn bộ). Lý do chính: Auto Backup có giới hạn dung lượng nên có thể chỉ khôi phục được DB và `active_dataset.json` mà thiếu media, tạo ra dataset hỏng trên máy mới. Kiểm thử hành vi theo OS/OEM. Export ZIP là cơ chế sao lưu duy nhất.
- Cài APK ngoài Play Store: người dùng phải cho phép "Cài ứng dụng không rõ nguồn gốc" cho ứng dụng dùng để mở APK, và Google Play Protect có thể hiện cảnh báo. README cho bạn bè cần giải thích điều này và cung cấp SHA-256 của file APK để đối chiếu.
- App lock bằng biometric/device credential là P2; không gọi khóa giao diện là mã hóa dữ liệu. Android sandbox bảo vệ trước truy cập app thông thường, không bảo đảm trước thiết bị đã bị xâm nhập.
- Dùng ảnh cho tham khảo riêng tư; không tự upload hay công khai album. Drive do người dùng tự quản lý quyền chia sẻ.

## 11. Yêu cầu phi chức năng

| Mã | Mục tiêu thiết kế (chưa benchmark) |
|---|---|
| NFR-01 | Mọi CRUD/search/view ảnh hoạt động offline |
| NFR-02 | Mở thư viện trong khoảng 2 giây với bộ dữ liệu thử nghiệm 500 Outfit / 2.000 ảnh trên thiết bị mục tiêu |
| NFR-03 | Cuộn ảnh mượt, thumbnail lazy load; không decode toàn bộ ảnh một lượt |
| NFR-04 | Backup/restore có progress, UI không treo; hủy được trước commit. Backup không chặn chỉnh sửa; restore chỉ chặn ghi trong giai đoạn đổi dataset |
| NFR-05 | Không mất dữ liệu đang có nếu import sai, thiếu ảnh, thiếu dung lượng, mất mạng, app bị kill |
| NFR-06 | Không có traffic nền do OutfitVault chủ động tạo |
| NFR-07 | Không yêu cầu quyền rộng không cần thiết |
| NFR-08 | Hỗ trợ màn hình Android nhỏ/lớn, portrait, text scaling và dark mode; minSdk chốt ở PR-01 sao cho phủ được điện thoại của bản thân và bạn bè dự kiến dùng |
| NFR-09 | File backup đọc được sau khi đổi điện thoại và nâng cấp schema trong phạm vi tương thích |
| NFR-10 | Giá và chi phí chính xác theo dữ liệu nhập; không mất dấu tiếng Việt |
| NFR-11 | Thông báo lỗi dành cho người không phải lập trình viên: nói rõ chuyện gì xảy ra, dữ liệu hiện tại có an toàn không và cần làm gì tiếp |

Benchmark bằng thiết bị thật, Flutter profile/release mode; ghi cấu hình, số lượng ảnh, dung lượng trống và kích thước backup. Các con số là mục tiêu thiết kế, chưa đo và không phải cam kết.

### 11.1. Tiêu chí trải nghiệm cần đo

| Mã | Kịch bản | Mục tiêu thử nghiệm ban đầu |
|---|---|---|
| UX-01 | Có sẵn ảnh mẫu, mở app và lưu Outfit | Khoảng 30 giây, không bắt nhập tên |
| UX-02 | Chia sẻ một link, chọn Outfit gần đây/Slot và lưu | Khoảng 15 giây khi đã biết nơi gắn; không tính thời gian tìm sản phẩm bên ngoài |
| UX-03 | Từ chi tiết Outfit mở link của món cần mua | Không quá 3 thao tác có chủ đích |
| UX-04 | Tìm lại bộ đồ đã lưu bằng tên/ảnh sau một tuần | Khoảng 15 giây với bộ thử 20 Outfit / 40 Product |
| UX-05 | Lưu món chưa có tên rồi chọn lại khi gắn vào bộ khác | Phân biệt được bằng ảnh/tên gợi ý, không buộc đặt tên trước |

Đây là giả thuyết để kiểm chứng, có thể điều chỉnh sau bản thử. Không tính thời gian tìm ảnh trong hàng nghìn ảnh Gallery hoặc chờ website bên ngoài vào tốc độ xử lý app. Ghi lại số thao tác và điểm phải dừng suy nghĩ; ưu tiên giảm bước nhập hơn thêm màn hình phân loại.

### 11.2. Một tuần sử dụng thực tế sau MVP

Chủ dự án tự dùng APK ký release trước, sau khi đã vượt kiểm tra backup/restore. Chưa phát cho bạn bè trong tuần này. Lưu các bộ đồ thật, bổ sung món đã có, mở lại link và tạo ít nhất một bản sao lưu ngoài app. Ghi ngắn các lần gặp khó: quên gắn món, khó tìm bộ, nhập quá lâu, ảnh quá nhỏ, không rõ trạng thái sao lưu. Cuối tuần chọn tính năng P1 dựa trên vấn đề xuất hiện thường xuyên; không mặc định triển khai toàn bộ danh sách mở rộng.

### 11.3. Phát cho bạn bè

- Điều kiện: đã qua một tuần dùng thật, không phát hiện lỗi có thể mất dữ liệu, đã thử cài đè cập nhật ít nhất một lần.
- Bắt đầu với 1–2 người có điện thoại khác hãng với máy của chủ dự án; ghi nhận Drive có trong trình chọn tệp không, Quick Add từ các app mua sắm họ dùng có gửi được link không.
- Gửi kèm README ngắn: cách cài, cảnh báo Play Protect, cách tạo bản sao lưu và nhắc rằng gỡ app là mất dữ liệu nếu chưa sao lưu ra ngoài.
- Phát hành bản mới có migration: ghi chú thay đổi nhắc tạo bản sao lưu trước khi cài đè.

## 12. Quy tắc lỗi và xử lý tình huống

| Tình huống | Hành vi mong muốn |
|---|---|
| Chọn ảnh rồi hủy | Không tạo Product/Outfit rác |
| Chỉ có link chia sẻ | Lưu Product chưa có ảnh (placeholder + tên theo hostname), thêm ảnh sau |
| Không có tên hoặc giá | Vẫn lưu; hiển thị mặc định phù hợp |
| Sản phẩm dùng ở nhiều Outfit | Sửa trạng thái phản ánh mọi nơi; báo số bộ liên quan khi sửa và cho tạo bản sao |
| Món chính bị xóa | Slot trống, không tự chọn món khác |
| Ẩn món đã sở hữu | Danh sách mặc định ẩn món; tiến độ Outfit vẫn tính owned |
| Hai biến thể dùng chung URL | Lưu hai Product với sở hữu riêng, không tự gộp |
| Sửa dữ liệu khi đang backup | Luôn cho sửa; snapshot không đổi; marker vẫn theo revision snapshot |
| Xóa Outfit khi đang backup | Cho xóa; GC tạm dừng nên ảnh snapshot cần vẫn còn đến khi ZIP xong |
| Link hỏng/không có app xử lý | Báo lỗi, cho copy/sửa link |
| File Drive chưa tải xong | Không báo cloud success, cho thử lại |
| Drive không có trong picker | Xuất local hoặc tải xuống từ Drive thủ công |
| Restore ZIP lỗi/version mới hơn | Từ chối, giữ nguyên dataset hiện tại |
| Restore bị hủy giữa chừng | Dọn staging; dataset cũ không đổi |
| App bị kill khi commit restore | Journal đưa về đúng một dataset (cũ hoặc mới); marker theo thư mục dataset nên tự đúng; không trộn dữ liệu |
| Mở lại app từ Recents sau khi share | Không mở lại form cũ, không tạo Product trùng |
| Bạn bè dùng bản app cũ mở backup tạo bởi bản mới | Từ chối, báo cần cập nhật OutfitVault lên phiên bản tối thiểu ghi trong backup |
| Không đủ dung lượng | Dừng trước commit, hướng dẫn giải phóng dung lượng |
| Người dùng xóa app | Khôi phục từ file Drive đã lưu bên ngoài app |

## 13. Roadmap triển khai theo PR

PR-01 đến PR-08 (gồm PR-07A và PR-07B) là MVP. Mỗi PR có mô tả, tiêu chí nghiệm thu, validation và migration nếu cần. Kiểm thử dữ liệu được thực hiện ngay khi thêm logic tương ứng; PR-08 xác nhận chất lượng phát hành. PR-09 trở đi là tùy chọn sau một tuần dùng thật.

### PR-01 — Foundation và định danh ứng dụng

- [ ] Tạo Flutter app với applicationId theo namespace riêng (ví dụ `io.github.<username>.outfitvault`); applicationId không đổi được sau khi đã phát hành mà vẫn giữ đường cập nhật. Git repository, lint/format.
- [ ] Chốt minSdk theo thiết bị của bản thân và bạn bè dự kiến dùng.
- [ ] Riverpod, routes và theme Light/Dark/System cơ bản.
- [ ] Ba tab Bộ đồ/Muốn mua/Đã có, Settings, empty states.
- [ ] Tạo keystore release, ghi rõ nơi lưu: một bản trong password manager (kèm mật khẩu) và một bản offline. Mất keystore thì mọi người dùng, kể cả bạn bè, phải gỡ app để cài bản mới.
- [ ] Chạy debug APK trên thiết bị Android mục tiêu.

**Nghiệm thu:** mở offline, chuyển tab/đổi theme, analyze và các test hiện có pass. Chưa tạo màn hình P1.

### PR-02 — Database, ảnh và thử export/restore sớm

- [ ] P0 Drift tables, FK/index, trigger data_revision, migration foundation, schema dump bằng drift_dev, dataset path service.
- [ ] Photo Picker, copy ảnh vào sandbox, thumbnail, staging và garbage collection an toàn.
- [ ] Xác minh `VACUUM INTO` chạy được với Drift/sqlite3 trên thiết bị thật, kể cả khi đang có thao tác ghi song song.
- [ ] Bản thử kỹ thuật tối thiểu: một Outfit và vài ảnh → snapshot → ZIP → khôi phục vào dataset thử/cài đặt thử sạch.
- [ ] Thử đọc/ghi một file nhỏ qua Android document picker trên điện thoại thật; ghi nhận Drive có xuất hiện không và kiểm tra fallback local.
- [ ] Test lifecycle ảnh và DB; ghi nhận thời gian/dung lượng của prototype.

**Nghiệm thu:** xóa ảnh nguồn không mất ảnh local; ZIP thử khôi phục đủ dữ liệu và ảnh. Đây là proof of concept trên dữ liệu thử, chưa cho dùng làm kho dữ liệu chính.

### PR-03 — Outfit, Product và Slot cốt lõi

- [ ] Outfit với một ảnh mẫu, tên gợi ý, favorite, grid, xem ảnh và sửa/xóa.
- [ ] Product với một ảnh và/hoặc một link; trường còn lại tùy chọn.
- [ ] Slot có một món chính; chọn Product đã có và dùng chung nhiều Outfit.
- [ ] Mở/copy link, validate scheme; hiển thị số Outfit liên quan; tên gợi ý theo hostname.
- [ ] Slot mặc định bắt buộc, menu đổi bắt buộc/không bắt buộc.
- [ ] Lưu ảnh theo quy tắc loại nguồn (mục 8). Đo UX-01 để quyết định cắt ảnh cơ bản có vào MVP không.
- [ ] Tạo bản sao Product để lưu biến thể, không đổi món trong các Outfit khác.

**Nghiệm thu:** lưu một bộ hoàn chỉnh offline; một Product dùng chung nhiều Outfit; xóa Outfit không xóa Product/media đang dùng.

### PR-04 — Sở hữu, chi phí và tìm kiếm cơ bản

- [ ] purchase_status độc lập is_archived; Wishlist/Wardrobe là query trên Product.
- [ ] Tính chi phí theo reference_price_vnd, phân biệt null/0, khử trùng Product ID.
- [ ] Tiến độ/Ready to Wear đúng cả khi không có Slot bắt buộc hoặc có món đã ẩn.
- [ ] Tìm kiếm tiếng Việt qua search_key (gồm map đ → d), danh mục, trạng thái, sửa tên nhanh.

**Nghiệm thu:** đổi sở hữu một lần cập nhật mọi Outfit; ẩn món không mất sở hữu; tổng tiền theo cùng một nguồn giá.

### PR-05 — Quick Add bằng link

- [ ] ACTION_SEND text/plain khi app cold/warm; tách link và cho xem lại.
- [ ] Gợi ý Outfit gần đây, chọn Slot hoặc lưu riêng, ảnh/tên/giá không bắt buộc.
- [ ] Chống lưu trùng theo cơ chế mục 4.6: draftId, tiêu thụ Intent, bỏ qua `FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY`, khóa nút khi đang lưu. Chia sẻ lại cùng URL ở lần mới vẫn có thể tạo biến thể.
- [ ] Luồng copy/dán link thủ công hoạt động khi app nguồn không share được.

**Nghiệm thu:** link chia sẻ mở form đúng, lưu một lần, hoạt động khi chưa có ảnh. Đo UX-01/02/03 bằng dữ liệu thử.

### PR-06 — Backup hoàn chỉnh và xuất file Android

- [ ] Snapshot bằng `VACUUM INTO`; chốt revision từ snapshot.
- [ ] Manifest, hash streaming, media đầy đủ, ZIP .partial (SQLite DEFLATE, media STORE), validation và giới hạn.
- [ ] Operation mutex và GC pause; GC luôn được bật lại kể cả khi lỗi. Người dùng sửa dữ liệu được trong suốt quá trình backup.
- [ ] SAF create document qua content URI, export local, chia sẻ file và fallback Drive thủ công.
- [ ] `export_marker.json` trong thư mục dataset chỉ ghi sau stream thành công, theo revision snapshot; phân biệt xuất file với upload cloud.
- [ ] Kiểm tra hủy, provider lỗi, thiếu dung lượng, sửa/xóa dữ liệu trong lúc backup.

**Nghiệm thu:** ZIP chứa đủ DB/ảnh, không có temp/cache/absolute path; ghi đích lỗi không đánh dấu thành công; chọn Drive nếu có hoặc tải lên thủ công được.

### PR-07A — Restore cơ bản và migration

- [ ] Inspect format/schema/hash và archive safety; so schema với file dump drift_dev theo version.
- [ ] Preview gắn với bytes staging đã xác minh; hủy preview không đổi dữ liệu.
- [ ] Restore vào dataset ID mới, migration trên staging, đổi pointer, ghi `restore_info.json`.
- [ ] Từ chối backup tạo bởi bản app mới hơn với thông báo cần cập nhật.
- [ ] Roundtrip trên cài đặt thử sạch và kiểm tra backup schema cũ trong phạm vi hỗ trợ.

**Nghiệm thu:** dữ liệu/ảnh/link/sở hữu khớp snapshot; backup lỗi hoặc version mới hơn bị từ chối mà không đổi dữ liệu đang dùng.

### PR-07B — Recovery và fault injection

- [ ] Recovery journal (old/new dataset ID, giai đoạn); startup đọc journal để hoàn tất hoặc rollback.
- [ ] Rollback trỏ lại dataset cũ; xác nhận marker cũ vẫn đúng mà không cần xử lý thêm.
- [ ] Fault injection trước/sau đổi pointer, DB staging không mở được, hết chỗ, hủy, mất mạng khi đọc URI Drive.
- [ ] Kịch bản kill app chạy thủ công: thêm debug flag dừng app tại từng giai đoạn, kill bằng `adb shell am kill` hoặc force stop, mở lại và kiểm tra. Không kỳ vọng CI tự động phủ phần này.
- [ ] Dọn dataset cũ theo chính sách sau khi restore thành công và đã kiểm tra.

**Nghiệm thu:** mọi lỗi không thay dữ liệu đang dùng; kill app ở bất kỳ giai đoạn nào đều kết thúc ở đúng một dataset nguyên vẹn.

### PR-08 — Kiểm chứng và phát hành MVP

- [ ] Kiểm tra end-to-end từ lưu ảnh/link đến backup và restore.
- [ ] Xác nhận APK release không có quyền INTERNET và Auto Backup đã tắt.
- [ ] Đo hiệu năng và UX trên thiết bị thật; kiểm tra dark mode, text scale.
- [ ] Dọn temp/orphan an toàn, thông báo lỗi và trạng thái sao lưu rõ.
- [ ] Build APK ký release, README và hướng dẫn chuyển máy; README cho bạn bè (cài đặt, Play Protect, sao lưu); công bố SHA-256 của APK.
- [ ] Settings hiển thị phiên bản app và schema; rà lại toàn bộ thông báo lỗi theo NFR-11.
- [ ] Cài đè bản release bằng cùng applicationId/signature; migration giữ dữ liệu.
- [ ] Thử đọc/khôi phục bản sao lưu ngoài sandbox và xác minh fallback Drive.
- [ ] Chạy các kiểm thử P0 trong mục 14 và hoàn thành mục 16.

**Nghiệm thu:** APK MVP dùng được và cập nhật được, có bản sao lưu ngoài app đã thử khôi phục. Đây là mốc bắt đầu sử dụng dữ liệu thật hằng ngày.

### Sau PR-08 — Một tuần dùng thật

Ghi lại trở ngại theo mục 11.2. Ưu tiên sửa lỗi và giảm thao tác lưu/tìm lại trước khi chọn P1. Sao lưu trước các bản cập nhật có migration.

### Sau tuần dùng thật — Phát cho bạn bè

Thực hiện theo mục 11.3: bắt đầu với 1–2 người, thiết bị khác hãng, thu thập trở ngại trước khi phát thêm. Góp ý của bạn bè được gộp vào danh sách chọn P1.

### PR-09 — Tổ chức và nhập liệu mở rộng (P1, theo nhu cầu)

- [ ] Collections/Tags, nhiều ảnh và ảnh bìa.
- [ ] Nhận một ảnh qua image/*; nhiều ảnh/multiple share chỉ khi thực sự cần.
- [ ] Migration và kiểm tra backup/restore cho schema mới.

### PR-10 — Lựa chọn mua sắm mở rộng (P1, theo nhu cầu)

- [ ] Alternatives, nhiều link mỗi Product, đổi primary.
- [ ] Cảnh báo trùng có xét biến thể; không gộp theo URL tự động.
- [ ] Ưu tiên/lịch sử giá nhập tay nếu có nhu cầu; giữ quy tắc nguồn giá rõ ràng.

### PR-11 — Hotspots và Mix & Match (P1, theo nhu cầu)

- [ ] Hotspot chuẩn hóa tọa độ, kiểm tra resize/rotate.
- [ ] Tạo Outfit từ Product đã có, không trùng dữ liệu.
- [ ] Điều chỉnh quy tắc ảnh bìa cho Outfit không có ảnh mẫu; collage chỉ khi cần.

### 13.1. Ước lượng thời gian

Mốc 4–8 tuần trong bản đề xuất cũ chỉ là tham khảo, chưa có số giờ/tuần hoặc kết quả prototype để xác nhận. Sau PR-02, ghi thời gian có thể dành mỗi tuần, mức quen Flutter/Android và tốc độ thực tế để ước lượng lại PR-03 đến PR-08. PR-06, PR-07A và PR-07B dự kiến là nhóm tốn công nhất; nếu một PR vượt quá phạm vi review hợp lý thì tách tiếp thay vì gộp. Mỗi PR là phạm vi review, không mặc định tương đương một ngày hoặc một tuần.

## 14. Kế hoạch kiểm thử

| ID | Kịch bản | Kết quả mong đợi |
|---|---|---|
| T01 | Tạo Outfit chỉ có ảnh | Lưu thành công, tên mặc định |
| T02 | Product có ảnh nhưng không giá/link | Lưu được |
| T03 | Product chỉ có link hợp lệ | Lưu draft và bổ sung ảnh sau |
| T04 | Link sai scheme | Từ chối mở |
| T05 | Product dùng ở 3 Outfit | Không tạo 3 bản Product |
| T06 | Đánh dấu owned | Mọi Outfit cập nhật |
| T07 | Xóa một Outfit | Product dùng chung còn nguyên |
| T08 | Xóa Product đang dùng | Có xác nhận, Slot trống |
| T09 | Giá null và giá 0 | Hiển thị khác nhau |
| T10 (P1) | Nhiều option một Slot | Chỉ primary tính chi phí |
| T11 | Product lặp ở hai Slot | Tổng tiền khử trùng theo ID |
| T12 | Outfit rỗng | Không báo Ready to Wear |
| T13 (P1) | Xóa collection | Outfit vẫn tồn tại |
| T14 | Tìm từ tiếng Việt có/không dấu, gồm "đ" (gõ "dam" tìm ra "Đầm") | Kết quả theo quy tắc mục 7.5 |
| T15 | Ảnh nguồn bị xóa | Ảnh local vẫn xem được |
| T16 | Share link text/plain cold start và warm start | Form nhận đúng, chỉ lưu sau xác nhận, không trùng cùng sự kiện |
| T16b | Share link, lưu, rồi mở lại app từ Recents | Không mở lại form cũ, không tạo Product thứ hai |
| T17 (P1) | Hotspot khi resize/rotate | Vẫn đúng vị trí trên ảnh |
| T18 | CRUD/search/view ảnh khi offline | Hoạt động bình thường; trang mua bên ngoài cần kết nối riêng |
| T19 | Backup DB có WAL | Snapshot có đủ bản ghi đã commit |
| T20 | Backup ảnh 500+ file | Không giữ cả archive trong RAM |
| T21 | Export qua Drive picker nếu có | File xuất thành công, UI không giả nhận upload |
| T22 | Drive không xuất hiện | Fallback export local hoạt động |
| T23 | Khôi phục bản backup sau cài mới | Dữ liệu/ảnh/link/trạng thái giống snapshot |
| T24 | ZIP sai checksum hoặc thiếu ảnh | Từ chối, dữ liệu hiện tại nguyên vẹn |
| T25 | ZIP có path traversal/symlink/duplicate | Từ chối an toàn |
| T26 | ZIP vượt giới hạn hoặc thiếu bộ nhớ | Dừng trước commit |
| T27 | Backup schema mới hơn | Yêu cầu nâng cấp, không overwrite |
| T28 | Backup schema cũ được hỗ trợ | Migration trên staging thành công |
| T29 | Hủy preview restore | Không thay đổi dữ liệu |
| T30 | Kill app trước/sau đổi pointer (thủ công qua debug flag + adb) | Recovery journal đưa về đúng một dataset, không trộn dữ liệu |
| T31 | DB staging không mở được | Rollback dataset cũ |
| T32 | Mất mạng khi đọc URI Drive | Báo lỗi, giữ dataset cũ |
| T33 | Cancel export và provider write lỗi | Không đánh dấu đã xuất thành công |
| T34 | Update APK cùng signature | Database migration giữ dữ liệu |
| T35 | Dark mode và text scale lớn | Không cắt nút/thông tin thiết yếu |
| T36 | Restore backup chứa DB schema lạ | Từ chối, không chạy schema ngoài danh sách |
| T37 | Ẩn Product owned đang dùng trong Outfit | Wardrobe mặc định ẩn; tiến độ và Ready to Wear không giảm |
| T38 | Hai màu/size cùng URL | Hai Product độc lập, trạng thái sở hữu không ảnh hưởng nhau |
| T39 (P1) | Giá tham khảo 250k, link chính 270k | Tổng dự kiến là 250k cho đến khi cập nhật Product |
| T40 | Sửa Product dùng chung và tạo bản sao | Sửa tác động mọi nơi; bản sao có ID/sở hữu riêng, không tự đổi Outfit khác |
| T41 | Snapshot revision 100, sửa thành 101 khi provider đang ghi | Marker ghi 100; vẫn báo có thay đổi chưa sao lưu |
| T42 | Restore dataset mới rồi mở Settings | Dataset mới không có marker; hiển thị thông tin khôi phục và "chưa tạo bản sao lưu mới"; rollback thì marker dataset cũ vẫn đúng |
| T43 | Có Slot nhưng tất cả không bắt buộc | Không chia 0, không báo Ready to Wear |
| T44 | Revision qua trigger cho mọi đường ghi (CRUD, share, nhân bản, đổi thứ tự) và thumbnail | Mọi đường ghi nghiệp vụ đều làm revision tăng; tạo thumbnail không đổi revision |
| T45 | Chia sẻ lại cùng URL ở sự kiện mới | Có thể tạo biến thể; giao lại cùng sự kiện không tạo trùng |
| T46 | Đo luồng lưu/tìm lại bằng dữ liệu thử | Ghi kết quả UX-01..05, điều chỉnh điểm gây chậm |
| T47 | Giá tham khảo khác giá đã mua | Tổng dự kiến dùng reference_price_vnd; purchase_price_vnd hiển thị riêng |
| T48 | Xóa Outfit ngay sau khi snapshot bắt đầu | ZIP vẫn đủ ảnh; ảnh bị GC sau khi backup kết thúc |
| T49 | Sửa Product trong lúc đang tạo ZIP | Thao tác sửa không bị chặn; backup chứa dữ liệu tại thời điểm snapshot |
| T50 | Slot mới tạo | Mặc định bắt buộc; đổi sang không bắt buộc thì tiến độ tính lại đúng |
| T51 | Ảnh chụp màn hình PNG có chữ nhỏ | Không bị ép sang JPEG; chữ vẫn đọc được |
| T52 | Product chỉ có link, không Slot | Tên gợi ý theo hostname; phân biệt được trong trình chọn Product |
| T53 | Cài và chạy trên điện thoại khác hãng (của bạn bè) | Photo Picker, Quick Add, export/restore hoạt động; ghi nhận Drive có trong picker không |
| T54 | APK release | Không có quyền INTERNET; Auto Backup tắt |

Các ca không ghi P1 thuộc MVP; chỉ chạy ca P1 khi triển khai tính năng tương ứng. Các mục tiêu UX là phép đo thủ công, không cần tạo bài test tự động chỉ để khớp con số thời gian.

Unit tests: domain calculations, purchase_status/is_archived, revision/marker rules, URL validation, chuẩn hóa search_key, tên gợi ý theo hostname, filter, backup manifest, archive path validation. Integration tests: Drift transactions/migrations (dùng schema dump drift_dev), trigger data_revision, image lifecycle, export/restore roundtrip. Widget tests: empty state, form, progress, preview. Device tests: SAF/Drive, photo picker, shares, app restart/kill, update APK. Test provider mock không thay thế thử nghiệm trên thiết bị thật.

## 15. Khởi tạo, build và phát hành cá nhân

Các lệnh định hướng, chạy sau khi cài Flutter/Android SDK tương thích:

```bash
flutter doctor
flutter create --org io.github.<username> outfitvault   # thay bằng namespace của bạn, không đổi sau khi phát hành
cd outfitvault
flutter pub get
flutter analyze
flutter test
flutter run
```

Sau khi thêm Drift và build_runner theo phiên bản đã chọn:

```bash
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter build apk --release
```

Cấu hình signing release theo tài liệu Flutter Android; tạo keystore riêng, lưu bản sao an toàn, không commit mật khẩu, key.properties hay keystore. Giữ applicationId và signing key qua các lần cập nhật. Nơi lưu keystore ghi trong checklist PR-01; mất keystore thì cả bạn bè đang dùng app cũng không cài đè được bản mới. Thử cài đè bản release trên thiết bị sau khi backup; nếu signature khác, Android có thể không cho cập nhật. Không gỡ app để sửa lỗi signature trước khi có bản sao lưu ngoài sandbox đã xác minh.

CI tùy chọn: GitHub Actions chạy format check, analyze, unit/widget tests, build debug hoặc release test. Không để ảnh cá nhân, DB hoặc backup thật trong Git. Nếu dùng repo công khai, chỉ dùng ảnh/demo có quyền sử dụng; không chứa link cá nhân hoặc dữ liệu thật. Không cần đưa lên Play Store để sử dụng cá nhân hoặc chia cho nhóm nhỏ bạn bè. Phân phối APK qua GitHub Releases (repo riêng tư, mời bạn bè) hoặc link Drive, kèm SHA-256 và ghi chú thay đổi. Nếu sau này muốn cập nhật tự động qua Play Store, cần tự kiểm tra lại điều kiện tài khoản nhà phát triển và kênh thử nghiệm tại thời điểm đó.

## 16. Tiêu chí nghiệm thu MVP

- [ ] Tạo/sửa/xóa Outfit với một ảnh mẫu, tên tùy chọn, yêu thích.
- [ ] Tạo Product từ một ảnh và/hoặc một link; tên, giá và thông tin khác không bắt buộc.
- [ ] Slot có một món chính; mở link và tái sử dụng Product giữa nhiều Outfit.
- [ ] Hai biến thể có sở hữu riêng dù cùng URL; tạo bản sao không sửa Outfit khác.
- [ ] Wishlist/Wardrobe cập nhật nhất quán; ẩn không làm mất tình trạng sở hữu.
- [ ] Chi phí dùng giá tham khảo, phân biệt null/0, không cộng trùng Product.
- [ ] Tiến độ/Ready to Wear không sai khi không có Slot bắt buộc.
- [ ] Tìm kiếm/lọc cơ bản; tiếng Việt, Light/Dark/System.
- [ ] Quick Add text/plain hoạt động cold/warm, không lưu trùng cùng sự kiện.
- [ ] Core hoạt động offline; ảnh không phụ thuộc Gallery hoặc link bên ngoài.
- [ ] Xuất ZIP đầy đủ DB/ảnh, có progress và fallback Drive thủ công.
- [ ] Khôi phục trên bản cài thử sạch từ file ngoài app thành công.
- [ ] Khôi phục lỗi/hủy/thiếu chỗ/mất kết nối không phá dataset hiện tại.
- [ ] Có kiểm thử migration và recovery khi app bị kill.
- [ ] Revision snapshot/marker đúng khi dữ liệu tiếp tục thay đổi; dataset tạo từ restore không mang marker cũ; mọi đường ghi đều làm đổi revision.
- [ ] Backup không chặn chỉnh sửa; xóa dữ liệu trong lúc backup không làm thiếu ảnh trong ZIP.
- [ ] Quick Add không tạo trùng khi mở lại app từ Recents.
- [ ] Tìm kiếm không dấu đúng với chữ "đ".
- [ ] APK release không có quyền INTERNET, Auto Backup đã tắt; Settings hiển thị phiên bản app/schema; README cho bạn bè.
- [ ] APK ký release, cài đè cập nhật được và giữ dữ liệu; README/hướng dẫn backup.
- [ ] Đã ghi kết quả kiểm tra chức năng P0 và các phép đo UX trên thiết bị thật.

Collections, Tags, nhiều ảnh/link, Alternatives, Hotspots, Mix & Match và collage không là điều kiện phát hành MVP.

## 17. Rủi ro và hướng xử lý

| Rủi ro | Giải pháp |
|---|---|
| Quên backup | Hiển thị marker/revision của dataset hiện tại, nhắc nhẹ trong Settings |
| Bạn bè mất dữ liệu vì gỡ app khi chưa sao lưu | README và màn hình đầu tiên nhắc rằng dữ liệu chỉ nằm trên máy; trạng thái "chưa sao lưu" hiển thị rõ |
| Bạn bè dùng nhiều phiên bản app khác nhau | Settings hiển thị phiên bản; backup ghi phiên bản tối thiểu; bản cũ từ chối backup mới hơn với thông báo cập nhật |
| Mất keystore | Lưu hai bản (password manager + offline) ngay từ PR-01 |
| Gánh nặng hỗ trợ bạn bè | Phát dần 1–2 người; thông báo lỗi tự giải thích; không hứa hỗ trợ tính năng ngoài MVP |
| Upload Drive chưa hoàn tất | Phân biệt xuất file và upload cloud; kiểm tra trong Drive |
| Thư viện ảnh lớn | Thumbnail, nén có kiểm soát, streaming ZIP, giới hạn dung lượng |
| File backup hỏng | Manifest/hash, giữ nhiều bản, test restore định kỳ |
| Dữ liệu không nhất quán | Snapshot SQLite + media lock, transaction, revision và dataset journal |
| Link sản phẩm đổi/hết hàng | Sửa link, lưu link thay thế, giữ ảnh mẫu local |
| Tính năng quá nhiều | PR-08 phát hành MVP; P1 chỉ chọn sau một tuần dùng thật |
| Sửa món dùng chung ngoài ý muốn | Hiển thị số Outfit liên quan, có tạo bản sao biến thể |
| Backup chậm với thư viện lớn | Không chặn chỉnh sửa nhờ GC pause; media dùng STORE; đo thời gian đóng gói trên thiết bị thật |
| Quên tăng revision ở một đường ghi | Revision tăng bằng trigger, có test T44 |
| Chính sách Drive API | Chỉ triển khai file export/import do người dùng chủ động; đánh giá lại nếu mở rộng |

## 18. Mở rộng sau MVP

- P1: Collections/Tags, nhiều ảnh, nhận ảnh chia sẻ, nhiều link, Alternatives, Duplicate Detection, Hotspots, Mix & Match, ưu tiên và lịch sử giá nhập tay.
- Chỉ chọn hạng mục giải quyết trở ngại quan sát được trong tuần dùng thật. Ví dụ khó lưu từ ảnh chia sẻ thì ưu tiên image/*; khó tìm bộ thì ưu tiên Collections/Tags.
- P2: collage, bảng màu xử lý local, app lock tùy chọn, lịch mặc đồ, xuất ảnh bảng phối đồ và localization.
- Mọi tính năng thêm bảng/cột phải có migration, backup roundtrip và chính sách tương thích. App cũ từ chối backup schema mới hơn.
- Nếu sau này cần nhiều bản mua cùng biến thể, bổ sung quantity/purchase records theo yêu cầu riêng; chưa đưa vào MVP.
- Không tự động hóa mua hàng hoặc bổ sung mạng xã hội. Đồng bộ đa thiết bị là phạm vi mở rộng riêng cần conflict resolution và quản lý thiết bị; backup tiếp tục là snapshot do người dùng chủ động.

## 19. Portfolio và README

Tên đề xuất: **OutfitVault — Personal Outfit Wishlist & Wardrobe**.

Mô tả (chỉ dùng trong CV sau khi các chức năng thực sự được triển khai; chỉ ghi có người dùng thật nếu đã thực sự phát cho bạn bè):

> Developed a local-first Flutter application that connects outfit inspiration images with reusable clothing items, product links, shopping status and a personal wardrobe. Designed a relational SQLite data model, local media storage, and portable backup/restore with integrity checks and failure recovery using Android's document picker.

Các kỹ năng có thể minh chứng: Flutter/Dart, Riverpod, Drift/SQLite, quan hệ dùng chung, Android platform channels/content URI, quản lý ảnh, transactional persistence, snapshot/revision, migration, recovery, kiểm thử và signing.

README nên có ảnh demo, ERD MVP, kiến trúc, luồng thêm nhanh và backup, hướng dẫn build, thiết bị kiểm thử và kết quả thực tế. Video demo ưu tiên bốn hành vi: một món dùng trong nhiều bộ, ảnh vẫn còn sau khi xóa nguồn, khôi phục đầy đủ trên cài đặt thử sạch, cập nhật APK giữ dữ liệu. Chỉ ghi chức năng/benchmark đã thực sự triển khai và đo.

## 20. Tài liệu kỹ thuật tham khảo

Nguồn dùng để xác định hướng kiến trúc, kiểm tra lại khi triển khai:

- Android — Storage Access Framework: https://developer.android.com/training/data-storage/shared/documents-files
- Android — DocumentsProvider: https://developer.android.com/reference/android/provider/DocumentsProvider
- Android — Photo Picker: https://developer.android.com/training/data-storage/shared/photopicker
- Android — Nhận dữ liệu từ ứng dụng khác: https://developer.android.com/training/sharing/receive
- Google Drive API Terms of Service: https://developers.google.com/workspace/drive/api/terms
- Google Workspace API User Data and Developer Policy: https://developers.google.com/workspace/workspace-api-user-data-developer-policy
- Google Drive API application data folder: https://developers.google.com/workspace/drive/api/guides/appdata
- Google Drive API scopes: https://developers.google.com/workspace/drive/api/guides/api-specific-auth
- Flutter Android release: https://docs.flutter.dev/deployment/android
- SQLite Online Backup API: https://www.sqlite.org/backup.html
- SQLite VACUUM INTO: https://www.sqlite.org/lang_vacuum.html
- Drift: https://drift.simonbinder.eu/
- Drift — Importing and exporting databases: https://drift.simonbinder.eu/examples/existing_databases/

Các tài liệu Drive, SAF và hướng xuất database Drift liên quan đến quyết định lưu file được đối chiếu ngày 06/12/2026. Khi bắt đầu code cần kiểm tra lại phiên bản package, SQLite driver và hành vi Android trên thiết bị thật. Tài liệu không khẳng định các tính năng đã được triển khai hoặc benchmark.

---

**Nguyên tắc cuối cùng:** OutfitVault phải nhanh, riêng tư, dễ dùng và dễ chuyển dữ liệu. Mỗi lần mở app, người dùng nhìn thấy ngay bộ đồ yêu thích, biết món nào đã có, món nào muốn mua và mở được link mua hàng. Mọi dữ liệu chính nằm trên thiết bị; Drive chỉ là nơi người dùng giữ file sao lưu có thể khôi phục độc lập.
