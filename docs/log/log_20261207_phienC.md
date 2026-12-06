# Log Phiên C — Quick Add — 2026-12-07

Nhánh thật: `claude/laughing-zhukovsky-f284cf` (worktree, thay cho `feat/quick-add`).

## Phiên 1

### Tóm tắt công việc

> `feat: Quick Add — nhận link chia sẻ Android và form /quick-add (C1)`

- Kotlin: `ShareIntentBridge.kt` là plugin Flutter (`ActivityAware`), channel `outfitvault/share`, method `takePending`, gợi ý `onShare` khi warm start. `draftId` UUID mỗi Intent; tiêu thụ Intent bằng `setIntent(Intent())` + cờ trong saved state; bỏ `FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY`; chỉ `text/plain` ≤ 20.000 ký tự. `MainActivity.kt` thêm đúng 1 dòng `flutterEngine.plugins.add(ShareIntentBridge())`. Manifest thêm intent-filter SEND text/plain.
- Dart: `lib/core/platform/share_bridge.dart`; `lib/features/quick_add/` (domain `extractHttpUrls`, data `QuickAddDraftStore` + `QuickAddService`, application providers, presentation `QuickAddScreen`); route `/quick-add` trong khối `// routes: C`.
- Form: chọn 1 link khi có nhiều, tên gợi ý theo hostname, giá/ảnh tùy chọn, Outfit (nhớ Outfit dùng lần trước) + Slot hoặc lưu riêng, khóa nút khi đang lưu; mở lại draft đã lưu thì mở Product cũ.
- Store `draftId` ở `control/quick_add.json` (ngoài dataset, không backup), TTL 30 ngày, file hỏng thì coi như rỗng.

### Thay đổi ngoài vùng của C (nhỏ, có lý do)
- `lib/app/app.dart`: `OutfitVaultApp` nhận share (takePending sau frame đầu + khi có gợi ý) và push `/quick-add`. Cần vì chỉ nơi này giữ router.
- `lib/app/shell.dart`: thêm nút "Thêm nhanh bằng link" để dán link thủ công (spec: luôn dùng được).
- `lib/features/products/data/product_repository.dart`: `create(attachToSlotId)` (gắn Slot cùng transaction) và `exists(id)`.
- `test/support/app_harness.dart`: tham số `shareBridge` để test thay bridge.
- Không thêm package. Không đổi schema/`lib/core/database`.

### Kiểm tra
- `dart format --set-exit-if-changed .`, `flutter analyze` (No issues), `flutter test` 257 pass (trước đó 242), `flutter build apk --debug` OK.
- Test mới: URL extraction; draft store (TTL, file hỏng); service — T16/T16b (cùng draftId không trùng, gọi song song gộp), T45 (cùng URL draftId mới tạo biến thể), T52 (chỉ link, tên theo hostname, không Slot), gắn Slot cùng lúc ghi; ShareBridge; widget test luồng share → form → lưu một lần, nút khóa.
- Emulator `giank_shot` (ảnh trong `screens_phienC/`): cold start từ `am start SEND` mở đúng form (`cold.png`), lưu vào thư viện (`saved.png`), Món xuất hiện ở "Muốn mua" (`wishlist.png`); kill process rồi mở lại từ Recents không mở lại form và không tạo trùng (`reopened.png`); warm start với 2 link hiện bộ chọn (`warm.png`); Back rồi mở lại từ launcher không hiện form cũ (`warm_after.png`).
- Lỗi đã gặp và sửa: `whenComplete(() => _inFlight.remove(...))` trả về chính future nên tự chờ (treo); đã đổi sang thân hàm khối.

### Trạng thái task
- ✅ C1 code + test tự động + thử tay emulator
- 🔄 Điện thoại thật: chưa cắm máy (adb chỉ thấy emulator). Cần thử chia sẻ từ Chrome/Shopee thật, cold/warm/Recents.
- 🔄 Đo UX-02 (≈15 giây) và UX-03: cần người dùng thao tác thật; emulator chỉ kiểm được luồng.

### Ghi chú tồn đọng cho phiên sau
- Chia sẻ từ app có `text/plain` kèm tiêu đề (Chrome gửi "Tiêu đề\nURL") đã xử lý bằng tách URL; chưa thử với Shopee/Lazada thật.
- Process death giữa lúc form đang mở: form không khôi phục (draft chưa lưu mất, không mất dữ liệu đã lưu).
- Slot đã có món: chọn thay sẽ ghi đè món chính (dropdown ghi "sẽ thay món hiện có").
- Outfit "Outfit – 06/12/2026 23:30" không có ảnh trên emulator là dữ liệu thử cũ, không liên quan C.
