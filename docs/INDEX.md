# INDEX — Bản đồ Tài liệu Dự án

> File này là **mục lục trung tâm**, giúp AI (và người mới) nắm nhanh toàn bộ cấu trúc tài liệu của dự án.
> ⚠️ File nằm trong danh sách file tên cố định (WORKING_RULES 1.3) — **luôn ghi đè/cập nhật trực tiếp**, không đính kèm ngày tháng.

**Cập nhật lần cuối:** 2026-12-07 00:00

---

## 1. Tài liệu Cốt lõi (luôn phải đọc khi bootstrap)
| File | Mô tả | Link |
|---|---|---|
| Quy tắc làm việc | Cách Claude làm việc với dự án (đọc trước tiên) | [./WORKING_RULES.md](./WORKING_RULES.md) |
| Bối cảnh dự án | Mục tiêu, tech stack, ràng buộc nghiệp vụ | [./PROJECT_CONTEXT.md](./PROJECT_CONTEXT.md) |
| Rule cục bộ | Rule riêng, ưu tiên cao nhất | [./LOCAL_RULE.md](./LOCAL_RULE.md) |
| Onboarding | Tài liệu cho thành viên mới | [./ONBOARDING.md](./ONBOARDING.md) |
| Kiến trúc | Các phần của app và cách chúng nối với nhau | [./ARCHITECTURE.md](./ARCHITECTURE.md) |
| Cài đặt & chạy | Cài môi trường, chạy, test, build | [./outfitvault_setup.md](./outfitvault_setup.md) |

## 2. Rule Con theo Module
> Dự án dùng `CLAUDE.md` trong từng thư mục module (`lib/features/<feature>/CLAUDE.md`, `lib/core/<phần>/CLAUDE.md`) thay cho `local_instructions/rules/`. Các file này được tạo khi module được làm.

| File | Phạm vi áp dụng | Trạng thái |
|---|---|---|
| `CLAUDE.md` (gốc repo) | Cả dự án: lệnh chạy/test/build, bản đồ thư mục | Đã có |
| `lib/core/database/CLAUDE.md` | Schema, migration, trigger | Đã có |
| `lib/core/storage/CLAUDE.md` | Media, thumbnail, GC, dataset | Đã có |
| `lib/features/backup/CLAUDE.md` | Sao lưu/khôi phục | Đã có |

## 3. Tài liệu có ngày (không ghi đè)
| File | Ngày tạo | Ghi chú | Link |
|---|---|---|---|
| `outfitvault_spec_20261206.md` | 2026-12-06 | Đặc tả + kế hoạch của người dùng (bản 1.2, Claude chỉ đọc) | [./spec/outfitvault_spec_20261206.md](./spec/outfitvault_spec_20261206.md) |
| `outfitvault_analysis_20261206.md` | 2026-12-06 | Phân tích kế hoạch: phiên 0, A–E, phase, nhánh | [./plan/outfitvault_analysis_20261206.md](./plan/outfitvault_analysis_20261206.md) |
| `adr/0001-stack.md` | 2026-12-06 | Chọn Flutter + Riverpod + Drift | [./adr/0001-stack.md](./adr/0001-stack.md) |
| `log_20261206_phien0.md` | 2026-12-06 | Nhật ký Phiên 0 Setup | [./log/log_20261206_phien0.md](./log/log_20261206_phien0.md) |
| `log_20261206_phienA.md` | 2026-12-06 | Nhật ký Phiên A (A1–A3), kết quả `VACUUM INTO`, PoC | [./log/log_20261206_phienA.md](./log/log_20261206_phienA.md) |
| `log_20261206_phienD.md` | 2026-12-06 | Nhật ký Phiên D (D1–D3): backup, restore, recovery, thử kill | [./log/log_20261206_phienD.md](./log/log_20261206_phienD.md) |
| `outfitvault_ghep-backup_impl_20261206.md` | 2026-12-06 | Kế hoạch triển khai: ghép backup vào app (bootstrap, đổi dataset, recovery) | [./plan/outfitvault_ghep-backup_impl_20261206.md](./plan/outfitvault_ghep-backup_impl_20261206.md) |
| `log_20261206_ghep-backup.md` | 2026-12-06 | Nhật ký ghép backup vào app + 12 ảnh luồng thử | [./log/log_20261206_ghep-backup.md](./log/log_20261206_ghep-backup.md) |
| `log_20261206_phienB.md` | 2026-12-06 | Nhật ký Phiên B (B1) + ảnh màn hình | [./log/log_20261206_phienB.md](./log/log_20261206_phienB.md) |
| `log_20261207_phienC.md` | 2026-12-07 | Nhật ký Phiên C (Quick Add) + 7 ảnh luồng chia sẻ | [./log/log_20261207_phienC.md](./log/log_20261207_phienC.md) |
| `log_20261207_phienE.md` | 2026-12-07 | Nhật ký Phiên E (kiểm chứng, phát hành) | [./log/log_20261207_phienE.md](./log/log_20261207_phienE.md) |
| `outfitvault_mvp_review_20261207.md` | 2026-12-07 | Review MVP: bảng T01–T54, NFR, checklist máy thật, cách đo UX + 8 ảnh | [./review/outfitvault_mvp_review_20261207.md](./review/outfitvault_mvp_review_20261207.md) |
| `ban_be_huong_dan_cai_dat.md` | 2026-12-07 | Hướng dẫn cài đặt cho bạn bè (Play Protect, SHA-256, sao lưu, chuyển máy) | [./misc/ban_be_huong_dan_cai_dat.md](./misc/ban_be_huong_dan_cai_dat.md) |
| `outfitvault_ux_review_20261207.md` | 2026-12-07 | Báo cáo kiểm thử UX (tester khó tính): 18 vấn đề + 6 ảnh | [./review/outfitvault_ux_review_20261207.md](./review/outfitvault_ux_review_20261207.md) |
| `outfitvault_ux_fix_20261207.md` | 2026-12-07 | Kết quả sửa 18 vấn đề UX, ảnh trước/sau | [./review/outfitvault_ux_fix_20261207.md](./review/outfitvault_ux_fix_20261207.md) |
| `log_20261207_uxfix.md` | 2026-12-07 | Nhật ký phiên sửa UX | [./log/log_20261207_uxfix.md](./log/log_20261207_uxfix.md) |
| `outfitvault_ux_review2_20261207.md` | 2026-12-07 | Báo cáo UX vòng 2 (bản release, dữ liệu mẫu): kiểm lại 18 mục, 21 vấn đề mới + 14 ảnh | [./review/outfitvault_ux_review2_20261207.md](./review/outfitvault_ux_review2_20261207.md) |
| `log_20261207_ux2.md` | 2026-12-07 | Nhật ký phiên UX vòng 2 (kèm chức năng chỉnh ảnh) | [./log/log_20261207_ux2.md](./log/log_20261207_ux2.md) |
| `outfitvault_ux_fix2_20261207.md` | 2026-12-07 | Kết quả sửa UX vòng 2 (UX2-01…22), ảnh sau khi sửa | [./review/outfitvault_ux_fix2_20261207.md](./review/outfitvault_ux_fix2_20261207.md) |
| `log_20261207_uxfix2.md` | 2026-12-07 | Nhật ký phiên sửa UX vòng 2 | [./log/log_20261207_uxfix2.md](./log/log_20261207_uxfix2.md) |
| `outfitvault_ux_review3_20261207.md` | 2026-12-07 | Báo cáo UX vòng 3 (bản release, dữ liệu thật Shopee): vòng 2 đạt 21/22, 18 vấn đề mới (ảnh không đưa vào git) | [./review/outfitvault_ux_review3_20261207.md](./review/outfitvault_ux_review3_20261207.md) |
| `log_20261207_ux3.md` | 2026-12-07 | Nhật ký phiên UX vòng 3 | [./log/log_20261207_ux3.md](./log/log_20261207_ux3.md) |
| `outfitvault_ux_fix3_20261207.md` | 2026-12-07 | Kết quả sửa UX vòng 3 (17/18 + UX2-21; UX3-11 chờ quyết) | [./review/outfitvault_ux_fix3_20261207.md](./review/outfitvault_ux_fix3_20261207.md) |
| `log_20261207_uxfix3.md` | 2026-12-07 | Nhật ký phiên sửa UX vòng 3 | [./log/log_20261207_uxfix3.md](./log/log_20261207_uxfix3.md) |
| `outfitvault_ux_review4_20261207.md` | 2026-12-07 | Báo cáo UX vòng 4 (dữ liệu thật): vòng 3 đạt 17/18, 13 vấn đề mới (ảnh không đưa vào git) | [./review/outfitvault_ux_review4_20261207.md](./review/outfitvault_ux_review4_20261207.md) |
| `log_20261207_ux4.md` | 2026-12-07 | Nhật ký phiên UX vòng 4 | [./log/log_20261207_ux4.md](./log/log_20261207_ux4.md) |
| `outfitvault_ux_fix4_20261207.md` | 2026-12-07 | Kết quả sửa UX vòng 4 (UX4-01..11, 13; UX4-12 chờ máy thật), có thử tay | [./review/outfitvault_ux_fix4_20261207.md](./review/outfitvault_ux_fix4_20261207.md) |
| `log_20261207_uxfix4.md` | 2026-12-07 | Nhật ký sửa UX vòng 4 | [./log/log_20261207_uxfix4.md](./log/log_20261207_uxfix4.md) |
| `outfitvault_phone_fix_20261208.md` | 2026-12-08 | Sửa lỗi sau đợt thử điện thoại thật Xiaomi 14T (PH-01..10; PH-07 lệch chữ spec 7.6 đã duyệt; PH-08 một phần) | [./review/outfitvault_phone_fix_20261208.md](./review/outfitvault_phone_fix_20261208.md) |
| `log_20261208_phonefix.md` | 2026-12-08 | Nhật ký phiên sửa lỗi máy thật | [./log/log_20261208_phonefix.md](./log/log_20261208_phonefix.md) |
| `outfitvault_categories_v2_20261208.md` | 2026-12-08 | UX3-11: danh mục Váy/Đầm, Mũ; schema 1→2 (lệch spec 4.2 đã duyệt) | [./review/outfitvault_categories_v2_20261208.md](./review/outfitvault_categories_v2_20261208.md) |
| `log_20261208_categories.md` | 2026-12-08 | Nhật ký phiên UX3-11 | [./log/log_20261208_categories.md](./log/log_20261208_categories.md) |

## 4. Cấu trúc Thư mục Tổng quan
> 💡 **Quy hoạch tài liệu:** mỗi loại tài liệu có thư mục riêng (xem `WORKING_RULES.md` mục 1.1).
```
docs/
├── adr/                    # Quyết định kiến trúc (ADR)
│   └── 0001-stack.md
├── ARCHITECTURE.md         # Kiến trúc app
├── outfitvault_setup.md    # Cài đặt & chạy
├── audit/                  # Báo cáo kiểm toán bảo mật/hiệu năng
│   └── TEMPLATE_audit_YYYYMMDD.md
├── explain/                # Giải thích chi tiết logic code
│   └── TEMPLATE_explain.md
├── local_instructions/
│   └── scripts/            # Script Claude viết cho dự án
├── log/                    # Nhật ký theo phiên
│   ├── log_20261206_phien0.md
│   ├── log_20261206_phienA.md
│   ├── log_20261206_ghep-backup.md
│   ├── log_20261206_phienB.md
│   ├── log_20261206_phienD.md
│   ├── log_20261207_phienC.md
│   ├── log_20261207_phienE.md
│   ├── log_20261207_ux2.md
│   ├── log_20261207_ux3.md
│   ├── log_20261207_ux4.md
│   ├── log_20261207_uxfix.md
│   ├── log_20261207_uxfix2.md
│   ├── log_20261207_uxfix3.md
│   ├── log_20261207_uxfix4.md
│   ├── log_20261208_categories.md
│   ├── log_20261208_phonefix.md
│   ├── screens_phienB/
│   ├── screens_phienC/
│   └── TEMPLATE_log_YYYYMMDD.md
├── misc/                   # Tài liệu khác
│   ├── ban_be_huong_dan_cai_dat.md
│   └── TEMPLATE_file.md
├── plan/                   # Kế hoạch, phân tích, kế hoạch triển khai
│   ├── outfitvault_analysis_20261206.md
│   ├── outfitvault_ghep-backup_impl_20261206.md
│   ├── TEMPLATE_analysis.md
│   ├── TEMPLATE_impl.md
│   └── TEMPLATE_plan.md
├── review/                 # Báo cáo code review
│   ├── outfitvault_mvp_review_20261207.md
│   ├── outfitvault_ux_fix_20261207.md
│   ├── outfitvault_ux_fix2_20261207.md
│   ├── outfitvault_ux_fix3_20261207.md
│   ├── outfitvault_ux_fix4_20261207.md
│   ├── outfitvault_categories_v2_20261208.md
│   ├── outfitvault_phone_fix_20261208.md
│   ├── outfitvault_ux_review_20261207.md
│   ├── outfitvault_ux_review2_20261207.md
│   ├── outfitvault_ux_review3_20261207.md
│   ├── outfitvault_ux_review4_20261207.md
│   ├── screens_phienE/
│   ├── screens_ux/
│   ├── screens_ux2/
│   ├── screens_uxfix2/
│   ├── screens_uxfix/
│   └── TEMPLATE_review.md
├── spec/                   # Đặc tả do người dùng viết (Claude chỉ đọc)
│   ├── outfitvault_spec_20261206.md
│   └── TEMPLATE_spec.md
├── INDEX.md                # [CORE] Bản đồ tài liệu
├── LOCAL_RULE.md           # [CORE] Quy tắc riêng của dự án
├── ONBOARDING.md           # [CORE] Cẩm nang cho người mới
├── PROJECT_CONTEXT.md      # [CORE] Bối cảnh, tech stack, tiến độ
├── WORKING_RULES.md        # [CORE] Quy tắc làm việc với Claude
└── TEMPLATE_setup.md       # Mẫu hướng dẫn cài/chạy
```

## 5. Ghi chú
- Mỗi khi tạo file tài liệu mới có đính kèm ngày tháng (theo WORKING_RULES 1.3), **bắt buộc** thêm dòng liên kết vào mục 3 ở trên.
- Nếu phát hiện mục lục này lỗi thời (thiếu module mới, sai tech stack...), nhờ phiên chính "đồng bộ lại docs".

