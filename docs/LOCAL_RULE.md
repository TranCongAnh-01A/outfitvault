# LOCAL RULE — Rule Cục bộ của Dự án

> ⚠️ File nằm trong danh sách file tên cố định (WORKING_RULES 1.3) — **luôn ghi đè/cập nhật trực tiếp**, không đính kèm ngày tháng.
> Theo `~/.claude/CLAUDE.md`, rule trong file này **được ưu tiên cao nhất**, ghi đè quy tắc chung (`WORKING_RULES.md`, CLAUDE.md chung) khi có xung đột
> (trừ các nguyên tắc an toàn/bảo mật cốt lõi vẫn giữ nguyên).

**Cập nhật lần cuối:** 2026-12-06 16:43

---

## A. Ngoại lệ / Ghi đè so với quy tắc chung
> Liệt kê rõ những điểm dự án này làm khác đi so với quy tắc chung, để AI biết đây là chủ đích chứ không phải lỗi.

| Mục quy tắc chung | Nội dung quy tắc chung | Ngoại lệ áp dụng cho dự án này | Lý do |
|---|---|---|---|
| _(VD: WORKING_RULES 1.6)_ | Comment bắt buộc Tiếng Việt | Comment bằng Tiếng Anh | Team quốc tế |

## B. Quy tắc Riêng của Dự án
- (VD: Quy ước đặt tên branch Git riêng)
- (VD: Chuẩn response API riêng)
- (VD: Thư viện bắt buộc/cấm dùng)
- (VD: Ngôn ngữ cần giao tiếp trong dự án)

## C. Ràng buộc Bảo mật Đặc thù (nếu có)
- ...

## D. Rule Con theo Module
> Rule riêng của từng module đặt trong `CLAUDE.md` của thư mục module đó (xem `docs/ARCHITECTURE.md`); mục lục tài liệu ở [INDEX.md](./INDEX.md).

## E. Ghi chú
- Nếu không có ngoại lệ nào, AI mặc định áp dụng 100% quy tắc chung.
