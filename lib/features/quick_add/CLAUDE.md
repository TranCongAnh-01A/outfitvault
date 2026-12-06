# lib/features/quick_add — hướng dẫn (Phiên C)

Nhận link chia sẻ (`ACTION_SEND text/plain`) và form `/quick-add`. Spec 4.6 là chuẩn.

## Luồng
`ShareIntentBridge.kt` (plugin Flutter, channel `outfitvault/share`) → `ShareBridge.takePending()` (`lib/core/platform/share_bridge.dart`) → `OutfitVaultApp` (`lib/app/app.dart`) push `/quick-add` với `SharePayload{draftId,text}` → `QuickAddScreen` → `QuickAddService.save` → `ProductRepository.create(attachToSlotId)`.

## Quy tắc
- Không tự tạo Product, không mở URL khi nhận Intent; chỉ ghi khi nhấn Lưu, nút khóa lúc đang lưu.
- Kotlin: mỗi Intent hợp lệ có `draftId` mới; tiêu thụ ngay (`setIntent(Intent())` + cờ trong saved state); bỏ Intent `FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY`; chỉ nhận `text/plain`, tối đa 20.000 ký tự.
- `draftId` là khóa idempotent: `QuickAddDraftStore` (`control/quick_add.json`, ngoài dataset, không backup, TTL 30 ngày). Product đã bị xóa thì cho lưu lại. Cùng URL nhưng share mới (draftId mới) vẫn tạo biến thể.
- Chỉ lấy URL http/https (`extractHttpUrls`); nhiều URL thì cho chọn một.
- Ghi DB chỉ qua `ProductRepository`; gắn Slot nằm trong cùng transaction với tạo Product.
- Nhập tay: nút "Thêm nhanh bằng link" trên thanh trên của shell mở `/quick-add` không có share.
