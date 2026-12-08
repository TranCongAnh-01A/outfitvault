# OutfitVault — UX3-11: danh mục Váy/Đầm và Mũ (schema 1 → 2)

Ngày 2026-12-08 · phiên phụ, nhánh `claude/categories-v2-a69389` (worktree `laughing-zhukovsky-f284cf`) · log: [log_20261208_categories.md](../log/log_20261208_categories.md)

Cần phiên chính (Opus) review kỹ: migration `lib/core/database/app_database.dart` và thay đổi khôi phục `lib/features/backup/data/backup_archive_reader.dart`.

## 1. Đã làm gì

| Khu vực | Thay đổi |
|---|---|
| `app_database.dart` | `defaultCategories` 9 mục, thứ tự: Áo, Áo khoác, Quần, **Váy/Đầm** (`cat-dress`), Giày, **Mũ** (`cat-hat`), Phụ kiện, Túi, Khác. `currentSchemaVersion = 2`. `onUpgrade` chạy trong một `transaction`, bước `from < 2` → `_addDefaultCategoriesV2`. Thêm `restorableSchemaVersions = {1, 2}`. |
| `schema.drift` | Chỉ sửa comment dòng đầu. Bảng, index, trigger **không đổi**. |
| `drift_schemas/drift_schema_v2.json`, `test/generated_migrations/` | Sinh bằng đúng lệnh trong `lib/core/database/CLAUDE.md`. Phần `entities` của dump v2 giống hệt v1 (đã so). |
| `backup_archive_reader.dart` | `_checkVersions`: nhận schema trong `AppDatabase.restorableSchemaVersions`; schema lớn hơn app → `needsAppUpdate` (như cũ); schema khác ngoài tập → `unsupportedVersion`. |
| `lib/core/utils/label_match.dart` (mới) | `labelAliases` / `sameLabel`: so nhãn không dấu, và tên ghép "Váy/Đầm" khớp cả "Váy", "Đầm". |
| `slot_reuse.dart` | `sameSlotLabel` dùng `sameLabel` → áp cho chip "(đang trống)/(đã có món)", dùng lại vị trí trống, hỏi Thay/Thêm (UX4-01), đoán vị trí (`suggestedEmptySlot`) cả nhánh theo danh mục lẫn nhánh theo tên món. |
| `product_picker_screen.dart` | Ưu tiên món cùng danh mục: vị trí "Đầm"/"Váy" → `cat-dress`, "Mũ" → `cat-hat`. |
| `product_form_screen.dart` | UX4-04 điền sẵn danh mục theo nhãn vị trí bằng `sameLabel`. |
| `quick_add_screen.dart` | `_slotCategory`: vị trí không có `category_id` (người dùng gõ "Mũ") thì lấy danh mục cùng tên khi lưu món. |
| `tool/sample_data/` | Chân váy, 2 đầm → `cat-dress`; mũ lưỡi trai → `cat-hat`. |
| `CLAUDE.md` của `core/database` và `features/backup` | Ghi lịch sử schema, quyết định revision, tập schema khôi phục được. |

Không thêm package, không đổi manifest, không push.

Chip "Thêm món đồ"/"Gắn vào bộ đồ", bộ lọc Muốn mua/Đã có, dropdown Danh mục ở form món và Thêm nhanh đều đọc `categoriesProvider` (bảng `categories` theo `sort_order`), nên tự có 2 mục mới, không cần sửa.

## 2. Migration 1 → 2

```
transaction {
  DROP TRIGGER IF EXISTS trg_categories_ai; DROP TRIGGER IF EXISTS trg_categories_au;
  for (i, c) in defaultCategories:
    INSERT OR IGNORE INTO categories (id, name, sort_order, archived) VALUES (c.id, c.name, i, 0)
    UPDATE categories SET sort_order = i WHERE id = c.id AND sort_order <> i
  m.create(trgCategoriesAi); m.create(trgCategoriesAu)   -- SQL lấy từ schema.drift
}
```

- Idempotent theo id: id đã có thì giữ nguyên tên và `archived`, chỉ dời `sort_order`.
- Chỉ đụng 9 id mặc định. Danh mục id khác (app hiện chưa có UI tạo danh mục), món, vị trí, `category_id` của món/vị trí đều giữ nguyên. Món đầm/mũ người dùng đã xếp vào "Khác"/"Phụ kiện" **không** tự chuyển sang danh mục mới (không đoán thay người dùng).
- Lỗi giữa chừng → rollback, file vẫn ở `user_version = 1`, lần mở sau chạy lại.

## 3. Quyết định `data_revision`: **không đổi**

Lý do: hai dòng này là dữ liệu mặc định của app, không phải dữ liệu người dùng tạo. Bản sao lưu schema 1 ở revision R, khi khôi phục cũng được migration thêm đúng hai dòng đó, nên "dữ liệu ở R sau nâng cấp" luôn dựng lại được từ bản sao lưu ở R. Vì vậy nói "đã sao lưu" hay "vừa khôi phục, chưa có thay đổi mới" (PH-07) vẫn đúng. Nếu để revision tăng: máy đã sao lưu sẽ bị báo "có thay đổi chưa sao lưu" ngay sau khi cập nhật, dataset vừa khôi phục mất trạng thái `restoredUnchanged`, dù người dùng chưa làm gì.

Cách làm hợp lệ với trigger: **không** ghi `dataset_meta` bằng tay (không tăng, không đặt lại). Migration là bước đổi schema và trigger là một phần schema, nên bước 1→2 tạm bỏ hai trigger `trg_categories_ai/au`, ghi danh mục, rồi tạo lại trigger từ chính định nghĩa trong `schema.drift`. Tất cả nằm trong một transaction của migration, chạy trước khi app (hay bất kỳ connection nào khác) ghi gì, nên không có thay đổi của người dùng nào lọt qua lúc trigger vắng. `trg_categories_ad` không bị bỏ vì migration không xoá.

Kiểm chứng (test `migration_test.dart`):
- sau nâng cấp `data_revision` và `updated_at` bằng đúng trước nâng cấp;
- `migrateAndValidate` so schema sau nâng cấp với dump v2 (trigger có mặt, SQL giống hệt);
- sau nâng cấp, đổi tên/thêm danh mục vẫn tăng revision (+1, +2).

Rủi ro còn lại: nếu sau này có bước migration khác cũng tạm bỏ trigger, phải giữ nguyên quy tắc "chỉ cho dữ liệu mặc định của app, trong transaction, tạo lại từ `schema.drift`". Đã ghi vào `lib/core/database/CLAUDE.md`.

## 4. Sao lưu / khôi phục

| Tình huống | Hành vi | Test |
|---|---|---|
| Khôi phục file schema 1 vào app mới | Kiểm tra như cũ (schema DDL v1 = v2 nên so `sqlite_master` vẫn khớp; `user_version` = manifest = 1), áp dụng, mở dataset → migration chạy → 9 danh mục, 1 bộ đồ, 3 ảnh còn nguyên, `user_version` 2, revision = revision bản sao lưu, `loadOverview` = `restoredUnchanged`. | `restore_service_test.dart` › schema versions › "a schema 1 backup restores…" |
| File tạo bởi app mới | manifest `databaseSchemaVersion` 2, DB 9 danh mục, khôi phục lại được, revision khớp. | "a backup made by this app is schema 2…", "a schema 2 backup restores…" |
| App cũ (schema 1) gặp file schema 2 | Code app cũ: `databaseSchemaVersion (2) > currentSchemaVersion (1)` → `RestoreFailure.needsAppUpdate`: "Bản sao lưu này được tạo bởi phiên bản OutfitVault mới hơn. Hãy cập nhật ứng dụng rồi thử lại. Dữ liệu hiện tại không bị thay đổi." Từ chối trước khi mở DB, dữ liệu hiện tại giữ nguyên. Không cần sửa app cũ. | "an app that only knows schema 1 asks to be updated…" (reader với `currentSchemaVersion: 1`) |
| Tập schema khôi phục được | Mỗi version trong `restorableSchemaVersions` có DDL giống hệt version hiện tại (so `sqlite_master` từ dump). Lần đổi DDL sau, test này sẽ đỏ, buộc phải làm schema mong đợi theo version. | `migration_test.dart` › "every restorable schema has the same DDL…" |

Test T27 cũ (`databaseSchemaVersion: 2` → cần cập nhật app) đổi thành `currentSchemaVersion + 1`.

## 5. Test

- `flutter test`: **388 pass** (trước 379 trên nhánh này; +9 mới trong `categories_v2_test.dart`, + test migration/khôi phục mới). `flutter analyze`: No issues found. `dart format lib test tool`: không đổi.
- Mới: `test/core/database/migration_test.dart` (thứ tự 9 mục, giữ món/vị trí/archived, revision giữ nguyên + trigger còn chạy, idempotent theo id, không đụng id khác, DDL các schema khôi phục được); `test/features/backup/restore_service_test.dart` (4 test schema); `test/features/categories_v2_test.dart` (khớp nhãn, đoán vị trí, hộp Thêm món đồ 9 chip ở cỡ chữ 1.0 và 1.6, Gắn vào bộ đồ chip Mũ đầu tiên + điền vị trí "Mũ" sẵn có, lọc Váy/Đầm ở 1.0 và 1.6, UX4-04 từ vị trí "Mũ" ra `cat-hat` và món Mũ được ưu tiên trong bộ chọn).

## 6. Thử tay trên emulator `giank_shot` (bản release, cài đè)

Dữ liệu thật trên emulator là dataset đã khôi phục từ bản sao lưu 07/12/2026 14:48 (12 bộ đồ · 32 món · 44 ảnh, 18,1 MB).

| | Trước (app cũ) | Sau (cài đè `app-release.apk`) |
|---|---|---|
| Phiên bản cấu trúc dữ liệu | 1 | **2** |
| Dữ liệu | 12 bộ đồ · 32 món · 44 ảnh (18,1 MB) | giống hệt |
| Trạng thái sao lưu | "Đã có trong file sao lưu đó, chưa có thay đổi mới" | **giữ nguyên** |
| Danh mục (menu Danh mục ở Muốn mua) | 7 | 9, đúng thứ tự |

- Chọn lọc "Váy/Đầm": chip hiện "Váy/Đầm", 0 món (món đầm cũ của người dùng nằm ở danh mục cũ, đúng ý không tự chuyển). Ở cỡ chữ 1.6 hàng chip xuống dòng gọn, không cắt chữ.
- Bộ đồ "Bụi bặm cuối tuần" (có vị trí "Mũ" người dùng gõ, đã có món) → Thêm món đồ ở cỡ chữ 1.6: 9 chip vừa hộp, chip "Mũ (đã có món)" nhận ra vị trí sẵn có, "Váy/Đầm" chưa có vị trí.
- `key.properties` chép tạm để build release rồi xoá ngay (đã kiểm `Test-Path` = False). Không cài bản debug. Không dùng điện thoại thật.
- Emulator để lại: dữ liệu thật đã nâng cấp, cỡ chữ 1.0, giao diện Tối, app ở màn Bộ đồ. Ảnh chụp ở scratchpad của phiên, không commit (có ảnh sản phẩm Shopee).

## 7. Độ lệch với spec 4.2 (spec chỉ đọc, phiên chính ghi nhận)

Spec `docs/spec/outfitvault_spec_20261206.md` mục 4.2 bảng trường Product, dòng "Danh mục": "Áo, áo khoác, quần, giày, phụ kiện, túi, khác" (7 mục). App nay có 9 mục: thêm **Váy/Đầm** (sau Quần) và **Mũ** (sau Giày), lý do UX3-11 (dữ liệu thật có đầm, chân váy, mũ). Đề nghị phiên chính cập nhật spec hoặc ghi vào danh sách lệch spec.

## 8. Việc còn lại / ngoài phạm vi

- **Lỗi có sẵn, không thuộc UX3-11:** màn chi tiết món, hàng "Đang dùng trong N bộ đồ" + nút "Gắn vào bộ đồ" (UX4-13, `product_detail_screen.dart:558`) tràn 4,1 px ở cỡ chữ 1.6 trên màn 360 dp (bắt được trong widget test). Nên làm riêng.
- Chưa có cách chuyển hàng loạt món cũ sang danh mục mới; người dùng sửa từng món trong form.
- "Nón" (cách gọi miền Nam) chưa khớp "Mũ"; nếu cần thì thêm vào tên danh mục, ví dụ "Mũ/Nón" (đổi tên mặc định cần thêm một bước migration).

XONG: commit 11338be (code) + docs | schema 1→2 | data_revision: không đổi khi nâng cấp (tạm bỏ trigger danh mục trong transaction, tạo lại từ schema.drift; có test) | test: 388 pass | thử emulator: cài đè release lên dữ liệu thật, 9 danh mục, 12 bộ đồ · 32 món nguyên, trạng thái sao lưu giữ nguyên, gọn ở cỡ chữ 1.6 | Còn: ghi lệch spec 4.2; lỗi tràn có sẵn ở product_detail_screen.dart:558 cỡ chữ 1.6
