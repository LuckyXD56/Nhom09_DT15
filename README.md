# Nhóm 09 – Đề tài DT15: Hệ thống Thi trắc nghiệm trực tuyến (PostgreSQL 18)

Đồ án cuối kỳ môn **Hệ quản trị Cơ sở dữ liệu (31241283)** sử dụng **PostgreSQL 18**, **pgAdmin 4**, **SQL** và **PL/pgSQL**.

## Cấu trúc thư mục

- `src/` — Mã nguồn SQL & PL/pgSQL chạy tuần tự trên CSDL trống:
  1. `01_schema.sql` — 10 bảng (gồm `nhat_ky_giam_sat` chống gian lận), khóa chính/ngoại, ràng buộc `NOT NULL`, `CHECK`, `UNIQUE`, chỉ mục.
  2. `02_data.sql` — Dữ liệu mẫu (6 chủ đề, 30 sinh viên, 4 ma trận, 186 câu hỏi với 180 câu sẵn sàng, 25 bài làm, 485 chi tiết bài làm).
  3. `03_queries_views.sql` — 7 truy vấn nghiệp vụ + `vw_chi_tiet_ket_qua_bai_lam` + `mv_thong_ke_cau_hoi` (`REFRESH CONCURRENTLY`).
  4. `04_procedures.sql` — 3 thủ tục (`sp_tao_de_tu_ma_tran`, `sp_nop_bai_va_cham_diem`, `sp_tao_hang_loat_de_thi`).
  5. `05_functions.sql` — 4 hàm (`fn_sinh_de_theo_ma_tran`, `fn_cham_diem_bai_lam`, `fn_thong_ke_ty_le_dung_cau_hoi`, `fn_quy_doi_xep_loai`).
  6. `06_triggers.sql` — 5 trigger (bảo vệ chi tiết bài làm, bảo vệ câu hỏi đã dùng, đồng bộ đề thi, bảo vệ phiên thi chống gian lận, tự động đếm vi phạm).
  7. `07_tests.sql` — Bộ kiểm thử hợp lệ/vi phạm và chứng minh 5 đề sinh từ cùng ma trận `MT_GK_2026`.
  8. `README.md` — Hướng dẫn cài đặt, chạy bằng `psql` / `pgAdmin 4`, sao lưu `pg_dump -Fc` và phục hồi `pg_restore`.
- `backup/dt15_trac_nghiem.backup` — Tệp sao lưu tạo bằng `pg_dump -Fc`.
- `docs/` — Báo cáo (`BaoCao_DT15.pdf`/`.docx`/`.md`), Slide (`Slide_DT15.pptx`/`.pdf`), Nhật ký nhóm (`NhatKy_Nhom.pdf`/`.docx`/`.md`), và ERD (`erd_dt15.png`).
- `minh_chung/` — 5 ảnh minh chứng kết quả chạy thực tế trên PostgreSQL 18 và Web Demo.
- `web/` & `Mo_Web_Demo.bat` — Giao diện Web Demo song ngữ (Việt / Thái) kết nối trực tiếp PostgreSQL 18.
- `Nhom09_DT15.zip` — Gói nén nộp bài hoàn chỉnh.

## Chạy nhanh Web Demo

1. Đảm bảo PostgreSQL 18 đang chạy tại `localhost:5432` với CSDL `dt15_thi_trac_nghiem`.
2. Nhấp đúp `Mo_Web_Demo.bat` (hoặc chạy `python web\server.py`) và mở `http://127.0.0.1:8765/`.
