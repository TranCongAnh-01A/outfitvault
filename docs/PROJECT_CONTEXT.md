# PROJECT CONTEXT — Bối cảnh Dự án

> ⚠️ File nằm trong danh sách file tên cố định (WORKING_RULES 1.3) — **luôn ghi đè/cập nhật trực tiếp**, không đính kèm ngày tháng.

**Cập nhật lần cuối:** 2026-12-06 16:43

---

## 1. Tổng quan Dự án
- **Tên dự án:** OutfitVault
- **Thư mục:** `D:\04.Project_me\outfitvault`
- **Mục tiêu chính:** ...
- **Đối tượng người dùng:** ...
- **Trạng thái hiện tại:** Khởi động — mới tạo `docs/`, chưa có code, chờ file kế hoạch

## 2. Tech Stack
| Tầng | Công nghệ | Phiên bản | Ghi chú |
|---|---|---|---|
| Frontend | App di động (dự kiến; stack do người dùng chọn — chờ xác nhận) | ... | Xác nhận trong bản phân tích |
| Backend | ... | ... | ... |
| Database | ... | ... | ... |
| DevOps/Hạ tầng | ... | ... | ... |

## 3. Kiến trúc Tổng quan
- **Mô hình kiến trúc:** (VD: Clean Architecture, MVVM, BLoC, Microservices...)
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
| Module | Mô tả | Trạng thái |
|---|---|---|
| ... | ... | ... |

## 7. Liên kết Liên quan
- Xem thêm tại [Bản đồ tài liệu](./INDEX.md)
- Rule cục bộ: [./LOCAL_RULE.md](./LOCAL_RULE.md)
