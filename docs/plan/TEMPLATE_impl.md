# 🛠️ KẾ HOẠCH TRIỂN KHAI: [TÊN_VIỆC]

> **Ngày:** YYYY-MM-DD HH:MM · **Phiên chính:** [model] · **Triển khai bằng:** [agent con / phiên phụ], [model], effort [mức]
> **Nhánh git:** `[nhánh]` (hoặc "không có git") · **Bật:** [skill/plugin]
> Người triển khai làm đúng file này. Chỗ nào không làm được hoặc phải làm khác: ghi vào báo cáo, không tự đổi hướng.

## 1. Mục tiêu
- **Xong khi:** [kết quả kiểm tra được, ví dụ "trang chủ hiện 4 khối, không lỗi console, mobile không vỡ"]
- **Không làm:** [những gì ngoài phạm vi]

## 2. Quyết định đã chốt
- [Quyết định + lý do ngắn; người triển khai không đổi những điểm này]

## 3. File được sửa
| File | Việc | Ghi chú |
|---|---|---|
| `...` | tạo / sửa / xoá | ... |

> Chỉ sửa các file trong bảng: mỗi dòng ghi **một** đường dẫn trong dấu backtick ở **cột đầu** (được dùng `*`, `**` và thư mục kết thúc bằng `/`). Giữ nguyên tiêu đề "## 3. File được sửa". GateGuard chốt danh sách lúc bật cổng và hỏi trước khi sửa file ngoài bảng (kể cả sửa bằng lệnh shell); khi đó nhắn phiên chính. Khi cổng bật, sửa file bằng Edit/Write.

## 4. Các bước
1. [ ] ...
2. [ ] ...
3. [ ] ...

## 5. Kiểm tra trước khi báo xong
- [ ] [lệnh test / lint / build cụ thể]
- [ ] [mở trang nào, kiểm tra gì, chụp màn hình]

## 6. Báo cáo
- Recap của wrap_up **bắt đầu bằng** dòng này, tối đa ~280 ký tự (phiên chính chỉ nhận ~400 ký tự):
  `XONG: <việc> | <n> file | KT: <ok/lỗi gì> | Khác KH: <không/có> | Còn: <không/gì> | Log: docs/log/<file>`
- Danh sách file đã đổi, lệnh đã chạy và kết quả, chỗ khác kế hoạch: ghi vào `docs/log/log_YYYYMMDD_<phiên>.md`.
