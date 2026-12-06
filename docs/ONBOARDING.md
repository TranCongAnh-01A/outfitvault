# ONBOARDING — Tài liệu Hướng dẫn Thành viên Mới

> ⚠️ File nằm trong danh sách file tên cố định (WORKING_RULES 1.3) — **luôn ghi đè/cập nhật trực tiếp**, không đính kèm ngày tháng.
> Nội dung được tạo/cập nhật tự động khi dùng trigger `#onboard` (xem E.13).

**Cập nhật lần cuối:** 2026-12-06 17:40

---

## 1. Tổng quan Kiến trúc Dự án
- **Sản phẩm:** OutfitVault là app Android lưu bộ phối đồ (ảnh mẫu) cùng các món đồ dùng chung, link mua và trạng thái sở hữu. Dữ liệu chỉ nằm trên máy; sao lưu bằng file ZIP người dùng tự lưu lên Drive.
- **Mô hình kiến trúc:** local-first, feature-first. Widgets → Riverpod controllers → repository → Drift/SQLite + kho ảnh local. Không backend, không gọi mạng cho dữ liệu.
- Sơ đồ tổng quan:
```mermaid
flowchart TD
    A[Màn hình Flutter] --> B[Riverpod controllers]
    B --> C[Repository / use case]
    C --> D[(Drift / SQLite)]
    C --> E[Ảnh trong bộ nhớ riêng]
    C --> F[Backup service]
    F --> G[Kotlin DocumentBridge / SAF]
    G --> H[File local hoặc Google Drive]
    I[Share Sheet Android] --> J[Kotlin ShareIntentBridge] --> K[Quick Add]
```
- Chi tiết hơn: [PROJECT_CONTEXT.md](./PROJECT_CONTEXT.md) mục 3 và `docs/ARCHITECTURE.md` (Phiên 0 tạo).

## 2. Danh sách Tech Stack Đang Sử Dụng
| Thành phần | Công nghệ | Phiên bản |
|---|---|---|
| Framework | Flutter stable + Dart, Material 3 | xem `pubspec.lock` (Phiên 0 pin) |
| State | flutter_riverpod | `pubspec.lock` |
| Điều hướng | go_router | `pubspec.lock` |
| Database | drift + sqlite3, drift_dev, build_runner | `pubspec.lock` |
| Ảnh | image_picker (Photo Picker), image | `pubspec.lock` |
| Tiện ích | url_launcher, uuid, crypto, archive, path_provider, shared_preferences | `pubspec.lock` |
| Native | Kotlin MethodChannel | theo Android Gradle Plugin của dự án |
| Nền tảng | Android, minSdk 26, applicationId `io.github.tranconganh01a.outfitvault` | — |
| CI | GitHub Actions | — |

## 3. Quy ước Viết Code của Team
- **Naming convention:** file Dart `snake_case.dart`, class `PascalCase`, biến/hàm `camelCase`, theo `flutter_lints`. Bảng/cột DB `snake_case`. Entity tiếng Anh (Outfit, Product, Slot, Wishlist, Wardrobe); chữ trên giao diện tiếng Việt.
- **Cấu trúc thư mục:**
```
lib/
├── main.dart
├── app/        # app.dart, router.dart, bootstrap.dart, theme/
├── core/       # database/, storage/, platform/, errors/, utils/, widgets/
└── features/   # outfits/, products/, wishlist/, wardrobe/, search/, settings/, quick_add/, backup/
                # mỗi feature: CLAUDE.md + domain/ data/ presentation/ khi cần
android/app/src/main/kotlin/io/github/tranconganh01a/outfitvault/   # MainActivity, DocumentBridge, ShareIntentBridge
drift_schemas/  test/  integration_test/  docs/
```
- **Quy tắc code khác:**
  - Không tạo lớp rỗng chỉ để đủ kiến trúc; Wishlist/Wardrobe là query trên Product.
  - Giá chưa biết là `null`, không phải `0`. Mọi đường ghi đi qua cùng validation + transaction.
  - Lệnh kiểm tra: `dart format .`, `flutter analyze`, `flutter test`; sau khi đổi Drift: `dart run build_runner build --delete-conflicting-outputs`.
  - Xem chi tiết tại [Local Rule](./LOCAL_RULE.md).

## 4. Luồng Làm việc với Git
- Quy tắc commit: `<Loại_commit>: <Mô tả bằng Tiếng Việt>` (feat, fix, docs, chore, test, refactor).
- Quy trình branch: `main` là nhánh chính. Mỗi mảng việc một nhánh: `feat/data` (A), `feat/app` (B), `feat/quick-add` (C), `feat/backup` (D). Phiên 0 (Setup) và E (Phát hành) làm trên `main`.
- Quy trình review/merge: xong phase cuối của phiên → `flutter analyze` + `flutter test` xanh, CI xanh → phiên chính kiểm tra theo bản phân tích (Opus review bắt buộc với `feat/backup` và thay đổi schema) → người dùng đồng ý → merge vào `main`. Hỏi trước khi push.

## 5. Danh sách File/Module Trọng yếu Cần Đọc Trước
| Thứ tự | File/Module | Lý do cần đọc |
|---|---|---|
| 1 | [WORKING_RULES.md](./WORKING_RULES.md) | Cách làm việc với Claude, tài liệu, phiên |
| 2 | [PROJECT_CONTEXT.md](./PROJECT_CONTEXT.md) | Nắm bối cảnh & ràng buộc dự án |
| 3 | [LOCAL_RULE.md](./LOCAL_RULE.md) | Quy tắc riêng của dự án |
| 4 | [plan/outfitvault_analysis_20261206.md](./plan/outfitvault_analysis_20261206.md) | Các phiên, phase, ai sửa file nào |
| 5 | [spec/outfitvault_spec_20261206.md](./spec/outfitvault_spec_20261206.md) | Đặc tả đầy đủ (mục 4 chức năng, 7 DB, 9 sao lưu, 14 kiểm thử) |
| 6 | [adr/0001-stack.md](./adr/0001-stack.md) | Vì sao chọn Flutter + Riverpod + Drift |
| 7 | `CLAUDE.md` gốc, `docs/outfitvault_setup.md` | Cách chạy, test, build (Phiên 0 tạo) |
| 8 | `lib/core/database/` | Schema dữ liệu, trigger data_revision (sau Phiên A) |

## 6. Câu hỏi Thường gặp (FAQ) — tuỳ chọn
- **Q:** Sao không dùng Google Drive API để sao lưu tự động?
  **A:** Điều khoản Drive API hạn chế việc app sao lưu nội dung, và sẽ cần OAuth. App chỉ xuất/nhập file ZIP qua trình chọn tệp Android (SAF); Drive xuất hiện ở đó nếu máy hỗ trợ, nếu không thì xuất ra máy rồi tự tải lên.
- **Q:** Gỡ app có mất dữ liệu không?
  **A:** Có. Dữ liệu chỉ nằm trong bộ nhớ riêng của app, Auto Backup của Android đã tắt. Phải tạo file sao lưu và lưu ra ngoài (Drive, thư mục Tải về) trước khi gỡ hoặc đổi máy.
- **Q:** Khôi phục có gộp với dữ liệu đang có không?
  **A:** Không. Khôi phục thay thế toàn bộ dữ liệu; app đề nghị xuất bản sao hiện tại trước.
- **Q:** Bản app cũ mở file sao lưu từ bản mới hơn thì sao?
  **A:** App từ chối và báo cần cập nhật OutfitVault lên phiên bản tối thiểu ghi trong file.
- **Q:** Cùng một mẫu áo nhưng khác màu/size?
  **A:** Tạo hai Product (dùng nút `Tạo bản sao`); mỗi cái có trạng thái sở hữu riêng dù chung link.
- **Q:** Mất keystore thì sao?
  **A:** Không cài đè được bản cập nhật; mọi người phải gỡ app (mất dữ liệu nếu chưa sao lưu). Vì vậy keystore được cất 2 bản ngay khi tạo.
