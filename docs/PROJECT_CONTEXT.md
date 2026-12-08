# PROJECT CONTEXT — Bối cảnh Dự án

> ⚠️ File nằm trong danh sách file tên cố định (WORKING_RULES 1.3) — **luôn ghi đè/cập nhật trực tiếp**, không đính kèm ngày tháng.

**Cập nhật lần cuối:** 2026-12-08 12:00

---

## 1. Tổng quan Dự án
- **Tên dự án:** OutfitVault — Personal Outfit Wishlist & Wardrobe
- **Thư mục:** `D:\04.Project_me\outfitvault`
- **Mục tiêu chính:** Lưu ảnh cảm hứng, ghi nhớ cách phối đồ và quản lý món muốn mua. **Outfit (bộ phối đồ)** là trung tâm: mỗi bộ có một ảnh mẫu, các Slot (áo ngoài, quần, giày...) và mỗi Slot gắn một món (Product) có ảnh và link mua. Một món dùng được trong nhiều Outfit; khi đánh dấu đã có, mọi Outfit chứa món đó đều cập nhật. Đặc tả đầy đủ: [spec](./spec/outfitvault_spec_20261206.md).
- **Mục tiêu sản phẩm:**
  - Nhớ cách phối, không chỉ lưu sản phẩm rời rạc.
  - Từ ảnh mẫu mở nhanh từng món và link mua.
  - Ít thao tác: tên, giá, màu, size, ghi chú đều không bắt buộc.
  - Biết món nào đã có, tránh mua trùng, biết bộ nào đã sẵn sàng để mặc (Ready to Wear).
  - Chạy offline, không cần tài khoản.
  - Đổi điện thoại vẫn khôi phục được từ file sao lưu trên Drive.
- **Đối tượng người dùng:** Chủ dự án. Sau một tuần dùng thật, chia APK cho nhóm nhỏ bạn bè (dưới 10 người, không phải lập trình viên). Mỗi máy là một bộ dữ liệu riêng, không chia sẻ hay đồng bộ giữa người dùng.
- **Phân phối:** APK Android ký release, phát thủ công (GitHub Releases riêng tư hoặc link Drive) kèm SHA-256 và ghi chú thay đổi. Không cần Play Store.
- **Trạng thái hiện tại:** Trên `main` (2026-12-08): đủ các phiên 0, A–E, **4 vòng kiểm thử UX** (vòng 1: 18, vòng 2: 22, vòng 3: 18, vòng 4: 13 vấn đề; đã sửa hết trừ mục ghi dưới; báo cáo và kết quả sửa xem [INDEX](./INDEX.md)) và **một đợt thử trên điện thoại thật** (Xiaomi 14T, Android 16): 10 lỗi PH-01..10 đã sửa ([kết quả](./review/outfitvault_phone_fix_20261208.md)), trong đó chia sẻ giờ chỉ một activity (`singleTask`) và quay về app nguồn, "Dùng ảnh này" còn ~0,5 s. **Schema 2** (2026-12-08, UX3-11): thêm danh mục **Váy/Đầm** (`cat-dress`) và **Mũ** (`cat-hat`), 9 danh mục; nâng cấp 1→2 không đổi `data_revision`; khôi phục được file sao lưu schema 1 ([báo cáo](./review/outfitvault_categories_v2_20261208.md)). 388 test pass. **Quyết định đã duyệt (lệch spec, spec chỉ đọc):** (1) màn **Chỉnh ảnh** khi nhập ảnh (người dùng quyết 2026-12-07); (2) spec 4.2 có 7 danh mục, app có 9 (UX3-11); (3) spec 7.6: dataset vừa khôi phục chưa có marker vẫn hiện trạng thái "khôi phục từ bản sao lưu …, chưa có thay đổi mới" dựa vào `restore_info.json` (PH-07), không ghi marker giả. **Để sau, không chặn chia bạn bè:** PH-08 Photo Picker của Google vẫn bắt bấm "Xong" (cần bộ chọn riêng); form Thêm nhanh chồng nhau nếu chia sẻ, bấm Home rồi chia sẻ tiếp; chi tiết món tràn 4 px ở cỡ chữ 1.6 trên màn 360 dp (`product_detail_screen.dart` hàng "Đang dùng trong N bộ đồ"); đo UX-01..05. **Tiếp theo:** người dùng tự thử trên điện thoại (chụm hai ngón, gõ tiếng Việt có dấu, sao lưu/khôi phục qua Drive thật); build APK release cuối kèm SHA-256 và [hướng dẫn cài cho bạn bè](./misc/ban_be_huong_dan_cai_dat.md); tuần dùng thật.

### 1.1. Thuật ngữ
| Thuật ngữ | Nghĩa |
|---|---|
| Outfit | Một bộ phối đồ được lưu |
| Ảnh mẫu | Ảnh tổng thể truyền cảm hứng; ảnh có `position = 0` là ảnh bìa |
| Product | Một món/biến thể cụ thể trong thư viện dùng chung (khác màu/size = Product khác) |
| Slot | Vị trí cần có trong Outfit; mặc định bắt buộc, 0 hoặc 1 Product chính (MVP) |
| Wishlist / Wardrobe | Query trên Product: `purchase_status` = wishlist/ordered hoặc owned |
| Backup | File ZIP chụp dữ liệu tại một thời điểm, không phải đồng bộ hai chiều |
| Dataset | Thư mục dữ liệu đang hoạt động (DB + media); restore luôn tạo dataset mới |
| data_revision | Số tăng ở mọi lần ghi nghiệp vụ (bằng trigger), dùng để biết có thay đổi chưa sao lưu |

## 2. Tech Stack
| Tầng | Công nghệ | Phiên bản | Ghi chú |
|---|---|---|---|
| App | Flutter stable + Dart, Material 3 tùy biến, chỉ Android (iOS ngoài MVP) | Flutter 3.41.6, Dart 3.11.4 | [ADR 0001](./adr/0001-stack.md) |
| State / điều hướng | flutter_riverpod, go_router | flutter_riverpod 2.6.1 (3.x vướng `meta` của Flutter) | |
| Database | drift + sqlite3 (cần `VACUUM INTO`), build_runner, drift_dev (schema dump, test migration) | drift 2.34.0 (ghim cứng), drift_dev 2.34.0, sqlite3 3.1.5 (SQLite 3.51); `VACUUM INTO` đã chạy trên emulator | |
| Lưu trữ / ảnh | path_provider, path, image_picker (Photo Picker), image (nén, EXIF) | xem `pubspec.lock` | image_cropper chỉ khi cắt ảnh vào MVP |
| Khác | url_launcher, uuid, crypto (SHA-256), archive (ZIP streaming), shared_preferences (chỉ theme/UI) | xem `pubspec.lock` | |
| Native | Kotlin MethodChannel: `DocumentBridge` (SAF, 2 hàm copy streaming), `ShareIntentBridge` | — | |
| Test | flutter_test, integration_test, test thủ công trên máy thật | — | |
| Backend / DevOps | Không backend, không Firebase. GitHub Actions CI (format, analyze, test, build) | — | |

**Môi trường máy dev:** Flutter tại `C:\src\flutter`, Android SDK 36.1, JDK 21 (target JVM 17), AGP 8.11.1, Gradle 8.14, Kotlin 2.2.20; emulator `giank_shot`; targetSdk 36; có điện thoại Android thật (chưa cắm thử). Cách cài/chạy: [outfitvault_setup.md](./outfitvault_setup.md).

## 3. Kiến trúc Tổng quan
- **Mô hình kiến trúc:** Local-first, feature-first, phân lớp tinh gọn: Widgets → Riverpod controllers → use case/repository → Drift/SQLite + kho ảnh local. Chỉ tạo lớp `domain/ data/ presentation/` trong feature khi thật sự cần. Wishlist/Wardrobe là query, không có bảng riêng.
- **Nguồn sự thật:** DB local là nguồn duy nhất. Drive chỉ chứa file ZIP tĩnh do người dùng xuất. Không polling, không đồng bộ, không gọi mạng cho CRUD.
- **Sơ đồ luồng chính:**
```mermaid
flowchart TD
 UI[Flutter Screens / Widgets] --> VM[Riverpod Controllers]
 VM --> UC[Use Cases]
 UC --> RP[Repository Interfaces]
 RP --> SQL[Drift / SQLite]
 RP --> IMG[Local Image Store]
 UC --> B[Backup Service]
 B --> SNAP[VACUUM INTO + ZIP + SHA-256]
 B --> SAF[Android SAF qua DocumentBridge]
 SAF --> LOC[File local]
 SAF --> DR[Google Drive nếu có trong picker]
 UI --> URL[url_launcher]
 URL --> SHOP[Trình duyệt / app mua hàng]
```
- **Bộ nhớ riêng của app:**
```
app-private/
├── control/            active_dataset.json, operation_journal.json
├── datasets/<id>/      database/outfitvault.sqlite, media/<uuid>.*, export_marker.json, restore_info.json
├── cache/thumbnails/   tạo lại được, không sao lưu
├── staging/            import ảnh, restore
└── export_tmp/         snapshot + ZIP tạm
```
- **Sao lưu:** `VACUUM INTO` (không khóa ghi) + tạm dừng GC media + operation mutex → ZIP (manifest + SQLite DEFLATE + media STORE) → người dùng chọn nơi lưu qua `ACTION_CREATE_DOCUMENT`. Marker export chỉ ghi khi stream đích đóng thành công, theo revision của snapshot.
- **Khôi phục:** chỉ Replace (không gộp). Chọn ZIP → staging → kiểm tra manifest/hash/schema/archive → giải nén vào dataset mới → preview → xác nhận → journal → đổi `active_dataset.json` atomic → rollback nếu lỗi hoặc app bị kill.
- **Database (MVP):** outfits, media_assets, outfit_images, products, product_images, product_links, outfit_slots, slot_options, categories, app_settings, dataset_meta. Chi tiết cột/ràng buộc ở mục 7 của spec và mục 3 của bản phân tích.

## 4. Ràng buộc Kỹ thuật & Nghiệp vụ
- **Ràng buộc kỹ thuật:**
  - Offline hoàn toàn cho CRUD/tìm kiếm/xem ảnh. Manifest release **không có quyền INTERNET**; tắt Android Auto Backup (`allowBackup=false` + data extraction rules).
  - Không xin `MANAGE_EXTERNAL_STORAGE` hay quyền đọc toàn bộ ảnh; dùng Photo Picker và SAF.
  - UUID TEXT làm khóa; tiền VND là INTEGER; thời gian UTC epoch ms; `NULL` cho giá chưa biết (không dùng 0 hay chuỗi rỗng).
  - `PRAGMA foreign_keys=ON` mỗi connection; mọi đường ghi (UI, share, nhân bản, import) qua cùng validation + transaction.
  - Đường dẫn media lưu tương đối; file media bất biến, tên UUID; import ghi file xong mới commit DB.
  - data_revision tăng bằng **trigger SQLite**, không tăng tay trong repository.
  - Tìm kiếm không dấu qua cột `search_key` (NFD, bỏ dấu, **map đ→d thủ công**); không nối SQL từ input.
  - Ảnh: JPEG nhỏ giữ nguyên bytes (bỏ GPS), JPEG lớn resize 2048px 85–90%, PNG chụp màn hình không ép sang JPEG.
  - Xử lý ảnh/ZIP ngoài UI isolate; không giữ toàn bộ archive trong RAM.
  - Không khóa phiên bản thư viện vào số chưa kiểm tra; pin bằng `pubspec.lock`. Không SDK quảng cáo, telemetry, AI.
- **Ràng buộc nghiệp vụ:**
  - MVP: 1 ảnh/Outfit; 1 ảnh + 1 link/Product; 1 món chính/Slot. Product phải có ít nhất ảnh hoặc link.
  - Chi phí chỉ dùng `reference_price_vnd`, khử trùng theo Product ID, tính cả món đã ẩn; giá đã mua hiển thị riêng.
  - Tiến độ = Slot bắt buộc có món owned / tổng Slot bắt buộc; không có Slot bắt buộc thì hiện `Chưa thiết lập món bắt buộc`.
  - `purchase_status` (wishlist/ordered/owned) độc lập với `is_archived` (ẩn).
  - Quick Add không tự tạo Product hay mở URL khi nhận share; chống lưu trùng bằng `draftId`.
  - Chỉ tạo bảng/màn hình P1/P2 khi bắt đầu tính năng đó (có migration).
- **Quy định đặc thù (quyền riêng tư, chính sách):**
  - Không dùng Drive REST API/appDataFolder (điều khoản Drive API); chỉ export/import do người dùng chủ động qua SAF.
  - Không analytics, không gửi ảnh ra ngoài, không lưu credential Google. Không log nội dung ảnh, link, ghi chú.
  - Backup ZIP không mã hóa: người dùng giữ trong Drive riêng tư.
  - Thông báo lỗi cho người không phải lập trình viên: nói chuyện gì xảy ra, dữ liệu có an toàn không, cần làm gì (NFR-11).
  - Không theo dõi/nhận diện người trong ảnh, không đánh giá ngoại hình.
- **Git/GitHub (2026-12-06):** có git; remote `https://github.com/TranCongAnh-01A/outfitvault.git` (private); nhánh mặc định `main`. Các phiên song song/lớn dùng nhánh `feat/<khu-vực>` theo bản phân tích.
- **Định danh app:** applicationId `io.github.tranconganh01a.outfitvault` (không đổi sau khi phát hành); minSdk 26. Keystore release do người dùng tự tạo và cất 2 bản; không commit keystore, `key.properties`, mật khẩu.

## 5. Quy ước Đặt tên & Cấu trúc Thư mục
- Giao diện tiếng Việt; tên entity trong mã nguồn tiếng Anh (Outfit, Product, Slot...).
- Dart: file `snake_case.dart`, class `PascalCase`, theo `flutter_lints`. Tên bảng/cột DB `snake_case`.
- Nhánh: `feat/<khu-vực>`; commit `<loại>: <mô tả tiếng Việt>`.
```
outfitvault/
├── CLAUDE.md  README.md  analysis_options.yaml  pubspec.yaml  pubspec.lock
├── .claude/settings.json  .githooks/  .github/workflows/ci.yml
├── android/app/src/main/kotlin/io/github/tranconganh01a/outfitvault/
│   ├── MainActivity.kt  DocumentBridge.kt  ShareIntentBridge.kt
├── lib/
│   ├── main.dart
│   ├── app/        app.dart, router.dart, bootstrap.dart, theme/
│   ├── core/       database/, storage/, platform/, errors/, utils/, widgets/
│   └── features/   outfits/, products/, wishlist/, wardrobe/, search/, settings/, quick_add/, backup/
├── drift_schemas/  schema dump theo version
├── test/  integration_test/
└── docs/
```
Ai được sửa thư mục nào: xem mục 3 của [bản phân tích](./plan/outfitvault_analysis_20261206.md).

## 6. Danh sách Module/Tính năng Chính
| Module | Mô tả | Ưu tiên | Phiên | Trạng thái |
|---|---|---|---|---|
| Foundation (M01) | Scaffold, công cụ kiểm tra, CI, hook | P0 | 0 | Xong |
| Lớp dữ liệu (M01) | Drift schema, ảnh, dataset, GC, DocumentBridge, PoC snapshot | P0 | A | Xong (còn thử máy thật) |
| Outfits / Product Library / Slots (M02–M04) | CRUD, dùng chung món, tạo bản sao biến thể | P0 | B | Xong (đã chạy tay trên emulator) |
| Wishlist/Wardrobe (M05) | Sở hữu, ẩn, chi phí, tiến độ, giá đã mua | P0 | B | Xong |
| Tìm kiếm cơ bản (M06) | search_key không dấu, lọc danh mục/trạng thái | P0 | B | Xong |
| Settings (M15) | Theme, phiên bản app/schema, dung lượng | P0 | B | Xong |
| Quick Add bằng link (M08) | Share intent text/plain, chống lưu trùng | P0 | C | Xong (emulator), chờ thử máy thật |
| Backup & Restore (M07) | ZIP, SAF, restore, journal, recovery | P0 | D | Xong, đã ghép vào app |
| Phát hành MVP | Kiểm chứng, APK release, README | P0 | E | Xong trên emulator, APK ký thật đã kiểm; chờ thử máy thật |
| M09–M13, M17 | Alternatives, Hotspots, Mix & Match, trùng lặp, lịch sử giá, Collections/Tags | P1 | sau tuần dùng thật | Chưa làm |
| M14, M16 | Collage, bảng màu, app lock | P2 | khi có nhu cầu | Chưa làm |

**Mốc:** PR-02 (Phiên A) có bản thử export/restore. PR-08 (Phiên E) là APK MVP. Sau đó dùng thật một tuần, rồi chia cho 1–2 người bạn có máy khác hãng.

## 7. Liên kết Liên quan
- Xem thêm tại [Bản đồ tài liệu](./INDEX.md)
- Rule cục bộ: [./LOCAL_RULE.md](./LOCAL_RULE.md)
- Đặc tả: [./spec/outfitvault_spec_20261206.md](./spec/outfitvault_spec_20261206.md)
- Phân tích & phiên: [./plan/outfitvault_analysis_20261206.md](./plan/outfitvault_analysis_20261206.md)
- Quyết định stack: [./adr/0001-stack.md](./adr/0001-stack.md)
