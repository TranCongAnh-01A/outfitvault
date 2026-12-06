# ARCHITECTURE — Kiến trúc OutfitVault

> File tên cố định, sửa trực tiếp. **Cập nhật lần cuối:** 2026-12-06 (Phiên 0). Phần "Đã có" là thứ thật sự có trong repo; phần "Kế hoạch" do các phiên sau làm, chi tiết ở [bản phân tích](./plan/outfitvault_analysis_20261206.md) mục 3 và [ADR 0001](./adr/0001-stack.md).

## 1. Đã có (sau Phiên 0)
- Dự án Flutter chỉ Android, `applicationId`/namespace `io.github.tranconganh01a.outfitvault`, minSdk 26, targetSdk theo Flutter (36).
- `lib/main.dart`: `ProviderScope` + `MaterialApp` Material 3, một màn hình chữ "OutfitVault" (khung tối thiểu).
- `test/smoke_test.dart`: kiểm tra app khởi động.
- Manifest chính: `allowBackup=false`, `fullBackupContent=false`, `dataExtractionRules` loại trừ mọi domain (cloud-backup và device-transfer). Không có `INTERNET` trong manifest main.
- Lớp kiểm tra: `analysis_options.yaml`, `.editorconfig`, `.githooks/pre-commit`, `.github/workflows/ci.yml`.
- Dependency MVP đã khai trong `pubspec.yaml` (chưa dùng): xem mục 3.

## 2. Kế hoạch kiến trúc (các phiên sau)
Local-first, feature-first; dữ liệu chỉ trên máy.

```
UI (widget) → Riverpod Notifier → Repository → Drift DAO (SQLite)  /  MediaStore (ảnh local)
                                                       ↑
                              Kotlin MethodChannel: DocumentBridge (SAF), ShareIntentBridge
```
- `lib/app/` (B): app, router (go_router), theme.
- `lib/core/database/` (A): bảng, DAO, migration, trigger `data_revision`.
- `lib/core/storage/` (A): `DatasetPaths`, `MediaStore`, thumbnail, GC.
- `lib/core/platform/` (A: document_bridge, C: share_bridge) + Kotlin tương ứng.
- `lib/core/{errors,utils,widgets}/` (B). `lib/features/<tên>/` (B, C quick_add, D backup).
- Hợp đồng giữa các phiên: bảng ở analysis mục 3.

## 3. Phiên bản thực tế đã pin (`pubspec.lock`)
| Gói | Phiên bản | Ghi chú |
|---|---|---|
| Flutter / Dart | 3.41.6 / 3.11.4 | stable; có bản mới hơn nhưng chưa nâng |
| flutter_riverpod | 2.6.1 | 3.x chưa dùng được, xem mục 4 |
| go_router | 17.5.0 | |
| drift / drift_dev | 2.32.0 / 2.34.0 | bản mới hơn cần `meta` mới hơn Flutter đang pin |
| sqlite3 | 3.1.5 | SQLite đi kèm qua build hook; **không cần** `sqlite3_flutter_libs` (đã EOL) |
| build_runner | 2.15.1 | |
| path_provider, path, image_picker, image, url_launcher, uuid, crypto, archive, shared_preferences | bản mới nhất tương thích | xem `pubspec.lock` |
| flutter_lints | 6.0.0 | |
| integration_test | sdk | |

## 4. Ràng buộc phiên bản cần nhớ
Flutter 3.41.6 pin `meta 1.17.0`. Vì vậy `drift`/`drift_dev` mới nhất (2.35.x), `riverpod` 3.x không giải được. Nếu cần bản mới, nâng Flutter (`flutter upgrade`) là quyết định của phiên chính/người dùng, không tự làm trong phiên phụ. Riverpod 2.x và 3.x khác API; các phiên B, C, D viết theo 2.x.
Gradle: AGP 8.11.1, Gradle 8.14, Kotlin 2.2.20, JDK 17 target (JDK 21 của Android Studio chạy Gradle).
