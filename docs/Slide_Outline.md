# ĐỀ CƯƠNG BÀI THUYẾT TRÌNH — ĐỀ TÀI DT15: THI TRẮC NGHIỆM TRỰC TUYẾN

**Môn học:** Hệ quản trị Cơ sở dữ liệu (`31241283`)  
**Công nghệ:** PostgreSQL 18 (SQL & PL/pgSQL)  
**Tổng thời lượng:** **20 phút** (10 phút trình bày + 5 phút demo trực tiếp + 5 phút hỏi đáp Q&A)

---

## PHẦN A: TRÌNH BÀY SLIDE (10 PHÚT — 10 SLIDES)

| Slide | Tiêu đề | Thời lượng | Nội dung trọng tâm | Hình ảnh / Sơ đồ minh họa |
| :---: | :--- | :---: | :--- | :--- |
| **1** | **Trang bìa & Giới thiệu nhóm** | 0:30 | Tên đề tài DT15 ("Thi trắc nghiệm trực tuyến"), môn học `31241283`, PostgreSQL 18, danh sách 6 thành viên & bảng phân công tóm tắt (`01_schema` .. `07_tests`). | Logo trường/môn học, bảng phân công gọn. |
| **2** | **Bài toán & Quy trình nghiệp vụ** | 1:00 | Thực trạng ra đề thủ công dễ lệch độ khó/trùng lặp. Quy trình 5 bước: Chủ đề (`chu_de`) -> Ngân hàng (`cau_hoi`) -> Ma trận (`ma_tran_de`) -> Sinh đề ngẫu nhiên (`de_thi`) -> Làm bài & Chấm điểm (`bai_lam`). | Sơ đồ luồng nghiệp vụ 5 bước (`flowchart LR`). |
| **3** | **Quy tắc nghiệp vụ cốt lõi (`R1`–`R12`)** | 1:00 | Tóm tắt 3 nhóm quy tắc: Toàn vẹn bảng & ma trận (`R1`–`R4`), Đủ câu `'san_sang'` & cấu trúc đề (`R5`–`R6`), Làm bài, khóa sửa sau nộp/chấm, bảo vệ câu hỏi & chấm điểm (`R7`–`R12`). | Bảng ánh xạ quy tắc <-> cơ chế CSDL (`CHECK`, `Procedure`, `Function`, `Trigger`). |
| **4** | **Thiết kế CSDL & Sơ đồ ERD** | 1:15 | Lược đồ **9 bảng** (`chu_de`, `sinh_vien`, `cau_hoi`, `ma_tran_de`, `chi_tiet_ma_tran`, `de_thi`, `de_thi_cau_hoi`, `bai_lam`, `chi_tiet_bai_lam`), **7 chỉ mục** và bộ dữ liệu mẫu (186 câu hỏi, 30 SV, 25 bài làm, 485 trả lời). | Sơ đồ ERD trích từ Mục 3.1 `BaoCao_DT15.md`. |
| **5** | **Truy vấn & Khung nhìn (CLO1 — `03_queries_views.sql`)** | 1:00 | Trình bày 7 truy vấn (`Q1`–`Q7`: `JOIN`, Subquery/`EXISTS`, `GROUP BY + HAVING`, `EXCEPT`, `CTE` + Window Functions, đối chiếu ma trận), View `vw_chi_tiet_ket_qua_bai_lam` và Materialized View `mv_thong_ke_cau_hoi` (`CONCURRENTLY`). | Sơ đồ bảng gốc -> `vw_chi_tiet_ket_qua_bai_lam` / `mv_thong_ke_cau_hoi`. |
| **6** | **Thủ tục lưu trữ (CLO2 — `04_procedures.sql`)** | 1:00 | Trình bày 3 thủ tục: `sp_tao_de_tu_ma_tran`, `sp_nop_bai_va_cham_diem`, `sp_tao_hang_loat_de_thi` (`IN`/`OUT`/`INOUT`/`DEFAULT`, `EXCEPTION`), nhấn mạnh thứ tự cập nhật `chi_tiet_bai_lam` trước khi đổi `bai_lam.trang_thai = 'da_cham'`. | Lưu đồ xử lý `sp_nop_bai_va_cham_diem`. |
| **7** | **Hàm định nghĩa (CLO3 — `05_functions.sql`)** | 1:00 | Trình bày 4 hàm và cách chọn mức biến động: `fn_sinh_de_theo_ma_tran` (`VOLATILE`), `fn_cham_diem_bai_lam` (`STABLE`), `fn_thong_ke_ty_le_dung_cau_hoi` (`STABLE`), `fn_quy_doi_xep_loai` (`IMMUTABLE`). | Bảng phân biệt `IMMUTABLE` / `STABLE` / `VOLATILE` trên 4 hàm của nhóm. |
| **8** | **Trọng tâm DT15: Hàm sinh đề ngẫu nhiên & Chấm điểm** | 1:30 | Giải thích `ROW_NUMBER() OVER (PARTITION BY chu_de_id, muc_do ORDER BY random())`, kiểm tra tồn kho `'san_sang'` trước khi sinh, chấm điểm trong `fn_cham_diem_bai_lam` và minh chứng **5 đề `DE_MC_2026_01..05`** từ `MT_GK_2026` (`ma_tran_id = 1`). | Bảng cấu trúc 15 ô của `MT_GK_2026` + sơ đồ `FULL OUTER JOIN` chứng minh `0` ô lệch. |
| **9** | **Bẫy sự kiện / Trigger (CLO4 — `06_triggers.sql`)** | 1:00 | 3 Trigger & Trigger Function: `trg_kiem_tra_chi_tiet_bai_lam` (`R8`, `R9`), `trg_bao_ve_cau_hoi` (`R10`), `trg_dong_bo_de_thi` (`R6` — đồng bộ `tong_so_cau`/`diem_toi_da` an toàn với `ON DELETE CASCADE`). | Bảng `BEFORE/AFTER` x `INSERT/UPDATE/DELETE` và chống đệ quy vô hạn. |
| **10** | **Kiểm thử, Sao lưu & Kết luận** | 0:45 | Tóm tắt 24 khối kiểm thử `DO $$` trong `07_tests.sql`, hướng dẫn `pg_dump -Fc` / `pg_restore`, hạn chế hiện tại và hướng mở rộng (RLS, hoán vị A/B/C/D, REST API). | Sơ đồ `01..07` -> `pg_dump -Fc` -> `pg_restore`. |

---

## PHẦN B: KỊCH BẢN DEMO TRỰC TIẾP TRÊN POSTGRESQL 18 (5 PHÚT)

> **Chuẩn bị trước khi lên trình bày:** Chạy sẵn `src/01_schema.sql` .. `src/06_triggers.sql` trên CSDL `dt15_trac_nghiem` (theo hướng dẫn `src/README.md`) và mở terminal `psql` với font chữ lớn.

| Bước | Thời gian | Nội dung demo | Lệnh thực thi trực tiếp (`psql`) | Kết quả cần chỉ rõ cho người xem |
| :---: | :---: | :--- | :--- | :--- |
| **1** | 0:00 – 0:45 | **Xem ma trận mẫu `MT_GK_2026` (`ma_tran_id = 1`)** | `SELECT ma_tran_id, ma_ky_thi, tong_so_cau, thoi_gian_lam_bai, diem_toi_da FROM ma_tran_de WHERE ma_tran_id = 1;` và `SELECT cd.ma_chu_de, ct.muc_do, ct.so_cau_hoi, ct.diem_moi_cau FROM chi_tiet_ma_tran ct JOIN chu_de cd ON cd.chu_de_id = ct.chu_de_id WHERE ct.ma_tran_id = 1 ORDER BY cd.thu_tu_hien_thi, ct.muc_do;` | Chỉ rõ 15 ô qua `CD01..CD05` x 3 mức độ, tổng 20 câu x `0.50`đ = `10.00`đ. |
| **2** | 0:45 – 2:15 | **Sinh 5 đề từ `ma_tran_id = 1` & chứng minh khớp ma trận (DT15)** | Chạy `CALL sp_tao_hang_loat_de_thi(1, 'DE_MC_2026', NULL, 5);` hoặc truy vấn `4.6` với `generate_series(1,5) CROSS JOIN LATERAL fn_sinh_de_theo_ma_tran(CASE WHEN g.lan_sinh > 0 THEN 1 END)`. | Chỉ rõ 5 đề `DE_MC_2026_01..05` (hoặc 5 lần gọi hàm) có 5 tập `cau_hoi_id` khác nhau nhưng `so_o_khop = 15`, `so_o_lech = 0`, `ket_luan = 'KHOP_MA_TRAN'` (lưu ý tham chiếu `g.lan_sinh` chống de-lateralization). |
| **3** | 2:15 – 3:30 | **Chấm điểm tự động & xem View/Materialized View** | `SELECT fn_cham_diem_bai_lam(24);` rồi `CALL sp_nop_bai_va_cham_diem(24, NULL, NULL, NULL, 'Demo cham bai');` và `SELECT bai_lam_id, ma_sv, tong_diem, xep_loai, trang_thai FROM vw_chi_tiet_ket_qua_bai_lam WHERE bai_lam_id = 24;` | `fn_cham_diem_bai_lam(24)` trả `7.00`; thủ tục cập nhật `bai_lam_id = 24` sang `'da_cham'`, `7.00`đ, `7` câu đúng, xếp loại `'Kha'`. |
| **4** | 3:30 – 4:30 | **Demo Trigger / Ràng buộc bắt lỗi (ca vi phạm)** | `UPDATE chi_tiet_bai_lam SET dap_an_chon = 'C' WHERE bai_lam_id = 1;` (trigger `trg_kiem_tra_chi_tiet_bai_lam` trên bài `'da_cham'`) và `DELETE FROM cau_hoi WHERE cau_hoi_id = 1;` (trigger `trg_bao_ve_cau_hoi`). | PostgreSQL trả về `ERROR` từ trigger ngăn sửa bài đã chấm và ngăn xóa câu hỏi đã dùng. |
| **5** | 4:30 – 5:00 | **Sao lưu `pg_dump -Fc` & Phục hồi `pg_restore`** | Hiển thị tệp `backup/dt15_trac_nghiem.backup` (`107.130 bytes`), `pg_restore -l`, và truy vấn đếm bảng/đối tượng trên `dt15_restore_test`. | Xác nhận khôi phục nguyên vẹn 9 bảng (`chu_de=6`, `cau_hoi=186`, `de_thi=8`, `bai_lam=25`, `chi_tiet_bai_lam=485`), 2 View/MV, 3 Procedure, 7 Function, 3 Trigger. |

---

## PHẦN C: DỰ KIẾN HỎI ĐÁP Q&A (5 PHÚT)

1. **Câu hỏi 1:** *Vì sao `fn_sinh_de_theo_ma_tran` phải khai báo `VOLATILE`, còn `fn_cham_diem_bai_lam` dùng `STABLE` và `fn_quy_doi_xep_loai` dùng `IMMUTABLE`?*  
   - **Gợi ý trả lời:** `fn_sinh_de_theo_ma_tran` dùng `ORDER BY random()` nên kết quả phải thay đổi ở mỗi lần gọi -> bắt buộc `VOLATILE`. `fn_cham_diem_bai_lam` chỉ đọc bảng (`SELECT`), kết quả ổn định trong một câu lệnh/giao dịch -> `STABLE`. `fn_quy_doi_xep_loai` chỉ tính toán trên hai tham số số học, không chạm bảng -> `IMMUTABLE`.

2. **Câu hỏi 2:** *Làm sao bảo đảm không sinh ra đề thi thiếu câu nếu ngân hàng câu hỏi bị thiếu ở một chủ đề nào đó?*  
   - **Gợi ý trả lời:** Cả `fn_sinh_de_theo_ma_tran` và `sp_tao_de_tu_ma_tran` đều có vòng lặp kiểm tra trước toàn bộ các ô `(chu_de_id, muc_do)` của `chi_tiet_ma_tran` với `cau_hoi` trạng thái `'san_sang'`. Chỉ cần thiếu 1 câu ở bất kỳ ô nào, hệ thống ném `RAISE EXCEPTION` trước khi chèn câu hỏi và rollback toàn bộ giao dịch.

3. **Câu hỏi 3:** *Làm sao `sp_nop_bai_va_cham_diem` cập nhật `dung_sai` và `diem_dat_duoc` trên `chi_tiet_bai_lam` mà không bị `trg_kiem_tra_chi_tiet_bai_lam` chặn?*  
   - **Gợi ý trả lời:** Trigger `trg_kiem_tra_chi_tiet_bai_lam` chỉ chặn `UPDATE` khi `bai_lam.trang_thai IN ('da_cham', 'huy')`; khi đang ở `'dang_lam'` hoặc `'da_nop'`, trigger chặn sửa `dap_an_chon`, `cau_hoi_id`, `bai_lam_id` nhưng cho phép cập nhật `dung_sai` và `diem_dat_duoc`. Vì vậy `sp_nop_bai_va_cham_diem` cập nhật `chi_tiet_bai_lam` **trước**, rồi mới chuyển `bai_lam.trang_thai` sang `'da_cham'`.

4. **Câu hỏi 4:** *Vì sao xóa một `de_thi` cha (`ON DELETE CASCADE`) không bị trigger `trg_dong_bo_de_thi` làm vấp `CHECK (tong_so_cau > 0)`?*  
   - **Gợi ý trả lời:** Trong `fn_trg_dong_bo_de_thi()`, sau khi đếm lại `v_tong_cau` trong `de_thi_cau_hoi`, trigger chỉ chạy `UPDATE de_thi` khi `v_tong_cau > 0`. Khi `ON DELETE CASCADE` xóa sạch các dòng con của một đề bị xóa, `v_tong_cau = 0` nên trigger bỏ qua bước cập nhật `de_thi`, tránh lỗi `chk_de_thi_tong_so_cau` và tránh đệ quy.

5. **Câu hỏi 5:** *`mv_thong_ke_cau_hoi` cần điều kiện gì để chạy `REFRESH MATERIALIZED VIEW CONCURRENTLY`?*  
   - **Gợi ý trả lời:** PostgreSQL yêu cầu ít nhất một `UNIQUE INDEX` không chứa điều kiện `WHERE` trên `MATERIALIZED VIEW` (nhóm đã tạo `uq_mv_thong_ke_cau_hoi_id` trên `cau_hoi_id`), giúp làm mới dữ liệu thống kê mà không khóa các phiên đang `SELECT` báo cáo.
