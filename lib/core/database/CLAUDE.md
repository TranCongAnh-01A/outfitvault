# lib/core/database — hướng dẫn (chỉ Phiên A sửa)

Drift database của một dataset. Schema nằm trong `schema.drift` (bảng, CHECK, index, partial unique index, trigger `data_revision`); `app_database.dart` chứa migration + seed; `connection.dart` mở DB.

## Quy tắc
- Đổi schema = tăng `AppDatabase.currentSchemaVersion` + bước trong `onUpgrade` + schema dump mới + test migration + kiểm tra backup/restore (LOCAL_RULE B). Phiên khác cần đổi schema thì nhắn phiên chính.
- Không tăng `data_revision` bằng tay. Trigger làm việc đó; seed `dataset_meta` luôn đặt sau seed categories để dataset mới bắt đầu ở revision 0.
- Ghi DB chỉ qua repository; UI không gọi DAO/DB trực tiếp.
- Cột tên `key` phải quote trong `.drift` (`"key"`).
- File `*.g.dart` và `test/generated_migrations/` được commit (CI không chạy build_runner).

## Lệnh
```
dart run build_runner build                 # sinh app_database.g.dart sau khi sửa schema.drift
dart run drift_dev schema dump lib/core/database/app_database.dart drift_schemas/
dart run drift_dev schema generate drift_schemas/ test/generated_migrations/
```

## Lịch sử schema
- v1: bản đầu.
- v2 (UX3-11): thêm danh mục `cat-dress` "Váy/Đầm" và `cat-hat` "Mũ", sắp lại `sort_order` các danh mục mặc định. Bảng/trigger không đổi. Bước 1→2 tạm bỏ `trg_categories_ai/au` trong cùng transaction rồi tạo lại từ `schema.drift`, nên **không đổi `data_revision`** (danh mục mặc định không phải dữ liệu người dùng; trạng thái "đã sao lưu"/"vừa khôi phục, chưa đổi" giữ nguyên). Đây là ngoại lệ có chủ đích, chỉ cho dữ liệu mặc định của app; mọi thay đổi khác vẫn để trigger đếm.
- `AppDatabase.restorableSchemaVersions`: version bản sao lưu được nhận khi khôi phục (DDL phải giống hiện tại; có test trong `migration_test.dart`).

## Phiên bản
`drift` được pin đúng `2.34.0` trong `pubspec.yaml`: `drift_dev 2.34.0` không chạy với drift 2.32.0 (thiếu `SqlDialect.duckdb`) và lệch với drift 2.34.1 (thiếu `allSchemaEntities`). Nâng cả hai cùng lúc khi pub cho phép.

## Mở DB
- `openDatasetDatabase(paths, datasetId)`: file DB trong isolate nền, bật `foreign_keys` + WAL mỗi connection.
- `openInMemoryDatabase()` cho test. Không bật extension loading.
