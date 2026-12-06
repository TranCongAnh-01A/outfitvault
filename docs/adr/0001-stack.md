# ADR 0001 — Chọn tech stack

- **Ngày:** 2026-12-06
- **Trạng thái:** Đã chấp nhận

## Bối cảnh
OutfitVault là app cá nhân, local-first. MVP chỉ làm Android, không backend, phân phối bằng APK. Ứng dụng cần ảnh lớn, SQLite có quan hệ, snapshot bằng `VACUUM INTO`, và tích hợp Android (SAF, Share Intent). Xem [đặc tả](../spec/outfitvault_spec_20261206.md) mục 0 và 6.

## Quyết định
- **Flutter stable + Dart**, Material 3, chỉ nền tảng Android trong MVP.
- **flutter_riverpod** quản lý state, **go_router** điều hướng.
- **drift + sqlite3** (có `VACUUM INTO`), build_runner, drift_dev để dump schema và test migration.
- **Kotlin MethodChannel** cho Storage Access Framework (chỉ 2 hàm copy streaming) và Share Intent.
- Tổ chức theo **feature-first**: `lib/core/` + `lib/features/<feature>/`.
- Phiên bản package: kiểm tra pub.dev lúc setup (Phiên 0), pin bằng `pubspec.lock`.

## Phương án đã cân nhắc
- **React Native/Expo:** dùng lại được kỹ năng JS, nhưng SQLite và snapshot kém trực tiếp hơn Drift. Kế hoạch đã chọn Flutter.
- **Bloc thay Riverpod:** nhiều boilerplate hơn cho app một người làm.
- **Drive REST API:** bị loại vì điều khoản Drive API và vì cần OAuth (mục 9.1 đặc tả).

## Hệ quả
- Build iOS sau này cần Mac hoặc build trên cloud.
- Phần native Kotlin phải test trên máy thật; test mock không thay thế được.
- Kho skill của Claude chưa có skill Flutter, nên các phiên dựa vào đặc tả và `flutter analyze` / test.
