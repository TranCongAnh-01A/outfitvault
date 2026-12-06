# 🧭 PHÂN TÍCH KẾ HOẠCH: OutfitVault

> Tạo từ kế hoạch: [../spec/outfitvault_spec_20261206.md](../spec/outfitvault_spec_20261206.md) (bản 1.2)
> **Ngày phân tích:** 2026-12-06 17:05 · **Model phân tích:** Claude Opus 5.5 (phiên chính)
> File có ngày, không ghi đè. Phân tích lại thì tạo bản mới (`_v2`...).

## 1. Tóm tắt ý tưởng
- **Mục tiêu:** app Android lưu bộ phối đồ (ảnh mẫu) cùng các món đồ dùng chung, link mua, trạng thái Muốn mua / Đã đặt / Đã có. Dữ liệu chỉ nằm trên máy (local-first), sao lưu bằng file ZIP do người dùng tự lưu lên Drive.
- **Người dùng:** chủ dự án; sau một tuần dùng thật thì chia APK cho dưới 10 người bạn.
- **Phạm vi làm (MVP = PR-01 → PR-08):** M01–M08, M15. Gồm Outfit, Product, Slot, Wishlist/Wardrobe, chi phí, tiến độ, tìm kiếm không dấu, Quick Add bằng link, Backup/Restore an toàn, APK ký release.
- **KHÔNG làm (đợt này):** mọi mục P1/P2 (Collections, Tags, nhiều ảnh/link, Alternatives, Hotspots, Mix & Match, Duplicate Detection, lịch sử giá, collage, app lock), iOS, backend, Firebase, Drive API, telemetry. Chỉ chọn P1 sau tuần dùng thật.

## 2. Đánh giá kế hoạch
| Điểm | Nhận xét |
|---|---|
| Rõ ràng | Rất chi tiết. Có sẵn stack, bảng DB, ràng buộc, quy tắc lỗi, 54 ca kiểm thử và lộ trình theo PR. Đủ để giao cho phiên làm việc mà không phải đoán. |
| Thiếu sót / mơ hồ | (1) applicationId và minSdk chưa chốt. (2) Chưa nói rõ có điện thoại Android thật để thử không (PR-02, PR-05, PR-07B bắt buộc thiết bị thật). (3) Chưa ghi phiên bản Flutter/Drift (kế hoạch cố ý để kiểm tra lúc bắt đầu, Phiên 0 sẽ pin). (4) `pubspec.yaml`, `router.dart`, `AndroidManifest.xml` là file nhiều PR cùng sửa (cách xử lý ở mục 3). |
| Rủi ro | Backup/Restore (PR-06/07A/07B) là phần khó và dễ mất dữ liệu nhất: cần Opus review trước khi merge. `VACUUM INTO` với Drift/sqlite3 phải chứng minh sớm (PR-02). Mất keystore thì không cập nhật app được: người dùng tự tạo và cất keystore, Claude không đụng mật khẩu. |
| Đề xuất bỏ hoặc hoãn | Không bỏ gì trong MVP. Giữ nguyên quyết định của kế hoạch: cắt ảnh cơ bản chỉ đưa vào sau khi đo UX-01. CI GitHub Actions nên có ngay từ Phiên 0 (rẻ, bắt lỗi sớm). |

### Câu hỏi cần người dùng trả lời trước khi làm
> **Đã trả lời 2026-12-06:** (1) `io.github.tranconganh01a` → applicationId `io.github.tranconganh01a.outfitvault`; (2) minSdk 26; (3) có điện thoại Android thật; (4) keystore: người dùng tự tạo ở E2.
1. **applicationId:** đề xuất `io.github.tranconganh01a.outfitvault` (theo tên GitHub; sau khi phát hành thì không đổi được). Đồng ý hay dùng tên khác?
2. **minSdk:** đề xuất **26 (Android 8.0)**, phủ gần hết điện thoại đang dùng. Máy của bạn và bạn bè có máy nào cũ hơn Android 8 không?
3. **Thiết bị thật:** bạn có điện thoại Android để bật USB debugging không? Hãng gì, Android mấy?
4. **Keystore release:** bạn tự tạo theo hướng dẫn Claude đưa ở Phase E2 và cất 2 bản (password manager + offline). Claude không nhập hay lưu mật khẩu.

## 3. Kiến trúc & thoả thuận chung
> Chốt ở đây để các phiên làm song song không lệch nhau.

- **Tech stack (đã chốt theo kế hoạch, ghi ở [ADR 0001](../adr/0001-stack.md)):** Flutter stable + Dart, Material 3; flutter_riverpod; go_router; drift + sqlite3 (cần `VACUUM INTO`), build_runner, drift_dev (schema dump); path_provider; image_picker, image (nén/EXIF); url_launcher; uuid, crypto; archive (ZIP streaming); shared_preferences (chỉ theme/UI). Kotlin MethodChannel cho SAF và Share Intent. Test: flutter_test, integration_test. Phiên bản: Phiên 0 kiểm tra pub.dev rồi pin trong `pubspec.lock`.
- **Máy hiện tại:** đã có Flutter (`C:\src\flutter`), Android SDK, Java. `adb` chưa có trong PATH (nằm trong `platform-tools` của SDK); Phiên 0 kiểm tra bằng `flutter doctor`.
- **Cấu trúc database:** đúng mục 7 của kế hoạch. Các bảng MVP: outfits, media_assets, outfit_images, products, product_images, product_links, outfit_slots, slot_options, categories, app_settings, dataset_meta. Có trigger data_revision trên mọi bảng nghiệp vụ. Tên cột, ràng buộc và index lấy nguyên văn mục 7.2–7.4. **Chủ sở hữu schema: Phiên A.** Phiên khác cần đổi schema thì nhắn phiên chính.
- **Contract giữa các phiên (không có HTTP API, chỉ có interface Dart):**

| Contract | File | Chủ | Ai dùng |
|---|---|---|---|
| Drift database, DAO, migration, trigger | `lib/core/database/` | A | B, C, D |
| `DatasetPaths` (đường dẫn dataset, media, staging, export_tmp, control/) | `lib/core/storage/dataset_paths.dart` | A | B, D |
| `MediaStore.importImage(source) → mediaId`, `GcController.pause/resume` | `lib/core/storage/` | A | B, C, D |
| `DocumentBridge.copyFileToUri / copyUriToFile` (MethodChannel `outfitvault/document`) | `lib/core/platform/document_bridge.dart` + `DocumentBridge.kt` | A | D |
| `ShareIntentBridge` (MethodChannel `outfitvault/share`) | `lib/core/platform/share_bridge.dart` + `ShareIntentBridge.kt` | C | C |
| `OutfitRepository`, `ProductRepository` (mục 6.4 kế hoạch) | `lib/features/outfits/`, `lib/features/products/` | B | C, D (chỉ đọc số lượng) |
| `BackupService` (export, inspect, restore) | `lib/features/backup/` | D | Settings (B gọi) |
| `normalizeSearchKey()` (map đ→d), `suggestProductName()` | `lib/core/utils/` | B | C |

- **Cấu trúc thư mục dự án** (theo mục 6.3 kế hoạch và hướng dẫn Flutter):
```
outfitvault/
├── CLAUDE.md  README.md  analysis_options.yaml  pubspec.yaml  pubspec.lock  .editorconfig
├── .claude/settings.json            # PostToolUse: dart format + flutter analyze file vừa sửa
├── .githooks/pre-commit             # dart format --set-exit-if-changed + analyze
├── .github/workflows/ci.yml         # pub get → format check → analyze → test → build apk debug
├── android/app/src/main/
│   ├── AndroidManifest.xml          # allowBackup=false, share intent-filter, FileProvider
│   └── kotlin/io/github/<ns>/outfitvault/
│       ├── MainActivity.kt
│       ├── DocumentBridge.kt        # (A) chỉ copy file local ↔ content URI
│       └── ShareIntentBridge.kt     # (C)
├── lib/
│   ├── main.dart
│   ├── app/            app.dart · router.dart · bootstrap.dart · theme/      (B)
│   ├── core/
│   │   ├── database/   tables, DAO, migrations, triggers                     (A)
│   │   ├── storage/    dataset_paths, media_store, thumbnails, gc            (A)
│   │   ├── platform/   document_bridge (A) · share_bridge (C)
│   │   ├── errors/     thông báo lỗi dễ hiểu (NFR-11)                        (B)
│   │   ├── utils/      search_key, url validate, tên gợi ý                   (B)
│   │   └── widgets/    widget dùng chung                                     (B)
│   └── features/
│       ├── outfits/  products/  wishlist/  wardrobe/  search/  settings/     (B)
│       ├── quick_add/                                                        (C)
│       └── backup/                                                           (D)
│       (mỗi feature: CLAUDE.md, domain/ data/ presentation/ — chỉ tạo lớp khi cần)
├── drift_schemas/                   # schema dump theo version (A)
├── test/  integration_test/
└── docs/
```
- **File dễ đụng nhau giữa các phiên:**
  - `pubspec.yaml`: Phiên 0 thêm sẵn toàn bộ dependency MVP ở trên. Phiên sau cần thêm package thì ghi vào log và merge lần lượt.
  - `lib/app/router.dart`: B làm chủ. C thêm route `/quick-add`, D thêm `/settings/backup` và `/settings/restore-preview`, mỗi bên chỉ thêm ở khối đánh dấu `// routes: <phiên>`.
  - `AndroidManifest.xml`: Phiên 0 đặt `allowBackup=false`, data extraction rules, bỏ INTERNET khỏi manifest main. C thêm intent-filter share. D thêm FileProvider. Mỗi bên sửa khối riêng.
  - `MainActivity.kt`: A tạo và đăng ký channel `document`; C chỉ thêm 1 dòng đăng ký channel `share`.
  - `lib/core/database/`: chỉ A sửa. Bảng/cột mới phải qua phiên chính.

## 4. Các phiên (session)
> Mỗi phiên là một mảng việc (giao diện, backend, ghép nối...). Không tách một mảng thành nhiều phiên; việc lớn trong một phiên thì chia phase bên trong phiên đó (mục 5).

- **Git/GitHub:** có · Nhánh chính: `main` · Repo: `https://github.com/TranCongAnh-01A/outfitvault` (private)
- **Hạn mức lúc phân tích:** tuần 3%, 5 giờ 10%, nên cho phép chạy song song bằng worktree.
- **Skill/plugin (cập nhật 2026-12-06 18:00):** đã cài 9 skill chính chủ của đội Flutter (`flutter/agent-plugins`) và đội Dart (`dart-lang/skills`) vào kho, đã bật cho dự án. Plugin `mattpocock-skills` (→ `tdd`) cho các phiên có logic dữ liệu. Không bật `impeccable`/`hallmark` vì hai cái này dành cho web. Viết tắt: **arch** = `flutter-apply-architecture-best-practices`, **unit** = `dart-add-unit-test`, **lint** = `dart-run-static-analysis`, **pubfix** = `dart-resolve-package-conflicts`, **route** = `flutter-setup-declarative-routing`, **layout** = `flutter-build-responsive-layout` + `flutter-fix-layout-issues`, **wtest** = `flutter-add-widget-test`, **itest** = `flutter-add-integration-test`.

| Phiên | Mảng việc | Model (lý do) | Skill/plugin (lý do) | Nhánh (lý do) | Chạy song song với | File/khu vực được sửa | Số phase |
|---|---|---|---|---|---|---|---|
| 0 | Setup: scaffold, công cụ kiểm tra, CI, CLAUDE.md | Sonnet, medium (việc theo checklist) | — | `main` (chạy một mình, là nền cho mọi phiên) | Không | toàn repo (lần đầu) | 1 |
| A | Lớp dữ liệu: Drift schema, media/ảnh, dataset, GC, DocumentBridge, PoC snapshot | Sonnet, medium (schema đã thiết kế sẵn trong spec) | plugin `mattpocock-skills` → tdd; skill (kho) arch, unit, lint, pubfix (drift/sqlite3 vướng phiên bản) | `feat/data` (song song với B1, rủi ro dữ liệu) | B (phase B1) | `lib/core/database/`, `lib/core/storage/`, `lib/core/platform/document_bridge.dart`, `DocumentBridge.kt`, `MainActivity.kt`, `drift_schemas/`, test tương ứng | 3 |
| B | App và tính năng: shell/theme/tab, Outfit, Product, Slot, Wishlist/Wardrobe, chi phí, tìm kiếm, Settings | Sonnet, medium (CRUD + UI từ spec rõ) | plugin `mattpocock-skills` → tdd; skill (kho) arch, route, layout, wtest, unit, lint | `feat/app` (lớn, song song với A rồi D) | A (lúc B1), D (lúc B2–B3) | `lib/app/`, `lib/core/{errors,utils,widgets}/`, `lib/features/{outfits,products,wishlist,wardrobe,search,settings}/`, test tương ứng | 3 |
| C | Quick Add: share intent Android + form thêm nhanh | Sonnet, medium | plugin `mattpocock-skills` → tdd; skill (kho) unit, wtest, lint | `feat/quick-add` | D | `ShareIntentBridge.kt`, `lib/core/platform/share_bridge.dart`, `lib/features/quick_add/`, khối share trong manifest, khối route quick-add | 1 |
| D | Backup & Restore: ZIP, manifest, SAF, restore, journal, recovery | Sonnet, **high** (phần dễ mất dữ liệu nhất); review cuối do **Opus phiên chính** | plugin `mattpocock-skills` → tdd; skill (kho) unit, itest, lint | `feat/backup` (rủi ro cao, song song với B/C) | B (B2–B3), C | `lib/features/backup/`, khối FileProvider trong manifest, khối route backup, test/integration_test backup | 3 |
| E | Kiểm chứng và phát hành MVP (PR-08) | Sonnet, medium; Opus phiên chính duyệt checklist cuối | skill (kho) itest, wtest, lint; skill (kho) `writing-guidelines` cho README | `main` (sau khi mọi nhánh đã merge) | Không | README, tài liệu cài đặt, cấu hình signing (không chứa bí mật), sửa lỗi nhỏ được phiên chính cho phép | 2 |

**Merge:** mỗi nhánh merge vào `main` sau khi phase cuối của nó đã kiểm tra xong và người dùng đồng ý. Phiên D: Opus phiên chính review trước rồi mới merge.

## 5. Phase trong từng phiên
> Việc ngắn: 1 phase, làm liền. Việc lớn: chia phase; xong mỗi phase thì cập nhật docs (mục "Khi xong phase") rồi mới sang phase sau, vẫn trong cùng phiên.
> **Khi xong mỗi phase (áp dụng cho mọi phase):** đánh dấu ✅ các ô trong file này, ghi `docs/log/log_YYYYMMDD_<phiên>.md`, commit trên nhánh của phiên (hỏi trước khi push). `PROJECT_CONTEXT.md` + `INDEX.md` do phiên chính cập nhật.

### Phiên 0: Setup (nhánh `main`)

#### 📍 Phase 0.1: Khởi tạo dự án và lớp an toàn
- **Việc:**
  - [x] ✅ `flutter doctor`; ghi lại phiên bản Flutter/Dart/AGP/JDK và có thiết bị/emulator không.
  - [x] ✅ `flutter create --org io.github.tranconganh01a --project-name outfitvault --platforms android .` ngay tại thư mục gốc (giữ `docs/`). Đặt minSdk = 26.
  - [x] ✅ Thêm dependency MVP (mục 3) với phiên bản ổn định mới nhất trên pub.dev; `flutter pub get`.
  - [~] ⚠️ (thiếu `.claude/settings.json` và `git config core.hooksPath`, bị chặn quyền; các file còn lại xong) `flutter_lints` + `analysis_options.yaml`, `.editorconfig`, `.githooks/pre-commit`, `.claude/settings.json` (PostToolUse format/analyze), `.github/workflows/ci.yml`.
  - [x] ✅ Bổ sung `.gitignore`: `.claude/skills/`, `.claude/gateguard.local.json`, `.claude/worktrees/`, `drift` generated nếu cần.
  - [x] ✅ Manifest: `allowBackup="false"` + data extraction rules loại trừ toàn bộ; manifest main không có INTERNET.
  - [x] ✅ Một smoke test pass; `flutter analyze`, `flutter test`, `flutter build apk --debug` đều xanh.
  - [x] ✅ Viết `CLAUDE.md` gốc, `docs/ARCHITECTURE.md`, `docs/outfitvault_setup.md` từ những gì đã thật sự có.
- **Xong khi (kiểm tra được):** analyze/test/build debug đều pass; app mặc định chạy được trên emulator hoặc máy thật (có ảnh chụp hoặc output); CI file có sẵn; commit đầu trên `main`.

### Phiên A: Lớp dữ liệu (nhánh `feat/data`) — PR-02

#### 📍 Phase A1: Drift schema và dataset
- **Việc:**
  - [x] ✅ Bảng MVP, FK, CHECK, index, partial unique index (mục 7.2–7.4); `PRAGMA foreign_keys=ON` mỗi connection; WAL.
  - [x] ✅ Trigger data_revision trên mọi bảng nghiệp vụ (mục 7.6); seed dataset_meta id=1, categories mặc định.
  - [x] ✅ Schema dump version 1 bằng drift_dev vào `drift_schemas/`; khung test migration.
  - [x] ✅ `DatasetPaths` + `control/active_dataset.json` (đọc/ghi atomic); mở DB theo dataset đang hoạt động.
  - [x] ✅ Test: ràng buộc, cascade/set null, trigger tăng revision cho insert/update/delete (một phần T44).
- **Xong khi:** `flutter test` pass các test schema/trigger; schema dump có trong repo.

#### 📍 Phase A2: Ảnh và vòng đời media
- **Việc:**
  - [x] ✅ `MediaStore`: nhận ảnh từ picker → staging → kiểm tra decode → áp EXIF orientation, bỏ GPS → quy tắc JPEG/PNG (mục 8) → rename tên UUID → trả mediaId để caller commit DB.
  - [x] ✅ Thumbnail 320–480px theo nhu cầu trong `cache/thumbnails/`, xử lý ngoài UI isolate.
  - [x] ✅ GC media hết tham chiếu + `GcController.pause/resume`; dọn orphan khi khởi động.
  - [x] ✅ Test vòng đời ảnh (T15, T51), GC không xóa ảnh đang được tham chiếu.
- **Xong khi:** test pass; xóa ảnh nguồn không mất ảnh local (thử tay trên thiết bị). *(Test tự động ✅; thử tay trên thiết bị gộp vào A3.)*

#### 📍 Phase A3: DocumentBridge và bản thử snapshot (PoC)
- **Việc:**
  - [x] ✅ `DocumentBridge.kt` + Dart wrapper: `copyFileToUri`, `copyUriToFile` (streaming, xử lý cancel/null URI/lỗi quyền).
  - [x] ✅ Hàm `snapshotTo(path)` bằng `VACUUM INTO`; thử trong lúc đang có thao tác ghi song song (T19).
  - [x] ✅ Màn hình debug ẩn (chỉ bản debug): 1 Outfit + vài ảnh → snapshot → ZIP thô → khôi phục vào dataset thử; ghi kích thước/thời gian.
  - [~] ⚠️ (chưa có máy thật cắm vào; đã thử SAF khứ hồi trên emulator, Drive chưa biết) Thử picker trên điện thoại thật: ghi nhận Drive có trong picker không, fallback local.
- **Xong khi:** PoC khôi phục đủ dữ liệu và ảnh; kết quả `VACUUM INTO` + Drive picker ghi vào log. **Nếu `VACUUM INTO` không chạy được: dừng, nhắn phiên chính** (ảnh hưởng thiết kế Phiên D).

### Phiên B: App và tính năng (nhánh `feat/app`) — PR-01 (UI) + PR-03 + PR-04

#### 📍 Phase B1: App shell (chạy song song với A)
- **Việc:**
  - [x] ✅ Design tokens Light/Dark (mục 5.1), theme M3, chọn Light/Dark/System lưu shared_preferences.
  - [x] ✅ go_router + 3 tab `Bộ đồ | Muốn mua | Đã có`, Settings từ góc trên, empty states (`Tạo bộ đồ đầu tiên` / `Khôi phục bản sao lưu`).
  - [x] ✅ `core/errors` (thông báo lỗi tiếng Việt dễ hiểu), `core/utils` (normalizeSearchKey có đ→d, validate URL http/https, suggestProductName theo hostname) + unit test (T04, T14, T52).
- **Xong khi:** app mở offline, chuyển tab/đổi theme được; test utils pass. Chưa có màn hình P1.

#### 📍 Phase B2: Outfit, Product, Slot (sau khi A1–A2 đã merge vào `main`; rebase `feat/app`)
- **Việc:**
  - [x] ✅ OutfitRepository/ProductRepository qua DAO của A, giới hạn MVP (1 ảnh/Outfit, 1 ảnh + 1 link/Product, 1 món chính/Slot).
  - [x] ✅ Thư viện lưới 2 cột, tạo Outfit từ 1 ảnh, tên mặc định, yêu thích, xem ảnh toàn màn hình, sửa/xóa.
  - [x] ✅ Product: tạo/sửa/xóa/ẩn, `Đang dùng trong N bộ đồ`, `Tạo bản sao`, mở/copy link.
  - [x] ✅ Slot: thêm/xóa/sắp xếp, mặc định bắt buộc, menu đổi bắt buộc; chọn Product có sẵn hoặc mới.
  - [~] ⚠️ (test xong, chưa đo UX-01 trên người dùng thật) Test T01–T08, T38, T40, T50; đo UX-01 để quyết định có cắt ảnh hay không (ghi log, báo phiên chính).
- **Xong khi:** lưu được một bộ hoàn chỉnh offline; 1 Product dùng chung nhiều Outfit; xóa Outfit không xóa Product/ảnh đang dùng.

#### 📍 Phase B3: Sở hữu, chi phí, tìm kiếm, Settings
- **Việc:**
  - [x] ✅ purchase_status tách is_archived; Wishlist/Wardrobe là query; công tắc xem món ẩn.
  - [x] ✅ Tổng giá tham khảo/còn muốn mua/đã đặt, khử trùng Product ID, phân biệt null/0; tiến độ + Ready to Wear (T09, T11, T12, T37, T43, T47).
  - [x] ✅ Tìm kiếm qua search_key, lọc danh mục/trạng thái/giá đã biết, sửa tên nhanh.
  - [x] ✅ Settings: theme, phiên bản app + schema, dung lượng, dọn thumbnail; chừa chỗ cho mục Sao lưu (D gắn vào).
- **Xong khi:** đổi sở hữu một lần thì mọi Outfit cập nhật; ẩn món không mất sở hữu; test pass. Merge `feat/app` sau khi người dùng duyệt.

### Phiên C: Quick Add (nhánh `feat/quick-add`) — PR-05 (bắt đầu sau khi B2 đã merge)

#### 📍 Phase C1: Nhận link chia sẻ và form thêm nhanh
- **Việc:**
  - [x] ✅ Intent-filter ACTION_SEND text/plain; `ShareIntentBridge.kt` xử lý cold/warm start, tiêu thụ Intent, bỏ qua `FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY`.
  - [x] ✅ draftId (UUID) trong saved state; bảng draftId đã dùng **ngoài dataset** (metadata thiết bị, có TTL) làm khóa idempotent.
  - [x] ✅ Form `/quick-add`: tách URL (chọn 1 nếu có nhiều), Outfit gần đây + Slot hoặc lưu riêng, ảnh/tên/giá tùy chọn, khóa nút khi đang lưu; dán link thủ công.
  - [~] ⚠️ (test T16, T16b, T45, T52 xong; thử tay cold/warm/Recents trên emulator, chưa có máy thật; chưa đo UX-02/03 trên người dùng thật) Test T16, T16b, T45 (unit cho logic draftId, thử tay cold/warm/Recents trên máy thật); đo UX-02/03.
- **Xong khi:** link chia sẻ mở đúng form, lưu một lần, không trùng khi mở lại từ Recents.

### Phiên D: Backup & Restore (nhánh `feat/backup`) — PR-06 + PR-07A + PR-07B (bắt đầu sau khi A đã merge)

#### 📍 Phase D1: Tạo bản sao lưu (PR-06)
- **Việc:**
  - [x] ✅ Operation mutex + GC pause (luôn bật lại GC kể cả khi lỗi); `VACUUM INTO` qua `snapshotTo` của A; đọc revision R từ snapshot.
  - [x] ✅ Manifest (mục 9.3), SHA-256 streaming, ZIP `.partial` (SQLite DEFLATE, media STORE), kiểm tra rồi rename.
  - [x] ✅ `ACTION_CREATE_DOCUMENT` qua DocumentBridge; FileProvider + Share Sheet; `export_marker.json` chỉ ghi sau khi stream đóng thành công.
  - [x] ✅ Màn hình `/settings/backup` (số lượng, lần xuất gần nhất, trạng thái chưa sao lưu).
  - [x] ✅ Test T19, T20, T22, T33, T41, T44, T48, T49 (host + emulator); T21 (Drive thật) 🔄 chưa thử, cần điện thoại thật.
- **Xong khi:** ZIP đủ DB/ảnh, không có temp/cache/đường dẫn tuyệt đối; hủy hoặc lỗi ghi thì không ghi marker.

#### 📍 Phase D2: Khôi phục cơ bản và migration (PR-07A)
- **Việc:**
  - [x] ✅ Inspect: format, version, minAppVersion, manifest, hash, archive safety (mục 9.6: whitelist path, giới hạn kích thước/entries).
  - [x] ✅ (migration chưa có vì mới schema v1; version cũ bị từ chối) So `sqlite_master` với schema dump; `integrity_check`, `foreign_key_check`; migration chỉ trên staging.
  - [x] ✅ Preview `/settings/restore-preview` gắn với operation token + bytes staging đã xác minh.
  - [x] ✅ Restore vào datasetId mới, đổi `active_dataset.json` atomic, ghi `restore_info.json`, reload Riverpod/router.
  - [x] ✅ Test T23–T29, T36, T42.
- **Xong khi:** roundtrip trên bản cài sạch khớp snapshot; backup hỏng hoặc version mới hơn bị từ chối mà dữ liệu hiện tại không đổi.

#### 📍 Phase D3: Recovery và fault injection (PR-07B)
- **Việc:**
  - [x] ✅ `operation_journal.json` (old/new datasetId, giai đoạn); khi khởi động thì hoàn tất hoặc rollback.
  - [x] ✅ Debug flag dừng tại từng giai đoạn; kịch bản kill bằng `adb shell am kill` / force stop (thủ công, ghi kết quả).
  - [x] ✅ Fault injection: DB staging hỏng, hết chỗ, hủy, mất mạng khi đọc URI Drive (T30–T32).
  - [x] ✅ Dọn dataset cũ theo chính sách sau khi restore thành công.
- **Xong khi:** kill app ở bất kỳ giai đoạn nào đều kết thúc ở đúng một dataset nguyên vẹn. Sau đó **Opus phiên chính review** toàn bộ `feat/backup` rồi mới merge.

### Phiên E: Kiểm chứng và phát hành (nhánh `main`) — PR-08 (sau khi A, B, C, D đã merge)

#### 📍 Phase E1: Kiểm chứng end-to-end
- **Việc:**
  - [x] Chạy toàn bộ ca P0 mục 14 (tự động + thủ công trên máy thật), dark mode, text scale lớn (T35). ✅ tự động + emulator xong; ⏳ máy thật còn lại (xem review mục 4)
  - [x] Đo hiệu năng NFR-02/03 với bộ dữ liệu thử; đo UX-01..05 (T46). ✅ NFR-02/03 đã đo; ⏳ UX-01..05 chờ người dùng (cách đo ở review mục 6)
  - [x] Rà thông báo lỗi theo NFR-11; dọn temp/orphan. ✅
- **Xong khi:** bảng kết quả kiểm thử ghi vào `docs/review/outfitvault_mvp_review_YYYYMMDD.md`.

#### 📍 Phase E2: Build release và tài liệu
- **Việc:**
  - [x] Hướng dẫn người dùng tự tạo keystore + `key.properties` (không commit); cấu hình signing trong Gradle đọc từ `key.properties`. ✅ (setup mục 10; keystore thật do người dùng tạo)
  - [x] `flutter build apk --release`; kiểm tra không có INTERNET, Auto Backup tắt (`aapt dump permissions`, T54). ✅ không INTERNET, allowBackup=0
  - [x] Cài đè bản release giữ dữ liệu (T34); khôi phục từ file ngoài sandbox. ✅ trên emulator (khóa debug); ⏳ thử lại với khóa thật
  - [x] README (portfolio), README cho bạn bè (cài đặt, Play Protect, sao lưu), SHA-256 của APK, hướng dẫn chuyển máy. ✅ (SHA-256: tính lúc phát hành, setup mục 10.3)
- **Xong khi:** mục 16 của kế hoạch đều đạt; phiên chính duyệt checklist; bắt đầu tuần dùng thật.

## 6. Thứ tự bắt đầu
1. **Phiên 0** trước, chạy một mình trên `main`. Cần trả lời câu hỏi 1–2 (applicationId, minSdk) trước khi chạy.
2. Sau khi Phiên 0 được kiểm tra: **Phiên A** (`feat/data`) và **Phiên B** (chỉ phase B1, `feat/app`) chạy song song bằng worktree.
3. A xong và merge xong: **B** làm tiếp B2–B3, **D** (`feat/backup`) bắt đầu song song.
4. B2 merge xong: **C** (`feat/quick-add`) chạy song song với phần còn lại của D.
5. D xong: Opus phiên chính review rồi merge. Mọi nhánh đã merge thì làm **Phiên E**.
6. Sau E: tuần dùng thật → chọn P1 bằng một bản phân tích mới.

## 7. Ghi chú
- Nếu hạn mức tuần vượt 50% thì bỏ chạy song song, làm lần lượt 0 → A → B → C → D → E.
- Không đưa ảnh cá nhân, DB hay file backup thật lên Git.
- Phiên nào gặp vấn đề với kế hoạch (ví dụ `VACUUM INTO` lỗi, Drive không có trong picker trên mọi máy) thì nhắn phiên chính, không tự đổi thiết kế.
