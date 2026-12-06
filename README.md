# OutfitVault

App Android **local-first** để lưu bộ phối đồ, món đồ dùng chung giữa nhiều bộ và link mua. Không tài khoản, không máy chủ, không quyền mạng; dữ liệu nằm trên máy và được sao lưu bằng một file ZIP do người dùng tự lưu (ví dụ vào Google Drive).

## Tính năng
- **Bộ đồ (Outfit)** với ảnh mẫu; mỗi bộ có các **Slot** (áo, quần, giày...) gắn **món (Product)** có ảnh và link mua. Một món dùng ở nhiều bộ, đánh dấu "đã có" thì mọi bộ cập nhật theo.
- **Muốn mua / Đã có**, tổng chi phí tham khảo (khử trùng món lặp, phân biệt chưa có giá với giá 0), tiến độ "sẵn sàng để mặc".
- **Chia sẻ link vào app** (Quick Add) từ Chrome, Shopee... để lưu món nhanh, không lưu trùng.
- **Tìm kiếm không dấu** tiếng Việt (gõ `dam` ra "Đầm"), giao diện sáng/tối.
- **Sao lưu & khôi phục** ZIP có kiểm tra SHA-256; khôi phục luôn tạo dataset mới, lỗi thì quay về dữ liệu cũ nguyên vẹn, có phục hồi khi app bị kill giữa chừng.

## Điểm kỹ thuật
- Flutter 3.41 / Dart 3.11, Material 3, `flutter_riverpod`, `go_router`.
- `drift` + SQLite (`VACUUM INTO` để chụp snapshot không khóa ghi), `data_revision` tăng bằng trigger, schema dump + test migration.
- Kotlin `MethodChannel`: SAF (chép streaming tới/từ Drive hoặc Downloads), nhận share intent, FileProvider.
- Ảnh xử lý ngoài UI isolate, thumbnail lazy, dọn ảnh mồ côi bằng GC có tạm dừng khi sao lưu.
- Manifest release **không có `INTERNET`**, `allowBackup=false`. Không analytics, không Firebase.
- 257 test (unit, widget, recovery/kill giả lập); CI GitHub Actions: format, analyze, test, build.

## Chạy thử
Yêu cầu Flutter stable và Android SDK; chi tiết trong [docs/outfitvault_setup.md](docs/outfitvault_setup.md).
```
flutter pub get
flutter analyze
flutter test
flutter run
```
Bản APK ký release: xem mục 10 của [docs/outfitvault_setup.md](docs/outfitvault_setup.md). Hướng dẫn cho người dùng cuối: [docs/misc/ban_be_huong_dan_cai_dat.md](docs/misc/ban_be_huong_dan_cai_dat.md).

## Tài liệu
Mục lục: [docs/INDEX.md](docs/INDEX.md) · Đặc tả: [docs/spec](docs/spec/outfitvault_spec_20261206.md) · Kiến trúc: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

> Dự án cá nhân, không có ảnh hay dữ liệu thật trong repo.
