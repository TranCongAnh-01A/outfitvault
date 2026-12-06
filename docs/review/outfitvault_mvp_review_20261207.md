# 🔎 BÁO CÁO KIỂM CHỨNG MVP: OutfitVault (Phiên E, Phase E1)

> **Ngày review:** 2026-12-07 00:35
> Nhánh: `claude/release-109659`. Ảnh chụp: [screens_phienE](./screens_phienE/). Thiết bị: emulator `giank_shot` (Android 17, 1080x2400). **Chưa có máy thật** nên các ca cần máy thật nằm ở mục 3.

## 1. Tổng quan Đánh giá (Overview)
- **Mức độ an toàn:** Tốt (có việc còn treo cho máy thật, xem mục 3).
- **Tóm tắt:** Toàn bộ ca P0 mục 14 của spec hoặc đã có test tự động, hoặc đã chạy tay trên emulator, hoặc được liệt kê cho máy thật. Tìm thấy và sửa 2 lỗi: màn hình quay vòng vô hạn khi khôi phục thất bại mà mở lại dataset cũ cũng thất bại, và file tạm sao lưu không được dọn khi khởi động. Hiệu năng với 500 bộ đồ / 1500 món / 2000 ảnh đạt NFR-02/03 trên emulator.

---

## 2. Kết quả Review Chi tiết (Detailed Findings)

### 🔴 CRITICAL (đã sửa)
1. **Quay vòng mãi khi cả khôi phục lẫn mở lại dataset cũ đều lỗi**
   - **Vị trí:** `lib/app/app_host.dart` (`build` khi không có scope).
   - **Nguyên nhân:** cờ lỗi chỉ được bật khi mở dataset **ban đầu** thất bại. Nếu restore lỗi sau khi đã đóng DB cũ và `openDataset(oldId)` của rollback cũng lỗi, `_services` ở trạng thái null và UI hiện vòng quay mãi.
   - **Đã sửa:** `openDataset` bật `_failed` khi lỗi (rồi ném lại để rollback chạy tiếp); màn hình `DataOpenErrorApp` ("Chưa mở được dữ liệu", nói dữ liệu còn nguyên, đóng và mở lại app, đừng gỡ app) thay cho vòng quay; mở thành công về sau xóa cờ. Có test widget `shows an error screen, not a spinner, when no dataset opens`.

### 🟡 WARNING
1. **File tạm sao lưu không được dọn lúc khởi động** (`export_tmp/`): ZIP đã tạo, snapshot dở, bản chia sẻ cũ chỉ bị dọn ở lần sao lưu kế tiếp, có thể chiếm hàng chục MB mãi nếu người dùng không sao lưu nữa. **Đã sửa:** `AppHost` gọi `BackupService.cleanTemporaryFiles()` sau lần mở dataset đầu (lỗi bị bỏ qua), có test `start-up removes leftover export temp files`.
2. **Mã thử còn trong cây nguồn** (`lib/core/storage/poc/`, `lib/features/backup/debug/`, test PoC): không được `main.dart` tham chiếu nên tree-shake khỏi release, nhưng gây nhiễu. **Đã xóa** (còn trong lịch sử git); cập nhật hai `CLAUDE.md` liên quan. Đã grep không còn tham chiếu.
3. **Nhãn app** trong manifest là `outfitvault` (chữ thường): đổi thành `OutfitVault` (1 dòng ở `AndroidManifest.xml`, ngoài khối riêng của phiên nào; hiển thị dưới biểu tượng app).
4. **Mục "Theo máy" ở Cài đặt xuống dòng** khi chữ cỡ 200%: vẫn đọc được, không cắt nút. Chấp nhận, không sửa.
5. **Tên Outfit trong lưới bị cắt bằng `…`** ở chữ 200% (`Outfit – 06/1…`): thông tin đầy đủ nằm trong màn chi tiết. Chấp nhận.

### 🟢 SUGGESTION
1. Test thủ công "kill giữa chừng khi restore" (T30) đã mất lối vào debug; phần tự động `SimulatedKill` vẫn phủ mọi pha. Nếu cần thử tay trên máy thật, có thể dựng lại từ lịch sử git (commit trước `098643b`).
2. `tool/seed_bench/make_seed_zip_test.dart` giữ lại để đo lại sau khi thêm tính năng P1 (không chứa dữ liệu thật; ZIP sinh ra phải xóa sau khi đo). Cột `search_key` của seed chỉ là chữ thường nên dùng được cho tìm "phoi 12", không dùng để thử "dam" (không phải lỗi app).

---

## 3. Bảng ca kiểm thử P0 (spec mục 14)

Cột "Cách": **TĐ** = test tự động; **EM** = chạy tay trên emulator (ghi kết quả, có ảnh); **MT** = cần máy thật, xem checklist mục 4; **N/A** = P1 hoặc chưa áp dụng.

| ID | Cách | Phủ bởi / kết quả |
|---|---|---|
| T01 | TĐ | `features/outfits/outfit_repository_test.dart` |
| T02, T03 | TĐ | `features/products/product_repository_test.dart` |
| T04 | TĐ | `core/utils/url_utils_test.dart` |
| T05, T07, T08 | TĐ | `outfit_repository_test.dart` |
| T06, T38, T40, T47 | TĐ | `product_repository_test.dart` |
| T09 | TĐ | `core/utils/money_test.dart` |
| T10, T13, T17, T39 | N/A | P1 |
| T11, T12, T43 | TĐ | `features/outfits/outfit_metrics_test.dart` |
| T14 | TĐ + EM | `search_key_test.dart`; EM: tìm `phoi 12` trên 500 bộ ra "Bộ phối 12x" ([ảnh](./screens_phienE/t14_search_phoi12_500.png)) |
| T15 | TĐ + **MT** | `core/storage/media_lifecycle_test.dart`; xóa ảnh gốc trong Gallery trên máy thật còn treo |
| T16, T16b, T45 | TĐ + **MT** | `quick_add_flow_test.dart`, `quick_add_logic_test.dart`; chia sẻ thật từ Chrome/Shopee, cold/warm/Recents cần máy thật |
| T18 | EM | Manifest release không có INTERNET (T54) nên mọi thao tác không thể dùng mạng; mở và duyệt 500 bộ đồ chạy bình thường |
| T19 | TĐ | `core/database/snapshot_test.dart` |
| T20 | TĐ + EM | `backup_service_test.dart` (553 media); EM: ZIP 2000 ảnh / 112 MB kiểm tra và khôi phục không treo UI (kiểm tra ~40 giây) |
| T21 | TĐ + **MT** | fake bridge; Drive trong picker cần máy thật có tài khoản Google |
| T22 | EM | Fallback lưu vào Downloads chạy (log Phiên D) |
| T23 | TĐ + EM | `restore_service_test.dart`; EM: khôi phục seed 500/1500/2000 từ Downloads ra đúng 500 bộ đồ (Bộ phối 499..) |
| T24, T25, T26, T27, T29, T31, T36 | TĐ | `restore_service_test.dart` |
| T28 | N/A | Mới có schema v1; migration thật chờ schema v2 (đã có test migration/dump) |
| T30, T32 | TĐ | `restore_recovery_test.dart` (`SimulatedKill` mọi pha). Thử tay kill bằng adb trên máy thật: không còn lối vào debug |
| T33, T41, T48, T49 | TĐ | `backup_service_test.dart` |
| T34 | EM | Cài đè `app-release.apk` lên bản debug đang có dữ liệu và lên chính bản release: dữ liệu còn nguyên ([ảnh 1](./screens_phienE/t34_release_install_over.png), [ảnh 2](./screens_phienE/t34_final_release_over_release_500.png)). **Lưu ý:** cả hai bản ký bằng khóa debug vì chưa có keystore; kiểm tra chữ ký thật ở mục 4 |
| T35 | EM | Dark + chữ 200%: Home, Cài đặt, Sao lưu, menu thêm (thư mục [screens_phienE](./screens_phienE/), tệp `t35_dark_x2_*.png`). Không cắt nút/thông tin thiết yếu (xem 🟡 4, 5) |
| T37 | TĐ | `features/products/product_filter_test.dart` |
| T42 | TĐ | `features/backup/backup_screen_test.dart` |
| T44 | TĐ | `core/database/app_database_test.dart` |
| T46 | EM + **MT** | Xem mục 5 (đo NFR) và mục 6 (cách đo UX-01..05) |
| T50 | TĐ | `outfit_repository_test.dart` |
| T51 | TĐ | `core/storage/image_processor_test.dart` |
| T52 | TĐ | `core/utils/suggest_product_name_test.dart` |
| T53 | **MT** | Máy khác hãng của bạn bè |
| T54 | EM | `aapt dump permissions app-release.apk`: không có INTERNET; `allowBackup=0x0`, có `dataExtractionRules` |

## 4. Việc cần người dùng làm (máy thật, keystore)
**Chuẩn bị:** cắm điện thoại Android (bật Gỡ lỗi USB), `adb devices` thấy máy. Cài bản ký thật theo [outfitvault_setup.md mục 10](../outfitvault_setup.md) trước khi làm các ca có chữ ký.

1. **Keystore:** làm theo mục 10.1 (tạo `.jks`, sao lưu hai nơi, tạo `android/key.properties`), build lại `flutter build apk --release`, kiểm tra `apksigner verify --print-certs` không phải `Android Debug`.
2. **T34 thật:** cài bản v1 ký thật, tạo vài bộ đồ, tăng `versionCode`, build bản v2 cùng keystore, `adb install -r`: dữ liệu còn nguyên.
3. **Drive trong picker (T21/T53):** Cài đặt → Sao lưu → Tạo & lưu file sao lưu; xem **Google Drive** có trong danh sách không; nếu có, lưu vào Drive, mở Drive thấy file đúng dung lượng, UI không tự báo "đã tải lên Drive". Ghi nhận: có/không, thời gian ghi.
4. **T15:** thêm bộ đồ bằng ảnh trong Gallery, xóa ảnh gốc trong Gallery, mở lại bộ đồ trong app: ảnh vẫn xem được.
5. **Chia sẻ thật (T16/T16b/T45):** từ Chrome và app Shopee/Lazada chia sẻ link sản phẩm vào OutfitVault.
   - *Cold start:* tắt hẳn app trước; *warm:* app đang mở nền. Cả hai phải ra form `Thêm nhanh` đúng link, chỉ lưu khi bấm xác nhận.
   - Lưu xong, mở lại app từ **Recents**: không hiện lại form cũ, không tạo món thứ hai.
   - Chia sẻ lại cùng URL (sự kiện mới) tạo được biến thể.
6. **Khôi phục sau cài mới (T23):** tạo backup, gỡ app (đã chắc file ZIP nằm ngoài máy), cài lại, Khôi phục từ file: dữ liệu/ảnh/link/trạng thái giống nhau.
7. **Kill giữa chừng (T30, tùy chọn):** cần dựng lại lối vào debug từ git; thử tay không bắt buộc vì `SimulatedKill` đã phủ.
8. **T53:** nhờ một bạn dùng hãng máy khác cài thử: Photo Picker, chia sẻ link, sao lưu/khôi phục; hỏi có thấy Drive trong picker.
9. **UX-01..05:** mục 6.

## 5. Đo hiệu năng NFR-02/03 (bộ dữ liệu thử)
Bộ thử dựng bằng `tool/seed_bench/make_seed_zip_test.dart`: **500 bộ đồ, 1500 món, 2000 ảnh JPEG 1024x1365 giả (ZIP 112 MB)**, không có dữ liệu thật. Cách đo: đẩy ZIP vào Downloads, Khôi phục từ file trong app, rồi:

| Phép đo | Kết quả (emulator, bản release ký debug) | Ngưỡng |
|---|---|---|
| Kiểm tra ZIP 112 MB trước khi xem trước | ~40 giây, có thanh tiến độ, UI không treo | NFR-04 |
| Khởi động lạnh tới khi thấy lưới 500 bộ đồ **có ảnh thu nhỏ** | ~1,2 giây (chụp màn hình lúc 0,9s chưa có, 1,2s đã có; cộng độ trễ chụp ≤0,3s) | NFR-02: ≤ 2 giây |
| Bộ nhớ (PSS) sau khi mở / sau 25 lần vuốt nhanh qua danh sách | 79 MB → 90 MB, không tăng theo số ảnh | NFR-03: không decode toàn bộ ảnh |
| Tìm `phoi 12` trên 500 bộ đồ | kết quả hiện gần như tức thì ([ảnh](./screens_phienE/t14_search_phoi12_500.png)) | UX-04 |

`dumpsys gfxinfo` không đếm được khung hình của Flutter (Impeller), nên không có số jank; quan sát bằng mắt khi vuốt nhanh không thấy khựng. **Đo lại trên máy thật** (máy yếu hơn emulator trên PC có thể chậm hơn): làm ca khôi phục seed rồi bấm giờ.

## 6. Cách đo UX-01..05 cho người dùng
Dùng đồng hồ bấm giây trên điện thoại khác, làm 3 lần, ghi lần giữa. Dữ liệu thử cho UX-04/05: khôi phục seed hoặc tự tạo 20 bộ đồ / 40 món.

| Mã | Bắt đầu bấm giờ | Dừng | Mục tiêu |
|---|---|---|---|
| UX-01 | Chạm biểu tượng app (ảnh mẫu đã có sẵn trong Gallery) | Thấy bộ đồ mới trong danh sách sau khi Lưu, **không nhập tên** | ~30 giây |
| UX-02 | Bấm Chia sẻ link trong Chrome (đã biết món gắn vào bộ nào) | Món đã lưu và gắn vào Slot | ~15 giây |
| UX-03 | Mở chi tiết bộ đồ | Trình duyệt/app mua sắm mở đúng link của món cần mua | ≤ 3 thao tác có chủ đích (đếm số chạm) |
| UX-04 | Chạm kính lúp, gõ tên/từ gợi nhớ | Chạm vào đúng bộ đồ cần tìm | ~15 giây, bộ 20 bộ / 40 món |
| UX-05 | Lưu 2 món chỉ có link/ảnh (không đặt tên), rồi mở bộ khác | Chọn đúng món cũ trong trình chọn Product, chỉ dựa vào ảnh/tên gợi ý hostname | Phân biệt được, không bị buộc đặt tên |

Ghi kết quả vào bảng cuối file này hoặc log. Nếu UX-01 chậm do ảnh chụp màn hình cần bỏ thanh trạng thái, đó là căn cứ đưa "cắt ảnh cơ bản" vào MVP (spec mục 133).

| Mã | Lần đo (giây / số chạm) | Ghi chú |
|---|---|---|
| UX-01 | _chưa đo_ | |
| UX-02 | _chưa đo_ | |
| UX-03 | _chưa đo_ | |
| UX-04 | _chưa đo_ | |
| UX-05 | _chưa đo_ | |

## 7. Rà thông báo lỗi (NFR-11) và dọn tạm
- Mọi lỗi tới người dùng đi qua `userMessageFor` (`core/errors/app_error.dart`), `BackupFailure`/`RestoreFailure`: không có chuỗi kỹ thuật (`runtimeType`, đường dẫn) ra UI; các thông báo đã nói dữ liệu còn an toàn và cần làm gì. Màn hình lỗi mới (`DataOpenErrorApp`) theo cùng khuôn.
- **Orphan/temp:** GC ảnh mồ côi và `staging/import` chạy khi mở dataset (đã có); `staging/restore_*` dọn ở lần khôi phục kế; `export_tmp/` nay dọn khi khởi động; dataset cũ giữ 7 ngày rồi `DatasetCleaner` xóa.
- Trên emulator test, bản release không `run-as` được nên không liệt kê thư mục riêng của app; việc dọn được xác nhận bằng test (`app_host_test.dart`).

## 8. Checklist Hành động (Next Steps)
[ ] Người dùng: keystore + build ký thật (mục 4.1), thử T34 với khóa thật.
[ ] Người dùng: các ca máy thật (mục 4.3–4.8) và đo UX-01..05 (mục 6).
[ ] Phiên chính: duyệt, gộp nhánh, đồng bộ `PROJECT_CONTEXT.md`/`INDEX.md` (thêm link file này, `docs/misc/ban_be_huong_dan_cai_dat.md`, `tool/seed_bench/`).
[ ] Phiên chính: quyết định có đưa "cắt ảnh" vào MVP sau khi có số UX-01.
[ ] Dọn emulator `giank_shot`: đang chứa dataset thử 500 bộ đồ (dataset cũ giữ 7 ngày theo chính sách); xóa dữ liệu app khi cần.
