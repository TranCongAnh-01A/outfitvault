# PROJECT CONTEXT — Bối cảnh Dự án

> ⚠️ File nằm trong danh sách file tên cố định (WORKING_RULES 1.3) — **luôn ghi đè/cập nhật trực tiếp**, không đính kèm ngày tháng.

**Cập nhật lần cuối:** 2026-12-06 17:10

---

## 1. Tổng quan Dự án
- **Tên dự án:** OutfitVault
- **Thư mục:** `D:\04.Project_me\outfitvault`
- **Mục tiêu chính:** App Android local-first lưu bộ phối đồ (ảnh mẫu) với món đồ dùng chung, link mua, trạng thái Muốn mua/Đã đặt/Đã có; sao lưu bằng file ZIP lên Drive do người dùng tự chọn. Đặc tả: [spec](./spec/outfitvault_spec_20261206.md)
- **Đối tượng người dùng:** Chủ dự án; sau một tuần dùng thật thì chia APK cho dưới 10 người bạn
- **Trạng thái hiện tại:** Đã phân tích kế hoạch ([analysis](./plan/outfitvault_analysis_20261206.md)); chưa có code; tiếp theo là Phiên 0 Setup

## 2. Tech Stack
| Tầng | Công nghệ | Phiên bản | Ghi chú |
|---|---|---|---|
| App | Flutter stable + Dart, Material 3, chỉ Android | pin ở Phiên 0 | [ADR 0001](./adr/0001-stack.md) |
| State / điều hướng | flutter_riverpod, go_router | pin ở Phiên 0 | |
| Database | drift + sqlite3 (VACUUM INTO), drift_dev | pin ở Phiên 0 | local-first, trigger data_revision |
| Native | Kotlin MethodChannel (SAF, Share Intent) | — | |
| Backend / DevOps | Không backend; GitHub Actions CI; APK phát tay | — | |

## 3. Kiến trúc Tổng quan
- **Mô hình kiến trúc:** Local-first, feature-first (`lib/core/` + `lib/features/<feature>/`), Riverpod controllers → repositories → Drift/ảnh local
- **Sơ đồ luồng chính** *(khuyến khích dùng Mermaid)*:
```mermaid
flowchart LR
    A[Client] --> B[API Gateway]
    B --> C[Service Layer]
    C --> D[(Database)]
```

## 4. Ràng buộc Kỹ thuật & Nghiệp vụ
- Ràng buộc kỹ thuật: ...
- **Git/GitHub (2026-12-06):** có git; remote `https://github.com/TranCongAnh-01A/outfitvault.git` (private); nhánh mặc định `main`. Các phiên song song/lớn sẽ có nhánh riêng `feat/<khu-vực>` theo bản phân tích.
- Ràng buộc nghiệp vụ: ...
- Các quy định đặc thù (pháp lý, bảo mật ngành, v.v.): ...

## 5. Quy ước Đặt tên & Cấu trúc Thư mục
```
project-root/
├── src/ (hoặc lib/)
├── docs/
├── tests/
└── ...
```

## 6. Danh sách Module/Tính năng Chính
| Module | Mô tả | Phiên | Trạng thái |
|---|---|---|---|
| Foundation (M01) | Scaffold, công cụ kiểm tra, CI | 0 | Chưa làm |
| Lớp dữ liệu (M01) | Drift schema, ảnh, dataset, GC, DocumentBridge | A | Chưa làm |
| Outfits/Products/Slots (M02–M04) | CRUD, dùng chung món | B | Chưa làm |
| Wishlist/Wardrobe, tìm kiếm, Settings (M05, M06, M15) | Sở hữu, chi phí, search không dấu | B | Chưa làm |
| Quick Add (M08) | Share intent text/plain | C | Chưa làm |
| Backup & Restore (M07) | ZIP, SAF, restore, recovery | D | Chưa làm |
| Phát hành MVP | Kiểm chứng, APK release, README | E | Chưa làm |

## 7. Liên kết Liên quan
- Xem thêm tại [Bản đồ tài liệu](./INDEX.md)
- Rule cục bộ: [./LOCAL_RULE.md](./LOCAL_RULE.md)
