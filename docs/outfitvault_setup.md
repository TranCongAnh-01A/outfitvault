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
Không có `.env`. Keystore release do người dùng tự tạo (mục 10), không commit; `android/key.properties` đã nằm trong `.gitignore`. Cấu hình Android: `android/app/build.gradle.kts` (minSdk 26, applicationId), `android/app/src/main/AndroidManifest.xml`, `res/xml/data_extraction_rules.xml`. `android/gradle.properties` có `kotlin.incremental=false` (xem mục 9).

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
✅ Mong đợi: `Built build\app\outputs\flutter-apk\app-debug.apk` (~150 MB, lần đầu ~3 phút do tải Gradle). APK debug có `INTERNET` (Flutter tự thêm cho hot reload); manifest main không có, nên release sẽ không có. Build release: xem mục 10.

## 9. Sự cố thường gặp
| Vấn đề | Nguyên nhân | Cách khắc phục |
|---|---|---|
| Build in ra stack trace Kotlin `different roots` (C: và D:) nhưng vẫn `Built` | Kotlin incremental compile không xử lý pub cache ở ổ C và dự án ở ổ D | Đã đặt `kotlin.incremental=false` trong `android/gradle.properties` |
| `drift_dev` không giải được phiên bản | Flutter 3.41.6 pin `meta 1.17.0` | Dùng drift 2.32.x + drift_dev 2.34.x; chỉ nâng khi nâng Flutter |
| `adb` không nhận lệnh | Chưa có trong PATH | Dùng đường dẫn đầy đủ tới `platform-tools` |
| `.claude/settings.json` không có | Phiên 0 bị chặn ghi vào `.claude/` | Chép từ ghi chú Phiên 0 (xem log) |

## 10. Phát hành bản release (APK ký)

### 10.1. Tạo keystore (một lần, người dùng tự làm)
Keystore là chìa khóa ký app. **Mất keystore hoặc mật khẩu thì bạn bè không thể cài đè bản mới** (phải gỡ app, mất dữ liệu nếu chưa sao lưu). Claude không tạo và không lưu mật khẩu này.

1. Tạo file (PowerShell; `keytool` đi kèm Android Studio, sửa đường dẫn nếu khác). Chọn mật khẩu mạnh và **ghi lại ở nơi an toàn** (trình quản lý mật khẩu):
```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkey -v -keystore "$env:USERPROFILE\outfitvault-release.jks" -keyalg RSA -keysize 2048 -validity 10000 -alias outfitvault
```
2. **Sao lưu file `.jks` ở ít nhất hai nơi** (ví dụ ổ USB và Drive riêng tư). Không để trong thư mục dự án, không gửi qua chat, không đưa lên Git.
3. Tạo file `android/key.properties` (đã bị `.gitignore` chặn, không commit), nội dung:
```
storePassword=<mật khẩu keystore>
keyPassword=<mật khẩu key>
keyAlias=outfitvault
storeFile=C:/Users/<tên bạn>/outfitvault-release.jks
```
`storeFile` dùng dấu `/` (hoặc `\` đôi).

Nếu thiếu `android/key.properties`, `flutter build apk --release` vẫn chạy nhưng ký bằng khóa debug và in cảnh báo `WARNING: android/key.properties not found`. **Bản đó chỉ để thử trên máy mình, không đưa cho người khác** (khóa khác nên sau này không cài đè được lên bản ký thật).

### 10.2. Build và kiểm tra
```powershell
flutter build apk --release
```
✅ Mong đợi: `Built build\app\outputs\flutter-apk\app-release.apk` (~64 MB).

Kiểm tra (đường dẫn `build-tools` theo phiên bản bạn có):
```powershell
$bt = "$env:LOCALAPPDATA\Android\sdk\build-tools\36.1.0"
$apk = "build\app\outputs\flutter-apk\app-release.apk"
& "$bt\aapt.exe" dump permissions $apk
& "$bt\aapt.exe" dump xmltree $apk AndroidManifest.xml | Select-String "allowBackup|INTERNET"
```
✅ Mong đợi: **không** có `android.permission.INTERNET` (chỉ có quyền nội bộ `...DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` của AndroidX); `allowBackup` bằng `0x0`. Kiểm tra chữ ký (cần `JAVA_HOME` trỏ tới JDK, ví dụ thư mục `jbr` của Android Studio):
```powershell
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
& "$bt\apksigner.bat" verify --print-certs $apk
```
Dòng `Signer #1 certificate DN` phải là khóa của bạn, không phải `Android Debug`.

### 10.3. SHA-256 của APK
```powershell
Get-FileHash build\app\outputs\flutter-apk\app-release.apk -Algorithm SHA256
```
Gửi chuỗi SHA-256 cùng APK để bạn bè đối chiếu (xem [hướng dẫn cho bạn bè](./misc/ban_be_huong_dan_cai_dat.md)). Đổi tên file khi phát hành, ví dụ `OutfitVault-1.0.0.apk`.

### 10.4. Số phiên bản
Đổi `version: 1.0.0+1` trong `pubspec.yaml` (phần sau `+` là versionCode, **phải tăng mỗi bản phát hành** thì Android mới cho cài đè) và hằng số trong `lib/app/app_info.dart` cho khớp.

### 10.5. Thử cài đè (T34)
Cài bản cũ, tạo dữ liệu, rồi `adb install -r app-release.apk` (cùng khóa ký, versionCode bằng hoặc cao hơn). Dữ liệu phải còn. Nếu báo `INSTALL_FAILED_UPDATE_INCOMPATIBLE` là khóa ký khác: **đừng gỡ app** trước khi đã sao lưu ZIP ra ngoài máy.

### 10.6. Dọn emulator sau khi đo
Bộ dữ liệu thử lớn (500 bộ đồ / 2000 ảnh) dựng bằng `tool/seed_bench/make_seed_zip_test.dart` (xem [review](./review/outfitvault_mvp_review_20261207.md)); sau khi đo thì xóa file ZIP thử và gỡ/xóa dữ liệu app trên emulator.
