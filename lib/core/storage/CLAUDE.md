# lib/core/storage + lib/core/platform/document_bridge.dart — hướng dẫn (Phiên A)

Contract cho B/C/D (chỉ Phiên A sửa):

| Việc | API |
|---|---|
| Đường dẫn dataset | `DatasetPaths(root)`; dataset đang dùng: `ActiveDatasetStore(paths).readOrCreate()` rồi `openDatasetDatabase(paths, id)` |
| Nhập ảnh | `MediaStore(paths, datasetId, dao).importImage(sourcePath) → mediaId`; caller **sau đó** commit dòng `outfit_images`/`product_images` trong transaction của mình |
| Thumbnail | `ThumbnailService.thumbnailFor(mediaId, maxEdge: 360)` (không đổi `data_revision`) |
| GC | `MediaGarbageCollector.collect()` (gọi lúc khởi động, sau khi xoá Outfit/Product); backup: `await gcController.pause()` … `finally resume()` |
| Snapshot | `AppDatabase.snapshotTo(path)` + `inspectSnapshot(path)` (revision R, integrity, danh sách media) |
| SAF | `DocumentBridge`: `pickCreateDocument`, `pickOpenDocument`, `copyFileToUri`, `copyUriToFile(maxBytes)`, `cancel`; lỗi là `DocumentBridgeException(DocumentFailure)` |

## Quy tắc
- Chỉ một `GcController`, một `MediaDao` cho mỗi dataset; tất cả dùng chung khi bootstrap.
- Media bất biến, tên UUID, đường dẫn tương đối `media/<uuid>.<ext>`; không tự xoá file media ngoài GC.
- Ảnh/thumbnail xử lý trong isolate nền (`Isolate.run`), không decode ảnh ở isolate UI.
- `GC` chỉ xoá đối tượng cũ hơn `grace` (10 phút) để không đụng ảnh vừa import chưa được commit.
- Không log đường dẫn/nội dung ảnh của người dùng.
- Kotlin `DocumentBridge` chỉ nhận `content:` URI và đường dẫn nằm trong thư mục dữ liệu app; không lưu URI, không xin quyền persistable.

## PoC
Mã thử Phase A3 (`poc/`) đã bị xoá ở Phiên E (không được `main.dart` tham chiếu); xem lịch sử git nếu cần.
