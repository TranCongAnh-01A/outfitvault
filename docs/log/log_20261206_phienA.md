## Log mới nhất của file này là: Phiên A (cập nhật theo từng phase, xem mục Phase mới nhất ở cuối)

# Log Phiên A (Lớp dữ liệu) — Ngày 2026-12-06

> Nhánh thật: `claude/data-f3f260` (tên do công cụ worktree đặt, thay cho `feat/data` trong bản phân tích). Phiên phụ, chạy song song với Phiên B.
> Skill đã bật: flutter-apply-architecture-best-practices, dart-add-unit-test, dart-run-static-analysis, dart-resolve-package-conflicts. Plugin `mattpocock-skills` (tdd) đã bật ở cấp local nhưng chỉ có hiệu lực từ phiên mới → phiên này làm TDD theo cách thường (viết test cùng lúc với code).

---

## Phiên 1 — Phase A1: Drift schema và dataset

### Tóm tắt công việc

> `feat: schema Drift v1, trigger data_revision, DatasetPaths và active_dataset.json`

- `lib/core/database/schema.drift`: 11 bảng MVP đúng mục 7.2–7.4 (FK, CHECK, index, 2 partial unique index), 30 trigger `data_revision` (insert/update/delete × 10 bảng nghiệp vụ, không có trigger trên `dataset_meta`).
- `app_database.dart`: `AppDatabase` (schemaVersion 1), seed 7 danh mục mặc định rồi mới tạo `dataset_meta` → dataset mới bắt đầu ở revision 0; `currentRevision()`.
- `connection.dart`: mở DB theo dataset (isolate nền), mỗi connection bật `foreign_keys` + WAL; `openInMemoryDatabase()` cho test.
- `drift_schemas/drift_schema_v1.json` (có trigger/index) + `test/generated_migrations/` (helper test migration).
- `lib/core/storage/dataset_paths.dart`: `DatasetPaths` (layout mục 8, kiểm tra datasetId, `resolveMedia` chặn thoát khỏi dataset) và `ActiveDatasetStore` (ghi `control/active_dataset.json` atomic: file tạm → rename; file hỏng thì báo lỗi, không tự tạo dataset mới).
- Test: ràng buộc, cascade/set null/restrict, trigger tăng revision cho mọi bảng (T44 phần DB), rollback không đổi revision, migration/schema khớp dump, DatasetPaths/active_dataset.

### Quyết định và lệch so với kế hoạch (cần phiên chính biết)
- **Pin `drift: 2.34.0` trong `pubspec.yaml`** (trước là `^2.32.0`). Lý do: `drift_dev 2.34.0` không biên dịch với drift 2.32.0 (thiếu `SqlDialect.duckdb`) và lệch API với drift 2.34.1 (thiếu `allSchemaEntities`, làm `schema dump` lỗi). `pubspec.lock` đổi theo. sqlite3 vẫn 3.1.5. Các phiên khác cần `flutter pub get` sau khi merge.
- Thêm `test/generated_migrations/**` vào `analyzer.exclude` của `analysis_options.yaml` (code sinh ra vi phạm strict-raw-types). File dùng chung, chỉ thêm 1 dòng.
- Dùng file `.drift` (thay vì class Dart) vì Dart table không diễn tả được partial index và trigger; schema dump có đủ trigger.
- File `*.g.dart` và `test/generated_migrations/` được commit vì CI không chạy build_runner.
- Chưa viết DAO riêng cho Outfit/Product: Phiên B dùng accessor sinh sẵn (`db.outfits`, `db.products`...) trong repository. `MediaDao` sẽ có ở A2.
- Không thêm package mới.
- `VACUUM INTO` đã thử nhanh trong `flutter test` (SQLite 3.51.2, WAL): chạy được trên máy dev; kiểm chứng trên Android ở A3.

### Trạng thái task
- ✅ Bảng MVP, FK, CHECK, index, partial unique index; `foreign_keys=ON` + WAL mỗi connection
- ✅ Trigger data_revision + seed dataset_meta/categories
- ✅ Schema dump v1 + khung test migration
- ✅ DatasetPaths + active_dataset.json + mở DB theo dataset
- ✅ Test ràng buộc / cascade / trigger

### Kiểm tra
- `dart format --set-exit-if-changed lib test`: sạch · `flutter analyze`: No issues found · `flutter test`: 28 test pass.

### File bị ảnh hưởng
- Tạo mới: `lib/core/database/{schema.drift,app_database.dart,app_database.g.dart,connection.dart,CLAUDE.md}`, `lib/core/storage/dataset_paths.dart`, `drift_schemas/drift_schema_v1.json`, `test/core/database/{app_database_test,migration_test}.dart`, `test/core/storage/dataset_paths_test.dart`, `test/generated_migrations/{schema,schema_v1}.dart`
- Chỉnh sửa: `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`

### Ghi chú tồn đọng cho phiên sau
- Chưa có provider Riverpod cho database (thuộc bootstrap của Phiên B; dùng `openDatasetDatabase` + `ActiveDatasetStore.readOrCreate`).

---
