# OutfitVault — hướng dẫn cho Claude

App Android local-first (Flutter) lưu bộ phối đồ, món đồ dùng chung, link mua. Không backend. Trả lời người dùng bằng tiếng Việt.

## Đọc trước
`docs/WORKING_RULES.md` → `docs/PROJECT_CONTEXT.md` → `docs/INDEX.md`. Phiên phụ chỉ đọc file kế hoạch được giao: `docs/plan/outfitvault_analysis_20261206.md`. Spec `docs/spec/` chỉ đọc, không sửa. Kiến trúc: `docs/ARCHITECTURE.md`. Cài đặt/chạy: `docs/outfitvault_setup.md`.

## Lệnh (PowerShell, Flutter ở `C:\src\flutter\bin`)
```
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter build apk --debug
flutter run                      # cần emulator (giank_shot) hoặc điện thoại USB
dart run build_runner build --delete-conflicting-outputs   # sau khi có drift/code gen
```
`adb` nằm ở `%LOCALAPPDATA%\Android\sdk\platform-tools` (chưa có trong PATH).

## Cố định
- applicationId / namespace: `io.github.tranconganh01a.outfitvault`; minSdk 26; chỉ Android.
- Stack: Flutter + Dart, Material 3, flutter_riverpod 2.x, go_router, drift + sqlite3 3.x (`VACUUM INTO`), Kotlin MethodChannel (SAF, share intent). Không thêm package ngoài danh sách MVP khi chưa ghi vào log.
- Manifest main **không có INTERNET** (debug/profile có sẵn do Flutter, bình thường). `allowBackup=false`. Không thêm quyền mạng, telemetry, Firebase, Drive API.
- Không commit: keystore, `key.properties`, `.env`, ảnh/DB/backup thật. Không push khi chưa hỏi người dùng.

## Cấu trúc (feature-first)
`lib/app/` shell, router, theme · `lib/core/{database,storage,platform,errors,utils,widgets}/` · `lib/features/<tên>/{domain,data,presentation}/` (chỉ tạo lớp khi cần). Mỗi feature/khối lớn có `CLAUDE.md` riêng khi được làm.

## Quy ước code
- Lint: `analysis_options.yaml` (flutter_lints, strict-casts, strict-raw-types, single quotes). Phải `No issues found` trước khi xong việc.
- Code và comment tiếng Anh hoặc tiếng Việt đều được, nhưng thống nhất trong một file. Thông báo cho người dùng cuối bằng tiếng Việt dễ hiểu.
- Riverpod: controller (Notifier) → repository → Drift/ảnh local. UI không gọi DAO trực tiếp.
- Ghi DB chỉ qua repository; ảnh chỉ qua `MediaStore`.
- Test trước cho logic dữ liệu (chi phí, search key, trigger, vòng đời ảnh).

## Phân quyền khu vực giữa các phiên
`lib/core/database/` chỉ Phiên A sửa. `router.dart`, manifest, `MainActivity.kt` mỗi phiên chỉ sửa khối của mình (xem analysis mục 3). Cần đổi schema → nhắn phiên chính.

## Kiểm tra hàng ngày
Hook `.claude/settings.json` (nếu đã bật) tự format + analyze file `.dart` vừa sửa. Hook git `.githooks/pre-commit` cần bật bằng `git config core.hooksPath .githooks`. CI: `.github/workflows/ci.yml`.

## Khi gặp vấn đề với kế hoạch
Không tự đổi thiết kế; ghi vào log và nhắn phiên chính (ví dụ `VACUUM INTO` lỗi, Drive không hiện trong picker).
