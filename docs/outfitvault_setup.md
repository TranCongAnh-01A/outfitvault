# OUTFITVAULT_SETUP — Hướng dẫn Thiết lập

> File tên cố định, sửa trực tiếp. **Cập nhật lần cuối:** 2026-12-06 17:30 (Phiên 0)

## 1. Tổng quan
App Android local-first viết bằng Flutter, không backend. Hiện mới có khung app trống + công cụ kiểm tra; tính năng do Phiên A–E làm. Kiến trúc: [ARCHITECTURE.md](./ARCHITECTURE.md).

## 2. Yêu cầu hệ thống (đã kiểm tra trên máy này)
- Windows 11, Flutter 3.41.6 (stable) tại `C:\src\flutter`, Dart 3.11.4.
- Android SDK 36.1 (`%LOCALAPPDATA%\Android\sdk`), JDK 21 của Android Studio (target JVM 17).
- Emulator `giank_shot` (Android 17, ảnh `google_apis_playstore_ps16k`) hoặc điện thoại Android bật USB debugging.
- `flutter doctor`: mục Android toolchain còn cảnh báo **"Some Android licenses not accepted"**. Build debug vẫn chạy. Chấp nhận license là việc của người dùng: `flutter doctor --android-licenses`.
- `adb` chưa có trong PATH: dùng `%LOCALAPPDATA%\Android\sdk\platform-tools\adb.exe`.

## 3. Cài đặt
```powershell
git clone https://github.com/TranCongAnh-01A/outfitvault.git
cd outfitvault
$env:PATH = "C:\src\flutter\bin;$env:PATH"
flutter pub get
git config core.hooksPath .githooks
```
✅ Mong đợi: `Got dependencies!`; hook pre-commit bật (chặn commit khi chưa format/analyze lỗi).

## 4. Cấu hình
Không có `.env`. Chưa có keystore (người dùng tự tạo ở Phiên E, không commit). Cấu hình Android: `android/app/build.gradle.kts` (minSdk 26, applicationId), `android/app/src/main/AndroidManifest.xml`, `res/xml/data_extraction_rules.xml`. `android/gradle.properties` có `kotlin.incremental=false` (xem mục 9).

## 5. Chạy
```powershell
flutter emulators --launch giank_shot
flutter run
```
✅ Mong đợi: app mở, giữa màn hình có chữ "OutfitVault" (xem [ảnh](./misc/phien0_app_chay_emulator.png)).

## 6. Test
```powershell
dart format lib test
flutter analyze
flutter test
```
✅ Mong đợi: `No issues found!`, `All tests passed!` (1 smoke test).

## 7. Kịch bản thủ công
| # | Bước | Mong đợi |
|---|---|---|
| 1 | Cài `app-debug.apk` rồi mở | Hiện "OutfitVault", không crash |
| 2 | Tắt mạng rồi mở app | Vẫn chạy bình thường (không dùng mạng) |

## 8. Build
```powershell
flutter build apk --debug
```
✅ Mong đợi: `Built build\app\outputs\flutter-apk\app-debug.apk` (~150 MB, lần đầu ~3 phút do tải Gradle). APK debug có `INTERNET` (Flutter tự thêm cho hot reload); manifest main không có, nên release sẽ không có. Build release thuộc Phiên E.

## 9. Sự cố thường gặp
| Vấn đề | Nguyên nhân | Cách khắc phục |
|---|---|---|
| Build in ra stack trace Kotlin `different roots` (C: và D:) nhưng vẫn `Built` | Kotlin incremental compile không xử lý pub cache ở ổ C và dự án ở ổ D | Đã đặt `kotlin.incremental=false` trong `android/gradle.properties` |
| `drift_dev` không giải được phiên bản | Flutter 3.41.6 pin `meta 1.17.0` | Dùng drift 2.32.x + drift_dev 2.34.x; chỉ nâng khi nâng Flutter |
| `adb` không nhận lệnh | Chưa có trong PATH | Dùng đường dẫn đầy đủ tới `platform-tools` |
| `.claude/settings.json` không có | Phiên 0 bị chặn ghi vào `.claude/` | Chép từ ghi chú Phiên 0 (xem log) |
