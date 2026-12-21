# BÁO CÁO ĐỒ ÁN MÔN HỌC: HỆ QUẢN TRỊ CƠ SỞ DỮ LIỆU (31241283)

**Đề tài DT15: Hệ thống Thi trắc nghiệm trực tuyến**  
**Hệ quản trị CSDL:** PostgreSQL 18 (SQL & PL/pgSQL)

---

## 1. Bìa và bảng phân công

### 1.1. Thông tin chung
- **Môn học:** Hệ quản trị Cơ sở dữ liệu
- **Mã học phần:** `31241283`
- **Mã đề tài:** `DT15`
- **Tên đề tài:** Thi trắc nghiệm trực tuyến
- **Công nghệ sử dụng:** PostgreSQL 18 (`psql`, PL/pgSQL, `pg_dump` / `pg_restore`)
- **Giảng viên hướng dẫn:** `[Họ và tên giảng viên]`
- **Lớp / Nhóm:** `[Mã lớp - Tên nhóm]`

### 1.2. Danh sách thành viên
1. `[Thành viên 1 (MSSV)]` — Nhóm trưởng
2. `[Thành viên 2 (MSSV)]`
3. `[Thành viên 3 (MSSV)]`
4. `[Thành viên 4 (MSSV)]`
5. `[Thành viên 5 (MSSV)]`
6. `[Thành viên 6 (MSSV)]`

### 1.3. Bảng phân công nhiệm vụ

| Thành viên | Phần việc & đối tượng phụ trách | Mục báo cáo phụ trách | Mức đóng góp (%) |
| :--- | :--- | :--- | :---: |
| `[Thành viên 1 (MSSV)]` | Phân tích nghiệp vụ, quy tắc `R1`–`R12`, thiết kế lược đồ 9 bảng & dữ liệu mẫu (`src/01_schema.sql`, `src/02_data.sql`) | Mục 1, Mục 2, Mục 3 | 18% |
| `[Thành viên 2 (MSSV)]` | Xây dựng 7 truy vấn nghiệp vụ (`Q1`–`Q7`), `VIEW` (`vw_chi_tiet_ket_qua_bai_lam`) & `MATERIALIZED VIEW` (`mv_thong_ke_cau_hoi`) (`src/03_queries_views.sql` — CLO1) | Mục 4.1 | 16% |
| `[Thành viên 3 (MSSV)]` | Xây dựng 3 Thủ tục lưu trữ (`sp_tao_de_tu_ma_tran`, `sp_nop_bai_va_cham_diem`, `sp_tao_hang_loat_de_thi`) (`src/04_procedures.sql` — CLO2) | Mục 4.2 | 16% |
| `[Thành viên 4 (MSSV)]` | Xây dựng 4 Hàm định nghĩa (`fn_sinh_de_theo_ma_tran`, `fn_cham_diem_bai_lam`, `fn_thong_ke_ty_le_dung_cau_hoi`, `fn_quy_doi_xep_loai`) (`src/05_functions.sql` — CLO3, trọng tâm DT15) | Mục 4.3, Mục 5 | 20% |
| `[Thành viên 5 (MSSV)]` | Xây dựng 3 Bẫy sự kiện / Trigger (`trg_kiem_tra_chi_tiet_bai_lam`, `trg_bao_ve_cau_hoi`, `trg_dong_bo_de_thi`) (`src/06_triggers.sql` — CLO4) | Mục 4.4 | 16% |
| `[Thành viên 6 (MSSV)]` | Xây dựng kịch bản kiểm thử (`src/07_tests.sql`), hướng dẫn triển khai & sao lưu `pg_dump`/`pg_restore` (`src/README.md`), hoàn thiện báo cáo & Slide | Mục 6, Mục 7, Slide & Nhật ký | 14% |
| **Tổng cộng** | | | **100%** |

---

## 2. Phân tích bài toán

### 2.1. Mô tả nghiệp vụ hệ thống thi trắc nghiệm trực tuyến theo ma trận đề
Hệ thống **Thi trắc nghiệm trực tuyến** quản lý toàn bộ vòng đời tổ chức thi trắc nghiệm trên nền tảng PostgreSQL 18: từ quản lý danh mục chủ đề và ngân hàng câu hỏi, xây dựng **ma trận đề thi**, sinh đề ngẫu nhiên công bằng theo cơ cấu ma trận, ghi nhận bài làm của thí sinh đến chấm điểm tự động và thống kê chất lượng câu hỏi/kết quả thi.

Quy trình nghiệp vụ cốt lõi gồm 5 phân hệ liên kết chặt chẽ:
1. **Quản lý danh mục chủ đề và hồ sơ sinh viên (`chu_de`, `sinh_vien`):**
   - Lưu trữ các chủ đề/chương kiến thức (`CD01`..`CD06`), thứ tự hiển thị và trạng thái (`hoat_dong`, `tam_an`).
   - Quản lý danh sách sinh viên dự thi với mã sinh viên, email định danh duy nhất, lớp học, khóa học và trạng thái học tập (`dang_hoc`, `bao_luu`, `da_tot_nghiep`, `nghi_hoc`).
2. **Quản lý ngân hàng câu hỏi (`cau_hoi`):**
   - Mỗi câu hỏi gắn với một chủ đề, được phân mức độ khó (`de`, `trung_binh`, `kho`), có nội dung, 4 phương án (`dap_an_a..d`), 1 đáp án đúng (`A`/`B`/`C`/`D`), điểm mặc định, giải thích và trạng thái (`san_sang`, `nhap`, `ngung_su_dung`). Chỉ các câu hỏi ở trạng thái `san_sang` mới được đưa vào sinh đề thi.
3. **Thiết lập ma trận đề thi (`ma_tran_de`, `chi_tiet_ma_tran`):**
   - Khung `ma_tran_de` quy định mã kỳ thi, tên ma trận, tổng số câu, thời gian làm bài (phút), thang điểm tối đa và trạng thái (`hoat_dong`, `ngung_ap_dung`).
   - Bảng `chi_tiet_ma_tran` phân bổ chi tiết số câu hỏi (`so_cau_hoi`) và điểm mỗi câu (`diem_moi_cau`) cho từng ô `(chu_de_id, muc_do)`, bảo đảm các đề thi khác nhau sinh từ cùng một ma trận có độ phủ kiến thức và độ khó đồng đều.
4. **Sinh đề thi ngẫu nhiên theo ma trận (`de_thi`, `de_thi_cau_hoi`):**
   - Trước khi sinh đề, hệ thống xác nhận ma trận đang ở trạng thái `hoat_dong` và kiểm tra ngân hàng có đủ câu hỏi `san_sang` cho mọi ô `(chu_de_id, muc_do)` trong `chi_tiet_ma_tran`.
   - Hệ thống chọn ngẫu nhiên không trùng lặp đúng `so_cau_hoi` câu cho từng ô, đánh thứ tự câu liên tục `1..N` và gán điểm từng câu theo ma trận vào `de_thi_cau_hoi`.
5. **Làm bài, chấm điểm tự động và thống kê (`bai_lam`, `chi_tiet_bai_lam`):**
   - Sinh viên mở lượt thi (`bai_lam`) với số lần thi (`lan_thi`), thời điểm bắt đầu/nộp và trạng thái (`dang_lam`, `da_nop`, `da_cham`, `huy`).
   - Các câu trả lời trong `chi_tiet_bai_lam` bị kiểm soát chặt chẽ bởi Trigger để bảo đảm câu hỏi thuộc đúng đề thi và không cho phép gian lận sửa đáp án sau khi đã nộp hoặc đã chấm.
   - Khi nộp bài và chấm điểm, hệ thống đối chiếu `dap_an_chon` với `cau_hoi.dap_an_dung`, cập nhật `dung_sai`, `diem_dat_duoc`, tổng hợp `tong_diem`, `so_cau_dung`, quy đổi xếp loại 5 bậc trên thang 10 và cập nhật các khung nhìn thống kê.

### 2.2. Danh sách quy tắc nghiệp vụ (`R1` – `R12`)

- **R1 (Định danh duy nhất và thông tin bắt buộc):** Mã chủ đề (`ma_chu_de`), tên chủ đề (`ten_chu_de`), mã sinh viên (`ma_sv`), email đúng định dạng (`email`), mã kỳ thi (`ma_ky_thi`) và mã đề (`ma_de`) phải là duy nhất và không được rỗng; khóa học sinh viên nằm trong khoảng hợp lệ (`2018..2035`), trạng thái chủ đề và sinh viên thuộc tập giá trị cho phép.
- **R2 (Tính hợp lệ của ngân hàng câu hỏi):** Mỗi câu hỏi phải thuộc một chủ đề hợp lệ (`chu_de_id`); nội dung câu hỏi dài tối thiểu 5 ký tự (sau khi bỏ khoảng trắng); 4 phương án `dap_an_a..d` không được rỗng; `muc_do` thuộc `{'de', 'trung_binh', 'kho'}`; `dap_an_dung` thuộc `{'A', 'B', 'C', 'D'}`; `diem_mac_dinh` trong khoảng `(0, 10.00]`; `trang_thai` thuộc `{'san_sang', 'nhap', 'ngung_su_dung'}`; không trùng nội dung câu hỏi trong cùng một chủ đề.
- **R3 (Cấu trúc hợp lệ của ma trận đề):** Ma trận đề phải có `tong_so_cau > 0`, `thoi_gian_lam_bai` trong khoảng `1..300` phút, `diem_toi_da > 0` và `trang_thai` thuộc `{'hoat_dong', 'ngung_ap_dung'}`.
- **R4 (Tính duy nhất và dương của chi tiết ma trận):** Trong một ma trận đề, mỗi cặp `(chu_de_id, muc_do)` chỉ xuất hiện tối đa 1 dòng (`UNIQUE(ma_tran_id, chu_de_id, muc_do)`); `muc_do` thuộc `{'de', 'trung_binh', 'kho'}`; `so_cau_hoi > 0`; `diem_moi_cau` trong khoảng `(0, 10.00]`.
- **R5 (Ma trận hoạt động và đủ nguồn câu hỏi trước khi sinh đề):** Chỉ được phép sinh đề từ ma trận tồn tại, ở trạng thái `'hoat_dong'` và có ít nhất 1 dòng trong `chi_tiet_ma_tran`. Ngân hàng câu hỏi phải có số câu ở trạng thái `'san_sang'` lớn hơn hoặc bằng `so_cau_hoi` ở mọi ô `(chu_de_id, muc_do)`; nếu thiếu bất kỳ ô nào phải hủy thao tác và báo lỗi chi tiết.
- **R6 (Tính toàn vẹn của đề thi được sinh và đồng bộ tiêu đề đề):** Mỗi đề thi phải gắn với một ma trận hợp lệ (`ma_tran_id`), mỗi câu hỏi chỉ xuất hiện tối đa 1 lần trong một đề (`UNIQUE(de_thi_id, cau_hoi_id)`), thứ tự câu hỏi `> 0` và không trùng (`UNIQUE(de_thi_id, thu_tu_cau)`), `diem_cau` thuộc `(0, 10.00]`. Khi thêm/sửa/xóa dòng trong `de_thi_cau_hoi`, `de_thi.tong_so_cau` và `de_thi.diem_toi_da` phải tự động đồng bộ chính xác (nhưng vẫn cho phép xóa `de_thi` cha qua `ON DELETE CASCADE`).
- **R7 (Tính hợp lệ của bài làm):** Mỗi bài làm gắn với một sinh viên và một đề thi tồn tại, duy nhất theo `(sinh_vien_id, de_thi_id, lan_thi)` với `lan_thi > 0`; `tong_diem >= 0`, `so_cau_dung >= 0`, `trang_thai` thuộc `{'dang_lam', 'da_nop', 'da_cham', 'huy'}`; `thoi_gian_nop >= thoi_gian_bat_dau` (nếu có) và các trạng thái `'da_nop'`, `'da_cham'` bắt buộc có `thoi_gian_nop IS NOT NULL`.
- **R8 (Tính nhất quán của chi tiết bài làm):** Mỗi câu hỏi trong một lượt thi chỉ có tối đa 1 dòng trả lời (`UNIQUE(bai_lam_id, cau_hoi_id)`), `dap_an_chon` nhận `NULL` hoặc `{'A', 'B', 'C', 'D'}`, `diem_dat_duoc >= 0`, và câu hỏi được ghi nhận trong `chi_tiet_bai_lam` bắt buộc phải nằm trong danh sách `de_thi_cau_hoi` của đúng `de_thi_id` mà bài làm đang thi.
- **R9 (Khóa chỉnh sửa bài làm sau khi nộp/chấm/hủy):** Mọi thao tác `INSERT`/`UPDATE`/`DELETE` trên `chi_tiet_bai_lam` đều bị chặn nếu `bai_lam.trang_thai` là `'da_cham'` hoặc `'huy'`. Khi bài làm ở trạng thái `'da_nop'`, chặn `INSERT`/`DELETE` và chặn thay đổi `dap_an_chon`, `cau_hoi_id`, `bai_lam_id`, nhưng cho phép quy trình chấm điểm cập nhật `dung_sai` và `diem_dat_duoc` trước khi chuyển trạng thái bài làm sang `'da_cham'`.
- **R10 (Bảo vệ câu hỏi đã sử dụng và dấu thời gian cập nhật):** Không được phép xóa câu hỏi (`DELETE`) hoặc thay đổi các thuộc tính ảnh hưởng kết quả/ma trận (`dap_an_dung`, `chu_de_id`, `muc_do`) khi câu hỏi đã được sử dụng trong `de_thi_cau_hoi` hoặc `chi_tiet_bai_lam`. Mọi cập nhật hợp lệ trên `cau_hoi` phải tự động cập nhật `ngay_cap_nhat := NOW()`.
- **R11 (Chấm điểm chính xác và xếp loại đồng bộ):** Chấm điểm phải đối chiếu `chi_tiet_bai_lam.dap_an_chon` với `cau_hoi.dap_an_dung` theo `de_thi_cau_hoi.diem_cau` (đáp án đúng được trọn `diem_cau`, sai hoặc bỏ trống tính `0.00`); tổng hợp `tong_diem` và `so_cau_dung` cho `bai_lam`, đồng thời quy đổi điểm về thang 10 theo 5 mức thống nhất: `Xuat sac` (`>= 9.00`), `Gioi` (`>= 8.00`), `Kha` (`>= 6.50`), `Trung binh` (`>= 5.00`), `Yeu` (`< 5.00`).
- **R12 (Thống kê, phân tích và khung nhìn báo cáo):** Thống kê kết quả thí sinh, phân tích câu hỏi chưa sử dụng, kiểm định độ khó thực tế của câu hỏi và kiểm chứng độ khớp ma trận đề chỉ tính trên các bài làm hợp lệ (`da_nop`/`da_cham`), hỗ trợ khung nhìn thường và khung nhìn vật lý hóa (`MATERIALIZED VIEW`) làm mới đồng thời không khóa đọc (`CONCURRENTLY`).

---

## 3. Thiết kế CSDL

### 3.1. Sơ đồ thực thể kết hợp (ERD)

Sơ đồ Thực thể Kết hợp (ERD) dưới đây mô tả kiến trúc **9 bảng chuẩn hóa** chia thành 3 tầng nghiệp vụ (Danh mục & Ma trận chuẩn, Ngân hàng câu hỏi & Đề thi, Tổ chức thi & Chấm điểm) cùng **10 mối quan hệ 1–N** và chính sách tham chiếu `RESTRICT` / `CASCADE`:

![Hình 3.1: Sơ đồ Thực thể Kết hợp (ERD) Hệ thống Thi trắc nghiệm trực tuyến — Đề tài DT15](erd_dt15.png)

- **Nhóm danh mục & ma trận (`chu_de`, `ma_tran_de`, `sinh_vien`):** Định nghĩa khung chủ đề kiến thức, cấu trúc ma trận đề thi và hồ sơ thí sinh.
- **Nhóm ngân hàng & đề thi (`cau_hoi`, `chi_tiet_ma_tran`, `de_thi`, `de_thi_cau_hoi`):** Phân bổ định mức theo từng ô `(chu_de_id, muc_do)` và liên kết câu hỏi vào từng đề thi không trùng lặp.
- **Nhóm lượt thi & trả lời (`bai_lam`, `chi_tiet_bai_lam`):** Ghi nhận phiên làm bài của sinh viên, đáp án lựa chọn, kết quả đúng/sai và điểm từng câu.

### 3.2. Lược đồ quan hệ chi tiết (9 bảng & 7 chỉ mục — `src/01_schema.sql`, `src/02_data.sql`)

| STT | Tên bảng | Khóa chính (PK) | Khóa ngoại (FK) & Chính sách tham chiếu | Các cột chính & Kiểu dữ liệu | Số dòng mẫu (`02_data.sql`) |
| :-: | :--- | :--- | :--- | :--- | :---: |
| 1 | `chu_de` | `chu_de_id` (`INT IDENTITY`) | *(Không)* | `ma_chu_de VARCHAR(20)`, `ten_chu_de VARCHAR(150)`, `mo_ta TEXT`, `thu_tu_hien_thi INT`, `trang_thai VARCHAR(20)`, `ngay_tao TIMESTAMPTZ` | 6 (`CD01`..`CD06`) |
| 2 | `sinh_vien` | `sinh_vien_id` (`INT IDENTITY`) | *(Không)* | `ma_sv VARCHAR(20)`, `ho_ten VARCHAR(120)`, `email VARCHAR(150)`, `lop_hoc VARCHAR(30)`, `khoa_hoc INT`, `trang_thai VARCHAR(20)`, `ngay_tao TIMESTAMPTZ` | 30 (`27 dang_hoc`, `2 bao_luu`, `1 da_tot_nghiep`) |
| 3 | `cau_hoi` | `cau_hoi_id` (`INT IDENTITY`) | `chu_de_id` -> `chu_de(chu_de_id)` (`ON UPDATE CASCADE ON DELETE RESTRICT`) | `muc_do VARCHAR(20)`, `noi_dung TEXT`, `dap_an_a..d TEXT`, `dap_an_dung CHAR(1)`, `diem_mac_dinh NUMERIC(5,2)`, `giai_thich TEXT`, `trang_thai VARCHAR(20)`, `ngay_tao TIMESTAMPTZ`, `ngay_cap_nhat TIMESTAMPTZ` | 186 (`180 san_sang`, `3 nhap`, `3 ngung_su_dung`) |
| 4 | `ma_tran_de` | `ma_tran_id` (`INT IDENTITY`) | *(Không)* | `ma_ky_thi VARCHAR(30)`, `ten_ma_tran VARCHAR(150)`, `tong_so_cau INT`, `thoi_gian_lam_bai INT`, `diem_toi_da NUMERIC(5,2)`, `mo_ta TEXT`, `trang_thai VARCHAR(20)`, `ngay_tao TIMESTAMPTZ` | 4 (`MT_GK_2026`, `MT_CK_2026`, `MT_OT_2026`, `MT_CU_2025`) |
| 5 | `chi_tiet_ma_tran` | `chi_tiet_mt_id` (`INT IDENTITY`) | `ma_tran_id` -> `ma_tran_de` (`CASCADE`); `chu_de_id` -> `chu_de` (`RESTRICT`) | `muc_do VARCHAR(20)`, `so_cau_hoi INT`, `diem_moi_cau NUMERIC(5,2)` | 42 |
| 6 | `de_thi` | `de_thi_id` (`INT IDENTITY`) | `ma_tran_id` -> `ma_tran_de(ma_tran_id)` (`ON UPDATE CASCADE ON DELETE RESTRICT`) | `ma_de VARCHAR(30)`, `ten_de_thi VARCHAR(200)`, `tong_so_cau INT`, `thoi_gian_lam_bai INT`, `diem_toi_da NUMERIC(5,2)`, `trang_thai VARCHAR(20)`, `ngay_tao TIMESTAMPTZ` | 3 (`DE_GK_M01`, `DE_CK_M01`, `DE_OT_M01`) |
| 7 | `de_thi_cau_hoi` | `de_thi_cau_hoi_id` (`INT IDENTITY`) | `de_thi_id` -> `de_thi` (`CASCADE`); `cau_hoi_id` -> `cau_hoi` (`RESTRICT`) | `thu_tu_cau INT`, `diem_cau NUMERIC(5,2)` | 55 (`20 + 25 + 10`) |
| 8 | `bai_lam` | `bai_lam_id` (`INT IDENTITY`) | `sinh_vien_id` -> `sinh_vien` (`RESTRICT`); `de_thi_id` -> `de_thi` (`RESTRICT`) | `lan_thi INT`, `thoi_gian_bat_dau TIMESTAMPTZ`, `thoi_gian_nop TIMESTAMPTZ`, `tong_diem NUMERIC(6,2)`, `so_cau_dung INT`, `trang_thai VARCHAR(20)`, `ghi_chu TEXT` | 25 (`23 da_cham`, `1 da_nop`, `1 dang_lam`) |
| 9 | `chi_tiet_bai_lam` | `chi_tiet_bl_id` (`INT IDENTITY`) | `bai_lam_id` -> `bai_lam` (`CASCADE`); `cau_hoi_id` -> `cau_hoi` (`RESTRICT`) | `dap_an_chon CHAR(1)`, `dung_sai BOOLEAN`, `diem_dat_duoc NUMERIC(5,2)`, `thoi_gian_tra_loi TIMESTAMPTZ` | 485 |

**Hệ thống 7 chỉ mục B-tree tối ưu truy vấn (`src/01_schema.sql`):**
- `idx_cau_hoi_chu_de_muc_do` trên `cau_hoi (chu_de_id, muc_do, trang_thai)` — tăng tốc lọc ngân hàng câu hỏi `'san_sang'` khi sinh đề theo ma trận.
- `idx_ctmt_ma_tran` trên `chi_tiet_ma_tran (ma_tran_id)`.
- `idx_de_thi_ma_tran` trên `de_thi (ma_tran_id)`.
- `idx_dtch_de_thi_thu_tu` trên `de_thi_cau_hoi (de_thi_id, thu_tu_cau)`.
- `idx_bai_lam_sv_de` trên `bai_lam (sinh_vien_id, de_thi_id)`.
- `idx_bai_lam_trang_thai` trên `bai_lam (trang_thai)`.
- `idx_ctbl_bai_lam` trên `chi_tiet_bai_lam (bai_lam_id)`.

### 3.3. Tổng hợp ràng buộc toàn vẹn (liên kết `R1` – `R12`)

| Mã quy tắc | Mô tả tóm tắt | Cơ chế / Tên ràng buộc cài đặt | Tệp / Đối tượng áp dụng |
| :---: | :--- | :--- | :--- |
| **R1** | Định danh duy nhất, email hợp lệ, khóa học & trạng thái chuẩn | `uq_chu_de_ma`, `uq_chu_de_ten`, `chk_chu_de_thu_tu`, `chk_chu_de_trang_thai`, `uq_sinh_vien_ma`, `uq_sinh_vien_email`, `chk_sinh_vien_email`, `chk_sinh_vien_khoa_hoc`, `chk_sinh_vien_trang_thai`, `uq_ma_tran_de_ma_ky_thi`, `uq_de_thi_ma_de` | `01_schema.sql` (`chu_de`, `sinh_vien`, `ma_tran_de`, `de_thi`) |
| **R2** | Miền giá trị câu hỏi A/B/C/D, độ khó, điểm và chống trùng nội dung | `fk_cau_hoi_chu_de`, `uq_cau_hoi_chu_de_noi_dung`, `chk_cau_hoi_muc_do`, `chk_cau_hoi_noi_dung`, `chk_cau_hoi_dap_an_a..d`, `chk_cau_hoi_dap_an_dung`, `chk_cau_hoi_diem_mac_dinh`, `chk_cau_hoi_trang_thai` | `01_schema.sql` (`cau_hoi`) |
| **R3** | Số câu, thời gian (1..300 phút), điểm tối đa & trạng thái ma trận | `chk_ma_tran_tong_so_cau`, `chk_ma_tran_thoi_gian`, `chk_ma_tran_diem_toi_da`, `chk_ma_tran_trang_thai` | `01_schema.sql` (`ma_tran_de`) |
| **R4** | Duy nhất `(ma_tran_id, chu_de_id, muc_do)`, số câu & điểm `> 0` | `fk_ctmt_ma_tran`, `fk_ctmt_chu_de`, `uq_chi_tiet_ma_tran`, `chk_ctmt_muc_do`, `chk_ctmt_so_cau`, `chk_ctmt_diem_moi_cau` | `01_schema.sql` (`chi_tiet_ma_tran`) |
| **R5** | Ma trận phải `'hoat_dong'`, có chi tiết và đủ câu `'san_sang'` | Kiểm tra điều kiện & `RAISE EXCEPTION` trước khi sinh đề; phân tích năng lực nguồn | `04_procedures.sql` (`sp_tao_de_tu_ma_tran`), `05_functions.sql` (`fn_sinh_de_theo_ma_tran`), `03_queries_views.sql` (`Q6`) |
| **R6** | Không trùng câu/thứ tự trong đề; đồng bộ `tong_so_cau`, `diem_toi_da` | `uq_de_thi_cau_hoi`, `uq_de_thi_thu_tu`, `chk_dtch_thu_tu`, `chk_dtch_diem_cau`, `trg_dong_bo_de_thi`, `Q7` | `01_schema.sql`, `06_triggers.sql`, `03_queries_views.sql` |
| **R7** | Bài làm duy nhất theo `(sv, de, lan_thi)`, thời gian nộp `>=` bắt đầu | `uq_bai_lam_sv_de_lan`, `chk_bai_lam_lan_thi`, `chk_bai_lam_tong_diem`, `chk_bai_lam_so_cau_dung`, `chk_bai_lam_trang_thai`, `chk_bai_lam_thoi_gian`, `chk_bai_lam_nop_trang_thai` | `01_schema.sql` (`bai_lam`) |
| **R8** | Đáp án chọn `A..D`/NULL, duy nhất `(bai_lam_id, cau_hoi_id)`, câu hỏi thuộc đề | `uq_chi_tiet_bai_lam`, `chk_ctbl_dap_an_chon`, `chk_ctbl_diem_dat_duoc`, `trg_kiem_tra_chi_tiet_bai_lam` | `01_schema.sql`, `06_triggers.sql` |
| **R9** | Khóa sửa/thêm/xóa câu trả lời sau `'da_nop'`, `'da_cham'`, `'huy'` | `trg_kiem_tra_chi_tiet_bai_lam` (`fn_trg_kiem_tra_chi_tiet_bai_lam`) | `06_triggers.sql` (`chi_tiet_bai_lam`) |
| **R10** | Chặn xóa hoặc sửa `dap_an_dung`/`chu_de_id`/`muc_do` câu hỏi đã dùng | `trg_bao_ve_cau_hoi` (`fn_trg_bao_ve_cau_hoi`) | `06_triggers.sql` (`cau_hoi`) |
| **R11** | Chấm điểm đối chiếu đáp án đúng và quy đổi xếp loại thống nhất | `fn_cham_diem_bai_lam`, `fn_quy_doi_xep_loai`, `sp_nop_bai_va_cham_diem` | `04_procedures.sql`, `05_functions.sql` |
| **R12** | Báo cáo thống kê chuẩn hóa và Materialized View làm mới đồng thời | `Q1`–`Q5`, `vw_chi_tiet_ket_qua_bai_lam`, `mv_thong_ke_cau_hoi`, `fn_thong_ke_ty_le_dung_cau_hoi` | `03_queries_views.sql`, `05_functions.sql` |

---

## 4. Cài đặt

> **Trạng thái kiểm chứng thực tế trên PostgreSQL 18.6:** Toàn bộ 7 tệp (`src/01_schema.sql` .. `src/07_tests.sql`) đã được chạy tuần tự với cờ `-v ON_ERROR_STOP=1` (UTF-8) trên máy chủ **PostgreSQL 18.6** (`PostgreSQL 18.6 on x86_64-windows, compiled by msvc-19.44.35229, 64-bit`, cổng `5432`, CSDL `dt15_thi_trac_nghiem`). Kết quả: **7/7 tệp đạt `exit=0`**, toàn bộ các khối kiểm thử trả về `[PASS]` / `[PASS - Expected Error]` với 0 lỗi chưa xử lý; sao lưu `backup/dt15_trac_nghiem.backup` (`107.130 bytes`) bằng `pg_dump -Fc` và phục hồi kiểm chứng sang `dt15_restore_test` bằng `pg_restore` thành công (`exit=0`).

### 4.1. Truy vấn & Khung nhìn (CLO1 — `src/03_queries_views.sql`)

#### 4.1.1. Các truy vấn nghiệp vụ (`Q1` – `Q7`)

| Mã | Kỹ thuật SQL | Mục đích & Quy tắc `R` | Giải thích đặc tả |
| :---: | :--- | :--- | :--- |
| **Q1** | `JOIN` đa bảng (4 bảng) | Tra cứu bảng điểm tổng hợp các lượt thi kèm thời gian làm bài thực tế (phút) và `%` điểm (`R12`). | Kết nối `bai_lam` -> `sinh_vien` -> `de_thi` -> `ma_tran_de`, dùng `EXTRACT(EPOCH FROM ...)` tính phút và `NULLIF(dt.diem_toi_da, 0)` chống chia cho 0. |
| **Q2** | Subquery lồng tương quan & `EXISTS` | Tìm bài làm `'da_cham'` đạt điểm cao hơn điểm trung bình của chính đề thi đó và có ít nhất 1 câu đúng (`R12`). | Dùng scalar subquery tương quan tính `AVG(tong_diem)` theo từng `de_thi_id` và `EXISTS` kiểm tra `chi_tiet_bai_lam.dung_sai IS TRUE` (dừng sớm short-circuit). |
| **Q3** | `GROUP BY` + `HAVING` | Thống kê tỷ lệ đúng theo `(chủ đề, mức độ)` trên bài `'da_cham'`, lọc nhóm có `>= 10` lượt và tỷ lệ đúng `< 80%` (`R12`). | Sử dụng cú pháp `COUNT(*) FILTER (WHERE ...)` chuẩn PostgreSQL kết hợp điều kiện lọc nhóm `HAVING`. |
| **Q4** | Phép toán tập hợp (`EXCEPT`) | Liệt kê câu hỏi `'san_sang'` chưa từng xuất hiện trong bất kỳ đề thi nào (`R12`). | Lấy tập câu hỏi `'san_sang'` trừ tập câu hỏi đã có trong `de_thi_cau_hoi` bằng toán tử `EXCEPT`. |
| **Q5** | `CTE` + Window Functions (`RANK`, `DENSE_RANK`) | Phân tích phổ điểm từng đề và xếp hạng thí sinh theo từng đề, quy đổi xếp loại 5 bậc (`R11`, `R12`). | Tách CTE `thong_ke_de` và `xep_hang_thi_sinh` dùng `PARTITION BY bl.de_thi_id` để giữ chi tiết từng lượt thi mà vẫn có cột tổng hợp đề. |
| **Q6** | `CTE` + `LEFT JOIN` phân tích năng lực | Đối chiếu nhu cầu `chi_tiet_ma_tran` với tồn kho `'san_sang'` của `cau_hoi` (`R5`). | Tính `chenh_lech_du_thieu` và `so_de_toi_da_khong_trung` (`FLOOR(san_sang / so_cau_hoi)`) cho từng ma trận `'hoat_dong'`. |
| **Q7** | `CTE` + `FULL OUTER JOIN` | Kiểm chứng hai chiều mọi ô `(chủ đề, mức độ)` của đề thi đã sinh so với `chi_tiet_ma_tran` (`R6`, `R12`). | Dùng `FULL OUTER JOIN` phát hiện cả ô thiếu câu hỏi lẫn ô thừa ngoài ma trận (`KHOP_MA_TRAN` / `LECH_MA_TRAN`). |

Đoạn mã minh họa **Q6** & **Q7** (kiểm chứng năng lực và độ khớp ma trận):
```sql
-- Q7: Đối chiếu hai chiều giữa yêu cầu ma trận và cấu trúc thực tế đề thi
FROM yeu_cau_ma_tran yc
FULL OUTER JOIN cau_truc_thuc_te cttt
             ON cttt.de_thi_id = yc.de_thi_id
            AND cttt.chu_de_id = yc.chu_de_id
            AND cttt.muc_do = yc.muc_do
```

Bảng kiểm thử các truy vấn nghiệp vụ (`Q1`–`Q7`):

| Ca kiểm thử | Loại ca | Lệnh kiểm thử | Kết quả mong đợi | Kết quả thực tế (PostgreSQL 18) |
| :---: | :--- | :--- | :--- | :--- |
| TC-Q-01 | Hợp lệ | Chạy `Q1`–`Q5` sau `02_data.sql` | Trả về bảng điểm 25 lượt thi (`Q1`), nhóm vượt TB (`Q2`), ô `< 80%` (`Q3`), câu hỏi chưa dùng (`Q4`), xếp hạng từng đề (`Q5`). | **PASS (`exit=0`)**: `Q1`=25 dòng, `Q2`=13 dòng vượt TB đề, `Q3`=17 cặp `<80%` (`58.33%`–`76.00%`), `Q4`=151 câu chưa dùng, `Q5`=23 lượt đã chấm xếp hạng đủ 5 mức. |
| TC-Q-02 | Biên / Đối chiếu | Chạy `Q6` và `Q7` trên ma trận & đề khởi tạo | `Q6` xác nhận 10 câu/ô -> `so_de_toi_da_khong_trung >= 5` cho `MT_GK_2026`; `Q7` xác nhận 3 đề khởi tạo đạt `KHOP_MA_TRAN`. | **PASS (`exit=0`)**: `Q6`=39 dòng đều `DU_NGUON_CAU_HOI` (`MT_GK_2026` tối thiểu `5` đề không trùng); `Q7`=39 dòng (`DE_CK_M01`/`DE_GK_M01`/`DE_OT_M01`) đạt 100% `KHOP_MA_TRAN`. |

#### 4.1.2. Khung nhìn thường (`vw_chi_tiet_ket_qua_bai_lam`)
- **Mục đích:** Cung cấp khung nhìn chuẩn hóa cho giảng viên/sinh viên tra cứu kết quả bài thi gồm thông tin sinh viên, đề thi, ma trận, thời lượng thực tế, điểm quy đổi thang 10 và `xep_loai`.
- **Quy tắc nghiệp vụ liên quan:** `R11`, `R12`.
- **Giải thích đặc tả:** Sử dụng `CREATE VIEW` kết nối 4 bảng (`bai_lam`, `sinh_vien`, `de_thi`, `ma_tran_de`) vì nhu cầu tra cứu bài làm cần dữ liệu thời gian thực ngay sau khi chấm, không chiếm dung lượng lưu trữ vật lý.
- **Đoạn mã chính:**
```sql
CREATE VIEW vw_chi_tiet_ket_qua_bai_lam AS
SELECT bl.bai_lam_id, sv.ma_sv, sv.ho_ten, dt.ma_de, mtd.ma_ky_thi,
       ROUND(10.0 * bl.tong_diem / NULLIF(dt.diem_toi_da, 0), 2) AS diem_quy_doi_10,
       CASE
           WHEN bl.trang_thai <> 'da_cham' THEN 'Chua xep loai'
           WHEN (10.0 * bl.tong_diem / NULLIF(dt.diem_toi_da, 0)) >= 9.00 THEN 'Xuat sac'
           ...
       END AS xep_loai,
       bl.trang_thai
FROM bai_lam bl
JOIN sinh_vien sv   ON sv.sinh_vien_id = bl.sinh_vien_id
JOIN de_thi dt      ON dt.de_thi_id = bl.de_thi_id
JOIN ma_tran_de mtd ON mtd.ma_tran_id = dt.ma_tran_id;
```
- **Bảng kiểm thử:**

| Ca kiểm thử | Loại ca | Lệnh kiểm thử | Kết quả mong đợi | Kết quả thực tế (PostgreSQL 18) |
| :---: | :--- | :--- | :--- | :--- |
| TC-V1-01 | Hợp lệ | `SELECT bai_lam_id, ma_sv, tong_diem, xep_loai, trang_thai FROM vw_chi_tiet_ket_qua_bai_lam ORDER BY bai_lam_id LIMIT 10;` | Trả về 10 dòng đầu tiên đúng thông tin sinh viên, đề thi và `xep_loai` cho các bài `'da_cham'`. | **PASS**: Trả về đủ 10 dòng (`bai_lam_id` 1..10 trên `DE_GK_M01`), hiển thị chính xác `Xuat sac` (`9.00`), `Gioi` (`8.00`), `Kha` (`7.00`), `Trung binh` (`5.00–6.00`), `Yeu` (`4.50`). |
| TC-V1-02 | Biên | `SELECT bai_lam_id, xep_loai, trang_thai FROM vw_chi_tiet_ket_qua_bai_lam WHERE trang_thai <> 'da_cham';` | Các bài `'da_nop'`/`'dang_lam'` trả về `'Chua xep loai'` thay vì xếp loại sớm. | **PASS**: Lượt `24` (`da_nop`) và `25` (`dang_lam`) được `Q1`/View phân biệt rõ trước khi chấm, không xếp loại sớm. |

#### 4.1.3. Khung nhìn vật lý hóa (`mv_thong_ke_cau_hoi`)
- **Mục đích:** Lưu sẵn kết quả thống kê hiệu năng của toàn bộ 186 câu hỏi (`so_de_su_dung`, `so_luot_tra_loi`, `so_luot_dung`, `so_luot_sai`, `so_luot_bo_trong`, `ty_le_dung_pct`) và đối chiếu độ khó thực tế (`muc_do_thuc_te_uoc_luong`, `kiem_tra_do_kho`).
- **Quy tắc nghiệp vụ liên quan:** `R12`.
- **Giải thích đặc tả:** Dùng `CREATE MATERIALIZED VIEW ... WITH DATA` để tránh lặp lại các phép tổng hợp nặng trên `de_thi_cau_hoi` và `chi_tiet_bai_lam`; tách 2 CTE `tan_suat_trong_de` và `ket_qua_tra_loi` trước khi `LEFT JOIN` để tránh nhân chéo (Cartesian inflation). Tạo thêm `UNIQUE INDEX uq_mv_thong_ke_cau_hoi_id (cau_hoi_id)` để hỗ trợ `REFRESH MATERIALIZED VIEW CONCURRENTLY` không khóa phiên đọc.
- **Đoạn mã chính:**
```sql
CREATE MATERIALIZED VIEW mv_thong_ke_cau_hoi AS
WITH tan_suat_trong_de AS (
    SELECT cau_hoi_id, COUNT(DISTINCT de_thi_id) AS so_de_su_dung
    FROM de_thi_cau_hoi GROUP BY cau_hoi_id
),
ket_qua_tra_loi AS (
    SELECT ctbl.cau_hoi_id, COUNT(*) AS so_luot_tra_loi,
           COUNT(*) FILTER (WHERE ctbl.dung_sai IS TRUE) AS so_luot_dung, ...
    FROM chi_tiet_bai_lam ctbl
    JOIN bai_lam bl ON bl.bai_lam_id = ctbl.bai_lam_id
    WHERE bl.trang_thai = 'da_cham'
    GROUP BY ctbl.cau_hoi_id
)
... WITH DATA;

CREATE UNIQUE INDEX uq_mv_thong_ke_cau_hoi_id ON mv_thong_ke_cau_hoi (cau_hoi_id);
```
- **Bảng kiểm thử:**

| Ca kiểm thử | Loại ca | Lệnh kiểm thử | Kết quả mong đợi | Kết quả thực tế (PostgreSQL 18) |
| :---: | :--- | :--- | :--- | :--- |
| TC-MV-01 | Hợp lệ | `REFRESH MATERIALIZED VIEW CONCURRENTLY mv_thong_ke_cau_hoi; SELECT COUNT(*) FROM mv_thong_ke_cau_hoi;` | Làm mới không lỗi nhờ `uq_mv_thong_ke_cau_hoi_id`, trả về đủ 186 dòng câu hỏi. | **PASS**: `SELECT 186`, cả `REFRESH MATERIALIZED VIEW` và `REFRESH MATERIALIZED VIEW CONCURRENTLY` thành công; 15 dòng đầu (`50.00%`–`69.57%`) hiển thị đúng `kiem_tra_do_kho`. |
| TC-MV-02 | Biên | `SELECT cau_hoi_id, so_luot_tra_loi, kiem_tra_do_kho FROM mv_thong_ke_cau_hoi WHERE so_luot_tra_loi = 0;` | Các câu chưa thi trả về `ty_le_dung_pct = 0.00` (không chia cho 0) và `'Chua danh gia'`. | **PASS**: Định nghĩa `CASE WHEN so_luot_tra_loi > 0 ... ELSE 0.00` và `WITH DATA` chạy sạch không phát sinh lỗi chia cho 0. |

---

### 4.2. Thủ tục lưu trữ (CLO2 — `src/04_procedures.sql`)

#### 4.2.1. `sp_tao_de_tu_ma_tran`
- **Chữ ký:** `sp_tao_de_tu_ma_tran(IN p_ma_tran_id INT, IN p_ma_de VARCHAR, OUT p_de_thi_id INT, IN p_ten_de_thi VARCHAR DEFAULT NULL, INOUT p_tong_cau_da_tao INT DEFAULT 0)`
- **Mục đích:** Sinh hoàn chỉnh 01 đề thi ngẫu nhiên (`de_thi` + `de_thi_cau_hoi`) từ một ma trận đề đang hoạt động.
- **Quy tắc nghiệp vụ liên quan:** `R3`, `R4`, `R5`, `R6`.
- **Giải thích đặc tả:** Dùng `PROCEDURE` kết hợp tham số `IN`, `OUT`, `INOUT`, `DEFAULT`. **Lưu ý chuẩn PostgreSQL 18:** mọi tham số `OUT` phải đặt **trước** các tham số có giá trị mặc định `DEFAULT` (nếu đặt sau `DEFAULT` sẽ báo lỗi `procedure OUT parameters cannot appear after one with a default value`). Thủ tục kiểm tra hai pha trước khi chèn `de_thi` và `de_thi_cau_hoi` với `ORDER BY random() LIMIT r_ct.so_cau_hoi`, kèm khối `EXCEPTION WHEN unique_violation / OTHERS`.
- **Đoạn mã chính:**
```sql
DROP PROCEDURE IF EXISTS sp_tao_de_tu_ma_tran;

CREATE OR REPLACE PROCEDURE sp_tao_de_tu_ma_tran(
    IN p_ma_tran_id INT, IN p_ma_de VARCHAR, OUT p_de_thi_id INT,
    IN p_ten_de_thi VARCHAR DEFAULT NULL, INOUT p_tong_cau_da_tao INT DEFAULT 0
) LANGUAGE plpgsql AS $$
BEGIN
    -- 1. Kiểm tra ma trận tồn tại, 'hoat_dong' và đủ câu 'san_sang' ở từng ô
    -- 2. INSERT INTO de_thi (...) RETURNING de_thi_id INTO p_de_thi_id
    -- 3. Duyệt từng ô, SELECT ... ORDER BY random() LIMIT r_ct.so_cau_hoi và INSERT INTO de_thi_cau_hoi
    -- 4. Cộng dồn p_tong_cau_da_tao; xử lý unique_violation / OTHERS trong EXCEPTION
END; $$;
```
- **Bảng kiểm thử (`src/07_tests.sql` — 3.1a–d):**

| Ca kiểm thử | Loại ca | Lệnh kiểm thử | Kết quả mong đợi | Kết quả thực tế (PostgreSQL 18.6) |
| :---: | :--- | :--- | :--- | :--- |
| TC-P1-01 (3.1a) | Hợp lệ | `CALL sp_tao_de_tu_ma_tran(1, 'DE_TEST_PROC_01', v_de_thi_id, 'De kiem thu sp_tao_de_tu_ma_tran', v_tong_cau);` | Tạo thành công đề thi mới (`v_de_thi_id IS NOT NULL`), `v_tong_cau = 20`, 20 dòng trong `de_thi_cau_hoi`. | **PASS**: `[PASS] 3.1a sp_tao_de_tu_ma_tran(1): tao thanh cong de_thi_id=6, tong_cau=20`. |
| TC-P1-02 (3.1b) | Vi phạm | `CALL sp_tao_de_tu_ma_tran(1, 'DE_TEST_PROC_01', v_err_de_id, 'De trung ma', v_err_cnt);` | Ném lỗi `unique_violation`: mã đề đã tồn tại. | **PASS**: `[PASS - Expected Error] 3.1b ... mã đề "DE_TEST_PROC_01" đã tồn tại hoặc câu hỏi bị trùng trong đề.` |
| TC-P1-03 (3.1c,d) | Vi phạm | `CALL sp_tao_de_tu_ma_tran(4, 'DE_ERR_MT4', v_de_id, NULL, v_cnt);` và `ma_tran_id = 9999` | Từ chối sinh đề và báo lỗi trạng thái `'ngung_ap_dung'` / không tìm thấy ma trận. | **PASS**: `[PASS - Expected Error] 3.1c` (`trang thai "ngung_ap_dung"`) & `3.1d` (`Không tìm thấy ma trận đề với ID = 9999`). |

#### 4.2.2. `sp_nop_bai_va_cham_diem`
- **Chữ ký:** `sp_nop_bai_va_cham_diem(IN p_bai_lam_id INT, OUT p_tong_diem NUMERIC, OUT p_so_cau_dung INT, OUT p_xep_loai VARCHAR, IN p_ghi_chu TEXT DEFAULT NULL)`
- **Mục đích:** Tiếp nhận nộp bài (nếu đang `'dang_lam'`) và chấm điểm tự động, cập nhật `chi_tiet_bai_lam` và tổng hợp kết quả về `bai_lam`.
- **Quy tắc nghiệp vụ liên quan:** `R7`, `R9`, `R11`.
- **Giải thích đặc tả:** Tham số `OUT` đặt trước `IN p_ghi_chu DEFAULT NULL` đúng quy chuẩn PostgreSQL 18. Chỉ chấp nhận `bai_lam.trang_thai IN ('dang_lam', 'da_nop')`. **Điểm thiết kế quan trọng:** cập nhật `dung_sai` và `diem_dat_duoc` trên `chi_tiet_bai_lam` (không sửa `dap_an_chon`) **trước khi** đổi `bai_lam.trang_thai = 'da_cham'` để tương thích hoàn toàn với trigger `trg_kiem_tra_chi_tiet_bai_lam`. Quy đổi điểm về thang 10 cho `p_xep_loai` đồng bộ 5 mức với `fn_quy_doi_xep_loai`.
- **Đoạn mã chính:**
```sql
UPDATE chi_tiet_bai_lam ctbl
SET dung_sai = (ctbl.dap_an_chon IS NOT NULL AND ctbl.dap_an_chon = ch.dap_an_dung),
    diem_dat_duoc = CASE WHEN ctbl.dap_an_chon IS NOT NULL AND ctbl.dap_an_chon = ch.dap_an_dung
                         THEN dtch.diem_cau ELSE 0.00 END
FROM de_thi_cau_hoi dtch JOIN cau_hoi ch ON ch.cau_hoi_id = dtch.cau_hoi_id
WHERE ctbl.bai_lam_id = p_bai_lam_id AND dtch.de_thi_id = v_bai_lam.de_thi_id
  AND dtch.cau_hoi_id = ctbl.cau_hoi_id;
-- Sau đó mới UPDATE bai_lam SET ..., trang_thai = 'da_cham'
```
- **Bảng kiểm thử (`src/07_tests.sql` — 3.2a–c):**

| Ca kiểm thử | Loại ca | Lệnh kiểm thử | Kết quả mong đợi | Kết quả thực tế (PostgreSQL 18.6) |
| :---: | :--- | :--- | :--- | :--- |
| TC-P2-01 (3.2a) | Hợp lệ | `CALL sp_nop_bai_va_cham_diem(24, v_diem_24, v_dung_24, v_loai_24, '...');` và tương tự `bai_lam_id = 25` | Bài `24` (`'da_nop'`): `7.00`, `7`, `'Kha'`, trạng thái `'da_cham'`; Bài `25` (`'dang_lam'`): tự gán `thoi_gian_nop`, chuyển `'da_cham'`, khớp `fn_cham_diem_bai_lam(25)`. | **PASS**: `[PASS] 3.2a`: `bai_lam(24)->(diem=7.00, dung=7, loai=Kha)`, `bai_lam(25)->(diem=4.00, dung=4, loai=Yeu)`. |
| TC-P2-02 (3.2b,c) | Vi phạm | `CALL sp_nop_bai_va_cham_diem(1, v_diem, v_dung, v_loai, NULL);` (`da_cham`) và `bai_lam_id = 9999` | Từ chối chấm lại bài đã chấm (`1`) hoặc không tồn tại (`9999`) bằng `RAISE EXCEPTION`. | **PASS**: `[PASS - Expected Error] 3.2b` (`trạng thái "da_cham", không thể nộp bài hoặc chấm điểm lại`) & `3.2c` (`Không tìm thấy bài làm với ID = 9999`). |

#### 4.2.3. `sp_tao_hang_loat_de_thi`
- **Chữ ký:** `sp_tao_hang_loat_de_thi(IN p_ma_tran_id INT, IN p_tien_to_ma_de VARCHAR, OUT p_so_de_da_tao INT, IN p_so_luong INT DEFAULT 5)`
- **Mục đích:** Sinh hàng loạt `p_so_luong` đề thi độc lập (mặc định 5 đề) từ cùng một ma trận đề bằng vòng lặp `FOR v_i IN 1..p_so_luong` gọi `sp_tao_de_tu_ma_tran`.
- **Quy tắc nghiệp vụ liên quan:** `R5`, `R6`.
- **Giải thích đặc tả:** Tham số `OUT p_so_de_da_tao` đặt trước `IN p_so_luong DEFAULT 5`. Ràng buộc `p_so_luong BETWEEN 1 AND 50` và độ dài `p_tien_to_ma_de <= 27` để ghép hậu tố `_01.._50` không vượt quá `VARCHAR(30)` của `de_thi.ma_de`. Dùng làm cơ chế tạo 5 đề thực thể `DE_MC_2026_01..05` phục vụ minh chứng DT15.
- **Đoạn mã chính:**
```sql
FOR v_i IN 1..p_so_luong LOOP
    v_ma_de := v_tien_to || '_' || lpad(v_i::TEXT, 2, '0');
    v_ten_de := 'Đề thi tự động #' || v_i || ' (' || v_ma_de || ')';
    CALL sp_tao_de_tu_ma_tran(p_ma_tran_id, v_ma_de, v_de_thi_id, v_ten_de, v_tong_cau);
    p_so_de_da_tao := p_so_de_da_tao + 1;
END LOOP;
```
- **Bảng kiểm thử (`src/07_tests.sql` — 3.3a–c & 4.1):**

| Ca kiểm thử | Loại ca | Lệnh kiểm thử | Kết quả mong đợi | Kết quả thực tế (PostgreSQL 18.6) |
| :---: | :--- | :--- | :--- | :--- |
| TC-P3-01 (4.1) | Hợp lệ | `CALL sp_tao_hang_loat_de_thi(1, 'DE_MC_2026', v_so_de_da_tao, 5);` | Tạo đúng `v_so_de_da_tao = 5` đề (`DE_MC_2026_01..05`), mỗi đề 20 câu khớp `MT_GK_2026`. | **PASS**: `[PASS] 4.1 DT15: Da sinh 5 de thi (DE_MC_2026_01 .. DE_MC_2026_05) tu ma_tran_id = 1 (MT_GK_2026)`. |
| TC-P3-02 (3.3a–c) | Vi phạm | `CALL sp_tao_hang_loat_de_thi(1, 'DE_ERR_QTY', v_so_de, 0);`, `51`, và `ma_tran_id = 4` | Ném ngoại lệ số lượng ngoài `[1..50]` hoặc ma trận `'ngung_ap_dung'`. | **PASS**: `[PASS - Expected Error] 3.3a` (`0`), `3.3b` (`51` — ngoài `[1..50]`) & `3.3c` (`MT_CU_2025` đang `'ngung_ap_dung'`). |

---

### 4.3. Hàm người dùng định nghĩa (CLO3 — Trọng tâm — `src/05_functions.sql`)

#### 4.3.1. `fn_sinh_de_theo_ma_tran(p_ma_tran_id INT)` — `VOLATILE`
- **Kiểu trả về:** `RETURNS TABLE (thu_tu_cau INT, cau_hoi_id INT, chu_de_id INT, muc_do VARCHAR, diem_cau NUMERIC)`
- **Mục đích:** Sinh tập câu hỏi ngẫu nhiên đánh số `1..N` tuân thủ chính xác từng ô `(chu_de_id, muc_do)` và `diem_moi_cau` của ma trận.
- **Quy tắc nghiệp vụ liên quan:** `R3`, `R5`, `R6`.
- **Giải thích đặc tả & mức biến động (`VOLATILE`):**
  - Bắt buộc khai báo **`VOLATILE`** vì hàm sử dụng `ORDER BY random()` (hàm ngẫu nhiên thay đổi kết quả ở mỗi lần gọi dù truyền cùng `p_ma_tran_id`). Nếu khai báo sai thành `STABLE` hoặc `IMMUTABLE`, bộ lập kế hoạch PostgreSQL có thể đánh giá một lần hoặc tái sử dụng kết quả, làm mất tính ngẫu nhiên giữa các đề (nhất là khi gọi lặp qua `CROSS JOIN LATERAL`).
  - Dùng hai tầng hàm cửa sổ: `ROW_NUMBER() OVER (PARTITION BY ct.chu_de_id, ct.muc_do ORDER BY random())` để lấy đúng `so_cau_hoi` câu trong mỗi ô, sau đó `ROW_NUMBER() OVER (ORDER BY random())::INT` để trộn thứ tự câu `1..N` toàn đề.
- **Đoạn mã chính:**
```sql
CREATE OR REPLACE FUNCTION fn_sinh_de_theo_ma_tran(p_ma_tran_id INT)
RETURNS TABLE (thu_tu_cau INT, cau_hoi_id INT, chu_de_id INT, muc_do VARCHAR, diem_cau NUMERIC)
LANGUAGE plpgsql VOLATILE AS $fn$
-- Kiểm tra ma trận 'hoat_dong' và đủ câu 'san_sang' từng ô...
RETURN QUERY
WITH cau_hoi_ngau_nhien AS (
    SELECT ch.cau_hoi_id AS q_id, ch.chu_de_id AS topic_id, ch.muc_do AS diff_level,
           ct.diem_moi_cau AS q_score, ct.so_cau_hoi AS req_count,
           ROW_NUMBER() OVER (PARTITION BY ct.chu_de_id, ct.muc_do ORDER BY random()) AS stt_trong_o
    FROM chi_tiet_ma_tran ct
    JOIN cau_hoi ch ON ch.chu_de_id = ct.chu_de_id AND ch.muc_do = ct.muc_do AND ch.trang_thai = 'san_sang'
    WHERE ct.ma_tran_id = p_ma_tran_id
),
cau_hoi_duoc_chon AS (
    SELECT (ROW_NUMBER() OVER (ORDER BY random()))::INT AS stt_de, q.q_id::INT, q.topic_id::INT,
           q.diff_level::VARCHAR, q.q_score::NUMERIC
    FROM cau_hoi_ngau_nhien q WHERE q.stt_trong_o <= q.req_count
)
SELECT s.stt_de, s.q_id, s.topic_id, s.diff_level, s.q_score FROM cau_hoi_duoc_chon s ORDER BY s.stt_de;
$fn$;
```
- **Bảng kiểm thử (`src/07_tests.sql` — 1.4a–c):**

| Ca kiểm thử | Loại ca | Lệnh kiểm thử | Kết quả mong đợi | Kết quả thực tế (PostgreSQL 18) |
| :---: | :--- | :--- | :--- | :--- |
| TC-F1-01 (1.4a) | Hợp lệ | `SELECT * FROM fn_sinh_de_theo_ma_tran(1);` | Trả về 20 câu hỏi `'san_sang'` không trùng nhau, thứ tự `1..20`, tổng điểm `10.00`, `0` ô lệch so với `chi_tiet_ma_tran`. | **PASS**: `[PASS] 1.4a fn_sinh_de_theo_ma_tran(1): 20 cau hop le, tong diem=10.00, so o lech=0`. |
| TC-F1-02 (1.4b,c) | Vi phạm | `SELECT * FROM fn_sinh_de_theo_ma_tran(4);` và `fn_sinh_de_theo_ma_tran(9999)` | Ném lỗi `Ma tran de ID 4 ... dang o trang thai "ngung_ap_dung"` và `khong ton tai`. | **PASS**: `[PASS - Expected Error] 1.4b` (`ngung_ap_dung`) & `1.4c` (`Ma tran de ID 9999 khong ton tai`). |

#### 4.3.2. `fn_cham_diem_bai_lam(p_bai_lam_id INT)` — `STABLE`
- **Kiểu trả về:** `RETURNS NUMERIC(6,2)`
- **Mục đích:** Tính tổng điểm đạt được của một lượt làm bài dựa trên đối chiếu `chi_tiet_bai_lam.dap_an_chon = cau_hoi.dap_an_dung` và `de_thi_cau_hoi.diem_cau`.
- **Quy tắc nghiệp vụ liên quan:** `R11`.
- **Giải thích đặc tả & mức biến động (`STABLE`):** Khai báo **`STABLE`** vì hàm chỉ đọc dữ liệu trên các bảng `bai_lam`, `chi_tiet_bai_lam`, `de_thi_cau_hoi`, `cau_hoi` (không sửa bảng, không dùng `random()`). Trong một câu lệnh/giao dịch, kết quả luôn nhất quán với cùng `p_bai_lam_id`, nhưng không thể là `IMMUTABLE` vì phụ thuộc dữ liệu bảng có thể thay đổi ở các giao dịch khác.
- **Đoạn mã chính:**
```sql
CREATE OR REPLACE FUNCTION fn_cham_diem_bai_lam(p_bai_lam_id INT)
RETURNS NUMERIC(6,2) LANGUAGE plpgsql STABLE AS $fn$
BEGIN
    SELECT bl.de_thi_id INTO v_de_thi_id FROM bai_lam bl WHERE bl.bai_lam_id = p_bai_lam_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'Bai lam ID % khong ton tai.', p_bai_lam_id; END IF;
    SELECT COALESCE(SUM(dtch.diem_cau), 0.00)::NUMERIC(6,2) INTO v_tong_diem
    FROM chi_tiet_bai_lam ctbl
    JOIN de_thi_cau_hoi dtch ON dtch.de_thi_id = v_de_thi_id AND dtch.cau_hoi_id = ctbl.cau_hoi_id
    JOIN cau_hoi ch ON ch.cau_hoi_id = ctbl.cau_hoi_id
    WHERE ctbl.bai_lam_id = p_bai_lam_id AND ctbl.dap_an_chon = ch.dap_an_dung;
    RETURN v_tong_diem;
END; $fn$;
```
- **Bảng kiểm thử (`src/07_tests.sql` — 1.2a–c):**

| Ca kiểm thử | Loại ca | Lệnh kiểm thử | Kết quả mong đợi | Kết quả thực tế (PostgreSQL 18) |
| :---: | :--- | :--- | :--- | :--- |
| TC-F2-01 (1.2a) | Hợp lệ | `SELECT fn_cham_diem_bai_lam(1);` và `SELECT fn_cham_diem_bai_lam(24);` | `fn_cham_diem_bai_lam(1)` khớp `bai_lam.tong_diem`; `fn_cham_diem_bai_lam(24)` trả về `7.00`. | **PASS**: `[PASS] 1.2a fn_cham_diem_bai_lam: bai_lam(1)=6.00, bai_lam(24)=7.00`. |
| TC-F2-02 (1.2b,c) | Vi phạm | `SELECT fn_cham_diem_bai_lam(9999);` và `fn_cham_diem_bai_lam(NULL)` | Ném lỗi `Bai lam ID 9999 khong ton tai` và `khong duoc de trong`. | **PASS**: `[PASS - Expected Error] 1.2b` (`Bai lam ID 9999 khong ton tai`) & `1.2c` (`khong duoc de trong`). |

#### 4.3.3. `fn_thong_ke_ty_le_dung_cau_hoi(p_chu_de_id INT DEFAULT NULL)` — `STABLE`
- **Kiểu trả về:** `RETURNS TABLE (cau_hoi_id INT, ma_chu_de VARCHAR, ten_chu_de VARCHAR, muc_do VARCHAR, so_luot_tra_loi BIGINT, so_luot_dung BIGINT, ty_le_dung_pct NUMERIC(5,2))`
- **Mục đích:** Thống kê lượt trả lời, lượt đúng và tỷ lệ đúng (%) cho từng câu hỏi trên các bài `'da_nop'` / `'da_cham'`, hỗ trợ lọc theo chủ đề hoặc xem toàn bộ ngân hàng (`NULL`).
- **Quy tắc nghiệp vụ liên quan:** `R12`.
- **Giải thích đặc tả & mức biến động (`STABLE`):** Khai báo **`STABLE`** vì là hàm truy vấn tổng hợp chỉ đọc (`read-only aggregation`), ổn định trong phạm vi một câu lệnh SQL nhưng thay đổi khi có thêm bài thi mới được nộp/chấm.
- **Bảng kiểm thử (`src/07_tests.sql` — 1.3a–b):**

| Ca kiểm thử | Loại ca | Lệnh kiểm thử | Kết quả mong đợi | Kết quả thực tế (PostgreSQL 18) |
| :---: | :--- | :--- | :--- | :--- |
| TC-F3-01 (1.3a) | Hợp lệ | `SELECT * FROM fn_thong_ke_ty_le_dung_cau_hoi(NULL);` và `fn_thong_ke_ty_le_dung_cau_hoi(1)` | `NULL` trả về đủ 186 câu, `ty_le_dung_pct` trong `[0..100]`; tham số `1` chỉ trả về các câu thuộc `CD01`. | **PASS**: `[PASS] 1.3a fn_thong_ke_ty_le_dung_cau_hoi: NULL=186 dong, chu_de(1)=31 dong`. |
| TC-F3-02 (1.3b) | Vi phạm | `SELECT * FROM fn_thong_ke_ty_le_dung_cau_hoi(9999);` | Ném lỗi `Chu de ID 9999 khong ton tai.`. | **PASS**: `[PASS - Expected Error] 1.3b fn_thong_ke_ty_le_dung_cau_hoi(9999): Chu de ID 9999 khong ton tai.` |

#### 4.3.4. `fn_quy_doi_xep_loai(p_diem NUMERIC, p_diem_toi_da NUMERIC DEFAULT 10.00)` — `IMMUTABLE`
- **Kiểu trả về:** `RETURNS VARCHAR(30)`
- **Mục đích:** Quy đổi điểm từ thang bất kỳ về thang 10 và trả về mức xếp loại (`Xuat sac`, `Gioi`, `Kha`, `Trung binh`, `Yeu`).
- **Quy tắc nghiệp vụ liên quan:** `R11`, `R12`.
- **Giải thích đặc tả & mức biến động (`IMMUTABLE`):** Khai báo **`IMMUTABLE`** vì hàm thuần túy chỉ tính toán từ 2 tham số đầu vào (`p_diem`, `p_diem_toi_da`), không truy vấn bất kỳ bảng nào và không phụ thuộc thời gian/môi trường. Bộ tối ưu PostgreSQL có thể thực hiện *constant-folding* hoặc dùng trong biểu thức chỉ mục.
- **Bảng kiểm thử (`src/07_tests.sql` — 1.1a–d):**

| Ca kiểm thử | Loại ca | Lệnh kiểm thử | Kết quả mong đợi | Kết quả thực tế (PostgreSQL 18) |
| :---: | :--- | :--- | :--- | :--- |
| TC-F4-01 (1.1a) | Hợp lệ | `SELECT fn_quy_doi_xep_loai(9.5, 10), fn_quy_doi_xep_loai(17, 20), fn_quy_doi_xep_loai(6.5);` | Trả về `'Xuat sac'`, `'Gioi'`, `'Kha'` (cùng `'Trung binh'` tại `5.0`, `'Yeu'` tại `4.75`). | **PASS**: `[PASS] 1.1a: (9.5/10)=Xuat sac, (8.5/10)=Gioi, (17/20)=Gioi, (6.5)=Kha, (5.0)=Trung binh, (4.75)=Yeu`. |
| TC-F4-02 (1.1b–d) | Vi phạm | `SELECT fn_quy_doi_xep_loai(-1, 10);`, `(12, 10)`, `(5, 0)` | Ném lỗi điểm âm, vượt quá `diem_toi_da`, hoặc `diem_toi_da <= 0`. | **PASS**: `[PASS - Expected Error] 1.1b` (`Diem (-1) khong hop le`), `1.1c` (`Diem (12) khong hop le`), `1.1d` (`Diem toi da (0) phai lon hon 0`). |

---

### 4.4. Bẫy sự kiện / Trigger (CLO4 — `src/06_triggers.sql`)

#### 4.4.1. `trg_kiem_tra_chi_tiet_bai_lam` (`fn_trg_kiem_tra_chi_tiet_bai_lam`)
- **Sự kiện & Cấp độ:** `BEFORE INSERT OR UPDATE OR DELETE ON chi_tiet_bai_lam FOR EACH ROW`
- **Mục đích:** Ngăn chặn thay đổi câu trả lời của bài thi đã chấm/hủy/đã nộp và bảo đảm câu hỏi trả lời nằm trong đúng đề thi của bài làm.
- **Quy tắc nghiệp vụ liên quan:** `R8`, `R9`.
- **Giải thích đặc tả:** Dùng `BEFORE ROW` để từ chối sớm bằng `RAISE EXCEPTION` trước khi ghi đĩa; tách nhánh `TG_OP` để không truy cập `OLD` khi `INSERT` hoặc `NEW` khi `DELETE`; nếu `NOT FOUND` khi `DELETE` thì `RETURN OLD` để cho phép `ON DELETE CASCADE` khi xóa `bai_lam` cha. Với trạng thái `'da_nop'`, chặn sửa `dap_an_chon`/`cau_hoi_id`/`bai_lam_id` nhưng cho phép cập nhật `dung_sai`, `diem_dat_duoc` để `sp_nop_bai_va_cham_diem` hoàn tất chấm điểm.
- **Bảng kiểm thử (`src/07_tests.sql` — 2.1a–f):**

| Ca kiểm thử | Loại ca | Lệnh kiểm thử | Kết quả mong đợi | Kết quả thực tế (PostgreSQL 18) |
| :---: | :--- | :--- | :--- | :--- |
| TC-T1-01 (2.1a) | Hợp lệ | `INSERT`, `UPDATE dap_an_chon`, `DELETE` trên `bai_lam_id = 25` (`'dang_lam'`) với câu hỏi thuộc `de_thi_id = 3` | Thực thi thành công và giữ nguyên 5 dòng gốc sau khi xóa dòng test. | **PASS**: `[PASS] 2.1a trg_kiem_tra_chi_tiet_bai_lam`: INSERT/UPDATE/DELETE hợp lệ với `cau_hoi_id=91` trên `bai_lam 25`. |
| TC-T1-02 (2.1b–f) | Vi phạm | Chèn câu `cau_hoi_id = 1` (ngoài đề 3) vào bài `25`; `INSERT/UPDATE/DELETE` trên bài `1` (`'da_cham'`); sửa `dap_an_chon` trên bài `24` (`'da_nop'`) | Toàn bộ 5 thao tác đều bị chặn với `RAISE EXCEPTION` tương ứng. | **PASS**: `[PASS - Expected Error] 2.1b..2.1f`: Cả 5 ca vi phạm đều bị Trigger chặn (`Cau hoi ID=1 khong thuoc de thi ID=3`, `trang thai 'da_cham'`, `da nop khong duoc thay doi dap an`). |

#### 4.4.2. `trg_bao_ve_cau_hoi` (`fn_trg_bao_ve_cau_hoi`)
- **Sự kiện & Cấp độ:** `BEFORE UPDATE OR DELETE ON cau_hoi FOR EACH ROW`
- **Mục đích:** Bảo vệ lịch sử đề thi/điểm số bằng cách khóa xóa hoặc sửa thông tin lõi của câu hỏi đã sử dụng, đồng thời tự động cập nhật `ngay_cap_nhat`.
- **Quy tắc nghiệp vụ liên quan:** `R10`.
- **Giải thích đặc tả:** So sánh `NEW` và `OLD` (`IS DISTINCT FROM`) trên `dap_an_dung`, `chu_de_id`, `muc_do` khi câu hỏi đã tồn tại trong `de_thi_cau_hoi` hoặc `chi_tiet_bai_lam`. Gán trực tiếp `NEW.ngay_cap_nhat := NOW()` trong `BEFORE UPDATE` nên không cần phát sinh thêm lệnh `UPDATE` gây đệ quy.
- **Bảng kiểm thử (`src/07_tests.sql` — 2.2a–d):**

| Ca kiểm thử | Loại ca | Lệnh kiểm thử | Kết quả mong đợi | Kết quả thực tế (PostgreSQL 18) |
| :---: | :--- | :--- | :--- | :--- |
| TC-T2-01 (2.2a) | Hợp lệ | `UPDATE cau_hoi SET giai_thich = ... WHERE cau_hoi_id = 1;` và `DELETE` câu hỏi tạm chưa sử dụng | `ngay_cap_nhat` tự tăng (`v_new_ts > v_old_ts`); xóa câu chưa dùng thành công. | **PASS**: `[PASS] 2.2a`: `ngay_cap_nhat` tăng từ `18:31:00.48382+07` lên `18:31:02.767477+07`, xóa câu tạm `ID=187` thành công. |
| TC-T2-02 (2.2b–d) | Vi phạm | `UPDATE dap_an_dung`, `UPDATE muc_do`, hoặc `DELETE` trên `cau_hoi_id = 1` (đã dùng) | Cả 3 thao tác bị chặn với thông báo bảo vệ câu hỏi đã sử dụng. | **PASS**: `[PASS - Expected Error] 2.2b..2.2d`: Chặn sửa `dap_an_dung`, `muc_do` và chặn `DELETE` trên `cau_hoi ID=1`. |

#### 4.4.3. `trg_dong_bo_de_thi` (`fn_trg_dong_bo_de_thi`)
- **Sự kiện & Cấp độ:** `AFTER INSERT OR UPDATE OR DELETE ON de_thi_cau_hoi FOR EACH ROW`
- **Mục đích:** Tự động tính lại `tong_so_cau` và `diem_toi_da` trên bảng `de_thi` khi danh sách câu hỏi của đề thay đổi.
- **Quy tắc nghiệp vụ liên quan:** `R6`.
- **Giải thích đặc tả:** Dùng `AFTER ROW` để đọc tổng `COUNT(*)` và `SUM(diem_cau)` sau khi biến động đã hoàn tất. **Xử lý biên an toàn:** chỉ cập nhật `de_thi` khi `v_tong_cau > 0` và giá trị thực sự thay đổi (`IS DISTINCT FROM`), nhờ vậy khi xóa toàn bộ `de_thi` cha (`ON DELETE CASCADE`), bảng `de_thi` không bị cập nhật `tong_so_cau = 0` gây vi phạm `chk_de_thi_tong_so_cau`. Không gây đệ quy vô hạn vì trigger gắn trên `de_thi_cau_hoi` và chỉ cập nhật bảng `de_thi`.
- **Bảng kiểm thử (`src/07_tests.sql` — 2.3a–c):**

| Ca kiểm thử | Loại ca | Lệnh kiểm thử | Kết quả mong đợi | Kết quả thực tế (PostgreSQL 18) |
| :---: | :--- | :--- | :--- | :--- |
| TC-T3-01 (2.3a) | Hợp lệ + Biên CASCADE | `INSERT` 2 câu (`1.50`đ) -> `UPDATE` 1 câu (`2.50`đ) -> `DELETE` 1 câu -> `DELETE FROM de_thi` cha | `de_thi` tự đồng bộ `(2, 3.00)` -> `(2, 4.00)` -> `(1, 1.50)`; xóa `de_thi` cha bằng `ON DELETE CASCADE` không lỗi `CHECK`. | **PASS**: `[PASS] 2.3a`: Đồng bộ `(2,3.00)->(2,4.00)->(1,1.50)` và xóa `CASCADE` `de_thi` cha an toàn (0 lỗi `CHECK`). |
| TC-T3-02 (2.3b,c) | Vi phạm | Chèn trùng `cau_hoi_id` trong cùng đề hoặc chèn `diem_cau = 0.00` | Bị từ chối bởi `uq_de_thi_cau_hoi` và `chk_dtch_diem_cau`. | **PASS**: `[PASS - Expected Error] 2.3b` (`uq_de_thi_cau_hoi`) & `2.3c` (`chk_dtch_diem_cau`). |

---

## 5. Nội dung trọng tâm (DT15)

> **Câu hỏi trọng tâm:** *"Xây dựng hàm sinh đề ngẫu nhiên theo ma trận chủ đề và độ khó, và hàm chấm điểm bài thi."*

### 5.1. Giải pháp hàm sinh đề ngẫu nhiên theo ma trận chủ đề và độ khó
Bài toán sinh đề theo ma trận đòi hỏi vừa bảo đảm **tính ngẫu nhiên** giữa các đề thi (chống quay cóp/lộ đề), vừa bảo đảm **tính chuẩn xác tuyệt đối** về phân bổ kiến thức, độ khó và thang điểm theo ma trận đã phê duyệt. Nhóm triển khai kiến trúc hai tầng phối hợp giữa **CLO3 (`fn_sinh_de_theo_ma_tran`)** và **CLO2 (`sp_tao_de_tu_ma_tran`, `sp_tao_hang_loat_de_thi`)**:

1. **Xác thực điều kiện tiên quyết (Fail-fast validation):**
   - Kiểm tra `p_ma_tran_id` khác `NULL`, tồn tại trong `ma_tran_de` và có `trang_thai = 'hoat_dong'`.
   - Kiểm tra ma trận có ít nhất một dòng trong `chi_tiet_ma_tran`.
   - Duyệt toàn bộ các ô `(chu_de_id, muc_do)` của ma trận để đếm số câu hỏi ở trạng thái `'san_sang'` trong `cau_hoi`. Nếu bất kỳ ô nào có `v_available < r.so_cau_hoi`, hàm ném ngoại lệ `RAISE EXCEPTION` nêu rõ chủ đề, mức độ, số câu yêu cầu và số câu hiện có — tránh tuyệt đối việc sinh ra đề thi thiếu câu.
2. **Chọn ngẫu nhiên không trùng lặp theo từng ô ma trận (`VOLATILE`):**
   - Trong `fn_sinh_de_theo_ma_tran(p_ma_tran_id)` (`VOLATILE`), CTE `cau_hoi_ngau_nhien` đánh số ngẫu nhiên độc lập trong từng phân vùng `(chu_de_id, muc_do)` bằng `ROW_NUMBER() OVER (PARTITION BY ct.chu_de_id, ct.muc_do ORDER BY random())` và lọc `stt_trong_o <= req_count`.
   - CTE `cau_hoi_duoc_chon` tiếp tục xáo trộn toàn đề bằng `ROW_NUMBER() OVER (ORDER BY random())::INT` để cấp `thu_tu_cau` liên tục `1..N`, đồng thời gắn `diem_cau = ct.diem_moi_cau`.
3. **Lưu trữ đề thi thực thể và sinh hàng loạt:**
   - Thủ tục `sp_tao_de_tu_ma_tran` ghi đề thi mới vào `de_thi` và `de_thi_cau_hoi` trong cùng giao dịch; `sp_tao_hang_loat_de_thi` lặp `1..p_so_luong` để sinh đồng loạt nhiều đề độc lập từ cùng một ma trận.

### 5.2. Giải pháp hàm chấm điểm bài thi
Việc chấm điểm tách bạch rạch ròi giữa **hàm tính toán chỉ đọc (`fn_cham_diem_bai_lam`)** và **thủ tục chốt trạng thái (`sp_nop_bai_va_cham_diem`)**:
1. `fn_cham_diem_bai_lam(p_bai_lam_id INT)` (`STABLE`):
   - Kiểm tra bài làm tồn tại trong `bai_lam` và lấy `de_thi_id`.
   - Kết nối `chi_tiet_bai_lam` với `de_thi_cau_hoi` (theo đúng `de_thi_id` và `cau_hoi_id`) và `cau_hoi`, tính `COALESCE(SUM(dtch.diem_cau), 0.00)` với điều kiện `ctbl.dap_an_chon = ch.dap_an_dung`. Nhờ `COALESCE`, bài làm chưa trả lời đúng câu nào trả về `0.00` an toàn, câu bỏ trống (`NULL`) tự động không được cộng điểm.
2. `sp_nop_bai_va_cham_diem`:
   - Thực thi cập nhật `dung_sai` và `diem_dat_duoc` trên `chi_tiet_bai_lam` trước khi khóa `bai_lam.trang_thai = 'da_cham'` (tuân thủ `trg_kiem_tra_chi_tiet_bai_lam`), cập nhật `thoi_gian_nop`, `tong_diem`, `so_cau_dung` và tính `p_xep_loai` thống nhất 5 bậc với hàm `IMMUTABLE` `fn_quy_doi_xep_loai`.

### 5.3. Minh chứng riêng: Sinh 5 đề thi từ cùng 1 ma trận và truy vấn chứng minh đúng ma trận

#### a) Cấu trúc ma trận mẫu sử dụng (`ma_tran_id = 1`, `ma_ky_thi = 'MT_GK_2026'`)
- **Thông số khung:** `tong_so_cau = 20`, `thoi_gian_lam_bai = 45` phút, `diem_toi_da = 10.00`, trạng thái `'hoat_dong'`.
- **Phân bổ 15 ô chi tiết** qua 5 chủ đề đầu (`CD01`..`CD05`) x 3 mức độ (`de`, `trung_binh`, `kho`), mỗi câu `0.50` điểm; trong khi ngân hàng `cau_hoi` có sẵn **10 câu `'san_sang'` ở mỗi ô** (đủ năng lực sinh tối đa 5 đề hoàn toàn không trùng câu nào ở mọi ô có yêu cầu 2 câu, và 10 đề ở ô yêu cầu 1 câu):

| Chủ đề | `de` (`0.50`đ) | `trung_binh` (`0.50`đ) | `kho` (`0.50`đ) | Tổng câu / Điểm | Sẵn sàng trong ngân hàng / ô |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `CD01` — Thiết kế CSDL và Mô hình ER | 2 | 1 | 1 | 4 câu (`2.00`đ) | 10 / 10 / 10 |
| `CD02` — Chuẩn hóa dữ liệu và Phụ thuộc hàm | 1 | 2 | 1 | 4 câu (`2.00`đ) | 10 / 10 / 10 |
| `CD03` — Ngôn ngữ truy vấn SQL nâng cao | 2 | 1 | 1 | 4 câu (`2.00`đ) | 10 / 10 / 10 |
| `CD04` — Lập trình PL/pgSQL, Hàm và Thủ tục | 1 | 2 | 1 | 4 câu (`2.00`đ) | 10 / 10 / 10 |
| `CD05` — Trigger, Ràng buộc và Toàn vẹn dữ liệu | 1 | 2 | 1 | 4 câu (`2.00`đ) | 10 / 10 / 10 |
| **Tổng ma trận `MT_GK_2026`** | **7** | **8** | **5** | **20 câu (`10.00`đ)** | **150 câu `'san_sang'` (15 ô)** |

#### b) Hai hướng kiểm chứng thực tế trên PostgreSQL 18.6 (`src/07_tests.sql` — Phần 4)
1. **Kiểm chứng qua 5 đề thi lưu trữ (`DE_MC_2026_01`..`DE_MC_2026_05`):**
   - Lệnh sinh: `CALL sp_tao_hang_loat_de_thi(1, 'DE_MC_2026', v_so_de_da_tao, 5);` (Mục `4.1`).
   - Truy vấn `4.2`: Liệt kê 5 đề vừa sinh (`de_thi_id = 8..12`), tổng số câu thực tế (`20`), tổng điểm thực tế (`10.00`) và thứ tự câu `1..20`.
   - Truy vấn `4.3` (`75 rows` = 5 đề x 15 ô): Dùng `FULL OUTER JOIN` giữa `chi_tiet_ma_tran` và tập hợp đếm thực tế từ `de_thi_cau_hoi JOIN cau_hoi` theo `(de_thi_id, chu_de_id, muc_do)`, xuất cột `khop_ma_tran` (`t`) và `trang_thai_kiem_chung` (`KHOP_MA_TRAN` ở cả 75/75 dòng).
   - Truy vấn `4.4` & Khối khẳng định `4.5`: Tổng hợp từng đề (`so_o_kiem_tra = 15`, `so_o_khop = 15`, `so_o_lech = 0`, `danh_sach_cau_hoi_sap_xep` qua `ARRAY_AGG`), xác nhận `0` ô lệch trên tổng `75` ô và `5` tập câu hỏi phân biệt nhau.
2. **Kiểm chứng trực tiếp bằng hàm `fn_sinh_de_theo_ma_tran(1)` 5 lần liên tiếp & Bài học về bộ lập kế hoạch PostgreSQL 18:**
   - Truy vấn `4.6` & Khối khẳng định `4.7`: Gọi `generate_series(1, 5) AS g(lan_sinh)` kết hợp `CROSS JOIN LATERAL fn_sinh_de_theo_ma_tran(...)` trong CTE `AS MATERIALIZED` để cố định kết quả 5 lần sinh ngẫu nhiên và đối chiếu từng lần với `chi_tiet_ma_tran`.
   - **Bài học thực nghiệm quan trọng trên PostgreSQL 18:** Khi ban đầu viết `CROSS JOIN LATERAL fn_sinh_de_theo_ma_tran(1) AS q` (đối số là hằng số `1`, không tham chiếu cột nào của `g`), bộ lập kế hoạch PostgreSQL 18 nhận định hàm không phụ thuộc dòng bên trái nên đã **de-lateralize** nút `Function Scan`, chỉ đánh giá `fn_sinh_de_theo_ma_tran(1)` một lần và trả về cùng một tập câu hỏi cho cả 5 lần (`tap_khac_nhau = 1`). Khi sửa thành `CROSS JOIN LATERAL fn_sinh_de_theo_ma_tran(CASE WHEN g.lan_sinh > 0 THEN 1 END) AS q` (tham chiếu `g.lan_sinh` trong đối số), PostgreSQL 18 giữ nguyên vòng lặp `LATERAL` cho từng giá trị `lan_sinh = 1..5`, sinh ra **5 tập câu hỏi ngẫu nhiên khác nhau** và khớp `15/15` ô ở cả 5 lần.

#### c) Bảng tổng hợp minh chứng thực tế 5 đề sinh từ `MT_GK_2026` (`ma_tran_id = 1`)

| Mã đề / Lần sinh | Số ô kiểm tra | Số ô khớp | Số ô lệch | Tổng câu thực tế | Tổng điểm thực tế | Kết luận ma trận | Tập câu hỏi (`ARRAY_AGG`) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| `DE_MC_2026_01` (`id=8`) | 15 | **15** | **0** | 20 | 10.00 | `KHOP_MA_TRAN` | `{4,9,19,25,33,48,50,60,64,65,77,90,93,105,110,116,125,132,136,144}` |
| `DE_MC_2026_02` (`id=9`) | 15 | **15** | **0** | 20 | 10.00 | `KHOP_MA_TRAN` | `{3,10,15,22,32,45,49,56,65,67,71,86,99,105,106,120,127,138,140,146}` |
| `DE_MC_2026_03` (`id=10`) | 15 | **15** | **0** | 20 | 10.00 | `KHOP_MA_TRAN` | `{3,4,20,25,35,44,45,54,64,67,79,82,97,104,107,118,124,133,135,144}` |
| `DE_MC_2026_04` (`id=11`) | 15 | **15** | **0** | 20 | 10.00 | `KHOP_MA_TRAN` | `{3,7,11,29,37,41,43,54,62,67,78,81,96,103,108,112,125,137,139,146}` |
| `DE_MC_2026_05` (`id=12`) | 15 | **15** | **0** | 20 | 10.00 | `KHOP_MA_TRAN` | `{1,8,16,24,32,44,48,55,66,67,71,86,94,102,104,117,121,138,140,145}` |
| `fn_sinh_de_theo_ma_tran` (Lần 1) | 15 | **15** | **0** | 20 | 10.00 | `KHOP_MA_TRAN` | `{7,8,18,24,35,41,47,52,68,70,71,84,93,103,104,111,121,131,137,147}` |
| `fn_sinh_de_theo_ma_tran` (Lần 2) | 15 | **15** | **0** | 20 | 10.00 | `KHOP_MA_TRAN` | `{1,10,16,21,32,44,50,58,65,70,80,81,94,104,110,117,125,137,138,148}` |
| `fn_sinh_de_theo_ma_tran` (Lần 3) | 15 | **15** | **0** | 20 | 10.00 | `KHOP_MA_TRAN` | `{8,10,13,25,35,42,48,55,63,68,75,83,97,106,108,115,127,132,135,144}` |
| `fn_sinh_de_theo_ma_tran` (Lần 4) | 15 | **15** | **0** | 20 | 10.00 | `KHOP_MA_TRAN` | `{6,7,16,27,34,44,47,52,63,69,79,83,96,106,107,112,126,137,138,146}` |
| `fn_sinh_de_theo_ma_tran` (Lần 5) | 15 | **15** | **0** | 20 | 10.00 | `KHOP_MA_TRAN` | `{1,6,12,25,32,41,44,52,66,67,73,87,96,107,109,118,128,133,134,147}` |

---

## 6. Kết luận

### 6.1. Kết quả đạt được
- Hoàn thành phân tích nghiệp vụ và chuẩn hóa bộ 12 quy tắc `R1`–`R12` cho hệ thống **Thi trắc nghiệm trực tuyến theo ma trận đề**.
- Thiết kế và cài đặt hoàn chỉnh lược đồ PostgreSQL 18 gồm **9 bảng**, đầy đủ khóa chính `IDENTITY`, khóa ngoại có kiểm soát `RESTRICT/CASCADE`, các ràng buộc `CHECK`/`UNIQUE`/`NOT NULL` và **7 chỉ mục B-tree** (`src/01_schema.sql`), cùng bộ dữ liệu mẫu tái lập gồm **6 chủ đề, 30 sinh viên, 4 ma trận đề (42 ô chi tiết), 186 câu hỏi (180 câu `san_sang`), 3 đề thi khởi tạo, 25 bài làm và 485 chi tiết bài làm** (`src/02_data.sql`).
- Hiện thực đầy đủ các đối tượng theo chuẩn đầu ra học phần:
  - **CLO1 (`src/03_queries_views.sql`):** 7 truy vấn phân tích (`Q1`–`Q7`), 1 `VIEW` (`vw_chi_tiet_ket_qua_bai_lam`) và 1 `MATERIALIZED VIEW` (`mv_thong_ke_cau_hoi`) hỗ trợ `REFRESH MATERIALIZED VIEW CONCURRENTLY`.
  - **CLO2 (`src/04_procedures.sql`):** 3 thủ tục lưu trữ (`sp_tao_de_tu_ma_tran`, `sp_nop_bai_va_cham_diem`, `sp_tao_hang_loat_de_thi`) xử lý trọn gói giao dịch và kiểm soát ngoại lệ.
  - **CLO3 — Trọng tâm DT15 (`src/05_functions.sql`):** 4 hàm định nghĩa với đầy đủ 3 mức `VOLATILE` (`fn_sinh_de_theo_ma_tran`), `STABLE` (`fn_cham_diem_bai_lam`, `fn_thong_ke_ty_le_dung_cau_hoi`) và `IMMUTABLE` (`fn_quy_doi_xep_loai`).
  - **CLO4 (`src/06_triggers.sql`):** 3 Trigger và 3 Trigger Function (`trg_kiem_tra_chi_tiet_bai_lam`, `trg_bao_ve_cau_hoi`, `trg_dong_bo_de_thi`) bao phủ `INSERT`/`UPDATE`/`DELETE`, `BEFORE`/`AFTER`, sử dụng `OLD`/`NEW` an toàn.
- Chạy nghiệm thu thành công toàn bộ bộ kiểm thử tự động `src/07_tests.sql` (`exit=0` trên **PostgreSQL 18.6**, cổng `5432`, CSDL `dt15_thi_trac_nghiem`), chứng minh cả `sp_tao_hang_loat_de_thi` (`DE_MC_2026_01..05`) và 5 lần gọi `fn_sinh_de_theo_ma_tran(1)` đều khớp `15/15` ô ma trận `MT_GK_2026` (`0` ô lệch) với 5 tập câu hỏi khác nhau.
- Đóng gói và kiểm chứng sao lưu/phục hồi bằng `pg_dump -Fc` (`backup/dt15_trac_nghiem.backup`, `107.130 bytes`, `exit=0`) và `pg_restore --no-owner --exit-on-error` sang CSDL trống `dt15_restore_test` (`exit=0`), đối chiếu khớp 100% số dòng (`chu_de=6`, `sinh_vien=30`, `ma_tran_de=4`, `chi_tiet_ma_tran=42`, `cau_hoi=186`, `de_thi=8`, `de_thi_cau_hoi=155`, `bai_lam=25`, `chi_tiet_bai_lam=485`) và đối tượng (`views_regular=1`, `views_materialized=1`, `functions=7`, `procedures=3`, `triggers=3`).

### 6.2. Hạn chế
- Hệ thống tập trung ở tầng CSDL (SQL & PL/pgSQL), chưa xây dựng giao diện Web/Mobile và tầng API xác thực phiên đăng nhập thí sinh.
- Ngân hàng câu hỏi hiện hỗ trợ dạng trắc nghiệm đơn lựa chọn (4 phương án `A, B, C, D`, 1 đáp án đúng), chưa hỗ trợ câu hỏi nhiều đáp án đúng, câu hỏi điền khuyết hay nội dung đa phương tiện.
- Chưa lưu riêng thứ tự hoán vị 4 phương án A/B/C/D cho từng lượt làm bài của thí sinh.

### 6.3. Hướng mở rộng
- Mở rộng mô hình câu hỏi sang nhiều đáp án đúng, câu hỏi chùm theo đoạn văn và bổ sung bảng lưu hoán vị phương án A/B/C/D theo từng `bai_lam_id`.
- Khai thác `mv_thong_ke_cau_hoi` để xây dựng chỉ số độ phân cách câu hỏi (Item Discrimination) hỗ trợ giảng viên hiệu chỉnh ngân hàng câu hỏi.
- Triển khai **Row-Level Security (RLS)** của PostgreSQL 18 để phân tách quyền truy cập dữ liệu giữa Giảng viên và Sinh viên ngay tại tầng CSDL.
- Kết nối với tầng REST API / Web App phục vụ thi trực tuyến thời gian thực.

---

## 7. Tài liệu tham khảo và phụ lục

### 7.1. Tài liệu tham khảo chính thức PostgreSQL 18
1. **PostgreSQL Global Development Group — PostgreSQL 18 Documentation:**
   - *Chapter 5. Data Definition* (Constraints: `CHECK`, `NOT NULL`, `UNIQUE`, `PRIMARY KEY`, `FOREIGN KEY`, Identity Columns `GENERATED BY DEFAULT AS IDENTITY`).
   - *Chapter 9. Functions and Operators — Set Returning Functions* (`generate_series`).
   - *Chapter 39. Rules and Views / Materialized Views* (`CREATE VIEW`, `CREATE MATERIALIZED VIEW`, `REFRESH MATERIALIZED VIEW CONCURRENTLY`).
   - *Chapter 41. PL/pgSQL — SQL Procedural Language* (Block Structure, `%TYPE`, `RECORD`, `FOR` Loops, `RAISE EXCEPTION`, `EXCEPTION` Blocks, Trigger Functions với `NEW`/`OLD`/`TG_OP`).
   - *SQL Commands Reference:* `CREATE FUNCTION` (Volatility Categories: `IMMUTABLE`, `STABLE`, `VOLATILE`, `RETURNS TABLE`), `CREATE PROCEDURE`, `CREATE TRIGGER`, `CALL`.
   - *Client & Server Applications:* `psql`, `pg_dump` (Custom format `-Fc`), `pg_restore` (`-C`, `--no-owner`, `--exit-on-error`).
2. Tài liệu bài giảng & đề cương môn học **Hệ quản trị Cơ sở dữ liệu (31241283)**.

### 7.2. Phụ lục — Cấu trúc mã nguồn và hướng dẫn tái lập (`src/README.md`)

| Thứ tự | Tệp mã nguồn | Nội dung chính | Chuẩn đầu ra |
| :-: | :--- | :--- | :---: |
| 1 | `src/01_schema.sql` | 9 bảng, khóa chính/ngoại, `CHECK`/`UNIQUE`/`NOT NULL` và 7 chỉ mục | CLO1 |
| 2 | `src/02_data.sql` | Nạp 6 chủ đề, 30 sinh viên, 4 ma trận, 186 câu hỏi, 3 đề, 25 bài làm, 485 trả lời | CLO1 & DT15 |
| 3 | `src/03_queries_views.sql` | 7 truy vấn (`Q1`–`Q7`), `vw_chi_tiet_ket_qua_bai_lam`, `mv_thong_ke_cau_hoi` | CLO1 |
| 4 | `src/04_procedures.sql` | `sp_tao_de_tu_ma_tran`, `sp_nop_bai_va_cham_diem`, `sp_tao_hang_loat_de_thi` | CLO2 |
| 5 | `src/05_functions.sql` | `fn_sinh_de_theo_ma_tran`, `fn_cham_diem_bai_lam`, `fn_thong_ke_ty_le_dung_cau_hoi`, `fn_quy_doi_xep_loai` | CLO3 & DT15 |
| 6 | `src/06_triggers.sql` | `trg_kiem_tra_chi_tiet_bai_lam`, `trg_bao_ve_cau_hoi`, `trg_dong_bo_de_thi` | CLO4 |
| 7 | `src/07_tests.sql` | 24 khối `DO $$` kiểm thử toàn diện & minh chứng 5 đề `DE_MC_2026_01..05` | CLO2–4 & DT15 |
| — | `src/README.md` | Hướng dẫn chi tiết chạy trên `psql`, `pgAdmin 4` và `pg_dump`/`pg_restore` | — |

#### Quy trình chạy tuần tự và sao lưu/phục hồi trên PostgreSQL 18 (Windows PowerShell):
```powershell
chcp 65001
$env:PGCLIENTENCODING = "UTF8"
$pgBin = "C:\Program Files\PostgreSQL\18\bin"

# 1. Tạo CSDL trống encoding UTF8 và chạy tuần tự 01..07
& "$pgBin\psql.exe" -h localhost -U postgres -d postgres -v ON_ERROR_STOP=1 -c "DROP DATABASE IF EXISTS dt15_trac_nghiem;"
& "$pgBin\psql.exe" -h localhost -U postgres -d postgres -v ON_ERROR_STOP=1 -c "CREATE DATABASE dt15_trac_nghiem WITH ENCODING 'UTF8';"

foreach ($f in @("src/01_schema.sql","src/02_data.sql","src/03_queries_views.sql","src/04_procedures.sql","src/05_functions.sql","src/06_triggers.sql","src/07_tests.sql")) {
    & "$pgBin\psql.exe" -h localhost -U postgres -d dt15_trac_nghiem -v ON_ERROR_STOP=1 -f $f
    if ($LASTEXITCODE -ne 0) { throw "Loi khi chay $f" }
}

# 2. Sao lưu định dạng nén Custom (-Fc) và phục hồi kiểm chứng vào CSDL trống
New-Item -ItemType Directory -Force -Path backup | Out-Null
& "$pgBin\pg_dump.exe" -h localhost -U postgres -d dt15_trac_nghiem -Fc -v -f "backup/dt15_trac_nghiem.backup"

& "$pgBin\psql.exe" -h localhost -U postgres -d postgres -v ON_ERROR_STOP=1 -c "DROP DATABASE IF EXISTS dt15_restore_test;"
& "$pgBin\psql.exe" -h localhost -U postgres -d postgres -v ON_ERROR_STOP=1 -c "CREATE DATABASE dt15_restore_test WITH ENCODING 'UTF8';"
& "$pgBin\pg_restore.exe" -h localhost -U postgres -d dt15_restore_test --no-owner --exit-on-error -v "backup/dt15_trac_nghiem.backup"
```

### 7.3. Phụ lục mã nguồn đầy đủ
Phần phụ lục dưới đây lưu trữ toàn văn mã nguồn các tệp SQL và tài liệu hướng dẫn trong thư mục `src/` đã được kiểm chứng chạy tuần tự thành công trên PostgreSQL 18.6 (`exit=0`).

#### 7.3.1. `src/01_schema.sql` — Lược đồ 9 bảng, khóa chính/ngoại, ràng buộc CHECK/UNIQUE và 7 chỉ mục (CLO1)

```sql
-- ============================================================================
-- ĐỀ TÀI DT15: HỆ THỐNG THI TRẮC NGHIỆM TRỰC TUYẾN
-- Tệp: src/01_schema.sql
-- Mục tiêu (CLO1): Khởi tạo lược đồ cơ sở dữ liệu PostgreSQL 18 hoàn chỉnh
--   gồm 9 bảng, khóa chính, khóa ngoại, ràng buộc CHECK, UNIQUE, NOT NULL
--   và các chỉ mục tối ưu hóa truy vấn.
-- Lưu ý: Tệp chạy idempotent trên cơ sở dữ liệu trống hoặc đã tồn tại bảng.
-- ============================================================================

-- Xóa các bảng cũ theo thứ tự phụ thuộc để đảm bảo chạy lại sạch sẽ
DROP TABLE IF EXISTS chi_tiet_bai_lam CASCADE;
DROP TABLE IF EXISTS bai_lam CASCADE;
DROP TABLE IF EXISTS de_thi_cau_hoi CASCADE;
DROP TABLE IF EXISTS de_thi CASCADE;
DROP TABLE IF EXISTS chi_tiet_ma_tran CASCADE;
DROP TABLE IF EXISTS ma_tran_de CASCADE;
DROP TABLE IF EXISTS cau_hoi CASCADE;
DROP TABLE IF EXISTS sinh_vien CASCADE;
DROP TABLE IF EXISTS chu_de CASCADE;

-- ============================================================================
-- 1. Bảng chu_de: Danh mục chủ đề / chương kiến thức của môn học
-- ============================================================================
CREATE TABLE chu_de (
    chu_de_id       INT GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    ma_chu_de       VARCHAR(20) NOT NULL,
    ten_chu_de      VARCHAR(150) NOT NULL,
    mo_ta           TEXT,
    thu_tu_hien_thi INT NOT NULL DEFAULT 1,
    trang_thai      VARCHAR(20) NOT NULL DEFAULT 'hoat_dong',
    ngay_tao        TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT uq_chu_de_ma UNIQUE (ma_chu_de),
    CONSTRAINT uq_chu_de_ten UNIQUE (ten_chu_de),
    CONSTRAINT chk_chu_de_thu_tu CHECK (thu_tu_hien_thi > 0),
    CONSTRAINT chk_chu_de_trang_thai CHECK (trang_thai IN ('hoat_dong', 'tam_an'))
);

COMMENT ON TABLE chu_de IS 'Danh mục chủ đề / chương kiến thức dùng để phân loại câu hỏi';

-- ============================================================================
-- 2. Bảng sinh_vien: Thông tin thí sinh / sinh viên tham gia thi trực tuyến
-- ============================================================================
CREATE TABLE sinh_vien (
    sinh_vien_id    INT GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    ma_sv           VARCHAR(20) NOT NULL,
    ho_ten          VARCHAR(120) NOT NULL,
    email           VARCHAR(150) NOT NULL,
    lop_hoc         VARCHAR(30) NOT NULL,
    khoa_hoc        INT NOT NULL,
    trang_thai      VARCHAR(20) NOT NULL DEFAULT 'dang_hoc',
    ngay_tao        TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT uq_sinh_vien_ma UNIQUE (ma_sv),
    CONSTRAINT uq_sinh_vien_email UNIQUE (email),
    CONSTRAINT chk_sinh_vien_email CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    CONSTRAINT chk_sinh_vien_khoa_hoc CHECK (khoa_hoc BETWEEN 2018 AND 2035),
    CONSTRAINT chk_sinh_vien_trang_thai CHECK (trang_thai IN ('dang_hoc', 'bao_luu', 'da_tot_nghiep', 'nghi_hoc'))
);

COMMENT ON TABLE sinh_vien IS 'Hồ sơ sinh viên tham gia làm bài thi trắc nghiệm trực tuyến';

-- ============================================================================
-- 3. Bảng cau_hoi: Ngân hàng câu hỏi trắc nghiệm theo chủ đề và mức độ
-- ============================================================================
CREATE TABLE cau_hoi (
    cau_hoi_id      INT GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    chu_de_id       INT NOT NULL,
    muc_do          VARCHAR(20) NOT NULL,
    noi_dung        TEXT NOT NULL,
    dap_an_a        TEXT NOT NULL,
    dap_an_b        TEXT NOT NULL,
    dap_an_c        TEXT NOT NULL,
    dap_an_d        TEXT NOT NULL,
    dap_an_dung     CHAR(1) NOT NULL,
    diem_mac_dinh   NUMERIC(5,2) NOT NULL DEFAULT 1.00,
    giai_thich      TEXT,
    trang_thai      VARCHAR(20) NOT NULL DEFAULT 'san_sang',
    ngay_tao        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    ngay_cap_nhat   TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_cau_hoi_chu_de FOREIGN KEY (chu_de_id)
        REFERENCES chu_de(chu_de_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT uq_cau_hoi_chu_de_noi_dung UNIQUE (chu_de_id, noi_dung),
    CONSTRAINT chk_cau_hoi_muc_do CHECK (muc_do IN ('de', 'trung_binh', 'kho')),
    CONSTRAINT chk_cau_hoi_noi_dung CHECK (char_length(btrim(noi_dung)) >= 5),
    CONSTRAINT chk_cau_hoi_dap_an_a CHECK (char_length(btrim(dap_an_a)) > 0),
    CONSTRAINT chk_cau_hoi_dap_an_b CHECK (char_length(btrim(dap_an_b)) > 0),
    CONSTRAINT chk_cau_hoi_dap_an_c CHECK (char_length(btrim(dap_an_c)) > 0),
    CONSTRAINT chk_cau_hoi_dap_an_d CHECK (char_length(btrim(dap_an_d)) > 0),
    CONSTRAINT chk_cau_hoi_dap_an_dung CHECK (dap_an_dung IN ('A', 'B', 'C', 'D')),
    CONSTRAINT chk_cau_hoi_diem_mac_dinh CHECK (diem_mac_dinh > 0 AND diem_mac_dinh <= 10.00),
    CONSTRAINT chk_cau_hoi_trang_thai CHECK (trang_thai IN ('san_sang', 'nhap', 'ngung_su_dung'))
);

COMMENT ON TABLE cau_hoi IS 'Ngân hàng câu hỏi trắc nghiệm 4 lựa chọn A/B/C/D';

-- ============================================================================
-- 4. Bảng ma_tran_de: Khung ma trận đề thi (tổng số câu, thời gian, thang điểm)
-- ============================================================================
CREATE TABLE ma_tran_de (
    ma_tran_id          INT GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    ma_ky_thi           VARCHAR(30) NOT NULL,
    ten_ma_tran         VARCHAR(150) NOT NULL,
    tong_so_cau         INT NOT NULL,
    thoi_gian_lam_bai   INT NOT NULL,
    diem_toi_da         NUMERIC(5,2) NOT NULL DEFAULT 10.00,
    mo_ta               TEXT,
    trang_thai          VARCHAR(20) NOT NULL DEFAULT 'hoat_dong',
    ngay_tao            TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT uq_ma_tran_de_ma_ky_thi UNIQUE (ma_ky_thi),
    CONSTRAINT chk_ma_tran_tong_so_cau CHECK (tong_so_cau > 0),
    CONSTRAINT chk_ma_tran_thoi_gian CHECK (thoi_gian_lam_bai > 0 AND thoi_gian_lam_bai <= 300),
    CONSTRAINT chk_ma_tran_diem_toi_da CHECK (diem_toi_da > 0),
    CONSTRAINT chk_ma_tran_trang_thai CHECK (trang_thai IN ('hoat_dong', 'ngung_ap_dung'))
);

COMMENT ON TABLE ma_tran_de IS 'Khung cấu trúc đề thi chuẩn quy định tổng số câu, thời lượng và thang điểm';

-- ============================================================================
-- 5. Bảng chi_tiet_ma_tran: Phân bổ số câu hỏi theo từng cặp (chủ đề, mức độ)
-- ============================================================================
CREATE TABLE chi_tiet_ma_tran (
    chi_tiet_mt_id  INT GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    ma_tran_id      INT NOT NULL,
    chu_de_id       INT NOT NULL,
    muc_do          VARCHAR(20) NOT NULL,
    so_cau_hoi      INT NOT NULL,
    diem_moi_cau    NUMERIC(5,2) NOT NULL DEFAULT 0.50,

    CONSTRAINT fk_ctmt_ma_tran FOREIGN KEY (ma_tran_id)
        REFERENCES ma_tran_de(ma_tran_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_ctmt_chu_de FOREIGN KEY (chu_de_id)
        REFERENCES chu_de(chu_de_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT uq_chi_tiet_ma_tran UNIQUE (ma_tran_id, chu_de_id, muc_do),
    CONSTRAINT chk_ctmt_muc_do CHECK (muc_do IN ('de', 'trung_binh', 'kho')),
    CONSTRAINT chk_ctmt_so_cau CHECK (so_cau_hoi > 0),
    CONSTRAINT chk_ctmt_diem_moi_cau CHECK (diem_moi_cau > 0 AND diem_moi_cau <= 10.00)
);

COMMENT ON TABLE chi_tiet_ma_tran IS 'Chi tiết số lượng câu hỏi và điểm mỗi câu theo từng ô (chủ đề, mức độ)';

-- ============================================================================
-- 6. Bảng de_thi: Đề thi cụ thể được sinh từ một ma trận đề
-- ============================================================================
CREATE TABLE de_thi (
    de_thi_id           INT GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    ma_de               VARCHAR(30) NOT NULL,
    ma_tran_id          INT NOT NULL,
    ten_de_thi          VARCHAR(200) NOT NULL,
    tong_so_cau         INT NOT NULL,
    thoi_gian_lam_bai   INT NOT NULL,
    diem_toi_da         NUMERIC(5,2) NOT NULL DEFAULT 10.00,
    trang_thai          VARCHAR(20) NOT NULL DEFAULT 'san_sang',
    ngay_tao            TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT uq_de_thi_ma_de UNIQUE (ma_de),
    CONSTRAINT fk_de_thi_ma_tran FOREIGN KEY (ma_tran_id)
        REFERENCES ma_tran_de(ma_tran_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_de_thi_tong_so_cau CHECK (tong_so_cau > 0),
    CONSTRAINT chk_de_thi_thoi_gian CHECK (thoi_gian_lam_bai > 0 AND thoi_gian_lam_bai <= 300),
    CONSTRAINT chk_de_thi_diem_toi_da CHECK (diem_toi_da > 0),
    CONSTRAINT chk_de_thi_trang_thai CHECK (trang_thai IN ('nhap', 'san_sang', 'da_khoa'))
);

COMMENT ON TABLE de_thi IS 'Đề thi được sinh ngẫu nhiên hoặc biên soạn từ ma trận đề';

-- ============================================================================
-- 7. Bảng de_thi_cau_hoi: Danh sách câu hỏi thuộc từng đề thi và thứ tự hiển thị
-- ============================================================================
CREATE TABLE de_thi_cau_hoi (
    de_thi_cau_hoi_id   INT GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    de_thi_id           INT NOT NULL,
    cau_hoi_id          INT NOT NULL,
    thu_tu_cau          INT NOT NULL,
    diem_cau            NUMERIC(5,2) NOT NULL,

    CONSTRAINT fk_dtch_de_thi FOREIGN KEY (de_thi_id)
        REFERENCES de_thi(de_thi_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_dtch_cau_hoi FOREIGN KEY (cau_hoi_id)
        REFERENCES cau_hoi(cau_hoi_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT uq_de_thi_cau_hoi UNIQUE (de_thi_id, cau_hoi_id),
    CONSTRAINT uq_de_thi_thu_tu UNIQUE (de_thi_id, thu_tu_cau),
    CONSTRAINT chk_dtch_thu_tu CHECK (thu_tu_cau > 0),
    CONSTRAINT chk_dtch_diem_cau CHECK (diem_cau > 0 AND diem_cau <= 10.00)
);

COMMENT ON TABLE de_thi_cau_hoi IS 'Bảng liên kết đề thi và câu hỏi, đảm bảo không trùng câu hỏi trong cùng một đề';

-- ============================================================================
-- 8. Bảng bai_lam: Lượt làm bài thi của sinh viên
-- ============================================================================
CREATE TABLE bai_lam (
    bai_lam_id          INT GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    sinh_vien_id        INT NOT NULL,
    de_thi_id           INT NOT NULL,
    lan_thi             INT NOT NULL DEFAULT 1,
    thoi_gian_bat_dau   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    thoi_gian_nop       TIMESTAMPTZ,
    tong_diem           NUMERIC(6,2) NOT NULL DEFAULT 0.00,
    so_cau_dung         INT NOT NULL DEFAULT 0,
    trang_thai          VARCHAR(20) NOT NULL DEFAULT 'dang_lam',
    ghi_chu             TEXT,

    CONSTRAINT fk_bai_lam_sinh_vien FOREIGN KEY (sinh_vien_id)
        REFERENCES sinh_vien(sinh_vien_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_bai_lam_de_thi FOREIGN KEY (de_thi_id)
        REFERENCES de_thi(de_thi_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT uq_bai_lam_sv_de_lan UNIQUE (sinh_vien_id, de_thi_id, lan_thi),
    CONSTRAINT chk_bai_lam_lan_thi CHECK (lan_thi > 0),
    CONSTRAINT chk_bai_lam_tong_diem CHECK (tong_diem >= 0),
    CONSTRAINT chk_bai_lam_so_cau_dung CHECK (so_cau_dung >= 0),
    CONSTRAINT chk_bai_lam_trang_thai CHECK (trang_thai IN ('dang_lam', 'da_nop', 'da_cham', 'huy')),
    CONSTRAINT chk_bai_lam_thoi_gian CHECK (thoi_gian_nop IS NULL OR thoi_gian_nop >= thoi_gian_bat_dau),
    CONSTRAINT chk_bai_lam_nop_trang_thai CHECK (trang_thai IN ('dang_lam', 'huy') OR thoi_gian_nop IS NOT NULL)
);

COMMENT ON TABLE bai_lam IS 'Thông tin lượt thi của sinh viên, thời điểm bắt đầu/nộp và kết quả chấm điểm';

-- ============================================================================
-- 9. Bảng chi_tiet_bai_lam: Đáp án thí sinh chọn cho từng câu trong lượt thi
-- ============================================================================
CREATE TABLE chi_tiet_bai_lam (
    chi_tiet_bl_id      INT GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    bai_lam_id          INT NOT NULL,
    cau_hoi_id          INT NOT NULL,
    dap_an_chon         CHAR(1),
    dung_sai            BOOLEAN,
    diem_dat_duoc       NUMERIC(5,2) NOT NULL DEFAULT 0.00,
    thoi_gian_tra_loi   TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_ctbl_bai_lam FOREIGN KEY (bai_lam_id)
        REFERENCES bai_lam(bai_lam_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_ctbl_cau_hoi FOREIGN KEY (cau_hoi_id)
        REFERENCES cau_hoi(cau_hoi_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT uq_chi_tiet_bai_lam UNIQUE (bai_lam_id, cau_hoi_id),
    CONSTRAINT chk_ctbl_dap_an_chon CHECK (dap_an_chon IS NULL OR dap_an_chon IN ('A', 'B', 'C', 'D')),
    CONSTRAINT chk_ctbl_diem_dat_duoc CHECK (diem_dat_duoc >= 0)
);

COMMENT ON TABLE chi_tiet_bai_lam IS 'Chi tiết câu trả lời của sinh viên cho từng câu hỏi trong bài làm';

-- ============================================================================
-- CHỈ MỤC TỐI ƯU TRUY VẤN (INDEXES)
-- ============================================================================
CREATE INDEX idx_cau_hoi_chu_de_muc_do
    ON cau_hoi (chu_de_id, muc_do, trang_thai);

CREATE INDEX idx_ctmt_ma_tran
    ON chi_tiet_ma_tran (ma_tran_id);

CREATE INDEX idx_de_thi_ma_tran
    ON de_thi (ma_tran_id);

CREATE INDEX idx_dtch_de_thi_thu_tu
    ON de_thi_cau_hoi (de_thi_id, thu_tu_cau);

CREATE INDEX idx_bai_lam_sv_de
    ON bai_lam (sinh_vien_id, de_thi_id);

CREATE INDEX idx_bai_lam_trang_thai
    ON bai_lam (trang_thai);

CREATE INDEX idx_ctbl_bai_lam
    ON chi_tiet_bai_lam (bai_lam_id);
```

#### 7.3.2. `src/02_data.sql` — Dữ liệu mẫu tái lập: 6 chủ đề, 30 sinh viên, 4 ma trận, 186 câu hỏi, 3 đề, 25 bài làm, 485 chi tiết

```sql
-- ============================================================================
-- ĐỀ TÀI DT15: HỆ THỐNG THI TRẮC NGHIỆM TRỰC TUYẾN
-- Tệp: src/02_data.sql
-- Mục tiêu (CLO1 & DT15): Nạp dữ liệu mẫu đầy đủ, nhất quán và tái lập được:
--   - 6 chủ đề (chu_de)
--   - 30 sinh viên (sinh_vien)
--   - 4 ma trận đề (ma_tran_de) và 42 dòng chi_tiet_ma_tran
--     (Ma trận chính cho minh chứng sinh 5 đề: ma_tran_id = 1, mã 'MT_GK_2026')
--   - 186 câu hỏi (cau_hoi): 180 câu 'san_sang' (10 câu cho mỗi ô chủ đề x mức độ)
--     cùng 6 câu 'nhap'/'ngung_su_dung' phục vụ kiểm thử lọc trạng thái
--   - 3 đề thi khởi tạo (de_thi) với 55 dòng de_thi_cau_hoi khớp đúng ma trận
--   - 25 lượt thi (bai_lam) và 485 dòng trả lời chi tiết (chi_tiet_bai_lam)
-- ============================================================================

BEGIN;

-- ============================================================================
-- 1. DỮ LIỆU CHỦ ĐỀ (6 bản ghi)
-- ============================================================================
INSERT INTO chu_de (chu_de_id, ma_chu_de, ten_chu_de, mo_ta, thu_tu_hien_thi, trang_thai) VALUES
(1, 'CD01', 'Thiết kế CSDL và Mô hình ER', 'Thực thể, thuộc tính, quan hệ, bản số và ánh xạ ERD sang lược đồ quan hệ', 1, 'hoat_dong'),
(2, 'CD02', 'Chuẩn hóa dữ liệu và Phụ thuộc hàm', 'Bao đóng tập thuộc tính, khóa ứng viên, các dạng chuẩn 1NF, 2NF, 3NF, BCNF', 2, 'hoat_dong'),
(3, 'CD03', 'Ngôn ngữ truy vấn SQL nâng cao', 'JOIN, GROUP BY, HAVING, Subquery, CTE, Window Functions và View', 3, 'hoat_dong'),
(4, 'CD04', 'Lập trình PL/pgSQL, Hàm và Thủ tục', 'Khối lệnh PL/pgSQL, PROCEDURE, FUNCTION, đặc tả IMMUTABLE/STABLE/VOLATILE', 4, 'hoat_dong'),
(5, 'CD05', 'Trigger, Ràng buộc và Toàn vẹn dữ liệu', 'BEFORE/AFTER Trigger, biến NEW/OLD, Constraint và quy tắc nghiệp vụ', 5, 'hoat_dong'),
(6, 'CD06', 'Giao tác, Đồng thời và Sao lưu phục hồi', 'ACID, mức cô lập, khóa, deadlock, pg_dump và pg_restore', 6, 'hoat_dong');

-- ============================================================================
-- 2. DỮ LIỆU SINH VIÊN (30 bản ghi)
-- ============================================================================
INSERT INTO sinh_vien (sinh_vien_id, ma_sv, ho_ten, email, lop_hoc, khoa_hoc, trang_thai) VALUES
(1,  'SV2023001', 'Nguyễn Minh Anh',      'anh.nm23001@sv.edu.vn',   'CNTT01', 2023, 'dang_hoc'),
(2,  'SV2023002', 'Trần Quốc Bảo',        'bao.tq23002@sv.edu.vn',   'CNTT01', 2023, 'dang_hoc'),
(3,  'SV2023003', 'Lê Thị Thu Cúc',       'cuc.ltt23003@sv.edu.vn',  'CNTT01', 2023, 'dang_hoc'),
(4,  'SV2023004', 'Phạm Hoàng Dũng',      'dung.ph23004@sv.edu.vn',  'CNTT01', 2023, 'dang_hoc'),
(5,  'SV2023005', 'Hoàng Ngọc Diệp',      'diep.hn23005@sv.edu.vn',  'CNTT01', 2023, 'dang_hoc'),
(6,  'SV2023006', 'Vũ Đức Đạt',           'dat.vd23006@sv.edu.vn',   'CNTT01', 2023, 'dang_hoc'),
(7,  'SV2023007', 'Đặng Thị Hương Giang', 'giang.dth23007@sv.edu.vn','CNTT01', 2023, 'dang_hoc'),
(8,  'SV2023008', 'Bùi Gia Huy',          'huy.bg23008@sv.edu.vn',   'CNTT02', 2023, 'dang_hoc'),
(9,  'SV2023009', 'Đỗ Thị Khánh Hòa',     'hoa.dtk23009@sv.edu.vn',  'CNTT02', 2023, 'dang_hoc'),
(10, 'SV2023010', 'Ngô Thanh Hùng',       'hung.nt23010@sv.edu.vn',  'CNTT02', 2023, 'dang_hoc'),
(11, 'SV2023011', 'Dương Thảo Nguyên',    'nguyen.dt23011@sv.edu.vn','CNTT02', 2023, 'dang_hoc'),
(12, 'SV2023012', 'Lý Trung Kiên',        'kien.lt23012@sv.edu.vn',  'CNTT02', 2023, 'dang_hoc'),
(13, 'SV2023013', 'Phan Mỹ Linh',         'linh.pm23013@sv.edu.vn',  'CNTT02', 2023, 'dang_hoc'),
(14, 'SV2023014', 'Võ Tấn Lộc',           'loc.vt23014@sv.edu.vn',   'CNTT02', 2023, 'dang_hoc'),
(15, 'SV2023015', 'Trịnh Quang Minh',     'minh.tq23015@sv.edu.vn',  'KTPM01', 2023, 'dang_hoc'),
(16, 'SV2023016', 'Mai Thị Kim Ngân',     'ngan.mtk23016@sv.edu.vn', 'KTPM01', 2023, 'dang_hoc'),
(17, 'SV2023017', 'Tô Văn Nghĩa',         'nghia.tv23017@sv.edu.vn', 'KTPM01', 2023, 'dang_hoc'),
(18, 'SV2023018', 'Hồ Thị Phương Nhi',    'nhi.htp23018@sv.edu.vn',  'KTPM01', 2023, 'dang_hoc'),
(19, 'SV2023019', 'Chu Hải Phong',        'phong.ch23019@sv.edu.vn', 'KTPM01', 2023, 'dang_hoc'),
(20, 'SV2023020', 'Lâm Bảo Quyên',        'quyen.lb23020@sv.edu.vn', 'KTPM01', 2023, 'dang_hoc'),
(21, 'SV2023021', 'Cao Hữu Sơn',          'son.ch23021@sv.edu.vn',   'KTPM01', 2023, 'dang_hoc'),
(22, 'SV2023022', 'Thái Ngọc Tâm',        'tam.tn23022@sv.edu.vn',   'HTTT01', 2023, 'dang_hoc'),
(23, 'SV2023023', 'Đinh Công Thành',      'thanh.dc23023@sv.edu.vn', 'HTTT01', 2023, 'dang_hoc'),
(24, 'SV2023024', 'Lương Minh Thư',       'thu.lm23024@sv.edu.vn',   'HTTT01', 2023, 'dang_hoc'),
(25, 'SV2023025', 'Hà Văn Tiến',          'tien.hv23025@sv.edu.vn',  'HTTT01', 2023, 'dang_hoc'),
(26, 'SV2023026', 'Kiều Thị Bảo Trâm',    'tram.ktb23026@sv.edu.vn', 'HTTT01', 2023, 'dang_hoc'),
(27, 'SV2023027', 'Tạ Quốc Tuấn',         'tuan.tq23027@sv.edu.vn',  'HTTT01', 2023, 'dang_hoc'),
(28, 'SV2023028', 'Châu Thị Uyên',        'uyen.ct23028@sv.edu.vn',  'HTTT01', 2023, 'bao_luu'),
(29, 'SV2023029', 'Quách Minh Vương',     'vuong.qm23029@sv.edu.vn', 'CNTT01', 2022, 'bao_luu'),
(30, 'SV2022030', 'Huỳnh Nhật Vy',        'vy.hn22030@sv.edu.vn',    'CNTT02', 2022, 'da_tot_nghiep');

-- ============================================================================
-- 3. DỮ LIỆU MA TRẬN ĐỀ (4 bản ghi) VÀ CHI TIẾT MA TRẬN (42 bản ghi)
-- Lưu ý: ma_tran_id = 1 ('MT_GK_2026') là ma trận mẫu chính để sinh 5 đề thi
-- ============================================================================
INSERT INTO ma_tran_de (ma_tran_id, ma_ky_thi, ten_ma_tran, tong_so_cau, thoi_gian_lam_bai, diem_toi_da, mo_ta, trang_thai) VALUES
(1, 'MT_GK_2026', 'Ma trận Đề thi Giữa kỳ HQT CSDL 2026', 20, 45, 10.00,
 'Ma trận chuẩn giữa kỳ gồm 20 câu (0.50đ/câu) phân bổ đều qua 5 chủ đề đầu và 3 mức độ', 'hoat_dong'),
(2, 'MT_CK_2026', 'Ma trận Đề thi Cuối kỳ HQT CSDL 2026', 25, 60, 10.00,
 'Ma trận chuẩn cuối kỳ gồm 25 câu (0.40đ/câu) bao phủ toàn bộ 6 chủ đề', 'hoat_dong'),
(3, 'MT_OT_2026', 'Ma trận Ôn tập SQL và PL/pgSQL 2026', 10, 20, 10.00,
 'Ma trận kiểm tra nhanh 10 câu (1.00đ/câu) tập trung vào chủ đề 3 và 4', 'hoat_dong'),
(4, 'MT_CU_2025', 'Ma trận Đề thi Cũ năm 2025 (Ngừng áp dụng)', 10, 15, 10.00,
 'Ma trận cũ giữ lại để kiểm thử ràng buộc không cho sinh đề từ ma trận ngừng áp dụng', 'ngung_ap_dung');

-- Chi tiết ma trận 1: MT_GK_2026 (15 ô = 20 câu * 0.50 = 10.00 điểm)
INSERT INTO chi_tiet_ma_tran (ma_tran_id, chu_de_id, muc_do, so_cau_hoi, diem_moi_cau) VALUES
(1, 1, 'de',         2, 0.50),
(1, 1, 'trung_binh', 1, 0.50),
(1, 1, 'kho',        1, 0.50),
(1, 2, 'de',         1, 0.50),
(1, 2, 'trung_binh', 2, 0.50),
(1, 2, 'kho',        1, 0.50),
(1, 3, 'de',         2, 0.50),
(1, 3, 'trung_binh', 1, 0.50),
(1, 3, 'kho',        1, 0.50),
(1, 4, 'de',         1, 0.50),
(1, 4, 'trung_binh', 2, 0.50),
(1, 4, 'kho',        1, 0.50),
(1, 5, 'de',         1, 0.50),
(1, 5, 'trung_binh', 2, 0.50),
(1, 5, 'kho',        1, 0.50),

-- Chi tiết ma trận 2: MT_CK_2026 (18 ô = 25 câu * 0.40 = 10.00 điểm)
(2, 1, 'de',         2, 0.40),
(2, 1, 'trung_binh', 1, 0.40),
(2, 1, 'kho',        1, 0.40),
(2, 2, 'de',         2, 0.40),
(2, 2, 'trung_binh', 1, 0.40),
(2, 2, 'kho',        1, 0.40),
(2, 3, 'de',         2, 0.40),
(2, 3, 'trung_binh', 1, 0.40),
(2, 3, 'kho',        1, 0.40),
(2, 4, 'de',         2, 0.40),
(2, 4, 'trung_binh', 1, 0.40),
(2, 4, 'kho',        1, 0.40),
(2, 5, 'de',         2, 0.40),
(2, 5, 'trung_binh', 1, 0.40),
(2, 5, 'kho',        1, 0.40),
(2, 6, 'de',         2, 0.40),
(2, 6, 'trung_binh', 2, 0.40),
(2, 6, 'kho',        1, 0.40),

-- Chi tiết ma trận 3: MT_OT_2026 (6 ô = 10 câu * 1.00 = 10.00 điểm)
(3, 3, 'de',         2, 1.00),
(3, 3, 'trung_binh', 2, 1.00),
(3, 3, 'kho',        1, 1.00),
(3, 4, 'de',         2, 1.00),
(3, 4, 'trung_binh', 2, 1.00),
(3, 4, 'kho',        1, 1.00),

-- Chi tiết ma trận 4: MT_CU_2025 (3 ô = 10 câu * 1.00 = 10.00 điểm)
(4, 1, 'de',         5, 1.00),
(4, 1, 'trung_binh', 3, 1.00),
(4, 1, 'kho',        2, 1.00);

-- ============================================================================
-- 4. NGÂN HÀNG CÂU HỎI (186 bản ghi)
-- Mỗi cặp (chu_de_id 1..6, muc_do de/trung_binh/kho) có 10 câu 'san_sang'
-- Cộng thêm 6 câu ở trạng thái 'nhap' và 'ngung_su_dung'
-- ============================================================================
INSERT INTO cau_hoi (chu_de_id, muc_do, noi_dung, dap_an_a, dap_an_b, dap_an_c, dap_an_d, dap_an_dung, diem_mac_dinh, giai_thich, trang_thai) VALUES
-- ---------- CHỦ ĐỀ 1: Thiết kế CSDL và Mô hình ER (30 câu san_sang) ----------
-- CD01 - de (10 câu)
(1, 'de', '[CD01-D01] Trong mô hình thực thể kết hợp (ERD), hình chữ nhật dùng để biểu diễn thành phần nào?',
 'Tập thực thể', 'Thuộc tính', 'Mối quan hệ', 'Khóa ngoại', 'A', 0.50, 'Hình chữ nhật biểu diễn tập thực thể, hình oval cho thuộc tính và hình thoi cho quan hệ.', 'san_sang'),
(1, 'de', '[CD01-D02] Thuộc tính nào dùng để phân biệt duy nhất mỗi thực thể trong một tập thực thể?',
 'Thuộc tính đa trị', 'Thuộc tính khóa', 'Thuộc tính dẫn xuất', 'Thuộc tính suy diễn', 'B', 0.50, 'Thuộc tính khóa (Key attribute) xác định duy nhất từng thực thể.', 'san_sang'),
(1, 'de', '[CD01-D03] Trong lược đồ quan hệ, ràng buộc khóa ngoại (FOREIGN KEY) nhằm đảm bảo tính chất nào?',
 'Nén dữ liệu', 'Mã hóa cột', 'Toàn vẹn tham chiếu', 'Tốc độ truy vấn', 'C', 0.50, 'Khóa ngoại đảm bảo giá trị tham chiếu phải tồn tại ở bảng cha hoặc NULL.', 'san_sang'),
(1, 'de', '[CD01-D04] Trong mô hình ERD, hình thoi dùng để ký hiệu đối tượng nào?',
 'Thuộc tính phức hợp', 'Khóa chính', 'Tập thực thể yếu', 'Mối quan hệ', 'D', 0.50, 'Hình thoi biểu diễn mối quan hệ giữa các tập thực thể.', 'san_sang'),
(1, 'de', '[CD01-D05] Một thuộc tính có thể nhận nhiều giá trị cho cùng một thực thể (như số điện thoại) được gọi là gì?',
 'Thuộc tính đa trị', 'Thuộc tính khóa', 'Thuộc tính định danh', 'Thuộc tính đơn trị', 'A', 0.50, 'Thuộc tính đa trị chứa tập hợp nhiều giá trị cho một thực thể.', 'san_sang'),
(1, 'de', '[CD01-D06] Khi chuyển đổi quan hệ 1-N (một - nhiều) từ ERD sang mô hình quan hệ, khóa ngoại được đặt ở đâu?',
 'Không cần khóa ngoại', 'Ở bảng phía N (nhiều)', 'Ở bảng phía 1 (một)', 'Tạo thêm 2 bảng trung gian', 'B', 0.50, 'Khóa chính của phía 1 được đưa sang phía N làm khóa ngoại.', 'san_sang'),
(1, 'de', '[CD01-D07] Trong PostgreSQL, ràng buộc NOT NULL trên một cột có ý nghĩa gì?',
 'Cột tự động tăng giá trị', 'Cột không được chứa giá trị trùng', 'Cột không được phép chứa giá trị NULL', 'Cột phải là số nguyên dương', 'C', 0.50, 'NOT NULL bắt buộc mọi dòng phải có giá trị xác định cho cột đó.', 'san_sang'),
(1, 'de', '[CD01-D08] Khóa chính (PRIMARY KEY) của một bảng kết hợp hai ràng buộc cơ bản nào?',
 'FOREIGN KEY và INDEX', 'NOT NULL và DEFAULT', 'CHECK và DEFAULT', 'UNIQUE và NOT NULL', 'D', 0.50, 'Khóa chính yêu cầu giá trị vừa duy nhất (UNIQUE) vừa không rỗng (NOT NULL).', 'san_sang'),
(1, 'de', '[CD01-D09] Thuộc tính "Tuổi" được tính từ "Ngày sinh" thuộc loại thuộc tính nào trong ERD?',
 'Thuộc tính dẫn xuất', 'Thuộc tính khóa', 'Thuộc tính bắt buộc', 'Thuộc tính định danh', 'A', 0.50, 'Thuộc tính dẫn xuất (derived attribute) được tính toán từ thuộc tính khác.', 'san_sang'),
(1, 'de', '[CD01-D10] Quan hệ N-M (nhiều - nhiều) giữa hai tập thực thể khi ánh xạ sang CSDL quan hệ sẽ tạo ra thành phần nào?',
 'Xóa một trong hai thực thể', 'Một bảng liên kết mới chứa khóa ngoại của cả hai bảng', 'Gộp hai bảng thành một bảng duy nhất', 'Đặt mảng khóa chính vào một bảng', 'B', 0.50, 'Quan hệ N-M luôn cần một bảng trung gian (associative table).', 'san_sang'),

-- CD01 - trung_binh (10 câu)
(1, 'trung_binh', '[CD01-TB01] Thực thể yếu (Weak Entity) trong ERD được đặc trưng bởi điều gì?',
 'Không thể có thuộc tính riêng', 'Chỉ tham gia quan hệ 1-1', 'Không có khóa đầy đủ và phụ thuộc tồn tại vào thực thể chủ', 'Có ít nhất ba khóa ngoại', 'C', 0.50, 'Thực thể yếu cần khóa của thực thể chủ kết hợp với khóa riêng phần để định danh.', 'san_sang'),
(1, 'trung_binh', '[CD01-TB02] Khi xóa bản ghi cha mà muốn tự động ngăn chặn nếu đang có bản ghi con tham chiếu, ta dùng tùy chọn khóa ngoại nào?',
 'ON DELETE SET DEFAULT', 'ON DELETE CASCADE', 'ON DELETE SET NULL', 'ON DELETE RESTRICT', 'D', 0.50, 'RESTRICT (hoặc NO ACTION) từ chối xóa nếu còn bản ghi con tham chiếu.', 'san_sang'),
(1, 'trung_binh', '[CD01-TB03] Khi một thuộc tính đa trị trong ERD được ánh xạ sang mô hình quan hệ chuẩn 1NF, cách xử lý đúng là gì?',
 'Tách thành một bảng mới có khóa ngoại trỏ về bảng gốc', 'Lưu tất cả giá trị vào một chuỗi phân cách bởi dấu phẩy', 'Tạo thêm 3 cột cố định', 'Bỏ qua thuộc tính đa trị', 'A', 0.50, 'Thuộc tính đa trị được tách thành bảng riêng để đảm bảo tính nguyên tử 1NF.', 'san_sang'),
(1, 'trung_binh', '[CD01-TB04] Bản số (Cardinality) (1, N) tại nhánh nối thực thể A với quan hệ R có nghĩa là gì?',
 'Bắt buộc có N thực thể A trong bảng', 'Mỗi thực thể A tham gia ít nhất 1 và tối đa N lần vào quan hệ R', 'Mỗi thực thể A tham gia tối đa 1 lần', 'Quan hệ R có đúng N thuộc tính', 'B', 0.50, 'Cặp (min, max) cho biết số lần tham gia tối thiểu và tối đa vào mối quan hệ.', 'san_sang'),
(1, 'trung_binh', '[CD01-TB05] Quan hệ đệ quy (Recursive Relationship) xảy ra khi nào?',
 'Ba thực thể liên kết đồng thời', 'Khóa ngoại trỏ sang CSDL khác', 'Một tập thực thể có mối quan hệ với chính nó', 'Hai bảng không có khóa chung', 'C', 0.50, 'Ví dụ bảng nhan_vien có cột quan_ly_id tham chiếu chính nhan_vien_id.', 'san_sang'),
(1, 'trung_binh', '[CD01-TB06] Trong PostgreSQL 18, cú pháp chuẩn SQL nào được khuyến nghị để khai báo cột khóa chính tự tăng hiện đại?',
 'AUTO_INCREMENT', 'COUNTER PRIMARY', 'UNIQUE ROWID', 'GENERATED ALWAYS AS IDENTITY', 'D', 0.50, 'IDENTITY column tuân chuẩn SQL ANSI và linh hoạt hơn SERIAL truyền thống.', 'san_sang'),
(1, 'trung_binh', '[CD01-TB07] Trong thiết kế bảng de_thi_cau_hoi(de_thi_id, cau_hoi_id, thu_tu_cau), cặp ràng buộc UNIQUE nào vừa chống trùng câu hỏi vừa chống trùng thứ tự?',
 'UNIQUE(de_thi_id, cau_hoi_id) và UNIQUE(de_thi_id, thu_tu_cau)', 'UNIQUE(cau_hoi_id) và UNIQUE(thu_tu_cau)', 'Chỉ cần UNIQUE(de_thi_id)', 'Không cần ràng buộc UNIQUE', 'A', 0.50, 'Hai cặp UNIQUE đảm bảo trong cùng một đề không lặp câu hỏi và không trùng số thứ tự.', 'san_sang'),
(1, 'trung_binh', '[CD01-TB08] Khi ánh xạ quan hệ 1-1 bắt buộc ở cả hai phía sang CSDL quan hệ, thiết kế tối ưu thường là gì?',
 'Dùng khóa ngoại ở cả hai phía không có UNIQUE', 'Gộp vào cùng một bảng hoặc đặt khóa ngoại UNIQUE ở một phía', 'Luôn tách thành ba bảng riêng', 'Không sử dụng khóa ngoại', 'B', 0.50, 'Đặt FK kèm UNIQUE hoặc gộp bảng nếu hai thực thể có vòng đời đồng nhất.', 'san_sang'),
(1, 'trung_binh', '[CD01-TB09] Trong PostgreSQL, sự khác biệt chính giữa ON DELETE RESTRICT và ON DELETE NO ACTION là gì?',
 'NO ACTION chỉ dùng cho cột TEXT', 'Hai tùy chọn hoàn toàn không khác nhau trong mọi tình huống', 'NO ACTION cho phép hoãn kiểm tra đến cuối giao tác (DEFERRABLE), RESTRICT kiểm tra ngay lập tức', 'RESTRICT xóa luôn bản ghi con', 'C', 0.50, 'NO ACTION có thể kết hợp DEFERRABLE INITIALLY DEFERRED để kiểm tra lúc COMMIT.', 'san_sang'),
(1, 'trung_binh', '[CD01-TB10] Thực thể kết hợp (Associative Entity) được sử dụng khi nào trong mô hình ERD?',
 'Khi bảng không có khóa chính', 'Khi thuộc tính là kiểu BOOLEAN', 'Khi xóa bỏ toàn bộ khóa ngoại', 'Khi mối quan hệ N-M có thuộc tính riêng hoặc cần liên kết với thực thể khác', 'D', 0.50, 'Ví dụ quan hệ sinh_vien - de_thi phát sinh thực thể bai_lam mang điểm và thời gian.', 'san_sang'),

-- CD01 - kho (10 câu)
(1, 'kho', '[CD01-K01] Khi thiết kế mô hình phân cấp cha-con (Supertype/Subtype) với tính chất rời nhau và đầy đủ (Disjoint, Total), phương án lưu 1 bảng chung dùng cột phân loại có nhược điểm gì?',
 'Phát sinh nhiều giá trị NULL ở các cột chuyên biệt và khó đặt NOT NULL trực tiếp', 'Không thể tạo khóa chính', 'Không hỗ trợ chỉ mục B-tree', 'Không thể dùng câu lệnh SELECT', 'A', 0.50, 'Single Table Inheritance dễ gây cột thưa NULL nếu các lớp con có nhiều thuộc tính riêng.', 'san_sang'),
(1, 'kho', '[CD01-K02] Với mối quan hệ tam phân (Ternary Relationship) R(A, B, C), việc tách thành 3 quan hệ nhị phân (A-B, B-C, A-C) có luôn tương đương ngữ nghĩa không?',
 'Tương đương nếu có chỉ mục', 'Không, vì 3 quan hệ nhị phân không lưu được ràng buộc đồng thời của bộ ba (a, b, c)', 'Luôn tương đương trong mọi trường hợp', 'Chỉ khác khi dùng kiểu DATE', 'B', 0.50, 'Quan hệ tam phân lưu sự kết hợp đồng thời của cả 3 thực thể tại cùng một sự kiện.', 'san_sang'),
(1, 'kho', '[CD01-K03] Tại sao trong hệ thống thi trực tuyến cần lưu cột diem_cau trong bảng de_thi_cau_hoi thay vì chỉ đọc diem_mac_dinh từ cau_hoi?',
 'Vì khóa ngoại không trỏ tới cau_hoi được', 'Để giảm số dòng bảng de_thi_cau_hoi', 'Để giữ lịch sử điểm của đề thi ổn định khi câu hỏi gốc thay đổi điểm mặc định sau này', 'Vì PostgreSQL không cho JOIN bảng cau_hoi', 'C', 0.50, 'Snapshot điểm số theo từng đề thi giúp bảo toàn dữ liệu lịch sử chấm bài.', 'san_sang'),
(1, 'kho', '[CD01-K04] Khóa ngoại tham chiếu tới một ràng buộc UNIQUE (không phải PRIMARY KEY) trong PostgreSQL có hợp lệ không và cần điều kiện gì?',
 'Không bao giờ hợp lệ', 'Chỉ hợp lệ với kiểu INT', 'Hợp lệ với mọi cột bất kỳ không cần UNIQUE', 'Hợp lệ, miễn là tập cột được tham chiếu có ràng buộc PRIMARY KEY hoặc UNIQUE (không thể tham chiếu chỉ mục bộ phận)', 'D', 0.50, 'PostgreSQL yêu cầu cột đích của FK phải có ràng buộc UNIQUE hoặc PRIMARY KEY.', 'san_sang'),
(1, 'kho', '[CD01-K05] Trong bảng bai_lam(sinh_vien_id, de_thi_id, lan_thi), nếu muốn tối đa một sinh viên chỉ có một bài đang làm (trang_thai = ''dang_lam'') tại một thời điểm cho mỗi đề, thiết kế DDL nào tối ưu nhất?',
 'Tạo Partial Unique Index: CREATE UNIQUE INDEX ... ON bai_lam(sinh_vien_id, de_thi_id) WHERE trang_thai = ''dang_lam''', 'Đặt UNIQUE(sinh_vien_id, trang_thai)', 'Tạo khóa chính trên trang_thai', 'Không thể thực hiện bằng chỉ mục', 'A', 0.50, 'Partial Unique Index kiểm soát tính duy nhất có điều kiện với hiệu năng cao.', 'san_sang'),
(1, 'kho', '[CD01-K06] Khóa thay thế (Surrogate Key) như bai_lam_id so với Khóa tự nhiên (Natural Key) (sinh_vien_id, de_thi_id, lan_thi) mang lại lợi ích kiến trúc gì khi nối bảng chi_tiet_bai_lam?',
 'Cho phép trùng lặp hoàn toàn các lần thi', 'Giảm kích thước khóa ngoại ở bảng con và giữ nguyên tham chiếu khi quy tắc nghiệp vụ khóa tự nhiên thay đổi', 'Loại bỏ nhu cầu đánh chỉ mục', 'Tự động chuẩn hóa lên 3NF', 'B', 0.50, 'Surrogate key gọn nhẹ cho FK nhưng vẫn giữ UNIQUE constraint trên natural key.', 'san_sang'),
(1, 'kho', '[CD01-K07] Khi chuyển đổi thực thể yếu chi_tiet_bai_lam nếu dùng khóa nhận diện (Identifying Relationship), khóa chính của bảng con sẽ có cấu trúc gì?',
 'Chỉ gồm đáp án chọn', 'Không có khóa chính', 'Khóa phức hợp gồm khóa chính của bảng cha cộng thêm thuộc tính phân biệt của bảng con', 'Chỉ gồm thuộc tính thời gian trả lời', 'C', 0.50, 'Quan hệ nhận diện đưa PK của bảng cha vào thành một phần PK của bảng con.', 'san_sang'),
(1, 'kho', '[CD01-K08] Trong mô hình CSDL quan hệ, ràng buộc CHECK trên một bảng chỉ kiểm tra được phạm vi dữ liệu nào một cách trực tiếp và an toàn?',
 'Tổng các dòng ở bảng khác', 'Dữ liệu từ truy vấn SELECT sang bảng cha', 'Trạng thái của phiên giao tác khác', 'Các cột thuộc cùng một dòng (row-level) trong bảng đó', 'D', 0.50, 'CHECK constraint chỉ cho phép tham chiếu các cột của chính dòng hiện tại.', 'san_sang'),
(1, 'kho', '[CD01-K09] Trong PostgreSQL, nếu dùng ON DELETE CASCADE trên chuỗi A -> B -> C mà bảng C lại có FK ON DELETE RESTRICT từ bảng D, điều gì xảy ra khi xóa dòng ở A?',
 'Toàn bộ lệnh DELETE ở A bị hủy và rollback nếu D đang tham chiếu tới bản ghi C sắp bị xóa', 'A và B bị xóa, riêng C giữ lại', 'Hệ thống tự bỏ qua ràng buộc ở D', 'Dữ liệu bảng D bị xóa theo', 'A', 0.50, 'Tính nguyên tử của giao tác và toàn vẹn tham chiếu buộc toàn bộ thao tác xóa phải bị từ chối.', 'san_sang'),
(1, 'kho', '[CD01-K10] Để đảm bảo ràng buộc loại trừ (không cho phép hai ca thi của cùng phòng thi giao nhau về khoảng thời gian tstzrange), PostgreSQL cung cấp loại ràng buộc đặc biệt nào?',
 'FOREIGN KEY USING GIN', 'EXCLUDE USING GIST (phong_id WITH =, khoang_tg WITH &&)', 'CHECK (khoang_tg <> khoang_tg)', 'UNIQUE (phong_id, khoang_tg)', 'B', 0.50, 'Exclusion constraint với GiST ngăn chặn hiệu quả sự chồng lấn khoảng thời gian.', 'san_sang'),

-- ---------- CHỦ ĐỀ 2: Chuẩn hóa dữ liệu và Phụ thuộc hàm (30 câu san_sang) ----------
-- CD02 - de (10 câu)
(2, 'de', '[CD02-D01] Mục tiêu chính của quá trình chuẩn hóa cơ sở dữ liệu là gì?',
 'Bỏ qua toàn bộ khóa chính', 'Giảm số lượng bảng xuống còn 1', 'Giảm dư thừa dữ liệu và tránh các bất thường khi thêm, sửa, xóa', 'Tăng số lượng cột trùng lặp', 'C', 0.50, 'Chuẩn hóa loại bỏ dư thừa và các bất thường cập nhật (anomalies).', 'san_sang'),
(2, 'de', '[CD02-D02] Điều kiện để một quan hệ đạt chuẩn 1NF (First Normal Form) là gì?',
 'Không có khóa ngoại', 'Mọi cột đều có kiểu INT', 'Phải có ít nhất 5 cột', 'Mọi thuộc tính đều chứa giá trị nguyên tử (atomic), không có nhóm lặp hay đa trị', 'D', 0.50, '1NF yêu cầu mỗi ô trong bảng chỉ chứa một giá trị đơn, không phân tách được nữa.', 'san_sang'),
(2, 'de', '[CD02-D03] Phụ thuộc hàm X -> Y có nghĩa là gì?',
 'Biết giá trị của X xác định duy nhất giá trị của Y', 'Y luôn lớn hơn X', 'X và Y bắt buộc cùng kiểu dữ liệu', 'X phụ thuộc vào khóa ngoại Y', 'A', 0.50, 'Hai bộ có cùng giá trị trên X thì phải có cùng giá trị trên Y.', 'san_sang'),
(2, 'de', '[CD02-D04] Một quan hệ đạt chuẩn 2NF khi nào?',
 'Không có khóa chính phức hợp', 'Đạt 1NF và không có thuộc tính không khóa nào phụ thuộc bộ phận vào khóa', 'Chỉ cần không có giá trị NULL', 'Có đúng 2 cột', 'B', 0.50, '2NF loại bỏ phụ thuộc hàm bộ phận vào một phần của khóa ứng viên.', 'san_sang'),
(2, 'de', '[CD02-D05] Một quan hệ đạt chuẩn 3NF khi nào?',
 'Mọi cột đều là khóa chính', 'Có nhiều hơn 3 bảng', 'Đạt 2NF và không có phụ thuộc bắc cầu của thuộc tính không khóa vào khóa', 'Đạt 1NF và có khóa ngoại', 'C', 0.50, '3NF loại bỏ phụ thuộc bắc cầu A -> B -> C với B không phải khóa và C không khóa.', 'san_sang'),
(2, 'de', '[CD02-D06] Hiện tượng "khi xóa sinh viên cuối cùng của một lớp thì thông tin tên khoa của lớp đó cũng bị mất" gọi là gì?',
 'Bất thường chèn (Insert anomaly)', 'Phụ thuộc tầm thường', 'Khóa ứng viên', 'Bất thường xóa (Delete anomaly)', 'D', 0.50, 'Delete anomaly xảy ra khi việc xóa một thực thể làm mất thông tin thực thể khác lưu chung bảng.', 'san_sang'),
(2, 'de', '[CD02-D07] Siêu khóa (Superkey) là gì?',
 'Tập thuộc tính xác định duy nhất mọi bộ trong quan hệ', 'Khóa chỉ có đúng 1 thuộc tính', 'Thuộc tính cho phép giá trị NULL', 'Khóa ngoại trỏ sang bảng khác', 'A', 0.50, 'Siêu khóa xác định duy nhất toàn bộ các thuộc tính của quan hệ (bao đóng bằng U).', 'san_sang'),
(2, 'de', '[CD02-D08] Khóa ứng viên (Candidate Key) là siêu khóa có đặc điểm gì?',
 'Luôn trùng với khóa ngoại', 'Siêu khóa tối tiểu (bỏ đi bất kỳ thuộc tính nào thì không còn là siêu khóa)', 'Siêu khóa có nhiều thuộc tính nhất', 'Thuộc tính bất kỳ kiểu chuỗi', 'B', 0.50, 'Khóa ứng viên không chứa tập con thực sự nào cũng là siêu khóa.', 'san_sang'),
(2, 'de', '[CD02-D09] Quy tắc phản xạ trong hệ tiên đề Armstrong phát biểu điều gì?',
 'Nếu X -> Y và Y -> Z thì X -> Z', 'Nếu X -> Y thì X -> Z', 'Nếu Y là tập con của X thì X -> Y', 'Nếu X -> Y thì Y -> X', 'C', 0.50, 'X -> Y khi Y ⊆ X là phụ thuộc hàm tầm thường (Reflexivity).', 'san_sang'),
(2, 'de', '[CD02-D10] Thuộc tính khóa (Prime Attribute) là thuộc tính như thế nào?',
 'Thuộc tính luôn đứng đầu bảng', 'Thuộc tính không nằm trong khóa chính', 'Thuộc tính có ràng buộc CHECK', 'Thuộc tính tham gia vào ít nhất một khóa ứng viên của quan hệ', 'D', 0.50, 'Thuộc tính thuộc bất kỳ khóa ứng viên nào gọi là thuộc tính khóa.', 'san_sang'),

-- CD02 - trung_binh (10 câu)
(2, 'trung_binh', '[CD02-TB01] Cho quan hệ R(A, B, C, D) và tập phụ thuộc hàm F = {A -> B, B -> C, A -> D}. Bao đóng A+ là tập nào?',
 '{A, B, C, D}', '{A, B, D}', '{A, B}', '{A, C, D}', 'A', 0.50, 'Từ A có B, D; từ B suy ra C, nên A+ = {A, B, C, D}.', 'san_sang'),
(2, 'trung_binh', '[CD02-TB02] Nếu một quan hệ đạt 1NF và mọi khóa ứng viên của nó đều chỉ gồm 1 thuộc tính đơn, quan hệ đó chắc chắn đạt ít nhất dạng chuẩn nào?',
 '4NF', '2NF', '3NF', 'BCNF', 'B', 0.50, 'Khóa chỉ có 1 thuộc tính thì không thể tồn tại phụ thuộc bộ phận, nên luôn đạt 2NF.', 'san_sang'),
(2, 'trung_binh', '[CD02-TB03] Cho bảng chi_tiet_bai_lam(bai_lam_id, cau_hoi_id, ten_chu_de, dap_an_chon) với khóa chính (bai_lam_id, cau_hoi_id). Cột ten_chu_de vi phạm dạng chuẩn nào?',
 'Chỉ vi phạm 1NF', 'Không vi phạm chuẩn nào', 'Vi phạm 2NF vì ten_chu_de chỉ phụ thuộc vào cau_hoi_id (bộ phận của khóa)', 'Đạt chuẩn BCNF', 'C', 0.50, 'cau_hoi_id -> ten_chu_de là phụ thuộc bộ phận vào một phần khóa chính.', 'san_sang'),
(2, 'trung_binh', '[CD02-TB04] Cho bảng sinh_vien(ma_sv, ho_ten, ma_lop, ten_lop) với khóa ma_sv và ma_lop -> ten_lop. Quan hệ này đạt tối đa dạng chuẩn nào?',
 '3NF', 'BCNF', 'Chưa đạt 1NF', '2NF (vi phạm 3NF do phụ thuộc bắc cầu ma_sv -> ma_lop -> ten_lop)', 'D', 0.50, 'ten_lop phụ thuộc bắc cầu vào khóa ma_sv thông qua ma_lop.', 'san_sang'),
(2, 'trung_binh', '[CD02-TB05] Điều kiện của dạng chuẩn Boyce-Codd (BCNF) đối với mọi phụ thuộc hàm không tầm thường X -> Y là gì?',
 'X phải là một siêu khóa của quan hệ', 'Y phải là khóa chính', 'X và Y đều không phải khóa', 'Quan hệ chỉ có 2 thuộc tính', 'A', 0.50, 'BCNF yêu cầu vế trái của mọi PTH không tầm thường X -> Y đều là siêu khóa.', 'san_sang'),
(2, 'trung_binh', '[CD02-TB06] Khi thực hiện tách một quan hệ R thành R1 và R2, hai tính chất quan trọng nhất cần xét là gì?',
 'Chỉ cần giữ nguyên khóa ngoại', 'Kết nối không mất thông tin (Lossless Join) và bảo toàn phụ thuộc hàm', 'Số dòng bằng nhau và tên cột giống nhau', 'Giảm dung lượng đĩa và tăng số NULL', 'B', 0.50, 'Lossless join là bắt buộc để không sinh ra bộ giả khi JOIN lại.', 'san_sang'),
(2, 'trung_binh', '[CD02-TB07] Phép tách R thành R1 và R2 đảm bảo kết nối không mất thông tin (Lossless Join) khi thỏa mãn điều kiện nào trên tập giao (R1 ∩ R2)?',
 'R1 và R2 có số cột bằng nhau', 'R1 ∩ R2 chỉ có kiểu số nguyên', '(R1 ∩ R2) -> R1 hoặc (R1 ∩ R2) -> R2 suy diễn được từ F', 'R1 ∩ R2 phải là tập rỗng', 'C', 0.50, 'Phần giao phải là siêu khóa của ít nhất một trong hai quan hệ con.', 'san_sang'),
(2, 'trung_binh', '[CD02-TB08] Phủ tối tiểu (Minimal Cover / Canonical Cover) của tập phụ thuộc hàm F không yêu cầu tính chất nào sau đây?',
 'Vế phải của mỗi phụ thuộc hàm chỉ gồm 1 thuộc tính', 'Không có thuộc tính dư thừa ở vế trái', 'Không có phụ thuộc hàm dư thừa trong tập', 'Vế trái của mỗi phụ thuộc hàm chỉ chứa đúng 1 thuộc tính', 'D', 0.50, 'Vế trái có thể chứa nhiều thuộc tính nếu không có thuộc tính dư thừa.', 'san_sang'),
(2, 'trung_binh', '[CD02-TB09] Cho R(A, B, C) và F = {A -> B, B -> A, B -> C}. Khóa ứng viên của R là gì?',
 'Có hai khóa ứng viên là A và B', 'Chỉ có khóa ứng viên AB', 'Chỉ có khóa ứng viên C', 'Khóa ứng viên là AC', 'A', 0.50, 'Cả A+ và B+ đều bằng {A, B, C} và đều tối tiểu.', 'san_sang'),
(2, 'trung_binh', '[CD02-TB10] Trong thực tế thiết kế CSDL, khi nào người ta chủ động phi chuẩn hóa (Denormalization)?',
 'Để tránh tạo chỉ mục', 'Khi cần tăng tốc độ đọc báo cáo phức tạp và chấp nhận chi phí đồng bộ dữ liệu dư thừa', 'Khi chưa biết xác định khóa chính', 'Khi bảng có quá ít dòng', 'B', 0.50, 'Phi chuẩn hóa có kiểm soát giúp giảm JOIN ở hệ thống đọc nhiều hoặc kho dữ liệu.', 'san_sang'),

-- CD02 - kho (10 câu)
(2, 'kho', '[CD02-K01] Sự khác biệt cốt lõi giữa chuẩn 3NF và chuẩn BCNF là gì?',
 '3NF không cho phép khóa phức hợp', 'BCNF chỉ áp dụng cho bảng không có khóa', '3NF cho phép X -> A khi A là thuộc tính khóa dù X không là siêu khóa; BCNF thì không cho phép', 'BCNF yếu hơn 3NF', 'C', 0.50, 'Mọi quan hệ BCNF đều đạt 3NF nhưng chiều ngược lại không luôn đúng.', 'san_sang'),
(2, 'kho', '[CD02-K02] Cho R(A, B, C) với F = {AB -> C, C -> B}. Nhận định nào sau đây chính xác về dạng chuẩn của R?',
 'R đạt BCNF', 'R chỉ đạt 1NF', 'R vi phạm 2NF', 'R đạt 3NF nhưng vi phạm BCNF vì C -> B có C không phải siêu khóa (dù B là thuộc tính khóa)', 'D', 0.50, 'Các khóa ứng viên là AB và AC. C -> B có vế phải B là prime nên đạt 3NF, nhưng C không là siêu khóa nên vi phạm BCNF.', 'san_sang'),
(2, 'kho', '[CD02-K03] Phát biểu nào đúng về thuật toán phân rã về BCNF và 3NF?',
 'Luôn có thể tách một quan hệ bất kỳ về 3NF vừa lossless join vừa bảo toàn PTH; còn về BCNF luôn lossless join nhưng có thể làm mất PTH', 'Cả BCNF và 3NF đều không đảm bảo lossless join', 'BCNF luôn bảo toàn mọi phụ thuộc hàm', '3NF không bao giờ bảo toàn phụ thuộc hàm', 'A', 0.50, 'Ví dụ R(A,B,C) với AB->C, C->B khi tách về BCNF thành (C,B) và (A,C) sẽ mất PTH AB->C.', 'san_sang'),
(2, 'kho', '[CD02-K04] Cho R(A, B, C, D, E) và F = {AB -> C, C -> D, D -> E}. Tìm tất cả các khóa ứng viên của R.',
 'Khóa ứng viên là ABE', 'Chỉ có một khóa ứng viên duy nhất là AB', 'Có hai khóa ứng viên là AB và CD', 'Khóa ứng viên là ABC', 'B', 0.50, 'A và B không xuất hiện ở vế phải của bất kỳ PTH nào nên bắt buộc có trong mọi khóa; (AB)+ = ABCDE.', 'san_sang'),
(2, 'kho', '[CD02-K05] Phụ thuộc đa trị (MVD: X ->> Y) là cơ sở để định nghĩa dạng chuẩn nào?',
 'Chuẩn 3NF', 'Chuẩn 1NF', 'Chuẩn 4NF', 'Chuẩn 2NF', 'C', 0.50, '4NF xử lý các phụ thuộc đa trị độc lập gây dư thừa tích Đề-các.', 'san_sang'),
(2, 'kho', '[CD02-K06] Trong hệ tiên đề Armstrong, quy tắc giả bắc cầu (Pseudotransitivity) phát biểu rằng từ X -> Y và WY -> Z ta suy ra được gì?',
 'W -> Z', 'XY -> W', 'Z -> WX', 'WX -> Z', 'D', 0.50, 'Nhân thêm W vào X -> Y được WX -> WY, kết hợp WY -> Z cho WX -> Z.', 'san_sang'),
(2, 'kho', '[CD02-K07] Để kiểm tra hai tập phụ thuộc hàm F và G có tương đương nhau (F+ = G+) không, ta cần kiểm tra điều kiện nào?',
 'Mọi PTH trong F đều suy diễn được từ G và ngược lại mọi PTH trong G đều suy diễn được từ F', 'Số lượng PTH trong F và G phải bằng nhau', 'Các vế trái trong F và G giống hệt nhau từng ký tự', 'F và G đều chỉ có 1 thuộc tính vế phải', 'A', 0.50, 'F phủ G và G phủ F nghĩa là bao đóng của mỗi vế trái dưới tập kia chứa vế phải tương ứng.', 'san_sang'),
(2, 'kho', '[CD02-K08] Trong bảng bai_lam(bai_lam_id, de_thi_id, tong_so_cau_de, tong_diem), nếu tong_so_cau_de xác định bởi de_thi_id, việc lưu tong_so_cau_de trong bai_lam vi phạm dạng chuẩn nào và giải pháp đúng là gì?',
 'Vi phạm 4NF; xóa khóa chính bai_lam_id', 'Vi phạm 3NF (phụ thuộc bắc cầu qua de_thi_id); bỏ cột dư thừa ở bai_lam và lấy từ bảng de_thi', 'Đạt BCNF', 'Vi phạm 1NF; tách tong_so_cau_de thành mảng', 'B', 0.50, 'bai_lam_id -> de_thi_id -> tong_so_cau_de là phụ thuộc bắc cầu.', 'san_sang'),
(2, 'kho', '[CD02-K09] Cho R(A, B, C, D) với F = {A -> B, B -> C, C -> D, D -> A}. Số lượng khóa ứng viên của R là bao nhiêu?',
 '2 khóa ứng viên (AB, CD)', 'Không có khóa ứng viên', '4 khóa ứng viên (A, B, C, D)', '1 khóa ứng viên (A)', 'C', 0.50, 'Chu trình phụ thuộc hàm làm cho mỗi thuộc tính đơn đều có bao đóng bằng toàn bộ R.', 'san_sang'),
(2, 'kho', '[CD02-K10] Khi lưu cột tong_diem trong bảng bai_lam (dẫn xuất từ SUM(chi_tiet_bai_lam.diem_dat_duoc)), vì sao hệ thống thực tế thường giữ cột này kèm Trigger hoặc Procedure đồng bộ thay vì xóa bỏ hoàn toàn?',
 'Vì SQL không có hàm SUM', 'Vì BCNF bắt buộc phải có cột tổng hợp', 'Vì không thể JOIN hai bảng bai_lam và chi_tiet_bai_lam', 'Đánh đổi phi chuẩn hóa có kiểm soát để truy vấn bảng điểm nhanh mà vẫn đảm bảo nhất quán qua Trigger/Procedure', 'D', 0.50, 'Lưu giá trị tổng hợp kèm cơ chế đồng bộ chặt chẽ giúp tối ưu đọc báo cáo.', 'san_sang'),

-- ---------- CHỦ ĐỀ 3: Ngôn ngữ truy vấn SQL nâng cao (30 câu san_sang) ----------
-- CD03 - de (10 câu)
(3, 'de', '[CD03-D01] Trong câu lệnh SELECT, mệnh đề HAVING được sử dụng để làm gì?',
 'Lọc các nhóm sau khi thực hiện GROUP BY', 'Lọc từng dòng trước khi GROUP BY', 'Sắp xếp kết quả giảm dần', 'Đổi tên bảng tạm', 'A', 0.50, 'WHERE lọc dòng trước khi gom nhóm; HAVING lọc trên kết quả các nhóm.', 'san_sang'),
(3, 'de', '[CD03-D02] Phép nối LEFT JOIN giữa bảng A và bảng B trả về kết quả như thế nào?',
 'Tích Đề-các của A và B', 'Tất cả dòng của bảng A và các dòng khớp từ bảng B (NULL nếu B không khớp)', 'Chỉ các dòng khớp ở cả A và B', 'Tất cả dòng của bảng B và NULL cho A', 'B', 0.50, 'LEFT OUTER JOIN giữ lại toàn bộ bản ghi của bảng bên trái.', 'san_sang'),
(3, 'de', '[CD03-D03] Từ khóa nào loại bỏ các dòng trùng lặp trong kết quả của câu lệnh SELECT?',
 'FILTER', 'SINGLE', 'DISTINCT', 'UNIQUE_ROW', 'C', 0.50, 'SELECT DISTINCT trả về các bộ giá trị duy nhất.', 'san_sang'),
(3, 'de', '[CD03-D04] Trong PostgreSQL, để kiểm tra một cột có giá trị rỗng (NULL) hay không, cú pháp đúng là gì?',
 'WHERE thoi_gian_nop = NULL', 'WHERE thoi_gian_nop == NULL', 'WHERE NULL(thoi_gian_nop)', 'WHERE thoi_gian_nop IS NULL', 'D', 0.50, 'Trong SQL, mọi phép so sánh với NULL bằng toán tử = đều trả về UNKNOWN; phải dùng IS NULL.', 'san_sang'),
(3, 'de', '[CD03-D05] Hàm COALESCE(a, b, c) trong PostgreSQL trả về giá trị gì?',
 'Giá trị khác NULL đầu tiên trong danh sách đối số', 'Tổng của a, b và c', 'Giá trị lớn nhất trong a, b, c', 'Luôn trả về c', 'A', 0.50, 'COALESCE rất hữu ích để gán giá trị mặc định khi biểu thức trả về NULL.', 'san_sang'),
(3, 'de', '[CD03-D06] Sự khác biệt giữa COUNT(*) và COUNT(dap_an_chon) là gì?',
 'COUNT(dap_an_chon) đếm số ký tự của cột', 'COUNT(*) đếm mọi dòng kể cả NULL; COUNT(dap_an_chon) bỏ qua các dòng có dap_an_chon IS NULL', 'Hai biểu thức luôn cho kết quả giống hệt nhau', 'COUNT(*) chỉ đếm cột khóa chính', 'B', 0.50, 'COUNT(col) chỉ đếm những dòng mà col khác NULL.', 'san_sang'),
(3, 'de', '[CD03-D07] Trong câu lệnh SELECT chuẩn SQL, thứ tự thực thi logic đúng của các mệnh đề là gì?',
 'ORDER BY -> WHERE -> FROM -> SELECT', 'GROUP BY -> FROM -> SELECT -> HAVING', 'FROM -> WHERE -> GROUP BY -> HAVING -> SELECT -> ORDER BY -> LIMIT', 'SELECT -> FROM -> WHERE -> ORDER BY', 'C', 0.50, 'Hiểu thứ tự thực thi logic giúp biết lý do alias ở SELECT không dùng được trong WHERE.', 'san_sang'),
(3, 'de', '[CD03-D08] Sự khác biệt giữa UNION và UNION ALL khi gộp hai tập kết quả có cùng cấu trúc cột là gì?',
 'UNION ALL tự động sắp xếp tăng dần', 'UNION chỉ nối được tối đa 10 dòng', 'UNION ALL xóa các dòng NULL', 'UNION loại bỏ các dòng trùng lặp còn UNION ALL giữ lại toàn bộ kể cả trùng', 'D', 0.50, 'UNION ALL nhanh hơn vì không phải thực hiện bước sắp xếp/băm để loại trùng.', 'san_sang'),
(3, 'de', '[CD03-D09] Để lấy 5 sinh viên có điểm cao nhất trong kỳ thi, cặp mệnh đề nào đúng trong PostgreSQL?',
 'ORDER BY tong_diem DESC LIMIT 5', 'TOP 5 ORDER BY tong_diem', 'GROUP BY tong_diem LIMIT 5', 'FILTER 5 BY tong_diem DESC', 'A', 0.50, 'PostgreSQL dùng ORDER BY ... DESC LIMIT n (hoặc FETCH FIRST n ROWS ONLY).', 'san_sang'),
(3, 'de', '[CD03-D10] Khung nhìn (VIEW) thông thường trong PostgreSQL lưu trữ cái gì trên đĩa?',
 'Lưu tệp CSV xuất ra ngoài', 'Lưu định nghĩa câu truy vấn SQL, không lưu bản sao dữ liệu vật lý', 'Lưu toàn bộ bản sao dữ liệu như một bảng vật lý', 'Chỉ lưu tên các cột khóa chính', 'B', 0.50, 'Standard VIEW được mở rộng (query rewrite) mỗi khi truy vấn.', 'san_sang'),

-- CD03 - trung_binh (10 câu)
(3, 'trung_binh', '[CD03-TB01] Biểu thức bảng thông dụng CTE (WITH ... AS (...)) mang lại ưu điểm gì so với subquery lồng sâu?',
 'Cho phép bỏ qua toàn bộ khóa ngoại', 'Tự động xóa dữ liệu bảng gốc', 'Tăng tính dễ đọc, có thể tái sử dụng nhiều lần trong cùng truy vấn và hỗ trợ đệ quy (WITH RECURSIVE)', 'Luôn tự động tạo bảng vĩnh viễn trên đĩa', 'C', 0.50, 'CTE giúp chia nhỏ truy vấn phức tạp thành các bước logic rõ ràng.', 'san_sang'),
(3, 'trung_binh', '[CD03-TB02] Khác biệt giữa RANK() và DENSE_RANK() khi xếp hạng hai sinh viên đồng điểm cao nhất (cùng 9.50) và người tiếp theo đạt 9.00 là gì?',
 'RANK() gán 1, 2, 3; còn DENSE_RANK() gán 1, 1, 3', 'Cả hai đều gán 1, 1, 2', 'DENSE_RANK() không hỗ trợ ORDER BY', 'RANK() gán hạng 1, 1, 3; còn DENSE_RANK() gán hạng 1, 1, 2', 'D', 0.50, 'RANK() tạo khoảng trống thứ hạng sau đồng hạng; DENSE_RANK() đánh số liên tiếp.', 'san_sang'),
(3, 'trung_binh', '[CD03-TB03] Khi sử dụng Window Function (như AVG(tong_diem) OVER (PARTITION BY lop_hoc)), số lượng dòng trả về thay đổi như thế nào so với GROUP BY lop_hoc?',
 'Giữ nguyên từng dòng chi tiết của bảng, đồng thời gắn thêm giá trị tổng hợp của từng phân vùng', 'Thu gọn còn đúng 1 dòng mỗi lớp', 'Luôn giảm một nửa số dòng', 'Loại bỏ các dòng có điểm dưới trung bình', 'A', 0.50, 'Window function tính toán trên cửa sổ dòng mà không gộp mất chi tiết từng bản ghi.', 'san_sang'),
(3, 'trung_binh', '[CD03-TB04] Trong PostgreSQL, mệnh đề FILTER (WHERE ...) đi kèm hàm tổng hợp như COUNT(*) FILTER (WHERE dung_sai = TRUE) có tác dụng gì?',
 'Chỉ dùng được trong Trigger', 'Đếm có điều kiện trực tiếp trong hàm tổng hợp mà không cần CASE WHEN rườm rà', 'Xóa các dòng có dung_sai = FALSE', 'Thay thế hoàn toàn mệnh đề FROM', 'B', 0.50, 'Aggregate FILTER là cú pháp chuẩn SQL rất gọn và sạch trong PostgreSQL.', 'san_sang'),
(3, 'trung_binh', '[CD03-TB05] Hàm generate_series(1, 20) trong PostgreSQL thuộc loại hàm nào và thường dùng làm gì?',
 'Hàm băm mật khẩu', 'Hàm chỉ dùng trong câu lệnh DROP', 'Set-Returning Function (hàm trả về tập hợp), dùng sinh dãy số hoặc chuỗi thời gian kiểm thử', 'Hàm tổng hợp giống SUM', 'C', 0.50, 'generate_series sinh ra tập dòng liên tiếp rất hữu ích khi tạo dữ liệu mẫu hoặc điền khoảng trống.', 'san_sang'),
(3, 'trung_binh', '[CD03-TB06] Materialized View khác với View thông thường ở điểm nào quan trọng nhất?',
 'Materialized View không thể dùng SELECT', 'View thông thường nhanh hơn khi không cần cập nhật', 'Materialized View tự động cập nhật sau mỗi INSERT không cần làm mới', 'Materialized View lưu trữ kết quả truy vấn vật lý trên đĩa và cần lệnh REFRESH MATERIALIZED VIEW để cập nhật dữ liệu mới', 'D', 0.50, 'Materialized View lưu snapshot kết quả để tăng tốc báo cáo nặng.', 'san_sang'),
(3, 'trung_binh', '[CD03-TB07] Trong truy vấn tìm sinh viên CHƯA từng làm bất kỳ bài thi nào, vì sao toán tử NOT IN (subquery) dễ gây lỗi trả về 0 dòng nếu subquery có giá trị NULL?',
 'Vì x NOT IN (a, NULL) tương đương x <> a AND x <> NULL, cho kết quả UNKNOWN', 'Vì PostgreSQL cấm dùng NOT IN với INT', 'Vì NULL tự động bằng mọi số', 'Vì NOT IN chỉ chạy với bảng tạm', 'A', 0.50, 'Nên dùng NOT EXISTS hoặc LEFT JOIN ... WHERE pk IS NULL để an toàn trước giá trị NULL.', 'san_sang'),
(3, 'trung_binh', '[CD03-TB08] Trong PostgreSQL, để chọn ngẫu nhiên N câu hỏi trong một nhóm (chu_de_id, muc_do) bằng SQL thuần, biểu thức ORDER BY nào thường được dùng cho tập dữ liệu vừa phải?',
 'GROUP BY random() LIMIT N', 'ORDER BY random() LIMIT N', 'ORDER BY first() LIMIT N', 'ORDER BY distinct() LIMIT N', 'B', 0.50, 'Kết hợp ROW_NUMBER() OVER (PARTITION BY chu_de_id, muc_do ORDER BY random()) giúp lấy ngẫu nhiên theo từng ô ma trận.', 'san_sang'),
(3, 'trung_binh', '[CD03-TB09] Truy vấn EXISTS (SELECT 1 FROM ...) hoạt động hiệu quả hơn IN ở điểm nào trong nhiều trường hợp?',
 'Không cần điều kiện liên kết bảng', 'Tự động tạo khóa ngoại mới', 'Có thể dừng tìm kiếm ngay khi gặp dòng khớp đầu tiên (short-circuit) và an toàn với NULL', 'Luôn trả về toàn bộ các cột của bảng con', 'C', 0.50, 'Semi-join của EXISTS dừng ngay khi tìm thấy 1 bản ghi thỏa điều kiện.', 'san_sang'),
(3, 'trung_binh', '[CD03-TB10] Toán tử STRING_AGG(ma_de, '', '' ORDER BY ma_de) trong PostgreSQL dùng để làm gì?',
 'Tách một chuỗi thành nhiều dòng', 'Đếm số ký tự trong ma_de', 'So sánh hai chuỗi không phân biệt dấu', 'Gộp các chuỗi ma_de trong cùng nhóm thành một chuỗi duy nhất ngăn cách bởi dấu phẩy', 'D', 0.50, 'STRING_AGG là hàm tổng hợp chuỗi chuẩn của PostgreSQL.', 'san_sang'),

-- CD03 - kho (10 câu)
(3, 'kho', '[CD03-K01] Sự khác biệt khi đặt điều kiện lọc bảng phải `AND b.trang_thai = ''da_cham''` vào mệnh đề ON so với mệnh đề WHERE trong câu lệnh `A LEFT JOIN B` là gì?',
 'Đặt ở ON giữ lại toàn bộ dòng của A (kể cả khi B không thỏa); đặt ở WHERE biến truy vấn thành tương đương INNER JOIN và loại mất các dòng A không khớp', 'Hai cách viết cho kết quả giống hệt nhau', 'Đặt ở ON gây lỗi cú pháp SQL', 'Đặt ở WHERE giữ nhiều dòng hơn đặt ở ON', 'A', 0.50, 'Điều kiện ở WHERE lọc sau khi đã nối, nên các dòng B bị NULL sẽ bị loại nếu lọc cột của B.', 'san_sang'),
(3, 'kho', '[CD03-K02] Từ khóa LATERAL trong `FROM ma_tran_de m CROSS JOIN LATERAL (...)` cho phép subquery phía sau làm điều gì mà subquery thông thường trong FROM không làm được?',
 'Chạy song song trên nhiều CSDL khác nhau', 'Tham chiếu trực tiếp tới các cột của bảng đứng trước nó (m.ma_tran_id) trong cùng mệnh đề FROM', 'Bỏ qua kiểm tra quyền người dùng', 'Tự động tạo bảng mới', 'B', 0.50, 'LATERAL join cực kỳ mạnh cho bài toán Top-N per group hoặc sinh câu hỏi ngẫu nhiên theo từng dòng ma trận.', 'san_sang'),
(3, 'kho', '[CD03-K03] Với câu lệnh `REFRESH MATERIALIZED VIEW CONCURRENTLY mv_thong_ke;`, PostgreSQL yêu cầu điều kiện bắt buộc nào trên Materialized View?',
 'Chỉ chạy được trên bảng dưới 100 dòng', 'Phải tắt toàn bộ kết nối khác', 'Phải có ít nhất một UNIQUE INDEX không chứa biểu thức hoặc cột nullable tùy tiện bao phủ toàn bộ dòng duy nhất (không có WHERE)', 'Phải không có bất kỳ chỉ mục nào', 'C', 0.50, 'CONCURRENTLY cần UNIQUE INDEX để đối chiếu chênh lệch cũ-mới mà không khóa đọc View.', 'san_sang'),
(3, 'kho', '[CD03-K04] Khi dùng Window Function `SUM(diem) OVER (ORDER BY ngay_tao)` không chỉ định khung (frame), mặc định PostgreSQL áp dụng khung nào và hệ quả gì khi có 2 dòng cùng ngay_tao?',
 'ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING', 'Chỉ tính đúng 1 dòng hiện tại', 'Báo lỗi trùng khóa thời gian', 'RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW; các dòng trùng ngay_tao (peers) được cộng dồn chung một mức', 'D', 0.50, 'Mặc định là RANGE chứ không phải ROWS; dùng ROWS UNBOUNDED PRECEDING nếu muốn cộng lũy kế từng dòng riêng lẻ.', 'san_sang'),
(3, 'kho', '[CD03-K05] Để kiểm tra xem một đề thi đã sinh có khớp 100% với ma trận đề tương ứng về mọi ô (chủ đề, mức độ, số câu, điểm mỗi câu) hay không bằng một câu SQL đối chiếu hai chiều, kỹ thuật nào đầy đủ nhất?',
 'FULL OUTER JOIN giữa chi_tiet_ma_tran và tập hợp nhóm từ de_thi_cau_hoi JOIN cau_hoi theo (chu_de_id, muc_do)', 'Chỉ dùng INNER JOIN và đếm tổng số dòng', 'Chỉ kiểm tra COUNT(*) của de_thi_cau_hoi', 'Dùng CROSS JOIN giữa de_thi và chu_de', 'A', 0.50, 'FULL OUTER JOIN phát hiện được cả trường hợp thiếu ô ma trận lẫn trường hợp dư câu ngoài ma trận.', 'san_sang'),
(3, 'kho', '[CD03-K06] Trong PostgreSQL, nếu dùng một CTE gọi `ORDER BY random()` cho từng ô và tham chiếu CTE đó hai lần trong cùng câu lệnh, điều gì có thể xảy ra nếu CTE không được materialize?',
 'Kết quả luôn trả về thứ tự theo khóa chính', 'Bộ tối ưu có thể gộp (inline) CTE khiến hàm random() được đánh giá lại ở mỗi nhánh', 'PostgreSQL luôn từ chối chạy CTE có random()', 'random() chỉ chạy 1 lần mỗi ngày', 'B', 0.50, 'Từ PostgreSQL 12+, CTE không đệ quy mặc định có thể bị inline trừ khi dùng AS MATERIALIZED.', 'san_sang'),
(3, 'kho', '[CD03-K07] Toán tử `GROUPING SETS ((lop_hoc, muc_do), (lop_hoc), ())` trong một câu truy vấn SELECT có tác dụng gì?',
 'Chỉ giữ lại dòng tổng cuối cùng', 'Tự động tạo 3 bảng mới', 'Tính nhiều cấp độ tổng hợp (chi tiết, tổng theo lớp, tổng toàn bộ) chỉ trong một lần quét truy vấn', 'Xóa các nhóm bị trùng lặp', 'C', 0.50, 'GROUPING SETS (cùng ROLLUP, CUBE) thay thế hiệu quả cho nhiều câu UNION ALL.', 'san_sang'),
(3, 'kho', '[CD03-K08] Trong PostgreSQL, khi nào một VIEW đơn giản có thể thực hiện INSERT/UPDATE/DELETE trực tiếp (Updatable View)?',
 'Mọi View bất kỳ đều INSERT trực tiếp được', 'Chỉ khi View là Materialized View', 'Chỉ khi có ít nhất 2 phép JOIN', 'Khi FROM chỉ có đúng 1 bảng hoặc updatable view, không có GROUP BY, HAVING, DISTINCT, LIMIT, Window Function hay hàm tổng hợp', 'D', 0.50, 'View vi phạm tính ánh xạ 1-1 với dòng bảng gốc cần INSTEAD OF Trigger mới sửa được.', 'san_sang'),
(3, 'kho', '[CD03-K09] Hàm `PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY tong_diem)` trong PostgreSQL tính giá trị thống kê nào?',
 'Trung vị (Median) nội suy liên tục của phân phối điểm', 'Điểm trung bình cộng', 'Điểm xuất hiện nhiều nhất (Mode)', 'Độ lệch chuẩn mẫu', 'A', 0.50, 'Ordered-set aggregate PERCENTILE_CONT(0.5) trả về trung vị chính xác của tập điểm.', 'san_sang'),
(3, 'kho', '[CD03-K10] Để chống lỗi chia cho 0 khi tính tỷ lệ phần trăm đúng của câu hỏi `so_dung * 100.0 / tong_luot`, biểu thức phòng thủ ngắn gọn nhất trong PostgreSQL là gì?',
 'ABS(tong_luot)', 'ROUND(so_dung * 100.0 / NULLIF(tong_luot, 0), 2)', 'ROUND(so_dung * 100.0 / COALESCE(tong_luot, 0), 2)', 'so_dung * 100 / tong_luot', 'B', 0.50, 'NULLIF(tong_luot, 0) biến 0 thành NULL để phép chia trả về NULL an toàn thay vì lỗi division by zero.', 'san_sang'),

-- ---------- CHỦ ĐỀ 4: Lập trình PL/pgSQL, Hàm và Thủ tục (30 câu san_sang) ----------
-- CD04 - de (10 câu)
(4, 'de', '[CD04-D01] Trong PostgreSQL, sự khác biệt cơ bản khi gọi PROCEDURE so với FUNCTION là gì?',
 'PROCEDURE bắt buộc phải có RETURN TABLE', 'FUNCTION chỉ dùng được trong psql', 'PROCEDURE được gọi bằng lệnh CALL và không trả về giá trị trực tiếp qua SELECT như FUNCTION (trừ tham số OUT/INOUT)', 'FUNCTION không thể nhận tham số đầu vào', 'C', 0.50, 'Từ PostgreSQL 11+, PROCEDURE tách biệt với FUNCTION và được triệu gọi bằng CALL.', 'san_sang'),
(4, 'de', '[CD04-D02] Khối lệnh cơ bản của một hàm PL/pgSQL gồm những phần chính nào?',
 'SELECT ... FROM ... WHERE', 'CREATE ... DROP ... ALTER', 'INPUT ... OUTPUT ... STOP', 'DECLARE (tùy chọn), BEGIN ... END, và EXCEPTION (tùy chọn)', 'D', 0.50, 'Cấu trúc khối chuẩn PL/pgSQL gồm phần khai báo biến, thân thực thi và xử lý ngoại lệ.', 'san_sang'),
(4, 'de', '[CD04-D03] Lệnh nào trong PL/pgSQL dùng để phát sinh ngoại lệ (báo lỗi nghiệp vụ) kèm thông báo tùy chỉnh?',
 'RAISE EXCEPTION', 'THROW ERROR', 'PRINT FAIL', 'EXIT LOOP', 'A', 0.50, 'RAISE EXCEPTION ném lỗi mức EXCEPTION và rollback câu lệnh hiện tại nếu không được bắt.', 'san_sang'),
(4, 'de', '[CD04-D04] Trong PL/pgSQL, toán tử gán giá trị cho một biến là gì?',
 '<<', ':= (hoặc =)', '==', '->', 'B', 0.50, 'Khuyến nghị dùng := để gán biến trong PL/pgSQL nhằm phân biệt rõ với phép so sánh = trong SQL.', 'san_sang'),
(4, 'de', '[CD04-D05] Khai báo biến dạng `v_diem cau_hoi.diem_mac_dinh%TYPE;` trong PL/pgSQL có lợi ích gì?',
 'Tạo thêm một cột mới trong bảng cau_hoi', 'Xóa dữ liệu cột diem_mac_dinh', 'Tự động lấy đúng kiểu dữ liệu hiện tại của cột diem_mac_dinh trong bảng cau_hoi', 'Ép kiểu thành chuỗi TEXT', 'C', 0.50, '%TYPE giúp mã PL/pgSQL tự thích nghi khi kiểu dữ liệu cột bảng thay đổi.', 'san_sang'),
(4, 'de', '[CD04-D06] Để trả về nhiều dòng dữ liệu dạng bảng từ một FUNCTION trong PostgreSQL, ta dùng mệnh đề khai báo nào?',
 'RETURNS VOID', 'RETURNS TRIGGER', 'RETURNS BOOLEAN', 'RETURNS TABLE (...)', 'D', 0.50, 'RETURNS TABLE(...) hoặc RETURNS SETOF cho phép dùng hàm như một nguồn bảng trong FROM.', 'san_sang'),
(4, 'de', '[CD04-D07] Một hàm phân loại xếp loại điểm (`>=8.5` Giỏi, `>=7.0` Khá...) chỉ phụ thuộc vào tham số điểm đầu vào, không đọc bảng nào thì nên gắn đặc tả độ biến động nào?',
 'IMMUTABLE', 'VOLATILE', 'STABLE', 'RESTRICTED', 'A', 0.50, 'Hàm thuần toán học/logic chỉ phụ thuộc đầu vào phải đánh dấu IMMUTABLE để tối ưu hiệu năng.', 'san_sang'),
(4, 'de', '[CD04-D08] Trong PL/pgSQL, câu lệnh `SELECT tong_diem INTO v_diem FROM bai_lam WHERE bai_lam_id = p_id;` dùng để làm gì?',
 'In ra màn hình v_diem', 'Gán giá trị cột truy vấn được vào biến v_diem', 'Tạo một bảng mới tên v_diem', 'Xóa dòng có bai_lam_id = p_id', 'B', 0.50, 'SELECT ... INTO lưu kết quả một dòng vào biến cục bộ PL/pgSQL.', 'san_sang'),
(4, 'de', '[CD04-D09] Từ khóa `RETURNS VOID` trên một hàm (hoặc dùng PROCEDURE) có ý nghĩa gì?',
 'Hàm trả về số nguyên 0', 'Hàm không được phép chứa lệnh INSERT', 'Hàm thực hiện tác vụ và không trả về giá trị dữ liệu cụ thể', 'Hàm trả về bảng rỗng', 'C', 0.50, 'RETURNS VOID thường dùng cho hàm thao tác không cần giá trị trả về.', 'san_sang'),
(4, 'de', '[CD04-D10] Để gỡ bỏ một hàm đã tồn tại mà không gây lỗi nếu chưa có hàm đó, cú pháp chuẩn là gì?',
 'DELETE FUNCTION ten_ham;', 'REMOVE FUNCTION ten_ham;', 'TRUNCATE FUNCTION ten_ham;', 'DROP FUNCTION IF EXISTS ten_ham(kieu_tham_so);', 'D', 0.50, 'PostgreSQL hỗ trợ nạp chồng hàm nên DROP FUNCTION cần kèm chữ ký kiểu tham số.', 'san_sang'),

-- CD04 - trung_binh (10 câu)
(4, 'trung_binh', '[CD04-TB01] Sự khác biệt giữa đặc tả STABLE và VOLATILE của một FUNCTION trong PostgreSQL là gì?',
 'STABLE không sửa CSDL và trả về cùng kết quả trong một câu lệnh đơn; VOLATILE có thể sửa CSDL hoặc thay đổi kết quả giữa các lần gọi (như random(), INSERT)', 'STABLE cho phép INSERT/UPDATE thoải mái', 'VOLATILE cấm đọc bất kỳ bảng nào', 'IMMUTABLE là tên khác của VOLATILE', 'A', 0.50, 'Hàm sinh đề ngẫu nhiên dùng random() và INSERT bắt buộc phải là VOLATILE.', 'san_sang'),
(4, 'trung_binh', '[CD04-TB02] Nếu đánh dấu sai một hàm có lệnh INSERT hoặc random() là IMMUTABLE, điều gì nguy hiểm sẽ xảy ra?',
 'CSDL tự động xóa bảng nguồn', 'PostgreSQL có thể tính trước (constant-fold) hoặc cache kết quả sai, hoặc báo lỗi không cho phép sửa dữ liệu trong ngữ cảnh chỉ đọc', 'Hàm chạy nhanh gấp 100 lần mà không có rủi ro', 'Hàm tự động chuyển thành PROCEDURE', 'B', 0.50, 'Khai báo sai volatility làm bộ lập kế hoạch truy vấn tối ưu sai ngữ nghĩa.', 'san_sang'),
(4, 'trung_binh', '[CD04-TB03] Trong PL/pgSQL, biến trạng thái đặc biệt `FOUND` có giá trị TRUE khi nào?',
 'Khi bảng bị khóa hoàn toàn', 'Khi có lỗi chia cho 0', 'Ngay sau một lệnh SELECT INTO, UPDATE, DELETE, FETCH trả về hoặc tác động ít nhất 1 dòng', 'Khi hàm biên dịch thành công', 'C', 0.50, 'Kiểm tra `IF NOT FOUND THEN ...` rất phổ biến sau SELECT INTO hoặc UPDATE.', 'san_sang'),
(4, 'trung_binh', '[CD04-TB04] Khi viết `SELECT ... INTO STRICT v_row FROM ...`, điều gì xảy ra nếu truy vấn trả về 0 dòng hoặc nhiều hơn 1 dòng?',
 'Biến v_row tự động nhận dòng đầu tiên', 'Không có lỗi gì, hàm bỏ qua lệnh này', 'Hàm tự động trả về NULL', 'PL/pgSQL ném ngoại lệ NO_DATA_FOUND hoặc TOO_MANY_ROWS ngay lập tức', 'D', 0.50, 'INTO STRICT giúp phát hiện sớm lỗi dữ liệu thiếu hoặc trùng bất thường.', 'san_sang'),
(4, 'trung_binh', '[CD04-TB05] Lệnh `RETURN NEXT` bên trong một hàm `RETURNS TABLE` dùng để làm gì?',
 'Đẩy thêm một dòng vào tập kết quả tích lũy của hàm rồi tiếp tục vòng lặp', 'Thoát ngay lập tức khỏi hàm', 'Quay lại đầu khối BEGIN', 'Xóa dòng vừa chèn khỏi bảng', 'A', 0.50, 'RETURN NEXT (hoặc RETURN QUERY) xây dựng tập kết quả dạng bảng từng bước.', 'san_sang'),
(4, 'trung_binh', '[CD04-TB06] Lợi thế quan trọng của PROCEDURE so với FUNCTION khi xử lý lô dữ liệu lớn là gì?',
 'PROCEDURE tự động vô hiệu hóa toàn bộ Trigger', 'PROCEDURE (khi không nằm trong giao tác cha bắt buộc) có thể gọi COMMIT và ROLLBACK bên trong thân thủ tục', 'PROCEDURE không cần kiểm tra khóa ngoại', 'PROCEDURE luôn chạy không cần quyền EXECUTE', 'B', 0.50, 'Transaction control (COMMIT/ROLLBACK) trong PL/pgSQL chỉ được hỗ trợ ở PROCEDURE.', 'san_sang'),
(4, 'trung_binh', '[CD04-TB07] Trong khối xử lý ngoại lệ `EXCEPTION WHEN unique_violation THEN ...`, hành vi ngầm định của PostgreSQL trước khi chạy nhánh xử lý là gì?',
 'Rollback toàn bộ các phiên kết nối khác', 'Tắt toàn bộ ràng buộc UNIQUE của bảng', 'Tự động rollback các thay đổi đã thực hiện bên trong khối BEGIN ... EXCEPTION đó (như một savepoint ngầm)', 'Giữ nguyên mọi dòng đã chèn trước lỗi', 'C', 0.50, 'Mỗi khối có EXCEPTION tạo một subtransaction ẩn để bảo toàn tính nhất quán khi bắt lỗi.', 'san_sang'),
(4, 'trung_binh', '[CD04-TB08] Khi sinh đề thi ngẫu nhiên theo ma trận trong PL/pgSQL, tại sao cần kiểm tra `COUNT(*) >= r.so_cau_hoi` cho từng ô (chủ đề, mức độ) trước khi hoặc trong khi chèn câu hỏi?',
 'Để tự động xóa ma trận đề', 'Để giảm số điểm tối đa về 0', 'Vì PostgreSQL không cho phép vòng lặp FOR', 'Để phát hiện sớm tình trạng ngân hàng thiếu câu hỏi ''san_sang'' và ném thông báo lỗi rõ ràng thay vì tạo đề thi thiếu câu', 'D', 0.50, 'Xác thực đủ câu hỏi cho mọi ô ma trận giúp đề thi sinh ra luôn hợp lệ và đủ cấu trúc.', 'san_sang'),
(4, 'trung_binh', '[CD04-TB09] Trong hàm PL/pgSQL, sự khác biệt giữa `RAISE NOTICE` và `RAISE EXCEPTION` là gì?',
 'RAISE NOTICE chỉ ghi thông báo cho client và tiếp tục chạy; RAISE EXCEPTION ngắt thực thi và gây rollback', 'Cả hai đều hủy giao tác', 'RAISE NOTICE chỉ dùng trong VIEW', 'RAISE EXCEPTION chỉ in cảnh báo nhẹ', 'A', 0.50, 'RAISE NOTICE hữu ích để debug hoặc ghi nhận thông tin tiến trình.', 'san_sang'),
(4, 'trung_binh', '[CD04-TB10] Để lấy ID vừa được sinh ra từ cột IDENTITY khi chèn một dòng mới vào bảng `de_thi` trong PL/pgSQL, cách chính xác và an toàn đồng thời nhất là gì?',
 'Đợi 1 giây rồi đọc dòng cuối', 'INSERT INTO de_thi (...) VALUES (...) RETURNING de_thi_id INTO v_de_thi_id;', 'SELECT MAX(de_thi_id) INTO v_de_thi_id FROM de_thi;', 'SELECT COUNT(*) FROM de_thi;', 'B', 0.50, 'Mệnh đề RETURNING an toàn tuyệt đối trước các giao tác đồng thời (concurrency-safe).', 'san_sang'),

-- CD04 - kho (10 câu)
(4, 'kho', '[CD04-K01] Trong hàm `RETURNS TABLE (de_thi_id INT, ...)` nếu tên cột đầu ra trùng với tên cột của bảng trong câu SQL bên trong hàm, rủi ro gì xảy ra nếu không đặt bí danh bảng (alias)?',
 'Hàm chạy nhanh hơn nhưng trả về 0', 'Không có rủi ro gì', 'Lỗi `column reference "..." is ambiguous` vì PL/pgSQL coi tên cột đầu ra như một biến cục bộ', 'PostgreSQL tự ưu tiên cột bảng hơn', 'C', 0.50, 'Luôn đặt alias bảng (ví dụ `dt.de_thi_id`) hoặc đặt tiền tố `p_` / `out_` cho biến/tham số.', 'san_sang'),
(4, 'kho', '[CD04-K02] Khi viết hàm chấm điểm bài thi `fn_cham_diem_bai_lam(p_bai_lam_id INT)`, nếu sinh viên bỏ trống một số câu trong đề (không có dòng hoặc `dap_an_chon IS NULL`), logic chấm điểm đúng phải đảm bảo điều gì?',
 'Cho điểm tuyệt đối các câu bỏ trống', 'Hủy toàn bộ đề thi gốc', 'Không cập nhật `tong_diem` của `bai_lam`', 'Câu chưa trả lời vẫn tính là sai (0 điểm, `dung_sai = FALSE`) và tổng điểm chỉ tính trên các câu đúng theo `de_thi_cau_hoi.diem_cau`', 'D', 0.50, 'Chấm điểm theo `de_thi_cau_hoi` LEFT JOIN `chi_tiet_bai_lam` đảm bảo không sót câu và không cộng nhầm điểm.', 'san_sang'),
(4, 'kho', '[CD04-K03] Trong một FUNCTION khai báo `SECURITY DEFINER`, cần lưu ý thiết lập bảo mật quan trọng nào trong PostgreSQL?',
 'Gắn `SET search_path = pg_catalog, public` để tránh tấn công chiếm quyền qua search_path (object shadowing)', 'Tắt toàn bộ khóa ngoại của bảng', 'Luôn dùng `VOLATILE` cho mọi hàm', 'Không bao giờ kiểm tra quyền tham số', 'A', 0.50, 'SECURITY DEFINER chạy dưới quyền người tạo hàm nên cố định search_path là thực hành bắt buộc.', 'san_sang'),
(4, 'kho', '[CD04-K04] Khi sử dụng `GET DIAGNOSTICS v_rows = ROW_COUNT;` ngay sau lệnh `UPDATE chi_tiet_bai_lam ...`, biến `v_rows` chứa giá trị gì?',
 'Mã lỗi SQLSTATE', 'Số dòng thực tế đã bị tác động bởi câu lệnh SQL vừa chạy trước đó', 'Tổng số dòng toàn bộ CSDL', 'Số cột của bảng', 'B', 0.50, 'GET DIAGNOSTICS ROW_COUNT giúp kiểm tra chính xác số bản ghi đã cập nhật/xóa.', 'san_sang'),
(4, 'kho', '[CD04-K05] Trong PL/pgSQL, khi một hàm `STABLE` được gọi trong `WHERE` của một truy vấn lớn, vì sao PostgreSQL có thể sử dụng Index Scan thay vì đánh giá lại hàm cho từng dòng như hàm `VOLATILE`?',
 'Vì VOLATILE luôn trả về NULL', 'Vì STABLE chạy bên ngoài máy chủ PostgreSQL', 'Vì STABLE đảm bảo kết quả hàm không đổi trong suốt một câu lệnh nên bộ lập kế hoạch có thể tính giá trị hàm để so sánh với chỉ mục', 'Vì STABLE tự động xóa chỉ mục cũ', 'C', 0.50, 'Đây là lý do phân loại đúng IMMUTABLE/STABLE/VOLATILE quyết định lớn đến kế hoạch thực thi.', 'san_sang'),
(4, 'kho', '[CD04-K06] Khi viết hàm sinh đề ngẫu nhiên `fn_sinh_de_thi_theo_ma_tran`, nếu hai phiên giao tác cùng sinh đề đồng thời với mã đề tự động dựa trên `COUNT(*) + 1`, lỗi gì dễ xảy ra và cách phòng tránh chuẩn là gì?',
 'Không bao giờ có lỗi đồng thời', 'PostgreSQL tự đổi tên bảng', 'Dùng `SLEEP(5)` để tránh trùng', 'Race condition gây trùng `ma_de` (`unique_violation`); nên dùng SEQUENCE riêng hoặc mã kết hợp timestamp/sequence/UUID', 'D', 0.50, 'Sequence trong PostgreSQL cấp phát số duy nhất an toàn cho đồng thời (lock-free atomic nextval).', 'san_sang'),
(4, 'kho', '[CD04-K07] Sự khác nhau giữa lệnh `PERFORM fn_abc();` và `SELECT fn_abc();` bên trong thân PL/pgSQL là gì?',
 'PERFORM thực thi câu lệnh/hàm và bỏ qua kết quả trả về; SELECT đơn thuần không có INTO sẽ báo lỗi trong PL/pgSQL', 'PERFORM chỉ dùng cho PROCEDURE', 'SELECT không cần INTO trong PL/pgSQL', 'PERFORM tự động COMMIT giao tác', 'A', 0.50, 'Trong PL/pgSQL, gọi hàm trả giá trị mà không gán biến phải dùng PERFORM.', 'san_sang'),
(4, 'kho', '[CD04-K08] Trong hàm trả về JSON/bảng hoặc tổng hợp kết quả, khi nào nên dùng `RETURN QUERY` thay cho vòng lặp `FOR ... LOOP ... RETURN NEXT`?',
 'RETURN QUERY chỉ dùng trong Trigger', 'Khi kết quả có thể lấy trực tiếp bằng một câu SQL tập hợp, giúp mã ngắn gọn và tận dụng tối đa bộ tối ưu SQL', 'Khi cần chạy chậm hơn', 'Khi câu lệnh không có bảng nguồn', 'B', 0.50, 'Xử lý theo tập hợp (set-based) với RETURN QUERY luôn nhanh hơn xử lý từng dòng (RBAR).', 'san_sang'),
(4, 'kho', '[CD04-K09] Trong khối EXCEPTION của PL/pgSQL, muốn lấy thông điệp lỗi gốc và mã SQLSTATE để ghi log hoặc chẩn đoán, ta dùng cơ chế nào?',
 'RAISE INFO ERROR;', 'READ LAST EXCEPTION;', 'GET STACKED DIAGNOSTICS v_state = RETURNED_SQLSTATE, v_msg = MESSAGE_TEXT;', 'SELECT * FROM pg_error_log;', 'C', 0.50, 'GET STACKED DIAGNOSTICS đọc chi tiết ngoại lệ đang được xử lý trong khối EXCEPTION.', 'san_sang'),
(4, 'kho', '[CD04-K10] Vì sao hàm đọc dữ liệu như `fn_tinh_diem_chuan_hoa(p_diem, p_diem_toi_da)` nên tách riêng thành hàm `IMMUTABLE`, còn `fn_cham_diem_bai_lam(p_bai_lam_id)` phải là `VOLATILE`?',
 'Cả hai đều phải là IMMUTABLE', 'Cả hai đều phải là STABLE', 'Chỉ có PROCEDURE mới có đặc tả IMMUTABLE', 'Hàm quy đổi thang điểm chỉ tính toán thuần trên tham số (IMMUTABLE), còn hàm chấm điểm đọc và UPDATE bảng bài làm (VOLATILE)', 'D', 0.50, 'Tách bạch logic thuần (pure) và logic có tác dụng phụ (side-effect) là thiết kế chuẩn.', 'san_sang'),

-- ---------- CHỦ ĐỀ 5: Trigger, Ràng buộc và Toàn vẹn dữ liệu (30 câu san_sang) ----------
-- CD05 - de (10 câu)
(5, 'de', '[CD05-D01] Trong PostgreSQL, trước khi tạo một Trigger trên bảng bằng `CREATE TRIGGER`, ta bắt buộc phải tạo đối tượng nào trước?',
 'Một Trigger Function trả về kiểu TRIGGER', 'Một Materialized View', 'Một bảng tạm', 'Một thủ tục PROCEDURE', 'A', 0.50, 'PostgreSQL tách biệt hàm trigger (RETURNS TRIGGER) và câu lệnh gắn trigger vào bảng.', 'san_sang'),
(5, 'de', '[CD05-D02] Biến bản ghi `NEW` trong một Trigger cấp dòng (`FOR EACH ROW`) có sẵn ở những sự kiện nào?',
 'Chỉ SELECT', 'INSERT và UPDATE', 'Chỉ DELETE', 'Chỉ TRUNCATE', 'B', 0.50, 'NEW đại diện cho dữ liệu dòng mới khi INSERT hoặc UPDATE; giá trị là NULL khi DELETE.', 'san_sang'),
(5, 'de', '[CD05-D03] Biến bản ghi `OLD` trong Trigger `FOR EACH ROW` chứa dữ liệu dòng trước khi thay đổi ở những sự kiện nào?',
 'Chỉ CREATE TABLE', 'Chỉ SELECT', 'UPDATE và DELETE', 'Chỉ INSERT', 'C', 0.50, 'OLD lưu bản ghi cũ trước khi bị UPDATE hoặc DELETE.', 'san_sang'),
(5, 'de', '[CD05-D04] Nếu muốn tự động chuẩn hóa giá trị hoặc gán `ngay_cap_nhat = NOW()` vào bản ghi sắp lưu, nên dùng loại Trigger thời điểm nào?',
 'AFTER DELETE ... FOR EACH STATEMENT', 'INSTEAD OF TRUNCATE', 'AFTER SELECT', 'BEFORE INSERT OR UPDATE ... FOR EACH ROW', 'D', 0.50, 'BEFORE ROW trigger cho phép chỉnh sửa các trường của NEW trước khi ghi xuống bảng.', 'san_sang'),
(5, 'de', '[CD05-D05] Khi một Trigger `BEFORE INSERT` trả về `NULL` (RETURN NULL;), điều gì xảy ra với dòng dữ liệu đang chèn?',
 'Thao tác INSERT dòng đó bị bỏ qua âm thầm (không chèn dòng và không chạy AFTER trigger cho dòng đó)', 'Toàn bộ CSDL bị xóa', 'Hệ thống chèn toàn giá trị NULL vào mọi cột', 'Tự động chuyển thành UPDATE', 'A', 0.50, 'RETURN NULL trong BEFORE ROW trigger hủy bỏ thao tác trên riêng dòng hiện tại.', 'san_sang'),
(5, 'de', '[CD05-D06] Biến ngữ cảnh `TG_OP` bên trong Trigger Function cho biết thông tin gì?',
 'Địa chỉ IP máy khách', 'Tên thao tác kích hoạt trigger: ''INSERT'', ''UPDATE'', ''DELETE'' hoặc ''TRUNCATE''', 'Tên người dùng đăng nhập', 'Tổng số cột của bảng', 'B', 0.50, 'TG_OP giúp viết một hàm trigger dùng chung xử lý nhiều sự kiện khác nhau.', 'san_sang'),
(5, 'de', '[CD05-D07] Trigger loại `INSTEAD OF` trong PostgreSQL được phép gắn trên đối tượng nào?',
 'Sequence', 'Kiểu ENUM', 'VIEW (khung nhìn)', 'Chỉ mục B-tree', 'C', 0.50, 'INSTEAD OF trigger hỗ trợ thực hiện INSERT/UPDATE/DELETE trên View phức tạp.', 'san_sang'),
(5, 'de', '[CD05-D08] Khác biệt giữa `FOR EACH ROW` và `FOR EACH STATEMENT` là gì?',
 'FOR EACH STATEMENT chạy nhanh hơn và có sẵn NEW/OLD từng dòng', 'FOR EACH ROW chỉ chạy khi bảng rỗng', 'Hai tùy chọn giống hệt nhau', 'FOR EACH ROW chạy 1 lần cho mỗi dòng bị tác động; FOR EACH STATEMENT chạy đúng 1 lần cho cả câu lệnh', 'D', 0.50, 'Statement-level trigger không truy cập trực tiếp NEW/OLD từng dòng (trừ transition tables).', 'san_sang'),
(5, 'de', '[CD05-D09] Nếu một Trigger dùng `RAISE EXCEPTION` khi phát hiện vi phạm quy tắc nghiệp vụ, tác dụng lên giao tác là gì?',
 'Ngăn chặn thao tác vi phạm và rollback câu lệnh hiện tại', 'Chỉ ghi log cảnh báo và vẫn lưu dữ liệu sai', 'Vô hiệu hóa tất cả các trigger khác', 'Tự động sửa dữ liệu rồi lưu', 'A', 0.50, 'Ngoại lệ trong trigger đảm bảo dữ liệu không hợp lệ không bao giờ lọt vào bảng.', 'san_sang'),
(5, 'de', '[CD05-D10] Trong PostgreSQL, trigger loại `AFTER` có thể sửa đổi trực tiếp giá trị của `NEW` để thay đổi dữ liệu vừa ghi vào chính bảng đó không?',
 'Có nếu dùng từ khóa RETURNING', 'Không, mọi thay đổi trên NEW trong AFTER trigger đều bị bỏ qua vì dòng đã được ghi xong', 'Có, thay đổi trực tiếp không cần lệnh UPDATE', 'Chỉ sửa được nếu bảng không có khóa chính', 'B', 0.50, 'Muốn sửa cột của NEW trước khi ghi phải dùng BEFORE trigger.', 'san_sang'),

-- CD05 - trung_binh (10 câu)
(5, 'trung_binh', '[CD05-TB01] Vì sao cần Trigger kiểm tra `chi_tiet_bai_lam.cau_hoi_id` phải thuộc `de_thi_cau_hoi` của đúng đề thi trong `bai_lam`?',
 'Vì PostgreSQL không hỗ trợ khóa ngoại trên INT', 'Để cho phép sinh viên trả lời câu hỏi của đề khác', 'Vì khóa ngoại thông thường trên `(bai_lam_id, cau_hoi_id)` không kiểm tra chéo được câu hỏi đó có nằm trong đề thi sinh viên đang làm hay không', 'Vì bảng chi_tiet_bai_lam không có khóa chính', 'C', 0.50, 'Đây là ràng buộc toàn vẹn liên bảng (cross-table integrity) mà FK đơn thuần chưa phủ hết.', 'san_sang'),
(5, 'trung_binh', '[CD05-TB02] Nếu sinh viên cố tình UPDATE hoặc INSERT đáp án vào `chi_tiet_bai_lam` khi `bai_lam.trang_thai` đã là ''da_nop'' hoặc ''da_cham'', Trigger nên xử lý thế nào?',
 'Tự động đổi trạng thái bài làm về dang_lam', 'Xóa sạch toàn bộ đáp án cũ', 'Cho phép sửa tự do không giới hạn', 'Kiểm tra trạng thái bài làm cha và `RAISE EXCEPTION` từ chối mọi chỉnh sửa bài đã nộp/đã chấm', 'D', 0.50, 'Khóa bài làm sau khi nộp là quy tắc cốt lõi chống gian lận.', 'san_sang'),
(5, 'trung_binh', '[CD05-TB03] Khi cài đặt Trigger trên bảng `chi_tiet_bai_lam` tự động cập nhật `bai_lam.tong_diem`, nếu sau đó một hàm/thủ tục chấm điểm cũng cập nhật `chi_tiet_bai_lam` hàng loạt, cần chú ý điều gì?',
 'Tránh vòng lặp đệ quy vô tận giữa Trigger hai bảng và đảm bảo kết quả tổng hợp nhất quán khi INSERT/UPDATE/DELETE', 'Trigger tự động tắt sau 5 lần chạy', 'Không thể cập nhật bảng khác từ Trigger', 'Phải xóa hết khóa ngoại trước khi chạy Trigger', 'A', 0.50, 'Luôn kiểm tra điều kiện thay đổi hoặc giới hạn phạm vi cột kích hoạt (UPDATE OF ...).', 'san_sang'),
(5, 'trung_binh', '[CD05-TB04] Cú pháp `CREATE TRIGGER trg_abc BEFORE UPDATE OF dap_an_dung, muc_do ON cau_hoi ...` có ưu điểm gì?',
 'Biến Trigger thành kiểu STATEMENT', 'Chỉ kích hoạt Trigger khi cột `dap_an_dung` hoặc `muc_do` được liệt kê trong lệnh UPDATE, giảm chi phí thừa', 'Cấm cập nhật mọi cột còn lại', 'Tự động tạo bản sao bảng cau_hoi', 'B', 0.50, 'UPDATE OF <columns> giúp tránh kích hoạt trigger không cần thiết khi sửa các cột khác.', 'san_sang'),
(5, 'trung_binh', '[CD05-TB05] Trong bảng `de_thi_cau_hoi`, quy tắc "không cho phép sửa hoặc xóa câu hỏi của một đề thi đã có sinh viên làm bài (`bai_lam`)" nên cài đặt ở đâu?',
 'Đặt `ON DELETE CASCADE` ở `bai_lam`', 'Không thể kiểm tra được trong PostgreSQL', 'Trigger BEFORE UPDATE OR DELETE trên `de_thi_cau_hoi` kiểm tra sự tồn tại của `bai_lam` gắn với `OLD.de_thi_id`', 'Ràng buộc CHECK trên bảng `de_thi_cau_hoi`', 'C', 0.50, 'CHECK không truy vấn được bảng khác nên Trigger là cơ chế đúng cho quy tắc liên bảng này.', 'san_sang'),
(5, 'trung_binh', '[CD05-TB06] Khi có nhiều Trigger cùng loại `BEFORE INSERT` gắn trên một bảng trong PostgreSQL, thứ tự thực thi giữa chúng được quyết định như thế nào?',
 'Theo thứ tự ngẫu nhiên', 'Trigger nào viết nhiều dòng hơn chạy trước', 'Chạy song song cùng lúc', 'Theo thứ tự bảng chữ cái (alphabetical order) của tên Trigger', 'D', 0.50, 'PostgreSQL sắp xếp và chạy các trigger cùng cấp theo tên từ A-Z.', 'san_sang'),
(5, 'trung_binh', '[CD05-TB07] Mệnh đề `WHEN (OLD.trang_thai IS DISTINCT FROM NEW.trang_thai)` trong `CREATE TRIGGER` dùng để làm gì?',
 'Chỉ gọi hàm Trigger khi giá trị cột `trang_thai` thực sự thay đổi (kể cả thay đổi từ/sang NULL)', 'Chặn mọi lệnh UPDATE lên bảng', 'Đổi kiểu dữ liệu của cột trang_thai', 'Ghi đè giá trị NEW bằng OLD', 'A', 0.50, 'Mệnh đề WHEN lọc điều kiện trước khi gọi Trigger Function, rất tối ưu và an toàn với NULL.', 'san_sang'),
(5, 'trung_binh', '[CD05-TB08] Khi xóa một dòng trong `BEFORE DELETE` Trigger, biến nào được trả về để cho phép thao tác xóa tiếp tục bình thường?',
 'RETURN FALSE;', 'RETURN OLD;', 'RETURN NEW;', 'RETURN NULL;', 'B', 0.50, 'Với DELETE trigger, NEW là NULL nên phải RETURN OLD để cho phép tiếp tục xóa.', 'san_sang'),
(5, 'trung_binh', '[CD05-TB09] Để kiểm tra xem câu hỏi được thêm vào `de_thi_cau_hoi` có đang ở trạng thái ''san_sang'' hay không và thuộc chủ đề/mức độ có trong ma trận của đề hay không, thời điểm trigger phù hợp là gì?',
 'BEFORE DELETE ON chu_de', 'AFTER INSERT ON sinh_vien', 'BEFORE INSERT OR UPDATE ON de_thi_cau_hoi FOR EACH ROW', 'AFTER TRUNCATE ON de_thi', 'C', 0.50, 'Kiểm tra ngay BEFORE INSERT/UPDATE giúp chặn dữ liệu sai trước khi ghi vào bảng.', 'san_sang'),
(5, 'trung_binh', '[CD05-TB10] Trong PostgreSQL, bảng chuyển tiếp (Transition Tables: `REFERENCING NEW TABLE AS ...`) dùng được với loại Trigger nào?',
 'Chỉ BEFORE Trigger không có điều kiện', 'Chỉ trên Materialized View', 'Chỉ trên câu lệnh SELECT', 'AFTER Trigger cấp câu lệnh (`FOR EACH STATEMENT`) hoặc cấp dòng không có WHEN phức tạp tùy cấu hình', 'D', 0.50, 'Transition tables cho phép AFTER STATEMENT trigger đọc toàn bộ tập dòng vừa thay đổi một lần.', 'san_sang'),

-- CD05 - kho (10 câu)
(5, 'kho', '[CD05-K01] Tại sao một Trigger kiểm tra tổng số câu của `chi_tiet_ma_tran` phải bằng `ma_tran_de.tong_so_cau` bằng `AFTER INSERT` đơn lẻ trên từng dòng lại dễ gây lỗi khi chèn lần lượt 15 ô chi tiết?',
 'Vì sau dòng đầu tiên tổng mới bằng 2 < 20 nên Trigger thường sẽ báo lỗi ngay trước khi kịp chèn các ô tiếp theo', 'Vì AFTER INSERT không nhìn thấy dòng vừa chèn', 'Vì SUM() bị cấm trong Trigger', 'Vì ma_tran_de không có cột tong_so_cau', 'A', 0.50, 'Quy tắc tổng hợp nhiều dòng cần `CREATE CONSTRAINT TRIGGER ... DEFERRABLE INITIALLY DEFERRED` để kiểm tra tại thời điểm COMMIT.', 'san_sang'),
(5, 'kho', '[CD05-K02] `CONSTRAINT TRIGGER` với tùy chọn `DEFERRABLE INITIALLY DEFERRED` trong PostgreSQL giải quyết bài toán nào?',
 'Chạy trigger bên ngoài giao tác', 'Hoãn kiểm tra ràng buộc liên bảng/tổng hợp cho đến khi kết thúc giao tác (COMMIT), cho phép nhiều lệnh DML hoàn thiện bộ dữ liệu trước khi kiểm tra', 'Tắt vĩnh viễn toàn bộ trigger trên bảng', 'Cho phép lưu dữ liệu sai qua nhiều giao tác', 'B', 0.50, 'Constraint trigger là tính năng mạnh của PostgreSQL cho các ràng buộc đa dòng như khớp tổng ma trận.', 'san_sang'),
(5, 'kho', '[CD05-K03] Nếu một Trigger trên bảng `chi_tiet_bai_lam` thực hiện `SELECT ... FROM bai_lam WHERE bai_lam_id = NEW.bai_lam_id FOR UPDATE`, mục đích là gì?',
 'Cho phép đọc bẩn (dirty read)', 'Tắt chỉ mục của bảng bai_lam', 'Khóa dòng `bai_lam` cha để tuần tự hóa các cập nhật đồng thời, tránh mất dữ liệu (lost update) khi tính tổng điểm hoặc kiểm tra trạng thái', 'Xóa dòng bai_lam cha ngay lập tức', 'C', 0.50, 'Khóa dòng cha bằng FOR UPDATE tránh race condition giữa thao tác nộp bài và lưu câu trả lời.', 'san_sang'),
(5, 'kho', '[CD05-K04] Khi viết Trigger ghi nhật ký kiểm toán (Audit Log) cho mọi thay đổi trên `cau_hoi(dap_an_dung)`, vì sao nên dùng `AFTER INSERT OR UPDATE OR DELETE` thay vì `BEFORE`?',
 'Vì BEFORE trigger không đọc được NEW', 'Vì AFTER trigger chạy ngoài giao tác', 'Vì BEFORE không có biến TG_OP', 'Vì AFTER chỉ ghi log khi thao tác và tất cả ràng buộc/BEFORE trigger khác đã chắc chắn thành công (tránh ghi log giả cho dòng bị hủy bởi trigger BEFORE khác)', 'D', 0.50, 'Audit log chuẩn luôn dùng AFTER trigger để phản ánh đúng trạng thái dữ liệu đã qua kiểm duyệt.', 'san_sang'),
(5, 'kho', '[CD05-K05] Trong PostgreSQL, nếu bạn cập nhật một cột bằng `UPDATE` bên trong một `AFTER UPDATE` Trigger trên chính bảng đó mà không có điều kiện dừng, chuyện gì xảy ra?',
 'Trigger tự gọi lại chính nó đệ quy đến khi tràn ngăn xếp (stack depth limit exceeded) và rollback', 'PostgreSQL tự bỏ qua lần thứ 2', 'Cập nhật tự động chuyển sang bảng khác', 'Chỉ chạy tối đa 2 lần rồi thành công', 'A', 0.50, 'Cần điều kiện `WHEN` hoặc kiểm tra `pg_trigger_depth() = 1` để chống đệ quy trigger.', 'san_sang'),
(5, 'kho', '[CD05-K06] Khác biệt giữa `ENABLE TRIGGER ALL` và `ENABLE REPLICA TRIGGER` trên một bảng PostgreSQL là gì?',
 'Không có chế độ REPLICA trong PostgreSQL', 'REPLICA trigger chỉ chạy khi session ở chế độ replica (thường dùng trong logical replication); mặc định session bình thường chạy ORIGIN/ALWAYS trigger', 'REPLICA trigger xóa dữ liệu bản sao', 'ALL chỉ bật trigger DELETE', 'B', 0.50, 'session_replication_role quyết định các mức kích hoạt trigger khi đồng bộ dữ liệu.', 'san_sang'),
(5, 'kho', '[CD05-K07] Biến `TG_ARGV[]` bên trong Trigger Function dùng để làm gì?',
 'Chứa mật khẩu kết nối CSDL', 'Lưu số dòng bị xóa', 'Nhận các tham số chuỗi tĩnh được truyền vào lúc khai báo `CREATE TRIGGER ... EXECUTE FUNCTION fn_trg(''arg1'')`', 'Chứa danh sách tên toàn bộ các bảng trong CSDL', 'C', 0.50, 'TG_ARGV và TG_NARGS cho phép tái sử dụng một hàm trigger tổng quát cho nhiều bảng với tham số khác nhau.', 'san_sang'),
(5, 'kho', '[CD05-K08] Trong PostgreSQL, sự kiện `TRUNCATE` có kích hoạt Trigger `BEFORE DELETE ... FOR EACH ROW` không?',
 'Có, chạy cho từng dòng giống hệt DELETE', 'Có, nhưng chỉ chạy khi bảng dưới 10 dòng', 'TRUNCATE tự động xóa định nghĩa Trigger', 'Không; TRUNCATE không quét từng dòng nên chỉ kích hoạt Trigger khai báo sự kiện `TRUNCATE` ở mức `FOR EACH STATEMENT`', 'D', 0.50, 'TRUNCATE nhanh vì giải phóng trang dữ liệu thay vì xóa từng dòng, nên không chạy ROW DELETE trigger.', 'san_sang'),
(5, 'kho', '[CD05-K09] Event Trigger (`CREATE EVENT TRIGGER`) khác với Table Trigger thông thường ở điểm nào?',
 'Event Trigger bắt các sự kiện DDL (như CREATE TABLE, ALTER TABLE, DROP TABLE) ở mức toàn CSDL thay vì DML trên một bảng cụ thể', 'Event Trigger chỉ chạy khi INSERT dữ liệu', 'Event Trigger thay thế cho khóa chính', 'Event Trigger chỉ chạy khi tắt máy chủ', 'A', 0.50, 'DDL Event Trigger giúp kiểm soát thay đổi lược đồ ở cấp độ quản trị CSDL.', 'san_sang'),
(5, 'kho', '[CD05-K10] Khi `chi_tiet_bai_lam` bị xóa theo hiệu ứng `ON DELETE CASCADE` do xóa một dòng ở `bai_lam`, các Trigger `AFTER DELETE` trên `chi_tiet_bai_lam` có được kích hoạt không?',
 'Chỉ kích hoạt trên sự kiện UPDATE', 'Có, các Trigger trên bảng con vẫn kích hoạt cho các dòng bị xóa theo CASCADE', 'Không, CASCADE bỏ qua toàn bộ Trigger', 'Chỉ kích hoạt nếu bảng con không có khóa chính', 'B', 0.50, 'Nếu Trigger con lại cố cập nhật ngược lại bảng cha đang bị xóa, cần kiểm tra để tránh xung đột hoặc vô nghĩa.', 'san_sang'),

-- ---------- CHỦ ĐỀ 6: Giao tác, Đồng thời và Sao lưu phục hồi (30 câu san_sang) ----------
-- CD06 - de (10 câu)
(6, 'de', '[CD06-D01] Trong bốn tính chất ACID của giao tác, chữ "A" (Atomicity - Tính nguyên tử) có nghĩa là gì?',
 'Mọi bảng đều không có khóa ngoại', 'Dữ liệu chỉ được lưu trong RAM', 'Giao tác hoặc thực hiện thành công toàn bộ, hoặc hủy bỏ (rollback) toàn bộ nếu có lỗi', 'Giao tác luôn chạy trong 1 mili-giây', 'C', 0.50, 'Atomicity đảm bảo không tồn tại trạng thái dở dang một nửa.', 'san_sang'),
(6, 'de', '[CD06-D02] Lệnh nào dùng để xác nhận lưu vĩnh viễn mọi thay đổi của giao tác hiện tại trong PostgreSQL?',
 'SAVE;', 'APPLY;', 'KEEP;', 'COMMIT;', 'D', 0.50, 'COMMIT kết thúc giao tác và bền vững hóa mọi thay đổi.', 'san_sang'),
(6, 'de', '[CD06-D03] Lệnh nào hủy bỏ các thay đổi chưa xác nhận trong giao tác hiện tại về trạng thái trước `BEGIN`?',
 'ROLLBACK;', 'UNDO_ALL;', 'REVERT;', 'CANCEL;', 'A', 0.50, 'ROLLBACK hoàn tác toàn bộ thay đổi chưa commit.', 'san_sang'),
(6, 'de', '[CD06-D04] Công cụ dòng lệnh chuẩn của PostgreSQL dùng để sao lưu logic một cơ sở dữ liệu là gì?',
 'psql_export', 'pg_dump', 'pg_copy', 'pg_save', 'B', 0.50, 'pg_dump trích xuất cấu trúc và dữ liệu CSDL ở mức nhất quán (snapshot).', 'san_sang'),
(6, 'de', '[CD06-D05] Công cụ nào dùng để phục hồi tệp sao lưu định dạng tùy chỉnh (`-Fc`) hoặc tar (`-Ft`) được tạo bởi `pg_dump`?',
 'pg_load', 'pg_recover', 'pg_restore', 'pg_import', 'C', 0.50, 'pg_restore phục hồi linh hoạt các bản dump định dạng custom/directory/tar.', 'san_sang'),
(6, 'de', '[CD06-D06] Mức cô lập giao tác mặc định trong PostgreSQL là gì?',
 'READ UNCOMMITTED', 'REPEATABLE READ', 'SERIALIZABLE', 'READ COMMITTED', 'D', 0.50, 'PostgreSQL mặc định sử dụng READ COMMITTED.', 'san_sang'),
(6, 'de', '[CD06-D07] Tình huống "Deadlock" (bế tắc) xảy ra khi nào?',
 'Hai hay nhiều giao tác giữ khóa tài nguyên này và chờ vô hạn khóa tài nguyên mà giao tác kia đang giữ', 'Khi ổ cứng đầy 100%', 'Khi bảng chưa có dữ liệu', 'Khi câu lệnh SELECT không có WHERE', 'A', 0.50, 'PostgreSQL tự phát hiện deadlock và hủy một giao tác để các giao tác khác tiếp tục.', 'san_sang'),
(6, 'de', '[CD06-D08] Trong `pg_dump -Fc -f backup.dump ten_db`, cờ `-Fc` có ý nghĩa gì?',
 'Xóa cơ sở dữ liệu sau khi sao lưu', 'Xuất bản sao lưu ở định dạng nhị phân tùy chỉnh (Custom format) nén sẵn và dùng được với pg_restore', 'Chỉ xuất tên các cột', 'Chỉ sao lưu bảng có tên bắt đầu bằng c', 'B', 0.50, 'Custom format (-Fc) hỗ trợ phục hồi chọn lọc và song song (-j).', 'san_sang'),
(6, 'de', '[CD06-D09] Điểm lưu tạm `SAVEPOINT sp1;` bên trong một giao tác dùng để làm gì?',
 'Tắt toàn bộ khóa của bảng', 'Sao lưu CSDL ra ổ đĩa ngoài', 'Cho phép `ROLLBACK TO SAVEPOINT sp1` để hoàn tác một phần thay đổi mà không hủy toàn bộ giao tác', 'Kết thúc giao tác ngay lập tức', 'C', 0.50, 'Savepoint hỗ trợ phục hồi cục bộ từng bước trong giao tác dài.', 'san_sang'),
(6, 'de', '[CD06-D10] Tính chất "D" (Durability - Tính bền vững) của ACID đảm bảo điều gì?',
 'Không ai có thể đọc được dữ liệu', 'Giao tác chạy mãi mãi không kết thúc', 'Bảng không bao giờ bị đầy', 'Dữ liệu đã COMMIT sẽ không bị mất ngay cả khi hệ thống mất điện hoặc gặp sự cố ngay sau đó', 'D', 0.50, 'PostgreSQL đảm bảo Durability nhờ cơ chế Write-Ahead Logging (WAL).', 'san_sang'),

-- CD06 - trung_binh (10 câu)
(6, 'trung_binh', '[CD06-TB01] Trong PostgreSQL, cơ chế MVCC (Multi-Version Concurrency Control) mang lại lợi ích lớn nhất gì cho đồng thời?',
 'Người đọc không chặn người ghi và người ghi không chặn người đọc nhờ lưu nhiều phiên bản dòng (tuple)', 'Cho phép hai người sửa cùng một dòng đồng thời không cần khóa', 'Loại bỏ hoàn toàn nhu cầu dùng VACUUM', 'Tự động sửa mọi lỗi cú pháp SQL', 'A', 0.50, 'MVCC giúp mức đồng thời đọc/ghi cực cao bằng cách mỗi giao tác thấy snapshot phù hợp.', 'san_sang'),
(6, 'trung_binh', '[CD06-TB02] Hiện tượng "Non-repeatable Read" là gì?',
 'Bị mất toàn bộ bảng', 'Trong cùng một giao tác, đọc lại cùng một dòng hai lần nhưng nhận được hai giá trị khác nhau do giao tác khác vừa UPDATE và COMMIT ở giữa', 'Đọc phải dữ liệu chưa commit của giao tác khác', 'Không thể kết nối tới máy chủ', 'B', 0.50, 'READ COMMITTED có thể gặp Non-repeatable Read; từ REPEATABLE READ trở lên sẽ ngăn được.', 'san_sang'),
(6, 'trung_binh', '[CD06-TB03] Trong PostgreSQL, ở mức cô lập `READ UNCOMMITTED`, liệu có xảy ra hiện tượng Dirty Read (đọc dữ liệu chưa commit) không?',
 'Chỉ xảy ra khi dùng DELETE', 'Chỉ xảy ra trên bảng có khóa ngoại', 'Không, vì PostgreSQL ánh xạ READ UNCOMMITTED hoạt động giống READ COMMITTED nên không bao giờ cho phép Dirty Read', 'Có, luôn đọc được dữ liệu chưa commit', 'C', 0.50, 'Kiến trúc MVCC của PostgreSQL không cho phép đọc dữ liệu chưa commit ở bất kỳ mức cô lập nào.', 'san_sang'),
(6, 'trung_binh', '[CD06-TB04] Lệnh `VACUUM` trong PostgreSQL (và tiến trình Autovacuum) thực hiện nhiệm vụ chính gì?',
 'Xóa toàn bộ bảng trong CSDL', 'Sao lưu CSDL sang máy chủ khác', 'Đổi mật khẩu người dùng', 'Thu hồi không gian các phiên bản dòng chết (dead tuples) do UPDATE/DELETE tạo ra và ngăn tràn XID (transaction ID wraparound)', 'D', 0.50, 'Do MVCC giữ lại tuple cũ cho đến khi không còn giao tác nào cần, VACUUM rất quan trọng để dọn dẹp.', 'san_sang'),
(6, 'trung_binh', '[CD06-TB05] Khi sử dụng `pg_dump` để sao lưu một CSDL đang hoạt động có nhiều giao tác ghi liên tục, bản sao lưu thu được có nhất quán không?',
 'Có, pg_dump chạy trong một giao tác REPEATABLE READ nên chụp được một ảnh chụp (snapshot) nhất quán tại thời điểm bắt đầu dump', 'Không, các bảng sẽ bị lệch thời điểm với nhau', 'Phải tắt máy chủ PostgreSQL mới chạy được pg_dump', 'pg_dump tự động xóa các kết nối khác', 'A', 0.50, 'pg_dump không khóa đọc ghi thông thường (chỉ lấy AccessShareLock) mà vẫn đảm bảo nhất quán toàn bộ CSDL.', 'san_sang'),
(6, 'trung_binh', '[CD06-TB06] Công cụ nào đi kèm PostgreSQL dùng để sao lưu TOÀN BỘ cụm máy chủ (bao gồm tất cả các database, roles/users và tablespaces)?',
 'createdb', 'pg_dumpall', 'pg_restore', 'pg_ctl', 'B', 0.50, 'pg_dump chỉ sao lưu 1 database và không chứa global roles; pg_dumpall sao lưu toàn cụm.', 'san_sang'),
(6, 'trung_binh', '[CD06-TB07] Trong một giao tác mức `REPEATABLE READ`, nếu giao tác A và B cùng đọc một dòng `bai_lam` rồi giao tác B cập nhật và COMMIT trước, chuyện gì xảy ra khi giao tác A cố UPDATE cùng dòng đó?',
 'Cả hai đều thành công không báo lỗi', 'Hệ thống tự tắt mức cô lập', 'PostgreSQL báo lỗi `ERROR: could not serialize access due to concurrent update` để bảo vệ snapshot và yêu cầu ứng dụng thử lại', 'Giao tác A ghi đè lặng lẽ lên kết quả của B', 'C', 0.50, 'First-committer-wins ngăn chặn Lost Update ở mức REPEATABLE READ/SERIALIZABLE.', 'san_sang'),
(6, 'trung_binh', '[CD06-TB08] Khi chạy `SELECT * FROM cau_hoi WHERE chu_de_id = 1 FOR UPDATE SKIP LOCKED LIMIT 5;`, tùy chọn `SKIP LOCKED` có tác dụng gì?',
 'Tắt toàn bộ cơ chế khóa của PostgreSQL', 'Xóa các dòng đang bị khóa', 'Khóa toàn bộ bảng cau_hoi', 'Bỏ qua các dòng đang bị giao tác khác khóa thay vì đứng chờ hoặc báo lỗi', 'D', 0.50, 'FOR UPDATE SKIP LOCKED rất hiệu quả để xây dựng hàng đợi công việc đồng thời.', 'san_sang'),
(6, 'trung_binh', '[CD06-TB09] Trong tệp cấu hình hoặc lệnh phục hồi, sự khác biệt giữa sao lưu logic (`pg_dump`) và sao lưu vật lý (`pg_basebackup` + WAL archiving) là gì?',
 'Sao lưu vật lý hỗ trợ Point-In-Time Recovery (PITR) tới từng giây cụ thể, còn pg_dump chỉ phục hồi tới đúng thời điểm snapshot lúc dump', 'pg_dump hỗ trợ PITR từng giây', 'pg_basebackup tạo ra tệp văn bản .sql', 'Hai phương pháp giống hệt nhau', 'A', 0.50, 'PITR kết hợp base backup với WAL logs cho phép khôi phục ngay trước thời điểm xảy ra sự cố xóa nhầm.', 'san_sang'),
(6, 'trung_binh', '[CD06-TB10] Để giảm nguy cơ Deadlock khi nhiều giao tác cùng cập nhật nhiều dòng trên bảng `cau_hoi` hoặc `bai_lam`, quy tắc lập trình tốt nhất là gì?',
 'Bỏ qua hoàn toàn khóa giao tác', 'Luôn khóa/cập nhật các bản ghi theo một thứ tự khóa chính nhất quán (ví dụ ORDER BY id ASC)', 'Khóa ngẫu nhiên để chia đều tải', 'Tăng thời gian ngủ giữa các lệnh UPDATE', 'B', 0.50, 'Thứ tự tài nguyên nhất quán phá vỡ điều kiện chờ vòng tròn (circular wait) gây deadlock.', 'san_sang'),

-- CD06 - kho (10 câu)
(6, 'kho', '[CD06-K01] Cơ chế `SERIALIZABLE` trong PostgreSQL được triển khai bằng thuật toán nào để không cần khóa đọc (read locks) như 2PL truyền thống?',
 'Khóa toàn bộ CSDL cho mỗi câu lệnh', 'Chạy đơn luồng trên 1 CPU', 'Serializable Snapshot Isolation (SSI) phát hiện xung đột đọc-ghi (rw-antidependency) và hủy giao tác khi có nguy cơ bất thường tuần tự hóa', 'Strict Two-Phase Locking chặn toàn bộ SELECT', 'C', 0.50, 'SSI giữ hiệu năng cao của MVCC nhưng vẫn đảm bảo tương đương thực thi tuần tự tuyệt đối.', 'san_sang'),
(6, 'kho', '[CD06-K02] Trong PostgreSQL, khi dùng `pg_restore -j 4 -d db_moi backup.dump` (phục hồi song song với 4 luồng), điều kiện định dạng tệp dump nào là bắt buộc?',
 'Chỉ dùng được với tệp `.sql` văn bản thuần', 'Phải nén bằng `.zip` thủ công', 'Phải chạy với `--schema-only`', 'Phải là định dạng Custom (`-Fc`) hoặc Directory (`-Fd`), không dùng được với Plain SQL (`.sql`)', 'D', 0.50, 'Định dạng `-Fc` và `-Fd` chứa mục lục (TOC) cho phép pg_restore phân phối bảng/index cho nhiều worker.', 'san_sang'),
(6, 'kho', '[CD06-K03] Trong ngữ cảnh `ALTER TABLE ...` trên bảng lớn đang hoạt động, vì sao lệnh cần `AccessExclusiveLock` lại có thể gây nghẽn toàn bộ truy vấn SELECT dù nó chỉ chờ một giao tác đọc dài đang mở?',
 'Do hàng đợi khóa (lock queue): AccessExclusiveLock đứng chờ giao tác đọc cũ hoàn tất, và mọi SELECT mới đến sau đều phải xếp hàng sau AccessExclusiveLock', 'Vì SELECT không dùng khóa nào cả', 'Vì AccessExclusiveLock tự hủy sau 1ms', 'Vì PostgreSQL cấm ALTER TABLE khi có dữ liệu', 'A', 0.50, 'Nên đặt `SET lock_timeout = ''2s''` trước khi chạy DDL để tránh làm tắc nghẽn toàn hệ thống.', 'san_sang'),
(6, 'kho', '[CD06-K04] Khi sử dụng `pg_dump` ở định dạng Custom (`-Fc`) rồi phục hồi sang một CSDL trống hoàn toàn bằng `pg_restore`, tùy chọn nào tự động tạo luôn CSDL đích trước khi nạp schema và dữ liệu?',
 'Cờ `-v` (`--verbose`)', 'Kết nối tới database bảo trì (như `-d postgres`) kèm cờ `-C` (`--create`)', 'Cờ `-a` (`--data-only`)', 'Cờ `-s` (`--schema-only`)', 'B', 0.50, 'Với `-C`, pg_restore phát lệnh CREATE DATABASE rồi tự kết nối vào CSDL mới tạo để khôi phục.', 'san_sang'),
(6, 'kho', '[CD06-K05] Trong hệ thống Write-Ahead Logging (WAL) của PostgreSQL, quy tắc "Write-Ahead" có nghĩa là gì?',
 'WAL chỉ ghi các câu lệnh SELECT', 'WAL chỉ lưu trong bộ nhớ RAM và xóa khi COMMIT', 'Mọi bản ghi nhật ký thay đổi (WAL record) phải được ghi bền vững xuống đĩa trước khi các trang dữ liệu đã sửa trong bộ nhớ (dirty buffers) được đẩy xuống đĩa', 'Trang dữ liệu ghi xuống đĩa trước rồi mới ghi WAL', 'C', 0.50, 'WAL đảm bảo khả năng crash recovery (redo) mà không cần flush ngẫu nhiên từng trang dữ liệu ngay lúc COMMIT.', 'san_sang'),
(6, 'kho', '[CD06-K06] Khi thực hiện `pg_restore --clean --if-exists -d target_db backup.dump`, các cờ `--clean --if-exists` có tác dụng gì?',
 'Xóa sạch tệp backup.dump sau khi phục hồi', 'Chỉ phục hồi dữ liệu bảng sinh_vien', 'Bỏ qua toàn bộ khóa ngoại', 'Phát lệnh DROP các đối tượng (nếu đang tồn tại) trước khi tạo lại đối tượng từ bản sao lưu', 'D', 0.50, 'Giúp khôi phục đè sạch lên một database đã có sẵn cấu trúc cũ.', 'san_sang'),
(6, 'kho', '[CD06-K07] Hiện tượng "Write Skew" (lệch ghi) có thể xảy ra ở mức cô lập nào trong PostgreSQL và không xảy ra ở mức nào?',
 'Có thể xảy ra ở REPEATABLE READ (Snapshot Isolation) nhưng được ngăn chặn hoàn toàn ở SERIALIZABLE (SSI)', 'Xảy ra ở SERIALIZABLE nhưng không xảy ra ở READ COMMITTED', 'Không bao giờ xảy ra ở REPEATABLE READ', 'Chỉ xảy ra khi dùng TRUNCATE', 'A', 0.50, 'Write Skew xảy ra khi hai giao tác đọc tập giao nhau và cập nhật hai dòng khác nhau vi phạm ràng buộc tổng thể.', 'san_sang'),
(6, 'kho', '[CD06-K08] Trong PostgreSQL, nếu dùng `pg_dump` sao lưu xong rồi chạy `pg_restore` vào DB mới, điều gì xảy ra với giá trị hiện tại của các đối tượng `SEQUENCE` / cột `IDENTITY`?',
 'Phải viết script riêng đặt lại sequence sau mọi lần pg_restore', 'pg_dump tự động xuất câu lệnh `SELECT pg_catalog.setval(...)` nên các sequence được phục hồi đúng giá trị mới nhất', 'Mọi sequence bị đặt lại về 1 gây lỗi trùng khóa khi INSERT mới', 'Sequence không được sao lưu bởi pg_dump', 'B', 0.50, 'pg_dump lưu cả trạng thái sequence hiện tại trong dữ liệu dump.', 'san_sang'),
(6, 'kho', '[CD06-K09] Giao thức Commit hai pha (Two-Phase Commit: `PREPARE TRANSACTION` / `COMMIT PREPARED`) dùng trong trường hợp nào?',
 'Để thay thế cho khóa chính', 'Để nén bản sao lưu pg_dump', 'Khi cần phối hợp giao tác phân tán nguyên tử trên nhiều nút/tài nguyên CSDL độc lập nhau', 'Để tăng tốc độ một câu SELECT đơn giản', 'C', 0.50, '2PC đảm bảo đồng thuận commit/abort trên các hệ quản trị phân tán.', 'san_sang'),
(6, 'kho', '[CD06-K10] Vì sao một giao tác `IDLE IN TRANSACTION` kéo dài hàng giờ trên máy khách lại gây hại nghiêm trọng cho hiệu năng của toàn bộ CSDL PostgreSQL?',
 'Chiếm toàn bộ dung lượng ổ cứng bằng tệp log văn bản', 'Tự động xóa bảng dữ liệu', 'Làm hỏng mã hóa SSL', 'Ngăn cản Autovacuum dọn dẹp các phiên bản dòng chết (dead tuples) phát sinh sau thời điểm giao tác đó mở snapshot, làm phình bảng (bloat)', 'D', 0.50, 'Cần cấu hình `idle_in_transaction_session_timeout` để tự ngắt các phiên treo.', 'san_sang'),

-- ---------- 6 CÂU HỎI TRẠNG THÁI 'nhap' VÀ 'ngung_su_dung' (phục vụ kiểm thử) ----------
(1, 'de', '[CD01-NHAP01] Câu hỏi nháp chưa duyệt về khái niệm thuộc tính phức hợp trong ERD.',
 'Thuộc tính có thể tách nhỏ thành các thuộc tính con', 'Thuộc tính không tách nhỏ được', 'Thuộc tính chỉ có số nguyên', 'Thuộc tính khóa ngoại', 'A', 0.50, 'Câu hỏi đang ở trạng thái nháp, không được chọn khi sinh đề.', 'nhap'),
(2, 'trung_binh', '[CD02-NHAP02] Câu hỏi nháp về phụ thuộc bắc cầu trong 3NF.',
 'Không tồn tại phụ thuộc hàm', 'A -> B -> C với B không là siêu khóa và C không là thuộc tính khóa', 'A -> A', 'A -> B với A là khóa chính', 'B', 0.50, 'Câu hỏi trạng thái nháp.', 'nhap'),
(3, 'kho', '[CD03-NHAP03] Câu hỏi nháp về truy vấn đệ quy WITH RECURSIVE.',
 'Chỉ chạy được với DELETE', 'Không dùng được trong View', 'Gồm phần neo (anchor) và phần đệ quy nối bằng UNION/UNION ALL', 'Không cần điều kiện dừng', 'C', 0.50, 'Câu hỏi trạng thái nháp.', 'nhap'),
(4, 'de', '[CD04-NGUNG01] Câu hỏi cũ ngừng sử dụng về cú pháp kiểu dữ liệu SERIAL cũ.',
 'Kiểu chuỗi độ dài cố định', 'Kiểu thời gian có múi giờ', 'Kiểu nhị phân', 'Tạo sequence ngầm và gán DEFAULT nextval(...)', 'D', 0.50, 'Câu hỏi đã ngừng sử dụng, phải bị loại khỏi đề thi mới.', 'ngung_su_dung'),
(5, 'trung_binh', '[CD05-NGUNG02] Câu hỏi cũ ngừng sử dụng về vô hiệu hóa Trigger tạm thời.',
 'ALTER TABLE ... DISABLE TRIGGER ...', 'DROP DATABASE ...', 'TRUNCATE TRIGGER ...', 'SELECT DISABLE TRIGGER', 'A', 0.50, 'Câu hỏi đã ngừng sử dụng.', 'ngung_su_dung'),
(6, 'kho', '[CD06-NGUNG03] Câu hỏi cũ ngừng sử dụng về tham số checkpoint_completion_target.',
 'Khóa bảng vô thời hạn', 'Phân tán quá trình ghi checkpoint đều hơn để giảm đột biến I/O', 'Tắt ghi WAL hoàn toàn', 'Xóa bảng khi mất điện', 'B', 0.50, 'Câu hỏi đã ngừng sử dụng.', 'ngung_su_dung');

-- ============================================================================
-- 5. ĐỀ THI KHỞI TẠO (3 đề thi) VÀ CHI TIẾT ĐỀ THI (55 câu hỏi)
-- ============================================================================
INSERT INTO de_thi (de_thi_id, ma_de, ma_tran_id, ten_de_thi, tong_so_cau, thoi_gian_lam_bai, diem_toi_da, trang_thai) VALUES
(1, 'DE_GK_M01', 1, 'Đề thi Giữa kỳ HQT CSDL - Mã đề 01', 20, 45, 10.00, 'san_sang'),
(2, 'DE_CK_M01', 2, 'Đề thi Cuối kỳ HQT CSDL - Mã đề 01', 25, 60, 10.00, 'san_sang'),
(3, 'DE_OT_M01', 3, 'Đề ôn tập SQL và PL/pgSQL - Mã đề 01', 10, 20, 10.00, 'san_sang');

-- Nạp de_thi_cau_hoi khớp chính xác 100% với chi_tiet_ma_tran cho cả 3 đề thi khởi tạo
WITH cau_hoi_xep_hang AS (
    SELECT
        ch.cau_hoi_id,
        ch.chu_de_id,
        ch.muc_do,
        ROW_NUMBER() OVER (PARTITION BY ch.chu_de_id, ch.muc_do ORDER BY ch.cau_hoi_id) AS stt_trong_o
    FROM cau_hoi ch
    WHERE ch.trang_thai = 'san_sang'
),
chi_tiet_chon AS (
    SELECT
        dt.de_thi_id,
        chxh.cau_hoi_id,
        ctmt.diem_moi_cau,
        ROW_NUMBER() OVER (
            PARTITION BY dt.de_thi_id
            ORDER BY ctmt.chu_de_id,
                     CASE ctmt.muc_do WHEN 'de' THEN 1 WHEN 'trung_binh' THEN 2 ELSE 3 END,
                     chxh.cau_hoi_id
        ) AS thu_tu_cau
    FROM de_thi dt
    JOIN chi_tiet_ma_tran ctmt ON ctmt.ma_tran_id = dt.ma_tran_id
    JOIN cau_hoi_xep_hang chxh
      ON chxh.chu_de_id = ctmt.chu_de_id
     AND chxh.muc_do = ctmt.muc_do
     AND chxh.stt_trong_o <= ctmt.so_cau_hoi
    WHERE dt.de_thi_id IN (1, 2, 3)
)
INSERT INTO de_thi_cau_hoi (de_thi_id, cau_hoi_id, thu_tu_cau, diem_cau)
SELECT de_thi_id, cau_hoi_id, thu_tu_cau, diem_moi_cau
FROM chi_tiet_chon
ORDER BY de_thi_id, thu_tu_cau;

-- ============================================================================
-- 6. DỮ LIỆU GIAO DỊCH: BÀI LÀM (25 lượt) VÀ CHI TIẾT BÀI LÀM (485 câu trả lời)
-- ============================================================================
-- 6.1. Sinh 15 bài làm đã chấm cho Đề 1 (DE_GK_M01 - 20 câu -> 300 chi tiết)
INSERT INTO bai_lam (bai_lam_id, sinh_vien_id, de_thi_id, lan_thi, thoi_gian_bat_dau, thoi_gian_nop, trang_thai, ghi_chu)
SELECT
    gs AS bai_lam_id,
    gs AS sinh_vien_id,
    1  AS de_thi_id,
    1  AS lan_thi,
    TIMESTAMPTZ '2026-10-15 08:00:00+07' + ((gs - 1) * INTERVAL '2 minutes') AS thoi_gian_bat_dau,
    TIMESTAMPTZ '2026-10-15 08:32:00+07' + ((gs - 1) * INTERVAL '3 minutes') AS thoi_gian_nop,
    'da_cham' AS trang_thai,
    'Bài thi giữa kỳ đợt 1' AS ghi_chu
FROM generate_series(1, 15) AS gs;

-- 6.2. Sinh 6 bài làm đã chấm cho Đề 2 (DE_CK_M01 - 25 câu -> 150 chi tiết)
INSERT INTO bai_lam (bai_lam_id, sinh_vien_id, de_thi_id, lan_thi, thoi_gian_bat_dau, thoi_gian_nop, trang_thai, ghi_chu)
SELECT
    15 + gs AS bai_lam_id,
    15 + gs AS sinh_vien_id,
    2       AS de_thi_id,
    1       AS lan_thi,
    TIMESTAMPTZ '2026-11-20 09:00:00+07' + ((gs - 1) * INTERVAL '2 minutes') AS thoi_gian_bat_dau,
    TIMESTAMPTZ '2026-11-20 09:48:00+07' + ((gs - 1) * INTERVAL '3 minutes') AS thoi_gian_nop,
    'da_cham' AS trang_thai,
    'Bài thi cuối kỳ đợt 1' AS ghi_chu
FROM generate_series(1, 6) AS gs;

-- 6.3. Sinh 2 bài làm đã chấm cho Đề 3 (DE_OT_M01 - 10 câu -> 20 chi tiết)
INSERT INTO bai_lam (bai_lam_id, sinh_vien_id, de_thi_id, lan_thi, thoi_gian_bat_dau, thoi_gian_nop, trang_thai, ghi_chu)
VALUES
(22, 1, 3, 1, '2026-11-25 14:00:00+07', '2026-11-25 14:15:00+07', 'da_cham', 'Ôn tập SQL & PL/pgSQL'),
(23, 2, 3, 1, '2026-11-25 14:02:00+07', '2026-11-25 14:18:00+07', 'da_cham', 'Ôn tập SQL & PL/pgSQL'),
-- Bài 24: đã nộp nhưng chưa chấm (phục vụ kiểm thử hàm chấm điểm)
(24, 22, 3, 1, '2026-12-01 10:00:00+07', '2026-12-01 10:16:00+07', 'da_nop', 'Chờ chấm điểm tự động'),
-- Bài 25: đang làm dở (chưa nộp, trả lời 5/10 câu)
(25, 23, 3, 1, '2026-12-05 15:00:00+07', NULL, 'dang_lam', 'Sinh viên đang làm bài');

-- 6.4. Sinh chi_tiet_bai_lam cho 23 bài làm 'da_cham' (tổng 470 dòng trả lời)
-- Quy tắc tái lập: mỗi sinh viên có tỷ lệ đúng đa dạng (từ ~50% đến ~95%), có câu bỏ trống (NULL)
WITH dap_an_sinh AS (
    SELECT
        bl.bai_lam_id,
        dtch.cau_hoi_id,
        dtch.thu_tu_cau,
        dtch.diem_cau,
        ch.dap_an_dung,
        bl.thoi_gian_bat_dau,
        CASE
            -- Tạo vài câu bỏ trống ở sinh viên có mã lẻ để dữ liệu thực tế hơn
            WHEN (bl.bai_lam_id % 5 = 0) AND (dtch.thu_tu_cau = dt.tong_so_cau) THEN NULL
            -- Đúng nếu chỉ số băm vượt ngưỡng theo từng sinh viên (tạo phổ điểm phong phú)
            WHEN ((bl.bai_lam_id * 7 + dtch.thu_tu_cau * 13) % 10) < (5 + (bl.bai_lam_id % 5)) THEN ch.dap_an_dung
            -- Chọn đáp án sai khác dap_an_dung
            ELSE CASE ch.dap_an_dung
                WHEN 'A' THEN 'B'
                WHEN 'B' THEN 'C'
                WHEN 'C' THEN 'D'
                ELSE 'A'
            END
        END AS dap_an_chon
    FROM bai_lam bl
    JOIN de_thi dt ON dt.de_thi_id = bl.de_thi_id
    JOIN de_thi_cau_hoi dtch ON dtch.de_thi_id = bl.de_thi_id
    JOIN cau_hoi ch ON ch.cau_hoi_id = dtch.cau_hoi_id
    WHERE bl.trang_thai = 'da_cham'
)
INSERT INTO chi_tiet_bai_lam (bai_lam_id, cau_hoi_id, dap_an_chon, dung_sai, diem_dat_duoc, thoi_gian_tra_loi)
SELECT
    das.bai_lam_id,
    das.cau_hoi_id,
    das.dap_an_chon,
    (das.dap_an_chon IS NOT NULL AND das.dap_an_chon = das.dap_an_dung) AS dung_sai,
    CASE
        WHEN das.dap_an_chon IS NOT NULL AND das.dap_an_chon = das.dap_an_dung THEN das.diem_cau
        ELSE 0.00
    END AS diem_dat_duoc,
    das.thoi_gian_bat_dau + (das.thu_tu_cau * INTERVAL '45 seconds') AS thoi_gian_tra_loi
FROM dap_an_sinh das
ORDER BY das.bai_lam_id, das.thu_tu_cau;

-- 6.5. Sinh chi_tiet_bai_lam cho bài 24 ('da_nop' - 10 câu, chưa chấm nên dung_sai IS NULL)
INSERT INTO chi_tiet_bai_lam (bai_lam_id, cau_hoi_id, dap_an_chon, dung_sai, diem_dat_duoc, thoi_gian_tra_loi)
SELECT
    24 AS bai_lam_id,
    dtch.cau_hoi_id,
    CASE
        WHEN dtch.thu_tu_cau <= 7 THEN ch.dap_an_dung
        WHEN dtch.thu_tu_cau = 8 THEN NULL
        ELSE CASE ch.dap_an_dung WHEN 'A' THEN 'C' ELSE 'A' END
    END AS dap_an_chon,
    NULL AS dung_sai,
    0.00 AS diem_dat_duoc,
    TIMESTAMPTZ '2026-12-01 10:00:00+07' + (dtch.thu_tu_cau * INTERVAL '50 seconds') AS thoi_gian_tra_loi
FROM de_thi_cau_hoi dtch
JOIN cau_hoi ch ON ch.cau_hoi_id = dtch.cau_hoi_id
WHERE dtch.de_thi_id = 3
ORDER BY dtch.thu_tu_cau;

-- 6.6. Sinh chi_tiet_bai_lam cho bài 25 ('dang_lam' - mới trả lời 5/10 câu đầu)
INSERT INTO chi_tiet_bai_lam (bai_lam_id, cau_hoi_id, dap_an_chon, dung_sai, diem_dat_duoc, thoi_gian_tra_loi)
SELECT
    25 AS bai_lam_id,
    dtch.cau_hoi_id,
    CASE WHEN dtch.thu_tu_cau <= 4 THEN ch.dap_an_dung ELSE 'D' END AS dap_an_chon,
    NULL AS dung_sai,
    0.00 AS diem_dat_duoc,
    TIMESTAMPTZ '2026-12-05 15:00:00+07' + (dtch.thu_tu_cau * INTERVAL '40 seconds') AS thoi_gian_tra_loi
FROM de_thi_cau_hoi dtch
JOIN cau_hoi ch ON ch.cau_hoi_id = dtch.cau_hoi_id
WHERE dtch.de_thi_id = 3
  AND dtch.thu_tu_cau <= 5
ORDER BY dtch.thu_tu_cau;

-- 6.7. Đồng bộ chính xác tong_diem và so_cau_dung cho tất cả các bài đã chấm
UPDATE bai_lam bl
SET
    so_cau_dung = COALESCE(kq.cnt_dung, 0),
    tong_diem   = COALESCE(kq.sum_diem, 0.00)
FROM (
    SELECT
        ctbl.bai_lam_id,
        COUNT(*) FILTER (WHERE ctbl.dung_sai IS TRUE) AS cnt_dung,
        SUM(ctbl.diem_dat_duoc) AS sum_diem
    FROM chi_tiet_bai_lam ctbl
    GROUP BY ctbl.bai_lam_id
) kq
WHERE bl.bai_lam_id = kq.bai_lam_id
  AND bl.trang_thai = 'da_cham';

-- ============================================================================
-- 7. ĐỒNG BỘ LẠI CÁC SEQUENCE IDENTITY SAU KHI CHÈN DỮ LIỆU KHỞI TẠO
-- ============================================================================
SELECT setval(pg_get_serial_sequence('chu_de', 'chu_de_id'),               COALESCE((SELECT MAX(chu_de_id) FROM chu_de), 1));
SELECT setval(pg_get_serial_sequence('sinh_vien', 'sinh_vien_id'),         COALESCE((SELECT MAX(sinh_vien_id) FROM sinh_vien), 1));
SELECT setval(pg_get_serial_sequence('cau_hoi', 'cau_hoi_id'),             COALESCE((SELECT MAX(cau_hoi_id) FROM cau_hoi), 1));
SELECT setval(pg_get_serial_sequence('ma_tran_de', 'ma_tran_id'),          COALESCE((SELECT MAX(ma_tran_id) FROM ma_tran_de), 1));
SELECT setval(pg_get_serial_sequence('chi_tiet_ma_tran', 'chi_tiet_mt_id'),COALESCE((SELECT MAX(chi_tiet_mt_id) FROM chi_tiet_ma_tran), 1));
SELECT setval(pg_get_serial_sequence('de_thi', 'de_thi_id'),               COALESCE((SELECT MAX(de_thi_id) FROM de_thi), 1));
SELECT setval(pg_get_serial_sequence('de_thi_cau_hoi', 'de_thi_cau_hoi_id'),COALESCE((SELECT MAX(de_thi_cau_hoi_id) FROM de_thi_cau_hoi), 1));
SELECT setval(pg_get_serial_sequence('bai_lam', 'bai_lam_id'),             COALESCE((SELECT MAX(bai_lam_id) FROM bai_lam), 1));
SELECT setval(pg_get_serial_sequence('chi_tiet_bai_lam', 'chi_tiet_bl_id'),COALESCE((SELECT MAX(chi_tiet_bl_id) FROM chi_tiet_bai_lam), 1));

COMMIT;
```

#### 7.3.3. `src/03_queries_views.sql` — 7 truy vấn nghiệp vụ (Q1–Q7), View thường và Materialized View (CLO1)

```sql
-- ============================================================================
-- ĐỀ TÀI DT15: HỆ THỐNG THI TRẮC NGHIỆM TRỰC TUYẾN
-- Tệp: src/03_queries_views.sql
-- Mục tiêu (CLO1):
--   Phần 1: Xây dựng >= 6 truy vấn nghiệp vụ (Q1..Q7) sử dụng đầy đủ các kỹ thuật:
--           JOIN nhiều bảng, Truy vấn lồng (subquery tương quan & EXISTS),
--           GROUP BY + HAVING, Phép toán tập hợp (EXCEPT), CTE (WITH ...),
--           và truy vấn phân tích đối chiếu ma trận đề - ngân hàng câu hỏi.
--   Phần 2: Xây dựng View thường (vw_chi_tiet_ket_qua_bai_lam) và
--           Materialized View (mv_thong_ke_cau_hoi) kèm UNIQUE INDEX để hỗ trợ
--           REFRESH MATERIALIZED VIEW CONCURRENTLY.
-- Lưu ý: Chạy sau src/01_schema.sql và src/02_data.sql; đảm bảo idempotent.
-- ============================================================================

-- ============================================================================
-- PHẦN 1: CÁC TRUY VẤN NGHIỆP VỤ (Q1 - Q7)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Q1 (JOIN nhiều bảng):
-- Mục đích: Tra cứu bảng điểm tổng hợp các lượt làm bài thi của sinh viên
--   kèm thông tin thí sinh, đề thi, khung ma trận đề, thời gian làm bài
--   thực tế (phút) và tỷ lệ phần trăm điểm đạt được.
-- ----------------------------------------------------------------------------
SELECT
    bl.bai_lam_id,
    sv.ma_sv,
    sv.ho_ten,
    sv.lop_hoc,
    dt.ma_de,
    dt.ten_de_thi,
    mtd.ma_ky_thi,
    mtd.ten_ma_tran,
    bl.lan_thi,
    bl.trang_thai,
    bl.thoi_gian_bat_dau,
    bl.thoi_gian_nop,
    CASE
        WHEN bl.thoi_gian_nop IS NOT NULL
        THEN ROUND((EXTRACT(EPOCH FROM (bl.thoi_gian_nop - bl.thoi_gian_bat_dau)) / 60.0)::NUMERIC, 1)
        ELSE NULL
    END AS thoi_gian_lam_phut,
    bl.so_cau_dung,
    dt.tong_so_cau,
    bl.tong_diem,
    dt.diem_toi_da,
    ROUND(100.0 * bl.tong_diem / NULLIF(dt.diem_toi_da, 0), 2) AS ty_le_diem_pct
FROM bai_lam bl
JOIN sinh_vien sv  ON sv.sinh_vien_id = bl.sinh_vien_id
JOIN de_thi dt     ON dt.de_thi_id = bl.de_thi_id
JOIN ma_tran_de mtd ON mtd.ma_tran_id = dt.ma_tran_id
ORDER BY dt.ma_de, bl.tong_diem DESC, sv.ma_sv, bl.lan_thi;


-- ----------------------------------------------------------------------------
-- Q2 (Truy vấn lồng - Correlated Scalar Subquery & EXISTS):
-- Mục đích: Liệt kê các lượt thi đã chấm điểm có tổng điểm cao hơn điểm
--   trung bình của chính đề thi đó, đồng thời xác nhận bằng EXISTS rằng
--   bài làm có ít nhất một câu trả lời đúng trong chi tiết bài làm.
-- ----------------------------------------------------------------------------
SELECT
    sv.ma_sv,
    sv.ho_ten,
    sv.lop_hoc,
    dt.ma_de,
    dt.ten_de_thi,
    bl.lan_thi,
    bl.tong_diem,
    (
        SELECT ROUND(AVG(bl_tb.tong_diem), 2)
        FROM bai_lam bl_tb
        WHERE bl_tb.de_thi_id = bl.de_thi_id
          AND bl_tb.trang_thai = 'da_cham'
    ) AS diem_trung_binh_de,
    ROUND(
        bl.tong_diem - (
            SELECT AVG(bl_tb.tong_diem)
            FROM bai_lam bl_tb
            WHERE bl_tb.de_thi_id = bl.de_thi_id
              AND bl_tb.trang_thai = 'da_cham'
        ),
        2
    ) AS chenh_lech_vuot_tb
FROM bai_lam bl
JOIN sinh_vien sv ON sv.sinh_vien_id = bl.sinh_vien_id
JOIN de_thi dt    ON dt.de_thi_id = bl.de_thi_id
WHERE bl.trang_thai = 'da_cham'
  AND bl.tong_diem > (
      SELECT AVG(bl_avg.tong_diem)
      FROM bai_lam bl_avg
      WHERE bl_avg.de_thi_id = bl.de_thi_id
        AND bl_avg.trang_thai = 'da_cham'
  )
  AND EXISTS (
      SELECT 1
      FROM chi_tiet_bai_lam ctbl
      WHERE ctbl.bai_lam_id = bl.bai_lam_id
        AND ctbl.dung_sai IS TRUE
  )
ORDER BY dt.ma_de, bl.tong_diem DESC, sv.ma_sv;


-- ----------------------------------------------------------------------------
-- Q3 (GROUP BY + HAVING):
-- Mục đích: Thống kê tỷ lệ trả lời đúng theo từng cặp (chủ đề, mức độ) trên
--   các bài thi đã chấm, lọc bằng HAVING để phát hiện những mảng kiến thức
--   có từ 10 lượt trả lời trở lên nhưng tỷ lệ đúng dưới 80% nhằm phục vụ
--   công tác phụ đạo và rà soát độ khó câu hỏi.
-- ----------------------------------------------------------------------------
SELECT
    cd.ma_chu_de,
    cd.ten_chu_de,
    ch.muc_do,
    COUNT(ctbl.chi_tiet_bl_id) AS tong_luot_tra_loi,
    COUNT(*) FILTER (WHERE ctbl.dung_sai IS TRUE) AS so_luot_dung,
    COUNT(*) FILTER (WHERE ctbl.dap_an_chon IS NULL) AS so_luot_bo_trong,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE ctbl.dung_sai IS TRUE)
        / NULLIF(COUNT(ctbl.chi_tiet_bl_id), 0),
        2
    ) AS ty_le_dung_pct
FROM chi_tiet_bai_lam ctbl
JOIN bai_lam bl  ON bl.bai_lam_id = ctbl.bai_lam_id
JOIN cau_hoi ch  ON ch.cau_hoi_id = ctbl.cau_hoi_id
JOIN chu_de cd   ON cd.chu_de_id = ch.chu_de_id
WHERE bl.trang_thai = 'da_cham'
GROUP BY cd.chu_de_id, cd.ma_chu_de, cd.ten_chu_de, ch.muc_do
HAVING COUNT(ctbl.chi_tiet_bl_id) >= 10
   AND ROUND(
       100.0 * COUNT(*) FILTER (WHERE ctbl.dung_sai IS TRUE)
       / NULLIF(COUNT(ctbl.chi_tiet_bl_id), 0),
       2
   ) < 80.00
ORDER BY ty_le_dung_pct ASC, cd.ma_chu_de, ch.muc_do;


-- ----------------------------------------------------------------------------
-- Q4 (Phép toán tập hợp - EXCEPT):
-- Mục đích: Tìm các câu hỏi đang ở trạng thái 'san_sang' trong ngân hàng
--   nhưng CHƯA TỪNG được chọn vào bất kỳ đề thi nào (loại trừ tập câu hỏi
--   đã xuất hiện trong bảng de_thi_cau_hoi bằng toán tử EXCEPT).
-- ----------------------------------------------------------------------------
SELECT
    ch.cau_hoi_id,
    cd.ma_chu_de,
    ch.muc_do,
    LEFT(ch.noi_dung, 90) AS noi_dung_tom_tat
FROM cau_hoi ch
JOIN chu_de cd ON cd.chu_de_id = ch.chu_de_id
WHERE ch.trang_thai = 'san_sang'
EXCEPT
SELECT
    ch.cau_hoi_id,
    cd.ma_chu_de,
    ch.muc_do,
    LEFT(ch.noi_dung, 90) AS noi_dung_tom_tat
FROM de_thi_cau_hoi dtch
JOIN cau_hoi ch ON ch.cau_hoi_id = dtch.cau_hoi_id
JOIN chu_de cd  ON cd.chu_de_id = ch.chu_de_id
ORDER BY ma_chu_de, muc_do, cau_hoi_id;


-- ----------------------------------------------------------------------------
-- Q5 (CTE - Common Table Expression kết hợp hàm cửa sổ):
-- Mục đích: Phân tích phổ điểm từng đề thi và xếp hạng thí sinh theo từng
--   đề bằng RANK() / DENSE_RANK(), quy đổi về thang 10 để xếp loại học lực.
-- ----------------------------------------------------------------------------
WITH thong_ke_de AS (
    SELECT
        bl.de_thi_id,
        COUNT(*) AS so_luot_da_cham,
        ROUND(AVG(bl.tong_diem), 2) AS diem_tb_de,
        MAX(bl.tong_diem) AS diem_cao_nhat,
        MIN(bl.tong_diem) AS diem_thap_nhat
    FROM bai_lam bl
    WHERE bl.trang_thai = 'da_cham'
    GROUP BY bl.de_thi_id
),
xep_hang_thi_sinh AS (
    SELECT
        bl.de_thi_id,
        dt.ma_de,
        dt.ten_de_thi,
        sv.ma_sv,
        sv.ho_ten,
        sv.lop_hoc,
        bl.lan_thi,
        bl.tong_diem,
        dt.diem_toi_da,
        ROUND(10.0 * bl.tong_diem / NULLIF(dt.diem_toi_da, 0), 2) AS diem_quy_doi_10,
        tk.diem_tb_de,
        tk.diem_cao_nhat,
        RANK() OVER (PARTITION BY bl.de_thi_id ORDER BY bl.tong_diem DESC, bl.thoi_gian_nop ASC) AS thu_hang,
        DENSE_RANK() OVER (PARTITION BY bl.de_thi_id ORDER BY bl.tong_diem DESC) AS hang_diem
    FROM bai_lam bl
    JOIN sinh_vien sv    ON sv.sinh_vien_id = bl.sinh_vien_id
    JOIN de_thi dt       ON dt.de_thi_id = bl.de_thi_id
    JOIN thong_ke_de tk  ON tk.de_thi_id = bl.de_thi_id
    WHERE bl.trang_thai = 'da_cham'
)
SELECT
    ma_de,
    ten_de_thi,
    thu_hang,
    hang_diem,
    ma_sv,
    ho_ten,
    lop_hoc,
    lan_thi,
    tong_diem,
    diem_toi_da,
    diem_quy_doi_10,
    diem_tb_de,
    diem_cao_nhat,
    CASE
        WHEN diem_quy_doi_10 >= 9.00 THEN 'Xuat sac'
        WHEN diem_quy_doi_10 >= 8.00 THEN 'Gioi'
        WHEN diem_quy_doi_10 >= 6.50 THEN 'Kha'
        WHEN diem_quy_doi_10 >= 5.00 THEN 'Trung binh'
        ELSE 'Yeu'
    END AS xep_loai
FROM xep_hang_thi_sinh
ORDER BY ma_de, thu_hang, ma_sv;


-- ----------------------------------------------------------------------------
-- Q6 (Truy vấn phân tích đáp ứng ma trận đề - ngân hàng câu hỏi):
-- Mục đích: Đối chiếu số câu hỏi yêu cầu trong từng ô (chủ đề, mức độ) của
--   chi_tiet_ma_tran với số câu hỏi trạng thái 'san_sang' hiện có trong
--   ngân hàng cau_hoi, qua đó xác định số câu dư/thiếu và số đề tối đa
--   có thể sinh hoàn toàn không trùng câu từ cùng một ma trận.
-- ----------------------------------------------------------------------------
WITH ngan_hang_san_sang AS (
    SELECT
        ch.chu_de_id,
        ch.muc_do,
        COUNT(*) AS so_cau_san_sang
    FROM cau_hoi ch
    WHERE ch.trang_thai = 'san_sang'
    GROUP BY ch.chu_de_id, ch.muc_do
)
SELECT
    mtd.ma_tran_id,
    mtd.ma_ky_thi,
    mtd.ten_ma_tran,
    cd.ma_chu_de,
    cd.ten_chu_de,
    ctmt.muc_do,
    ctmt.so_cau_hoi AS so_cau_yeu_cau,
    COALESCE(nh.so_cau_san_sang, 0) AS so_cau_san_sang,
    COALESCE(nh.so_cau_san_sang, 0) - ctmt.so_cau_hoi AS chenh_lech_du_thieu,
    FLOOR(COALESCE(nh.so_cau_san_sang, 0)::NUMERIC / ctmt.so_cau_hoi)::INT AS so_de_toi_da_khong_trung,
    CASE
        WHEN COALESCE(nh.so_cau_san_sang, 0) >= ctmt.so_cau_hoi THEN 'DU_NGUON_CAU_HOI'
        ELSE 'THIEU_CAU_HOI'
    END AS trang_thai_dap_ung
FROM chi_tiet_ma_tran ctmt
JOIN ma_tran_de mtd ON mtd.ma_tran_id = ctmt.ma_tran_id
JOIN chu_de cd      ON cd.chu_de_id = ctmt.chu_de_id
LEFT JOIN ngan_hang_san_sang nh
       ON nh.chu_de_id = ctmt.chu_de_id
      AND nh.muc_do = ctmt.muc_do
WHERE mtd.trang_thai = 'hoat_dong'
ORDER BY mtd.ma_tran_id, cd.thu_tu_hien_thi,
         CASE ctmt.muc_do WHEN 'de' THEN 1 WHEN 'trung_binh' THEN 2 ELSE 3 END;


-- ----------------------------------------------------------------------------
-- Q7 (Truy vấn kiểm chứng khớp ma trận của các đề thi đã sinh):
-- Mục đích: So sánh phân bổ câu hỏi thực tế trong de_thi_cau_hoi của từng
--   đề thi với định mức từng ô (chủ đề, mức độ) trong chi_tiet_ma_tran bằng
--   FULL OUTER JOIN để chứng minh mọi đề thi đã tạo đều tuân thủ đúng ma trận.
-- ----------------------------------------------------------------------------
WITH yeu_cau_ma_tran AS (
    SELECT
        dt.de_thi_id,
        ctmt.chu_de_id,
        ctmt.muc_do,
        ctmt.so_cau_hoi,
        ctmt.diem_moi_cau
    FROM de_thi dt
    JOIN chi_tiet_ma_tran ctmt ON ctmt.ma_tran_id = dt.ma_tran_id
),
cau_truc_thuc_te AS (
    SELECT
        dtch.de_thi_id,
        ch.chu_de_id,
        ch.muc_do,
        COUNT(*) AS so_cau_thuc_te,
        SUM(dtch.diem_cau) AS tong_diem_o
    FROM de_thi_cau_hoi dtch
    JOIN cau_hoi ch ON ch.cau_hoi_id = dtch.cau_hoi_id
    GROUP BY dtch.de_thi_id, ch.chu_de_id, ch.muc_do
)
SELECT
    dt.ma_de,
    mtd.ma_ky_thi,
    cd.ma_chu_de,
    COALESCE(yc.muc_do, cttt.muc_do) AS muc_do,
    COALESCE(yc.so_cau_hoi, 0) AS so_cau_ma_tran,
    COALESCE(cttt.so_cau_thuc_te, 0) AS so_cau_thuc_te,
    COALESCE(yc.so_cau_hoi * yc.diem_moi_cau, 0.00) AS diem_ma_tran_o,
    COALESCE(cttt.tong_diem_o, 0.00) AS diem_thuc_te_o,
    CASE
        WHEN COALESCE(yc.so_cau_hoi, 0) = COALESCE(cttt.so_cau_thuc_te, 0) THEN 'KHOP_MA_TRAN'
        ELSE 'LECH_MA_TRAN'
    END AS ket_luan_kiem_tra
FROM yeu_cau_ma_tran yc
FULL OUTER JOIN cau_truc_thuc_te cttt
             ON cttt.de_thi_id = yc.de_thi_id
            AND cttt.chu_de_id = yc.chu_de_id
            AND cttt.muc_do = yc.muc_do
JOIN de_thi dt     ON dt.de_thi_id = COALESCE(yc.de_thi_id, cttt.de_thi_id)
JOIN ma_tran_de mtd ON mtd.ma_tran_id = dt.ma_tran_id
JOIN chu_de cd     ON cd.chu_de_id = COALESCE(yc.chu_de_id, cttt.chu_de_id)
ORDER BY dt.ma_de, cd.thu_tu_hien_thi,
         CASE COALESCE(yc.muc_do, cttt.muc_do)
             WHEN 'de' THEN 1
             WHEN 'trung_binh' THEN 2
             ELSE 3
         END;


-- ============================================================================
-- PHẦN 2: KHUNG NHÌN (VIEW & MATERIALIZED VIEW)
-- ============================================================================

-- Xóa các đối tượng cũ theo thứ tự phụ thuộc để đảm bảo chạy lại idempotent
DROP MATERIALIZED VIEW IF EXISTS mv_thong_ke_cau_hoi CASCADE;
DROP VIEW IF EXISTS vw_chi_tiet_ket_qua_bai_lam CASCADE;

-- ----------------------------------------------------------------------------
-- V1 (Regular View): vw_chi_tiet_ket_qua_bai_lam
-- Mục đích: Cung cấp góc nhìn tổng hợp, thân thiện cho giảng viên/sinh viên
--   khi tra cứu kết quả bài làm gồm thông tin sinh viên, đề thi, ma trận,
--   thời lượng thực tế, điểm quy đổi thang 10 và xếp loại.
-- ----------------------------------------------------------------------------
CREATE VIEW vw_chi_tiet_ket_qua_bai_lam AS
SELECT
    bl.bai_lam_id,
    sv.sinh_vien_id,
    sv.ma_sv,
    sv.ho_ten,
    sv.lop_hoc,
    sv.khoa_hoc,
    dt.de_thi_id,
    dt.ma_de,
    dt.ten_de_thi,
    mtd.ma_tran_id,
    mtd.ma_ky_thi,
    mtd.ten_ma_tran,
    bl.lan_thi,
    bl.thoi_gian_bat_dau,
    bl.thoi_gian_nop,
    CASE
        WHEN bl.thoi_gian_nop IS NOT NULL
        THEN ROUND((EXTRACT(EPOCH FROM (bl.thoi_gian_nop - bl.thoi_gian_bat_dau)) / 60.0)::NUMERIC, 1)
        ELSE NULL
    END AS thoi_gian_lam_phut,
    dt.thoi_gian_lam_bai AS thoi_gian_quy_dinh_phut,
    bl.so_cau_dung,
    dt.tong_so_cau,
    bl.tong_diem,
    dt.diem_toi_da,
    ROUND(10.0 * bl.tong_diem / NULLIF(dt.diem_toi_da, 0), 2) AS diem_quy_doi_10,
    ROUND(100.0 * bl.tong_diem / NULLIF(dt.diem_toi_da, 0), 2) AS ty_le_diem_pct,
    CASE
        WHEN bl.trang_thai <> 'da_cham' THEN 'Chua xep loai'
        WHEN (10.0 * bl.tong_diem / NULLIF(dt.diem_toi_da, 0)) >= 9.00 THEN 'Xuat sac'
        WHEN (10.0 * bl.tong_diem / NULLIF(dt.diem_toi_da, 0)) >= 8.00 THEN 'Gioi'
        WHEN (10.0 * bl.tong_diem / NULLIF(dt.diem_toi_da, 0)) >= 6.50 THEN 'Kha'
        WHEN (10.0 * bl.tong_diem / NULLIF(dt.diem_toi_da, 0)) >= 5.00 THEN 'Trung binh'
        ELSE 'Yeu'
    END AS xep_loai,
    bl.trang_thai,
    bl.ghi_chu
FROM bai_lam bl
JOIN sinh_vien sv   ON sv.sinh_vien_id = bl.sinh_vien_id
JOIN de_thi dt      ON dt.de_thi_id = bl.de_thi_id
JOIN ma_tran_de mtd ON mtd.ma_tran_id = dt.ma_tran_id;

COMMENT ON VIEW vw_chi_tiet_ket_qua_bai_lam IS
    'Khung nhìn thường tổng hợp kết quả bài làm của sinh viên theo đề thi và ma trận đề';

-- Kiểm tra nhanh View thường
SELECT
    bai_lam_id,
    ma_sv,
    ho_ten,
    ma_de,
    lan_thi,
    so_cau_dung,
    tong_so_cau,
    tong_diem,
    xep_loai,
    trang_thai
FROM vw_chi_tiet_ket_qua_bai_lam
ORDER BY bai_lam_id
LIMIT 10;


-- ----------------------------------------------------------------------------
-- V2 (Materialized View): mv_thong_ke_cau_hoi
-- Mục đích: Lưu trữ trước số liệu thống kê hiệu năng của từng câu hỏi trong
--   ngân hàng (số đề sử dụng, số lượt trả lời đã chấm, số lượt đúng/sai/bỏ trống,
--   tỷ lệ đúng % và đối chiếu đánh giá độ khó thực tế so với mức độ khai báo).
-- Lưu ý hiệu năng: Dùng CTE tổng hợp riêng bảng de_thi_cau_hoi và chi_tiet_bai_lam
--   trước khi LEFT JOIN vào cau_hoi để tránh nhân chéo (Cartesian product).
-- ----------------------------------------------------------------------------
CREATE MATERIALIZED VIEW mv_thong_ke_cau_hoi AS
WITH tan_suat_trong_de AS (
    SELECT
        dtch.cau_hoi_id,
        COUNT(DISTINCT dtch.de_thi_id) AS so_de_su_dung
    FROM de_thi_cau_hoi dtch
    GROUP BY dtch.cau_hoi_id
),
ket_qua_tra_loi AS (
    SELECT
        ctbl.cau_hoi_id,
        COUNT(*) AS so_luot_tra_loi,
        COUNT(*) FILTER (WHERE ctbl.dung_sai IS TRUE) AS so_luot_dung,
        COUNT(*) FILTER (WHERE ctbl.dap_an_chon IS NOT NULL AND ctbl.dung_sai IS FALSE) AS so_luot_sai,
        COUNT(*) FILTER (WHERE ctbl.dap_an_chon IS NULL) AS so_luot_bo_trong
    FROM chi_tiet_bai_lam ctbl
    JOIN bai_lam bl ON bl.bai_lam_id = ctbl.bai_lam_id
    WHERE bl.trang_thai = 'da_cham'
    GROUP BY ctbl.cau_hoi_id
),
tong_hop AS (
    SELECT
        ch.cau_hoi_id,
        ch.chu_de_id,
        cd.ma_chu_de,
        cd.ten_chu_de,
        ch.muc_do AS muc_do_khai_bao,
        ch.trang_thai AS trang_thai_cau_hoi,
        COALESCE(tsd.so_de_su_dung, 0) AS so_de_su_dung,
        COALESCE(kq.so_luot_tra_loi, 0) AS so_luot_tra_loi,
        COALESCE(kq.so_luot_dung, 0) AS so_luot_dung,
        COALESCE(kq.so_luot_sai, 0) AS so_luot_sai,
        COALESCE(kq.so_luot_bo_trong, 0) AS so_luot_bo_trong,
        CASE
            WHEN COALESCE(kq.so_luot_tra_loi, 0) > 0
            THEN ROUND(100.0 * kq.so_luot_dung / kq.so_luot_tra_loi, 2)
            ELSE 0.00
        END AS ty_le_dung_pct
    FROM cau_hoi ch
    JOIN chu_de cd ON cd.chu_de_id = ch.chu_de_id
    LEFT JOIN tan_suat_trong_de tsd ON tsd.cau_hoi_id = ch.cau_hoi_id
    LEFT JOIN ket_qua_tra_loi kq    ON kq.cau_hoi_id = ch.cau_hoi_id
)
SELECT
    th.cau_hoi_id,
    th.chu_de_id,
    th.ma_chu_de,
    th.ten_chu_de,
    th.muc_do_khai_bao,
    th.trang_thai_cau_hoi,
    th.so_de_su_dung,
    th.so_luot_tra_loi,
    th.so_luot_dung,
    th.so_luot_sai,
    th.so_luot_bo_trong,
    th.ty_le_dung_pct,
    CASE
        WHEN th.so_luot_tra_loi = 0 THEN 'Chua co du lieu thi'
        WHEN th.ty_le_dung_pct >= 75.00 THEN 'de'
        WHEN th.ty_le_dung_pct >= 45.00 THEN 'trung_binh'
        ELSE 'kho'
    END AS muc_do_thuc_te_uoc_luong,
    CASE
        WHEN th.so_luot_tra_loi = 0 THEN 'Chua danh gia'
        WHEN (
            (th.muc_do_khai_bao = 'de' AND th.ty_le_dung_pct >= 75.00) OR
            (th.muc_do_khai_bao = 'trung_binh' AND th.ty_le_dung_pct >= 45.00 AND th.ty_le_dung_pct < 75.00) OR
            (th.muc_do_khai_bao = 'kho' AND th.ty_le_dung_pct < 45.00)
        ) THEN 'Phu hop muc do khai bao'
        WHEN (th.muc_do_khai_bao = 'kho' AND th.ty_le_dung_pct >= 75.00)
          OR (th.muc_do_khai_bao = 'trung_binh' AND th.ty_le_dung_pct >= 75.00)
        THEN 'De hon du kien - Can xem xet'
        ELSE 'Kho hon du kien - Can xem xet'
    END AS kiem_tra_do_kho
FROM tong_hop th
WITH DATA;

COMMENT ON MATERIALIZED VIEW mv_thong_ke_cau_hoi IS
    'Khung nhìn vật lý hóa thống kê tần suất sử dụng, tỷ lệ trả lời đúng và kiểm định độ khó từng câu hỏi';

-- Chỉ mục duy nhất trên cau_hoi_id (bắt buộc để hỗ trợ REFRESH MATERIALIZED VIEW CONCURRENTLY)
CREATE UNIQUE INDEX uq_mv_thong_ke_cau_hoi_id
    ON mv_thong_ke_cau_hoi (cau_hoi_id);

-- Chỉ mục phụ phục vụ lọc nhanh theo chủ đề và mức độ khai báo
CREATE INDEX idx_mv_tkch_chu_de_muc_do
    ON mv_thong_ke_cau_hoi (ma_chu_de, muc_do_khai_bao);

-- Làm mới Materialized View (dạng chuẩn và dạng CONCURRENTLY không khóa đọc)
REFRESH MATERIALIZED VIEW mv_thong_ke_cau_hoi;
REFRESH MATERIALIZED VIEW CONCURRENTLY mv_thong_ke_cau_hoi;

-- Kiểm tra dữ liệu từ Materialized View sau khi làm mới
SELECT
    cau_hoi_id,
    ma_chu_de,
    muc_do_khai_bao,
    so_de_su_dung,
    so_luot_tra_loi,
    so_luot_dung,
    ty_le_dung_pct,
    muc_do_thuc_te_uoc_luong,
    kiem_tra_do_kho
FROM mv_thong_ke_cau_hoi
WHERE so_luot_tra_loi > 0
ORDER BY ty_le_dung_pct ASC, cau_hoi_id
LIMIT 15;
```

#### 7.3.4. `src/04_procedures.sql` — 3 thủ tục lưu trữ PL/pgSQL (CLO2)

```sql
-- ============================================================================
-- ĐỀ TÀI DT15: HỆ THỐNG THI TRẮC NGHIỆM TRỰC TUYẾN
-- Tệp: src/04_procedures.sql
-- Mục tiêu (CLO2): Xây dựng các thủ tục lưu trữ (Stored Procedures) PL/pgSQL
--   phục vụ nghiệp vụ sinh đề từ ma trận, nộp bài và chấm điểm tự động,
--   cùng sinh hàng loạt đề thi từ cùng một ma trận chuẩn.
-- Lưu ý thứ tự chạy: Chạy sau 01_schema.sql, 02_data.sql, 03_queries_views.sql
--   và TRƯỚC 05_functions.sql. Tệp chỉ định nghĩa PROCEDURE (không gọi CALL
--   trực tiếp ở cấp tệp).
-- ============================================================================

-- ============================================================================
-- 1. sp_tao_de_tu_ma_tran
-- Mục đích: Sinh 01 đề thi ngẫu nhiên hoàn chỉnh từ một ma trận đề đang hoạt động,
--   kiểm tra đủ số câu hỏi 'san_sang' theo từng ô (chủ đề, mức độ), chèn vào
--   bảng de_thi và de_thi_cau_hoi với thứ tự câu liên tục 1..N.
-- Quy tắc nghiệp vụ:
--   - Chỉ sinh đề từ ma trận tồn tại và có trạng thái 'hoat_dong'.
--   - Ma trận phải có ít nhất 1 dòng chi tiết trong chi_tiet_ma_tran.
--   - Ngân hàng câu hỏi phải có đủ câu 'san_sang' cho mọi ô (chủ đề, mức độ).
--   - Mã đề thi là duy nhất và các câu hỏi trong cùng đề không trùng lặp.
-- Tham số:
--   - IN    p_ma_tran_id      : ID ma trận đề nguồn
--   - IN    p_ma_de           : Mã đề thi mới (duy nhất, <= 30 ký tự)
--   - OUT   p_de_thi_id       : ID đề thi vừa tạo
--   - IN    p_ten_de_thi      : Tên đề thi (tùy chọn, mặc định tự ghép từ ma trận)
--   - INOUT p_tong_cau_da_tao : Tổng số câu đã tạo (mặc định 0, cộng dồn)
-- ============================================================================
DROP PROCEDURE IF EXISTS sp_tao_de_tu_ma_tran;

-- Tac gia: [Thanh vien nhom - CLO2]
CREATE OR REPLACE PROCEDURE sp_tao_de_tu_ma_tran(
    IN p_ma_tran_id INT,
    IN p_ma_de VARCHAR,
    OUT p_de_thi_id INT,
    IN p_ten_de_thi VARCHAR DEFAULT NULL,
    INOUT p_tong_cau_da_tao INT DEFAULT 0
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_ma_tran           RECORD;
    v_so_o_ma_tran      INT := 0;
    v_tong_cau_chi_tiet INT := 0;
    v_tong_diem_chi_tiet NUMERIC(5,2) := 0.00;
    v_so_cau_kha_dung   INT := 0;
    v_thu_tu            INT := 0;
    v_ma_de_chuan       VARCHAR(30);
    v_ten_de_chuan      VARCHAR(200);
    r_ct                RECORD;
    r_ch                RECORD;
BEGIN
    -- Kiểm tra tham số đầu vào bắt buộc
    IF p_ma_tran_id IS NULL THEN
        RAISE EXCEPTION 'Mã ma trận đề (p_ma_tran_id) không được để trống.';
    END IF;

    IF p_ma_de IS NULL OR btrim(p_ma_de) = '' THEN
        RAISE EXCEPTION 'Mã đề thi (p_ma_de) không được để trống.';
    END IF;

    IF char_length(btrim(p_ma_de)) > 30 THEN
        RAISE EXCEPTION 'Mã đề thi "%" vượt quá độ dài tối đa 30 ký tự.', btrim(p_ma_de);
    END IF;

    v_ma_de_chuan := btrim(p_ma_de);

    -- Kiểm tra ma trận đề tồn tại và đang ở trạng thái 'hoat_dong'
    SELECT ma_ky_thi, ten_ma_tran, tong_so_cau, thoi_gian_lam_bai, diem_toi_da, trang_thai
    INTO v_ma_tran
    FROM ma_tran_de
    WHERE ma_tran_id = p_ma_tran_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Không tìm thấy ma trận đề với ID = %.', p_ma_tran_id;
    END IF;

    IF v_ma_tran.trang_thai <> 'hoat_dong' THEN
        RAISE EXCEPTION 'Ma trận đề ID = % (%) đang có trạng thái "%", chỉ được phép sinh đề khi trạng thái là "hoat_dong".',
            p_ma_tran_id, v_ma_tran.ma_ky_thi, v_ma_tran.trang_thai;
    END IF;

    -- Kiểm tra ma trận có dòng chi tiết phân bổ câu hỏi
    SELECT
        COUNT(*),
        COALESCE(SUM(so_cau_hoi), 0),
        COALESCE(SUM(so_cau_hoi * diem_moi_cau), 0.00)
    INTO v_so_o_ma_tran, v_tong_cau_chi_tiet, v_tong_diem_chi_tiet
    FROM chi_tiet_ma_tran
    WHERE ma_tran_id = p_ma_tran_id;

    IF v_so_o_ma_tran = 0 OR v_tong_cau_chi_tiet <= 0 THEN
        RAISE EXCEPTION 'Ma trận đề ID = % (%) chưa có dòng chi tiết hợp lệ trong chi_tiet_ma_tran.',
            p_ma_tran_id, v_ma_tran.ma_ky_thi;
    END IF;

    -- Duyệt từng ô (chủ đề, mức độ) để kiểm tra đủ số câu hỏi 'san_sang' trước khi chèn
    FOR r_ct IN
        SELECT
            ct.chu_de_id,
            cd.ten_chu_de,
            ct.muc_do,
            ct.so_cau_hoi,
            ct.diem_moi_cau
        FROM chi_tiet_ma_tran ct
        JOIN chu_de cd ON cd.chu_de_id = ct.chu_de_id
        WHERE ct.ma_tran_id = p_ma_tran_id
        ORDER BY cd.thu_tu_hien_thi, ct.chu_de_id,
                 CASE ct.muc_do
                     WHEN 'de' THEN 1
                     WHEN 'trung_binh' THEN 2
                     ELSE 3
                 END
    LOOP
        SELECT COUNT(*)
        INTO v_so_cau_kha_dung
        FROM cau_hoi ch
        WHERE ch.chu_de_id = r_ct.chu_de_id
          AND ch.muc_do = r_ct.muc_do
          AND ch.trang_thai = 'san_sang';

        IF v_so_cau_kha_dung < r_ct.so_cau_hoi THEN
            RAISE EXCEPTION 'Không đủ câu hỏi sẵn sàng cho chủ đề "%" (ID=%) mức độ "%": yêu cầu % câu nhưng chỉ có % câu.',
                r_ct.ten_chu_de, r_ct.chu_de_id, r_ct.muc_do, r_ct.so_cau_hoi, v_so_cau_kha_dung;
        END IF;
    END LOOP;

    -- Chuẩn hóa tên đề thi và tạo bản ghi đầu đề (header) trong bảng de_thi
    v_ten_de_chuan := LEFT(
        COALESCE(NULLIF(btrim(p_ten_de_thi), ''), v_ma_tran.ten_ma_tran || ' - ' || v_ma_de_chuan),
        200
    );

    INSERT INTO de_thi (
        ma_de,
        ma_tran_id,
        ten_de_thi,
        tong_so_cau,
        thoi_gian_lam_bai,
        diem_toi_da,
        trang_thai
    )
    VALUES (
        v_ma_de_chuan,
        p_ma_tran_id,
        v_ten_de_chuan,
        v_tong_cau_chi_tiet,
        v_ma_tran.thoi_gian_lam_bai,
        CASE WHEN v_tong_diem_chi_tiet > 0 THEN v_tong_diem_chi_tiet ELSE v_ma_tran.diem_toi_da END,
        'san_sang'
    )
    RETURNING de_thi_id INTO p_de_thi_id;

    -- Chọn ngẫu nhiên câu hỏi cho từng ô ma trận và chèn vào de_thi_cau_hoi
    v_thu_tu := 0;
    FOR r_ct IN
        SELECT
            ct.chu_de_id,
            ct.muc_do,
            ct.so_cau_hoi,
            ct.diem_moi_cau
        FROM chi_tiet_ma_tran ct
        JOIN chu_de cd ON cd.chu_de_id = ct.chu_de_id
        WHERE ct.ma_tran_id = p_ma_tran_id
        ORDER BY cd.thu_tu_hien_thi, ct.chu_de_id,
                 CASE ct.muc_do
                     WHEN 'de' THEN 1
                     WHEN 'trung_binh' THEN 2
                     ELSE 3
                 END
    LOOP
        FOR r_ch IN
            SELECT ch.cau_hoi_id
            FROM cau_hoi ch
            WHERE ch.chu_de_id = r_ct.chu_de_id
              AND ch.muc_do = r_ct.muc_do
              AND ch.trang_thai = 'san_sang'
            ORDER BY random()
            LIMIT r_ct.so_cau_hoi
        LOOP
            v_thu_tu := v_thu_tu + 1;
            INSERT INTO de_thi_cau_hoi (de_thi_id, cau_hoi_id, thu_tu_cau, diem_cau)
            VALUES (p_de_thi_id, r_ch.cau_hoi_id, v_thu_tu, r_ct.diem_moi_cau);
        END LOOP;
    END LOOP;

    -- Cộng dồn tổng số câu hỏi đã tạo vào tham số INOUT
    p_tong_cau_da_tao := COALESCE(p_tong_cau_da_tao, 0) + v_thu_tu;
EXCEPTION
    WHEN unique_violation THEN
        RAISE EXCEPTION 'Vi phạm ràng buộc duy nhất: mã đề "%" đã tồn tại hoặc câu hỏi bị trùng trong đề.', p_ma_de;
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Lỗi khi tạo đề thi từ ma trận ID = %: %', p_ma_tran_id, SQLERRM;
END;
$$;


-- ============================================================================
-- 2. sp_nop_bai_va_cham_diem
-- Mục đích: Xử lý nộp bài (nếu đang ở trạng thái 'dang_lam') và chấm điểm tự động
--   cho một lượt làm bài thi của sinh viên.
-- Quy tắc nghiệp vụ:
--   - Chỉ cho phép chấm bài làm có trạng thái 'dang_lam' hoặc 'da_nop'.
--   - Bài làm đã ở trạng thái 'da_cham' hoặc 'huy' phải bị từ chối.
--   - Cập nhật dung_sai, diem_dat_duoc trên chi_tiet_bai_lam TRƯỚC khi chuyển
--     bai_lam.trang_thai sang 'da_cham' (tương thích trigger bảo vệ bài đã chấm)
--     và không thay đổi cột dap_an_chon.
--   - Quy đổi điểm về thang 10 để xếp loại đồng bộ với fn_quy_doi_xep_loai:
--     Xuat sac (>= 9.0), Gioi (>= 8.0), Kha (>= 6.5), Trung binh (>= 5.0), Yeu (< 5.0).
-- Tham số:
--   - IN  p_bai_lam_id : ID bài làm cần nộp và chấm điểm
--   - OUT p_tong_diem  : Tổng điểm đạt được
--   - OUT p_so_cau_dung: Tổng số câu trả lời đúng
--   - OUT p_xep_loai   : Xếp loại ('Xuat sac', 'Gioi', 'Kha', 'Trung binh', 'Yeu')
--   - IN  p_ghi_chu    : Ghi chú bổ sung (tùy chọn, mặc định NULL giữ nguyên ghi chú cũ)
-- ============================================================================
DROP PROCEDURE IF EXISTS sp_nop_bai_va_cham_diem;

-- Tac gia: [Thanh vien nhom - CLO2]
CREATE OR REPLACE PROCEDURE sp_nop_bai_va_cham_diem(
    IN p_bai_lam_id INT,
    OUT p_tong_diem NUMERIC,
    OUT p_so_cau_dung INT,
    OUT p_xep_loai VARCHAR,
    IN p_ghi_chu TEXT DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_bai_lam       RECORD;
    v_diem_quy_doi  NUMERIC(6,2) := 0.00;
    v_thoi_gian_nop TIMESTAMPTZ;
BEGIN
    IF p_bai_lam_id IS NULL THEN
        RAISE EXCEPTION 'Mã bài làm (p_bai_lam_id) không được để trống.';
    END IF;

    -- Lấy thông tin bài làm và thang điểm tối đa của đề thi
    SELECT
        bl.bai_lam_id,
        bl.de_thi_id,
        bl.trang_thai,
        bl.thoi_gian_bat_dau,
        bl.thoi_gian_nop,
        bl.ghi_chu,
        dt.diem_toi_da
    INTO v_bai_lam
    FROM bai_lam bl
    JOIN de_thi dt ON dt.de_thi_id = bl.de_thi_id
    WHERE bl.bai_lam_id = p_bai_lam_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Không tìm thấy bài làm với ID = %.', p_bai_lam_id;
    END IF;

    IF v_bai_lam.trang_thai NOT IN ('dang_lam', 'da_nop') THEN
        RAISE EXCEPTION 'Bài làm ID = % đang ở trạng thái "%", không thể nộp bài hoặc chấm điểm lại.',
            p_bai_lam_id, v_bai_lam.trang_thai;
    END IF;

    -- BƯỚC 1: Cập nhật dung_sai và diem_dat_duoc trên chi_tiet_bai_lam TRƯỚC khi
    -- chuyển bai_lam.trang_thai sang 'da_cham' (không đụng tới dap_an_chon)
    UPDATE chi_tiet_bai_lam ctbl
    SET
        dung_sai = (ctbl.dap_an_chon IS NOT NULL AND ctbl.dap_an_chon = ch.dap_an_dung),
        diem_dat_duoc = CASE
            WHEN ctbl.dap_an_chon IS NOT NULL AND ctbl.dap_an_chon = ch.dap_an_dung
                THEN dtch.diem_cau
            ELSE 0.00
        END
    FROM de_thi_cau_hoi dtch
    JOIN cau_hoi ch ON ch.cau_hoi_id = dtch.cau_hoi_id
    WHERE ctbl.bai_lam_id = p_bai_lam_id
      AND dtch.de_thi_id = v_bai_lam.de_thi_id
      AND dtch.cau_hoi_id = ctbl.cau_hoi_id;

    -- BƯỚC 2: Tổng hợp tổng điểm và số câu đúng
    SELECT
        COALESCE(SUM(ctbl.diem_dat_duoc), 0.00),
        COALESCE(COUNT(*) FILTER (WHERE ctbl.dung_sai IS TRUE), 0)::INT
    INTO p_tong_diem, p_so_cau_dung
    FROM chi_tiet_bai_lam ctbl
    WHERE ctbl.bai_lam_id = p_bai_lam_id;

    -- BƯỚC 3: Cập nhật thông tin tổng kết và chuyển trạng thái bài làm sang 'da_cham'
    v_thoi_gian_nop := COALESCE(v_bai_lam.thoi_gian_nop, GREATEST(NOW(), v_bai_lam.thoi_gian_bat_dau));

    UPDATE bai_lam
    SET
        thoi_gian_nop = v_thoi_gian_nop,
        tong_diem     = p_tong_diem,
        so_cau_dung   = p_so_cau_dung,
        trang_thai    = 'da_cham',
        ghi_chu       = COALESCE(p_ghi_chu, ghi_chu)
    WHERE bai_lam_id = p_bai_lam_id;

    -- BƯỚC 4: Quy đổi điểm về thang 10 và xác định xếp loại
    IF v_bai_lam.diem_toi_da > 0 THEN
        v_diem_quy_doi := ROUND((p_tong_diem / v_bai_lam.diem_toi_da) * 10.0, 2);
    ELSE
        v_diem_quy_doi := 0.00;
    END IF;

    IF v_diem_quy_doi >= 9.00 THEN
        p_xep_loai := 'Xuat sac';
    ELSIF v_diem_quy_doi >= 8.00 THEN
        p_xep_loai := 'Gioi';
    ELSIF v_diem_quy_doi >= 6.50 THEN
        p_xep_loai := 'Kha';
    ELSIF v_diem_quy_doi >= 5.00 THEN
        p_xep_loai := 'Trung binh';
    ELSE
        p_xep_loai := 'Yeu';
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Lỗi khi nộp bài và chấm điểm cho bài làm ID = %: %', p_bai_lam_id, SQLERRM;
END;
$$;


-- ============================================================================
-- 3. sp_tao_hang_loat_de_thi
-- Mục đích: Sinh hàng loạt N đề thi độc lập (mặc định 5 đề) từ cùng một ma trận đề,
--   phục vụ chứng minh khả năng sinh 5 đề khác nhau nhưng khớp đúng ma trận (DT15).
-- Quy tắc nghiệp vụ:
--   - Số lượng đề cần tạo phải nằm trong khoảng 1..50.
--   - Tiền tố mã đề không được rỗng và tổng độ dài sau khi gắn hậu tố _01.._50 <= 30.
--   - Gọi lặp sp_tao_de_tu_ma_tran cho từng đề; nếu bất kỳ đề nào lỗi sẽ hoàn tác.
-- Tham số:
--   - IN  p_ma_tran_id    : ID ma trận đề nguồn
--   - IN  p_tien_to_ma_de : Tiền tố mã đề (vd: 'DE_GK_AUTO' -> 'DE_GK_AUTO_01'..)
--   - OUT p_so_de_da_tao  : Số đề thi đã tạo thành công
--   - IN  p_so_luong      : Số lượng đề cần tạo (mặc định 5, hợp lệ 1..50)
-- ============================================================================
DROP PROCEDURE IF EXISTS sp_tao_hang_loat_de_thi;

-- Tac gia: [Thanh vien nhom - CLO2]
CREATE OR REPLACE PROCEDURE sp_tao_hang_loat_de_thi(
    IN p_ma_tran_id INT,
    IN p_tien_to_ma_de VARCHAR,
    OUT p_so_de_da_tao INT,
    IN p_so_luong INT DEFAULT 5
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_tien_to   VARCHAR(30);
    v_ma_de     VARCHAR(30);
    v_ten_de    VARCHAR(200);
    v_de_thi_id INT;
    v_tong_cau  INT := 0;
    v_i         INT;
BEGIN
    p_so_de_da_tao := 0;

    IF p_ma_tran_id IS NULL THEN
        RAISE EXCEPTION 'Mã ma trận đề (p_ma_tran_id) không được để trống.';
    END IF;

    IF p_tien_to_ma_de IS NULL OR btrim(p_tien_to_ma_de) = '' THEN
        RAISE EXCEPTION 'Tiền tố mã đề (p_tien_to_ma_de) không được để trống.';
    END IF;

    IF p_so_luong IS NULL OR NOT (p_so_luong BETWEEN 1 AND 50) THEN
        RAISE EXCEPTION 'Số lượng đề cần tạo (%) không hợp lệ, chỉ cho phép trong khoảng 1 đến 50.', p_so_luong;
    END IF;

    IF char_length(btrim(p_tien_to_ma_de)) > 27 THEN
        RAISE EXCEPTION 'Tiền tố mã đề "%" quá dài (tối đa 27 ký tự để ghép hậu tố _01.._50).', btrim(p_tien_to_ma_de);
    END IF;

    v_tien_to := btrim(p_tien_to_ma_de);

    -- Vòng lặp FOR sinh lần lượt từng đề thi từ cùng một ma trận
    FOR v_i IN 1..p_so_luong LOOP
        v_ma_de := v_tien_to || '_' || lpad(v_i::TEXT, 2, '0');
        v_ten_de := 'Đề thi tự động #' || v_i || ' (' || v_ma_de || ')';
        v_de_thi_id := NULL;
        v_tong_cau := 0;

        CALL sp_tao_de_tu_ma_tran(
            p_ma_tran_id,
            v_ma_de,
            v_de_thi_id,
            v_ten_de,
            v_tong_cau
        );

        p_so_de_da_tao := p_so_de_da_tao + 1;
    END LOOP;
EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Lỗi khi tạo hàng loạt đề thi (ma_tran_id = %, đã xử lý %/% đề): %',
            p_ma_tran_id, COALESCE(p_so_de_da_tao, 0), COALESCE(p_so_luong, 0), SQLERRM;
END;
$$;
```

#### 7.3.5. `src/05_functions.sql` — 4 hàm người dùng định nghĩa: VOLATILE / STABLE / IMMUTABLE (CLO3 & DT15)

```sql
-- ============================================================================
-- ĐỀ TÀI DT15: HỆ THỐNG THI TRẮC NGHIỆM TRỰC TUYẾN
-- Tệp: src/05_functions.sql
-- Mục tiêu (CLO3 - Trọng tâm DT15): Xây dựng các hàm người dùng định nghĩa
--   (User-Defined Functions) bằng PL/pgSQL gồm cả hàm trả về giá trị vô hướng
--   (scalar) và hàm trả về bảng (RETURNS TABLE), khai báo chính xác mức độ
--   biến động (VOLATILE / STABLE / IMMUTABLE) kèm giải thích lý do lựa chọn.
-- Điều kiện tiên quyết: Chạy sau 01_schema.sql và 02_data.sql.
-- ============================================================================

-- ============================================================================
-- 1. HÀM fn_sinh_de_theo_ma_tran(p_ma_tran_id INT)
--    Mục đích: Sinh danh sách câu hỏi ngẫu nhiên theo đúng cơ cấu (chủ đề,
--              mức độ, số lượng, điểm mỗi câu) của một ma trận đề hoạt động.
--    Quy tắc nghiệp vụ:
--      - R3, R5: Kiểm tra ma trận đề hoạt động và đủ câu hỏi 'san_sang' ở từng ô.
--      - R6: Mỗi câu hỏi trong đề được chọn ngẫu nhiên, không trùng lặp.
--    Giải thích mức độ biến động (VOLATILE):
--      Hàm BẮT BUỘC khai báo VOLATILE vì bên trong sử dụng hàm ngẫu nhiên
--      ORDER BY random() để xáo trộn và chọn câu hỏi. Với cùng một tham số
--      p_ma_tran_id, mỗi lần gọi hàm phải trả về một tập câu hỏi khác nhau;
--      nếu khai báo STABLE hoặc IMMUTABLE, PostgreSQL có thể cache/tối ưu hóa
--      và trả về kết quả lặp lại hoặc không nhất quán giữa các lần gọi.
-- ============================================================================
-- Tac gia: [Thanh vien nhom - CLO3]
CREATE OR REPLACE FUNCTION fn_sinh_de_theo_ma_tran(p_ma_tran_id INT)
RETURNS TABLE (
    thu_tu_cau  INT,
    cau_hoi_id  INT,
    chu_de_id   INT,
    muc_do      VARCHAR,
    diem_cau    NUMERIC
)
LANGUAGE plpgsql
VOLATILE
AS $fn$
DECLARE
    v_trang_thai    VARCHAR(20);
    v_ten_ma_tran   VARCHAR(150);
    v_so_o_ma_tran  INT;
    v_available     INT;
    r               RECORD;
BEGIN
    -- Kiểm tra tham số đầu vào
    IF p_ma_tran_id IS NULL THEN
        RAISE EXCEPTION 'Ma tran de (p_ma_tran_id) khong duoc de trong.';
    END IF;

    -- Kiểm tra sự tồn tại và trạng thái của ma trận đề
    SELECT mt.trang_thai, mt.ten_ma_tran
    INTO v_trang_thai, v_ten_ma_tran
    FROM ma_tran_de mt
    WHERE mt.ma_tran_id = p_ma_tran_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Ma tran de ID % khong ton tai.', p_ma_tran_id;
    END IF;

    IF v_trang_thai <> 'hoat_dong' THEN
        RAISE EXCEPTION
            'Ma tran de ID % ("%") dang o trang thai "%", khong the sinh de.',
            p_ma_tran_id, v_ten_ma_tran, v_trang_thai;
    END IF;

    -- Kiểm tra ma trận có ít nhất một ô chi tiết trong chi_tiet_ma_tran
    SELECT COUNT(*)
    INTO v_so_o_ma_tran
    FROM chi_tiet_ma_tran ct
    WHERE ct.ma_tran_id = p_ma_tran_id;

    IF v_so_o_ma_tran = 0 THEN
        RAISE EXCEPTION
            'Ma tran de ID % ("%") chua co chi tiet phan bo cau hoi trong chi_tiet_ma_tran.',
            p_ma_tran_id, v_ten_ma_tran;
    END IF;

    -- Kiểm tra đủ số lượng câu hỏi 'san_sang' cho từng ô (chu_de_id, muc_do)
    FOR r IN
        SELECT
            ct.chu_de_id,
            cd.ten_chu_de,
            ct.muc_do,
            ct.so_cau_hoi
        FROM chi_tiet_ma_tran ct
        JOIN chu_de cd ON cd.chu_de_id = ct.chu_de_id
        WHERE ct.ma_tran_id = p_ma_tran_id
        ORDER BY cd.thu_tu_hien_thi, ct.chu_de_id, ct.muc_do
    LOOP
        SELECT COUNT(*)
        INTO v_available
        FROM cau_hoi ch
        WHERE ch.chu_de_id = r.chu_de_id
          AND ch.muc_do = r.muc_do
          AND ch.trang_thai = 'san_sang';

        IF v_available < r.so_cau_hoi THEN
            RAISE EXCEPTION
                'Khong du cau hoi san sang cho chu de "%" (ID=%) - muc do "%": yeu cau %, hien co %.',
                r.ten_chu_de, r.chu_de_id, r.muc_do, r.so_cau_hoi, v_available;
        END IF;
    END LOOP;

    -- Lấy ngẫu nhiên đúng so_cau_hoi cho từng ô ma trận bằng hàm cửa sổ ROW_NUMBER()
    -- và đánh số thứ tự câu 1..N cho đề thi sinh ra
    RETURN QUERY
    WITH cau_hoi_ngau_nhien AS (
        SELECT
            ch.cau_hoi_id                                       AS q_id,
            ch.chu_de_id                                        AS topic_id,
            ch.muc_do                                           AS diff_level,
            ct.diem_moi_cau                                     AS q_score,
            ct.so_cau_hoi                                       AS req_count,
            ROW_NUMBER() OVER (
                PARTITION BY ct.chu_de_id, ct.muc_do
                ORDER BY random()
            )                                                   AS stt_trong_o
        FROM chi_tiet_ma_tran ct
        JOIN cau_hoi ch
          ON ch.chu_de_id = ct.chu_de_id
         AND ch.muc_do = ct.muc_do
         AND ch.trang_thai = 'san_sang'
        WHERE ct.ma_tran_id = p_ma_tran_id
    ),
    cau_hoi_duoc_chon AS (
        SELECT
            (ROW_NUMBER() OVER (ORDER BY random()))::INT        AS stt_de,
            q.q_id::INT                                         AS q_id,
            q.topic_id::INT                                     AS topic_id,
            q.diff_level::VARCHAR                               AS diff_level,
            q.q_score::NUMERIC                                  AS q_score
        FROM cau_hoi_ngau_nhien q
        WHERE q.stt_trong_o <= q.req_count
    )
    SELECT
        s.stt_de,
        s.q_id,
        s.topic_id,
        s.diff_level,
        s.q_score
    FROM cau_hoi_duoc_chon s
    ORDER BY s.stt_de;
END;
$fn$;

COMMENT ON FUNCTION fn_sinh_de_theo_ma_tran(INT) IS
    'Sinh danh sách câu hỏi ngẫu nhiên theo ma trận đề (VOLATILE do dùng random())';


-- ============================================================================
-- 2. HÀM fn_cham_diem_bai_lam(p_bai_lam_id INT)
--    Mục đích: Tính tổng điểm đạt được của một bài làm dựa trên đáp án thí sinh
--              đã chọn, đối chiếu đáp án đúng và thang điểm từng câu trong đề.
--    Quy tắc nghiệp vụ:
--      - R11: Chấm điểm chính xác bằng cách đối chiếu dap_an_chon với dap_an_dung
--             và cộng diem_cau tương ứng của đề thi.
--    Giải thích mức độ biến động (STABLE):
--      Hàm khai báo STABLE vì chỉ thực hiện truy vấn đọc dữ liệu từ các bảng
--      bai_lam, chi_tiet_bai_lam, de_thi_cau_hoi và cau_hoi, không sửa đổi
--      dữ liệu và không chứa hàm ngẫu nhiên. Trong cùng một câu lệnh hoặc
--      giao dịch, lời gọi lặp lại với cùng p_bai_lam_id luôn cho kết quả nhất
--      quán; tuy nhiên không thể dùng IMMUTABLE vì kết quả phụ thuộc dữ liệu
--      trong bảng và có thể thay đổi giữa các giao dịch khác nhau.
-- ============================================================================
-- Tac gia: [Thanh vien nhom - CLO3]
CREATE OR REPLACE FUNCTION fn_cham_diem_bai_lam(p_bai_lam_id INT)
RETURNS NUMERIC(6,2)
LANGUAGE plpgsql
STABLE
AS $fn$
DECLARE
    v_de_thi_id INT;
    v_tong_diem NUMERIC(6,2);
BEGIN
    IF p_bai_lam_id IS NULL THEN
        RAISE EXCEPTION 'Ma bai lam (p_bai_lam_id) khong duoc de trong.';
    END IF;

    -- Kiểm tra bài làm có tồn tại trong bảng bai_lam không
    SELECT bl.de_thi_id
    INTO v_de_thi_id
    FROM bai_lam bl
    WHERE bl.bai_lam_id = p_bai_lam_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Bai lam ID % khong ton tai.', p_bai_lam_id;
    END IF;

    -- Tổng hợp điểm các câu trả lời đúng; trả về 0.00 nếu không có câu nào đúng
    SELECT COALESCE(SUM(dtch.diem_cau), 0.00)::NUMERIC(6,2)
    INTO v_tong_diem
    FROM chi_tiet_bai_lam ctbl
    JOIN de_thi_cau_hoi dtch
      ON dtch.de_thi_id = v_de_thi_id
     AND dtch.cau_hoi_id = ctbl.cau_hoi_id
    JOIN cau_hoi ch
      ON ch.cau_hoi_id = ctbl.cau_hoi_id
    WHERE ctbl.bai_lam_id = p_bai_lam_id
      AND ctbl.dap_an_chon = ch.dap_an_dung;

    RETURN v_tong_diem;
END;
$fn$;

COMMENT ON FUNCTION fn_cham_diem_bai_lam(INT) IS
    'Tính tổng điểm một bài làm từ chi tiết trả lời và đáp án đúng (STABLE)';


-- ============================================================================
-- 3. HÀM fn_thong_ke_ty_le_dung_cau_hoi(p_chu_de_id INT DEFAULT NULL)
--    Mục đích: Thống kê số lượt trả lời, số lượt đúng và tỷ lệ đúng (%) của
--              từng câu hỏi trên các bài làm đã nộp/chấm; có thể lọc theo chủ đề.
--    Quy tắc nghiệp vụ:
--      - R12: Thống kê trên các lượt thi đã nộp/chấm ('da_nop', 'da_cham'),
--             loại bỏ bài 'dang_lam' và 'huy' để tránh sai lệch dữ liệu.
--    Giải thích mức độ biến động (STABLE):
--      Hàm khai báo STABLE vì thực hiện phép tổng hợp chỉ đọc (read-only
--      aggregation) trên dữ liệu bảng tại thời điểm truy vấn. Kết quả ổn định
--      trong phạm vi một câu lệnh SQL hoặc giao dịch nhưng thay đổi khi có thêm
--      bài làm mới được nộp/chấm, nên STABLE là mức chính xác nhất.
-- ============================================================================
-- Tac gia: [Thanh vien nhom - CLO3]
CREATE OR REPLACE FUNCTION fn_thong_ke_ty_le_dung_cau_hoi(
    p_chu_de_id INT DEFAULT NULL
)
RETURNS TABLE (
    cau_hoi_id      INT,
    ma_chu_de       VARCHAR,
    ten_chu_de      VARCHAR,
    muc_do          VARCHAR,
    so_luot_tra_loi BIGINT,
    so_luot_dung    BIGINT,
    ty_le_dung_pct  NUMERIC(5,2)
)
LANGUAGE plpgsql
STABLE
AS $fn$
BEGIN
    -- Nếu truyền p_chu_de_id thì bắt buộc phải tồn tại trong bảng chu_de
    IF p_chu_de_id IS NOT NULL THEN
        IF NOT EXISTS (
            SELECT 1
            FROM chu_de cd
            WHERE cd.chu_de_id = p_chu_de_id
        ) THEN
            RAISE EXCEPTION 'Chu de ID % khong ton tai.', p_chu_de_id;
        END IF;
    END IF;

    RETURN QUERY
    WITH thong_ke_tra_loi AS (
        SELECT
            ctbl.cau_hoi_id                                                     AS q_id,
            COUNT(*)::BIGINT                                                    AS tong_luot,
            COUNT(*) FILTER (WHERE ctbl.dap_an_chon = ch_in.dap_an_dung)::BIGINT AS dung_luot
        FROM chi_tiet_bai_lam ctbl
        JOIN bai_lam bl
          ON bl.bai_lam_id = ctbl.bai_lam_id
        JOIN cau_hoi ch_in
          ON ch_in.cau_hoi_id = ctbl.cau_hoi_id
        WHERE bl.trang_thai IN ('da_nop', 'da_cham')
          AND (p_chu_de_id IS NULL OR ch_in.chu_de_id = p_chu_de_id)
        GROUP BY ctbl.cau_hoi_id
    )
    SELECT
        ch.cau_hoi_id::INT,
        cd.ma_chu_de::VARCHAR,
        cd.ten_chu_de::VARCHAR,
        ch.muc_do::VARCHAR,
        COALESCE(tk.tong_luot, 0)::BIGINT,
        COALESCE(tk.dung_luot, 0)::BIGINT,
        CASE
            WHEN COALESCE(tk.tong_luot, 0) = 0 THEN 0.00::NUMERIC(5,2)
            ELSE ROUND((tk.dung_luot::NUMERIC * 100.0) / tk.tong_luot::NUMERIC, 2)::NUMERIC(5,2)
        END
    FROM cau_hoi ch
    JOIN chu_de cd
      ON cd.chu_de_id = ch.chu_de_id
    LEFT JOIN thong_ke_tra_loi tk
      ON tk.q_id = ch.cau_hoi_id
    WHERE p_chu_de_id IS NULL OR ch.chu_de_id = p_chu_de_id
    ORDER BY cd.thu_tu_hien_thi, ch.cau_hoi_id;
END;
$fn$;

COMMENT ON FUNCTION fn_thong_ke_ty_le_dung_cau_hoi(INT) IS
    'Thống kê lượt trả lời, lượt đúng và tỷ lệ đúng (%) theo từng câu hỏi (STABLE)';


-- ============================================================================
-- 4. HÀM fn_quy_doi_xep_loai(p_diem NUMERIC, p_diem_toi_da NUMERIC DEFAULT 10.00)
--    Mục đích: Quy đổi điểm thi từ thang điểm bất kỳ về thang 10 và trả về
--              mức xếp loại học lực tiếng Việt tương ứng.
--    Quy tắc nghiệp vụ:
--      - R12: Chuẩn hóa điểm thi hợp lệ (0 <= p_diem <= p_diem_toi_da, p_diem_toi_da > 0)
--             về thang 10 để xếp loại: >=9.00 Xuat sac, >=8.00 Gioi, >=6.50 Kha,
--             >=5.00 Trung binh, <5.00 Yeu.
--    Giải thích mức độ biến động (IMMUTABLE):
--      Hàm khai báo IMMUTABLE vì kết quả tính toán chỉ phụ thuộc thuần túy vào
--      hai tham số đầu vào (p_diem, p_diem_toi_da), hoàn toàn không truy vấn hay
--      phụ thuộc vào trạng thái bảng trong CSDL, thời gian hệ thống hay biến môi
--      trường. Với cùng cặp đầu vào, hàm luôn trả về đúng một chuỗi xếp loại,
--      giúp bộ tối ưu PostgreSQL thực hiện constant-folding hoặc dùng trong index.
-- ============================================================================
-- Tac gia: [Thanh vien nhom - CLO3]
CREATE OR REPLACE FUNCTION fn_quy_doi_xep_loai(
    p_diem          NUMERIC,
    p_diem_toi_da   NUMERIC DEFAULT 10.00
)
RETURNS VARCHAR(30)
LANGUAGE plpgsql
IMMUTABLE
AS $fn$
DECLARE
    v_diem_he_10 NUMERIC(5,2);
BEGIN
    IF p_diem IS NULL OR p_diem_toi_da IS NULL THEN
        RAISE EXCEPTION 'Diem (p_diem) va diem toi da (p_diem_toi_da) khong duoc de trong.';
    END IF;

    IF p_diem_toi_da <= 0 THEN
        RAISE EXCEPTION 'Diem toi da (%) phai lon hon 0.', p_diem_toi_da;
    END IF;

    IF p_diem < 0 OR p_diem > p_diem_toi_da THEN
        RAISE EXCEPTION
            'Diem (%) khong hop le: phai nam trong khoang [0, %].',
            p_diem, p_diem_toi_da;
    END IF;

    -- Quy đổi về thang điểm 10 làm tròn 2 chữ số thập phân
    v_diem_he_10 := ROUND((p_diem / p_diem_toi_da) * 10.00, 2);

    IF v_diem_he_10 >= 9.00 THEN
        RETURN 'Xuat sac';
    ELSIF v_diem_he_10 >= 8.00 THEN
        RETURN 'Gioi';
    ELSIF v_diem_he_10 >= 6.50 THEN
        RETURN 'Kha';
    ELSIF v_diem_he_10 >= 5.00 THEN
        RETURN 'Trung binh';
    ELSE
        RETURN 'Yeu';
    END IF;
END;
$fn$;

COMMENT ON FUNCTION fn_quy_doi_xep_loai(NUMERIC, NUMERIC) IS
    'Quy đổi điểm về thang 10 và xếp loại học lực (IMMUTABLE - hàm thuần túy)';
```

#### 7.3.6. `src/06_triggers.sql` — 3 Trigger & Trigger Function bảo vệ toàn vẹn nghiệp vụ (CLO4)

```sql
-- ============================================================================
-- DE TAI DT15: HE THONG THI TRAC NGHIEM TRUC TUYEN
-- Tep: src/06_triggers.sql
-- Muc tieu (CLO4): Cai dat cac Trigger va Trigger Function dam bao toan ven
--   du lieu nghiep vu (kiem tra trang thai bai lam, bao ve ngan hang cau hoi,
--   tu dong dong bo so cau va tong diem de thi), bao phu INSERT/UPDATE/DELETE,
--   BEFORE/AFTER, su dung bien OLD/NEW va tranh de quy vo han.
-- ============================================================================

-- ============================================================================
-- 1. TRIGGER 1: Kiem tra hop le chi tiet bai lam (BEFORE INSERT/UPDATE/DELETE)
--    - Ngan moi thao tac INSERT/UPDATE/DELETE khi bai lam da o trang thai
--      'da_cham' hoac 'huy'.
--    - Khi bai lam o trang thai 'da_nop': chan INSERT/DELETE va chan sinh vien
--      sua dap_an_chon / cau_hoi_id / bai_lam_id, nhung cho phep UPDATE cot
--      ket qua (dung_sai, diem_dat_duoc) de sp_nop_bai_va_cham_diem cham diem
--      truoc khi chuyen trang thai bai_lam sang 'da_cham'.
--    - Khi INSERT hoac UPDATE doi cau_hoi_id/bai_lam_id: bat buoc cau hoi phai
--      nam trong danh sach cau hoi cua de thi thuoc bai lam do.
-- ============================================================================
-- Tac gia: [Thanh vien nhom - CLO4]
CREATE OR REPLACE FUNCTION fn_trg_kiem_tra_chi_tiet_bai_lam()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_bai_lam_id        INT;
    v_trang_thai        VARCHAR(20);
    v_de_thi_id         INT;
    v_old_trang_thai    VARCHAR(20);
    v_can_kiem_tra_ch   BOOLEAN := FALSE;
BEGIN
    IF TG_OP = 'DELETE' THEN
        v_bai_lam_id := OLD.bai_lam_id;
    ELSE
        v_bai_lam_id := NEW.bai_lam_id;
    END IF;

    SELECT trang_thai, de_thi_id
    INTO v_trang_thai, v_de_thi_id
    FROM bai_lam
    WHERE bai_lam_id = v_bai_lam_id;

    -- Cho phep ON DELETE CASCADE khi ban ghi cha bai_lam da bi xoa
    IF NOT FOUND THEN
        IF TG_OP = 'DELETE' THEN
            RETURN OLD;
        END IF;
        RAISE EXCEPTION 'Khong tim thay bai lam ID=%!', v_bai_lam_id;
    END IF;

    -- Neu UPDATE doi bai_lam_id, kiem tra ca bai lam cu khong bi khoa
    IF TG_OP = 'UPDATE' THEN
        IF NEW.bai_lam_id IS DISTINCT FROM OLD.bai_lam_id THEN
            SELECT trang_thai
            INTO v_old_trang_thai
            FROM bai_lam
            WHERE bai_lam_id = OLD.bai_lam_id;

            IF v_old_trang_thai IN ('da_cham', 'huy', 'da_nop') THEN
                RAISE EXCEPTION 'Khong the chuyen chi tiet tu bai lam ID=% dang o trang thai ''%''!',
                    OLD.bai_lam_id, v_old_trang_thai;
            END IF;
        END IF;
    END IF;

    -- Chan moi thay doi khi bai lam da cham hoac da huy
    IF v_trang_thai IN ('da_cham', 'huy') THEN
        RAISE EXCEPTION 'Khong the % chi tiet bai lam ID=% vi bai lam dang o trang thai ''%''!',
            TG_OP, v_bai_lam_id, v_trang_thai;
    END IF;

    -- Khi bai lam da nop, chi cho phep cap nhat thong tin cham diem (dung_sai, diem_dat_duoc)
    IF v_trang_thai = 'da_nop' THEN
        IF TG_OP IN ('INSERT', 'DELETE') THEN
            RAISE EXCEPTION 'Khong the % chi tiet bai lam ID=% vi bai lam da nop (trang thai ''da_nop'')!',
                TG_OP, v_bai_lam_id;
        END IF;

        IF TG_OP = 'UPDATE' THEN
            IF NEW.dap_an_chon IS DISTINCT FROM OLD.dap_an_chon
               OR NEW.cau_hoi_id IS DISTINCT FROM OLD.cau_hoi_id
               OR NEW.bai_lam_id IS DISTINCT FROM OLD.bai_lam_id THEN
                RAISE EXCEPTION 'Bai lam ID=% da nop, khong duoc thay doi dap an da chon hoac cau hoi!',
                    v_bai_lam_id;
            END IF;
        END IF;
    END IF;

    -- Xac dinh xem co can kiem tra cau hoi thuoc de thi hay khong
    IF TG_OP = 'INSERT' THEN
        v_can_kiem_tra_ch := TRUE;
    ELSIF TG_OP = 'UPDATE' THEN
        IF NEW.cau_hoi_id IS DISTINCT FROM OLD.cau_hoi_id
           OR NEW.bai_lam_id IS DISTINCT FROM OLD.bai_lam_id THEN
            v_can_kiem_tra_ch := TRUE;
        END IF;
    END IF;

    IF v_can_kiem_tra_ch THEN
        IF NOT EXISTS (
            SELECT 1
            FROM de_thi_cau_hoi dtch
            WHERE dtch.de_thi_id = v_de_thi_id
              AND dtch.cau_hoi_id = NEW.cau_hoi_id
        ) THEN
            RAISE EXCEPTION 'Cau hoi ID=% khong thuoc de thi ID=% cua bai lam ID=%!',
                NEW.cau_hoi_id, v_de_thi_id, v_bai_lam_id;
        END IF;
    END IF;

    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_kiem_tra_chi_tiet_bai_lam ON chi_tiet_bai_lam;

-- Tac gia: [Thanh vien nhom - CLO4]
CREATE TRIGGER trg_kiem_tra_chi_tiet_bai_lam
BEFORE INSERT OR UPDATE OR DELETE ON chi_tiet_bai_lam
FOR EACH ROW
EXECUTE FUNCTION fn_trg_kiem_tra_chi_tiet_bai_lam();


-- ============================================================================
-- 2. TRIGGER 2: Bao ve cau hoi da su dung & tu dong cap nhat ngay_cap_nhat
--    (BEFORE UPDATE OR DELETE tren cau_hoi)
--    - Su dung OLD va NEW de bao ve tinh toan ven lich su de thi/bai lam:
--      + Chan DELETE neu cau hoi da co trong de_thi_cau_hoi hoac chi_tiet_bai_lam.
--      + Chan UPDATE cac cot anh huong ket qua cham/ma tran (dap_an_dung,
--        chu_de_id, muc_do) neu cau hoi da duoc su dung.
--      + Tu dong gan NEW.ngay_cap_nhat := NOW() cho moi lenh UPDATE hop le
--        (gan truc tiep tren NEW trong BEFORE trigger nen khong gay de quy).
-- ============================================================================
-- Tac gia: [Thanh vien nhom - CLO4]
CREATE OR REPLACE FUNCTION fn_trg_bao_ve_cau_hoi()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_da_su_dung BOOLEAN;
BEGIN
    v_da_su_dung := EXISTS (
        SELECT 1 FROM de_thi_cau_hoi dtch WHERE dtch.cau_hoi_id = OLD.cau_hoi_id
    ) OR EXISTS (
        SELECT 1 FROM chi_tiet_bai_lam ctbl WHERE ctbl.cau_hoi_id = OLD.cau_hoi_id
    );

    IF TG_OP = 'DELETE' THEN
        IF v_da_su_dung THEN
            RAISE EXCEPTION 'Khong the xoa cau hoi ID=% vi da duoc su dung trong de thi hoac bai lam!',
                OLD.cau_hoi_id;
        END IF;
        RETURN OLD;
    ELSIF TG_OP = 'UPDATE' THEN
        IF v_da_su_dung THEN
            IF NEW.dap_an_dung IS DISTINCT FROM OLD.dap_an_dung
               OR NEW.chu_de_id IS DISTINCT FROM OLD.chu_de_id
               OR NEW.muc_do IS DISTINCT FROM OLD.muc_do THEN
                RAISE EXCEPTION 'Khong the thay doi dap_an_dung, chu_de_id hoac muc_do cua cau hoi ID=% vi da duoc su dung trong de thi hoac bai lam!',
                    OLD.cau_hoi_id;
            END IF;
        END IF;

        NEW.ngay_cap_nhat := NOW();
        RETURN NEW;
    END IF;

    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS trg_bao_ve_cau_hoi ON cau_hoi;

-- Tac gia: [Thanh vien nhom - CLO4]
CREATE TRIGGER trg_bao_ve_cau_hoi
BEFORE UPDATE OR DELETE ON cau_hoi
FOR EACH ROW
EXECUTE FUNCTION fn_trg_bao_ve_cau_hoi();


-- ============================================================================
-- 3. TRIGGER 3: Dong bo tong_so_cau va diem_toi_da cua de_thi
--    (AFTER INSERT OR UPDATE OR DELETE tren de_thi_cau_hoi)
--    - Tinh lai COUNT(*) va COALESCE(SUM(diem_cau), 0.00) theo de_thi_id.
--    - Chi cap nhat de_thi khi v_tong_cau > 0 de tranh vi pham rang buoc
--      CHECK (tong_so_cau > 0) khi xoa toan bo de_thi qua ON DELETE CASCADE.
--    - Khong gay de quy vo han vi chi UPDATE bang de_thi (khong tac dong lai
--      bang de_thi_cau_hoi) va bo qua UPDATE neu gia tri khong doi.
-- ============================================================================
-- Tac gia: [Thanh vien nhom - CLO4]
CREATE OR REPLACE FUNCTION fn_trg_dong_bo_de_thi()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_new_de_thi_id INT;
    v_old_de_thi_id INT;
    v_de_thi_id     INT;
    v_tong_cau      INT;
    v_tong_diem     NUMERIC(5,2);
BEGIN
    IF TG_OP IN ('INSERT', 'UPDATE') THEN
        v_new_de_thi_id := NEW.de_thi_id;
    END IF;

    IF TG_OP IN ('DELETE', 'UPDATE') THEN
        v_old_de_thi_id := OLD.de_thi_id;
    END IF;

    FOR v_de_thi_id IN
        SELECT DISTINCT t.id
        FROM (VALUES (v_new_de_thi_id), (v_old_de_thi_id)) AS t(id)
        WHERE t.id IS NOT NULL
    LOOP
        SELECT COUNT(*)::INT, COALESCE(SUM(diem_cau), 0.00)::NUMERIC(5,2)
        INTO v_tong_cau, v_tong_diem
        FROM de_thi_cau_hoi
        WHERE de_thi_id = v_de_thi_id;

        IF v_tong_cau > 0 THEN
            UPDATE de_thi
            SET tong_so_cau = v_tong_cau,
                diem_toi_da = v_tong_diem
            WHERE de_thi_id = v_de_thi_id
              AND (tong_so_cau IS DISTINCT FROM v_tong_cau OR diem_toi_da IS DISTINCT FROM v_tong_diem);
        END IF;
    END LOOP;

    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS trg_dong_bo_de_thi ON de_thi_cau_hoi;

-- Tac gia: [Thanh vien nhom - CLO4]
CREATE TRIGGER trg_dong_bo_de_thi
AFTER INSERT OR UPDATE OR DELETE ON de_thi_cau_hoi
FOR EACH ROW
EXECUTE FUNCTION fn_trg_dong_bo_de_thi();
```

#### 7.3.7. `src/07_tests.sql` — Bộ kiểm thử tự động 24 khối DO $$ và minh chứng 5 đề DT15

```sql
-- ============================================================================
-- DE TAI DT15: HE THONG THI TRAC NGHIEM TRUC TUYEN
-- Tep: src/07_tests.sql
-- Muc tieu (CLO2, CLO3, CLO4 + DT15):
--   Bo kiem thu tong hop chay tuan tu sau 01_schema.sql .. 06_triggers.sql
--   tren co so du lieu sach voi 0 loi chua duoc xu ly (zero unhandled errors).
--   Bao gom:
--     - Phan 1: Kiem thu 4 ham trong 05_functions.sql (>= 2 ca: hop le + loi)
--     - Phan 2: Kiem thu 3 trigger trong 06_triggers.sql (hop le + vi pham + CASCADE)
--     - Phan 3: Kiem thu 3 thu tuc trong 04_procedures.sql (hop le + vi pham)
--     - Phan 4: Minh chung trong tam DT15 - Sinh 5 de thi tu cung ma tran
--               ma_tran_id = 1 ('MT_GK_2026') kem truy van chung minh khop ma tran
--               va phan bo cau hoi ngau nhien khac nhau giua 5 de.
-- ============================================================================

-- Dam bao thu tu kiem thu:
--   1. Functions truoc (khi bai_lam 24 van 'da_nop' va 25 van 'dang_lam')
--   2. Triggers truoc khi sp_nop_bai_va_cham_diem cham bai 24 va 25
--   3. Procedures (gom sp_tao_de_tu_ma_tran, sp_nop_bai_va_cham_diem, sp_tao_hang_loat_de_thi)
--   4. DT15 Proof (sinh 5 de DE_MC_2026_01..05 va kiem chung tung o ma tran)

-- ============================================================================
-- PHAN 1: KIEM THU CAC HAM (05_functions.sql - CLO3)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1.1. fn_quy_doi_xep_loai(p_diem, p_diem_toi_da) [IMMUTABLE]
-- ----------------------------------------------------------------------------
-- Test 1.1a (Hop le): Kiem tra cac nguong diem va quy doi tu thang 20 ve thang 10
DO $$
DECLARE
    v_kq1 VARCHAR(30);
    v_kq2 VARCHAR(30);
    v_kq3 VARCHAR(30);
    v_kq4 VARCHAR(30);
    v_kq5 VARCHAR(30);
    v_kq6 VARCHAR(30);
BEGIN
    v_kq1 := fn_quy_doi_xep_loai(9.50, 10.00);
    v_kq2 := fn_quy_doi_xep_loai(8.50, 10.00);
    v_kq3 := fn_quy_doi_xep_loai(17.00, 20.00); -- 8.50/10 -> Gioi
    v_kq4 := fn_quy_doi_xep_loai(6.50);        -- mac dinh p_diem_toi_da = 10.00 -> Kha
    v_kq5 := fn_quy_doi_xep_loai(5.00, 10.00);
    v_kq6 := fn_quy_doi_xep_loai(4.75, 10.00);

    IF v_kq1 <> 'Xuat sac' OR v_kq2 <> 'Gioi' OR v_kq3 <> 'Gioi'
       OR v_kq4 <> 'Kha' OR v_kq5 <> 'Trung binh' OR v_kq6 <> 'Yeu' THEN
        RAISE EXCEPTION '[FAIL] fn_quy_doi_xep_loai tra ve sai: %, %, %, %, %, %',
            v_kq1, v_kq2, v_kq3, v_kq4, v_kq5, v_kq6;
    END IF;

    RAISE NOTICE '[PASS] 1.1a fn_quy_doi_xep_loai hop le: (9.5/10)=%, (8.5/10)=%, (17/20)=%, (6.5)=%, (5.0)=%, (4.75)=%',
        v_kq1, v_kq2, v_kq3, v_kq4, v_kq5, v_kq6;
END $$;

-- Test 1.1b (Loi): Diem am (-1, 10)
DO $$
DECLARE
    v_raised BOOLEAN := FALSE;
    v_tmp VARCHAR(30);
BEGIN
    BEGIN
        v_tmp := fn_quy_doi_xep_loai(-1, 10);
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 1.1b fn_quy_doi_xep_loai(-1, 10): %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised for fn_quy_doi_xep_loai(-1, 10)!';
    END IF;
END $$;

-- Test 1.1c (Loi): Diem vuot qua diem toi da (12, 10) va diem toi da <= 0
DO $$
DECLARE
    v_raised BOOLEAN := FALSE;
    v_tmp VARCHAR(30);
BEGIN
    BEGIN
        v_tmp := fn_quy_doi_xep_loai(12, 10);
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 1.1c fn_quy_doi_xep_loai(12, 10): %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised for fn_quy_doi_xep_loai(12, 10)!';
    END IF;

    v_raised := FALSE;
    BEGIN
        v_tmp := fn_quy_doi_xep_loai(5, 0);
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 1.1d fn_quy_doi_xep_loai(5, 0): %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised for fn_quy_doi_xep_loai(5, 0)!';
    END IF;
END $$;


-- ----------------------------------------------------------------------------
-- 1.2. fn_cham_diem_bai_lam(p_bai_lam_id) [STABLE]
-- ----------------------------------------------------------------------------
-- Test 1.2a (Hop le): Cham diem bai_lam_id = 1 ('da_cham') va bai_lam_id = 24 ('da_nop')
DO $$
DECLARE
    v_diem_1        NUMERIC(6,2);
    v_diem_luu_1    NUMERIC(6,2);
    v_diem_24       NUMERIC(6,2);
BEGIN
    v_diem_1 := fn_cham_diem_bai_lam(1);
    SELECT tong_diem INTO v_diem_luu_1 FROM bai_lam WHERE bai_lam_id = 1;

    IF v_diem_1 IS DISTINCT FROM v_diem_luu_1 THEN
        RAISE EXCEPTION '[FAIL] fn_cham_diem_bai_lam(1) = % khac tong_diem da luu = %',
            v_diem_1, v_diem_luu_1;
    END IF;

    -- Bai 24 trong 02_data.sql dung 7/10 cau tren de 3 (1.00 diem/cau) -> 7.00
    v_diem_24 := fn_cham_diem_bai_lam(24);
    IF v_diem_24 <> 7.00 THEN
        RAISE EXCEPTION '[FAIL] fn_cham_diem_bai_lam(24) ky vong 7.00 nhung nhan %', v_diem_24;
    END IF;

    RAISE NOTICE '[PASS] 1.2a fn_cham_diem_bai_lam: bai_lam(1)=%, bai_lam(24)=%',
        v_diem_1, v_diem_24;
END $$;

-- Test 1.2b (Loi): bai_lam_id khong ton tai (9999) va NULL
DO $$
DECLARE
    v_raised BOOLEAN := FALSE;
    v_tmp NUMERIC(6,2);
BEGIN
    BEGIN
        v_tmp := fn_cham_diem_bai_lam(9999);
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 1.2b fn_cham_diem_bai_lam(9999): %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised for fn_cham_diem_bai_lam(9999)!';
    END IF;

    v_raised := FALSE;
    BEGIN
        v_tmp := fn_cham_diem_bai_lam(NULL);
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 1.2c fn_cham_diem_bai_lam(NULL): %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised for fn_cham_diem_bai_lam(NULL)!';
    END IF;
END $$;


-- ----------------------------------------------------------------------------
-- 1.3. fn_thong_ke_ty_le_dung_cau_hoi(p_chu_de_id) [STABLE]
-- ----------------------------------------------------------------------------
-- Test 1.3a (Hop le): Goi voi NULL (toan bo ngan hang) va p_chu_de_id = 1
DO $$
DECLARE
    v_cnt_all       INT;
    v_cnt_db_all    INT;
    v_cnt_cd1       INT;
    v_cnt_db_cd1    INT;
    v_invalid_pct   INT;
    v_other_cd      INT;
BEGIN
    SELECT COUNT(*),
           COUNT(*) FILTER (WHERE ty_le_dung_pct < 0 OR ty_le_dung_pct > 100 OR so_luot_dung > so_luot_tra_loi)
    INTO v_cnt_all, v_invalid_pct
    FROM fn_thong_ke_ty_le_dung_cau_hoi(NULL);

    SELECT COUNT(*) INTO v_cnt_db_all FROM cau_hoi;

    IF v_cnt_all <> v_cnt_db_all OR v_invalid_pct > 0 THEN
        RAISE EXCEPTION '[FAIL] fn_thong_ke_ty_le_dung_cau_hoi(NULL): cnt=%, db=%, invalid_pct=%',
            v_cnt_all, v_cnt_db_all, v_invalid_pct;
    END IF;

    SELECT COUNT(*), COUNT(*) FILTER (WHERE ma_chu_de <> 'CD01')
    INTO v_cnt_cd1, v_other_cd
    FROM fn_thong_ke_ty_le_dung_cau_hoi(1);

    SELECT COUNT(*) INTO v_cnt_db_cd1 FROM cau_hoi WHERE chu_de_id = 1;

    IF v_cnt_cd1 <> v_cnt_db_cd1 OR v_other_cd > 0 THEN
        RAISE EXCEPTION '[FAIL] fn_thong_ke_ty_le_dung_cau_hoi(1): cnt=%, db=%, other_cd=%',
            v_cnt_cd1, v_cnt_db_cd1, v_other_cd;
    END IF;

    RAISE NOTICE '[PASS] 1.3a fn_thong_ke_ty_le_dung_cau_hoi: NULL=% dong, chu_de(1)=% dong',
        v_cnt_all, v_cnt_cd1;
END $$;

-- Test 1.3b (Loi): p_chu_de_id = 9999 khong ton tai
DO $$
DECLARE
    v_raised BOOLEAN := FALSE;
    v_cnt INT;
BEGIN
    BEGIN
        SELECT COUNT(*) INTO v_cnt FROM fn_thong_ke_ty_le_dung_cau_hoi(9999);
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 1.3b fn_thong_ke_ty_le_dung_cau_hoi(9999): %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised for fn_thong_ke_ty_le_dung_cau_hoi(9999)!';
    END IF;
END $$;


-- ----------------------------------------------------------------------------
-- 1.4. fn_sinh_de_theo_ma_tran(p_ma_tran_id) [VOLATILE]
-- ----------------------------------------------------------------------------
-- Test 1.4a (Hop le): Sinh de tu ma_tran_id = 1 ('MT_GK_2026'), kiem tra 20 dong va khop ma tran
DO $$
DECLARE
    v_tong_dong     INT;
    v_distinct_ch   INT;
    v_min_stt       INT;
    v_max_stt       INT;
    v_tong_diem     NUMERIC(6,2);
    v_so_lech       INT;
    v_non_ready     INT;
BEGIN
    WITH sinh_thu AS MATERIALIZED (
        SELECT * FROM fn_sinh_de_theo_ma_tran(1)
    ),
    thuc_te AS (
        SELECT chu_de_id, muc_do, COUNT(*)::INT AS so_cau_tt
        FROM sinh_thu
        GROUP BY chu_de_id, muc_do
    ),
    yeu_cau AS (
        SELECT chu_de_id, muc_do, so_cau_hoi
        FROM chi_tiet_ma_tran
        WHERE ma_tran_id = 1
    )
    SELECT
        (SELECT COUNT(*) FROM sinh_thu),
        (SELECT COUNT(DISTINCT cau_hoi_id) FROM sinh_thu),
        (SELECT MIN(thu_tu_cau) FROM sinh_thu),
        (SELECT MAX(thu_tu_cau) FROM sinh_thu),
        (SELECT COALESCE(SUM(diem_cau), 0) FROM sinh_thu),
        (SELECT COUNT(*)
         FROM yeu_cau yc
         FULL OUTER JOIN thuc_te tt
                      ON tt.chu_de_id = yc.chu_de_id AND tt.muc_do = yc.muc_do
         WHERE COALESCE(yc.so_cau_hoi, 0) <> COALESCE(tt.so_cau_tt, 0)),
        (SELECT COUNT(*)
         FROM sinh_thu s
         JOIN cau_hoi ch ON ch.cau_hoi_id = s.cau_hoi_id
         WHERE ch.trang_thai <> 'san_sang')
    INTO v_tong_dong, v_distinct_ch, v_min_stt, v_max_stt, v_tong_diem, v_so_lech, v_non_ready;

    IF v_tong_dong <> 20 OR v_distinct_ch <> 20 OR v_min_stt <> 1 OR v_max_stt <> 20
       OR v_tong_diem <> 10.00 OR v_so_lech <> 0 OR v_non_ready <> 0 THEN
        RAISE EXCEPTION '[FAIL] fn_sinh_de_theo_ma_tran(1): dong=%, distinct=%, stt=%..%, diem=%, lech=%, non_ready=%',
            v_tong_dong, v_distinct_ch, v_min_stt, v_max_stt, v_tong_diem, v_so_lech, v_non_ready;
    END IF;

    RAISE NOTICE '[PASS] 1.4a fn_sinh_de_theo_ma_tran(1): 20 cau hop le, tong diem=%, so o lech=0',
        v_tong_diem;
END $$;

-- Test 1.4b (Loi): ma_tran_id = 4 ('ngung_ap_dung') va ma_tran_id = 9999 (khong ton tai)
DO $$
DECLARE
    v_raised BOOLEAN := FALSE;
    v_cnt INT;
BEGIN
    BEGIN
        SELECT COUNT(*) INTO v_cnt FROM fn_sinh_de_theo_ma_tran(4);
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 1.4b fn_sinh_de_theo_ma_tran(4 - ngung_ap_dung): %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised for fn_sinh_de_theo_ma_tran(4)!';
    END IF;

    v_raised := FALSE;
    BEGIN
        SELECT COUNT(*) INTO v_cnt FROM fn_sinh_de_theo_ma_tran(9999);
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 1.4c fn_sinh_de_theo_ma_tran(9999): %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised for fn_sinh_de_theo_ma_tran(9999)!';
    END IF;
END $$;


-- ============================================================================
-- PHAN 2: KIEM THU CAC TRIGGER (06_triggers.sql - CLO4)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 2.1. trg_kiem_tra_chi_tiet_bai_lam (BEFORE INSERT/UPDATE/DELETE tren chi_tiet_bai_lam)
-- ----------------------------------------------------------------------------
-- Test 2.1a (Hop le): INSERT, UPDATE va DELETE tren bai_lam_id = 25 ('dang_lam', de_thi_id = 3)
DO $$
DECLARE
    v_cau_hoi_hop_le INT;
    v_dap_an_sau     CHAR(1);
    v_cnt_con_lai    INT;
BEGIN
    -- Chon 1 cau hoi thuoc de_thi_id = 3 nhung chua duoc tra loi trong bai_lam_id = 25 (thu_tu_cau = 6)
    SELECT dtch.cau_hoi_id
    INTO v_cau_hoi_hop_le
    FROM de_thi_cau_hoi dtch
    WHERE dtch.de_thi_id = 3
      AND NOT EXISTS (
          SELECT 1
          FROM chi_tiet_bai_lam ctbl
          WHERE ctbl.bai_lam_id = 25
            AND ctbl.cau_hoi_id = dtch.cau_hoi_id
      )
    ORDER BY dtch.thu_tu_cau
    LIMIT 1;

    IF v_cau_hoi_hop_le IS NULL THEN
        RAISE EXCEPTION '[FAIL] Khong tim thay cau hoi chua tra loi trong bai_lam_id = 25';
    END IF;

    INSERT INTO chi_tiet_bai_lam (bai_lam_id, cau_hoi_id, dap_an_chon)
    VALUES (25, v_cau_hoi_hop_le, 'A');

    UPDATE chi_tiet_bai_lam
    SET dap_an_chon = 'B'
    WHERE bai_lam_id = 25 AND cau_hoi_id = v_cau_hoi_hop_le
    RETURNING dap_an_chon INTO v_dap_an_sau;

    IF v_dap_an_sau <> 'B' THEN
        RAISE EXCEPTION '[FAIL] Cap nhat dap_an_chon tren bai dang_lam that bai';
    END IF;

    DELETE FROM chi_tiet_bai_lam
    WHERE bai_lam_id = 25 AND cau_hoi_id = v_cau_hoi_hop_le;

    SELECT COUNT(*) INTO v_cnt_con_lai
    FROM chi_tiet_bai_lam
    WHERE bai_lam_id = 25;

    IF v_cnt_con_lai <> 5 THEN
        RAISE EXCEPTION '[FAIL] Ky vong bai_lam 25 con 5 cau sau khi xoa cau test, thuc te = %', v_cnt_con_lai;
    END IF;

    RAISE NOTICE '[PASS] 2.1a trg_kiem_tra_chi_tiet_bai_lam: INSERT/UPDATE/DELETE hop le tren bai_lam 25 (dang_lam), cau_hoi_id=%',
        v_cau_hoi_hop_le;
END $$;

-- Test 2.1b (Vi pham): Chen cau hoi KHONG thuoc de thi (cau_hoi_id=1 chu de 1 vao bai_lam 25 de 3)
DO $$
DECLARE
    v_raised BOOLEAN := FALSE;
BEGIN
    BEGIN
        INSERT INTO chi_tiet_bai_lam (bai_lam_id, cau_hoi_id, dap_an_chon)
        VALUES (25, 1, 'A');
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 2.1b Chen cau hoi khong thuoc de thi vao bai_lam 25: %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised when inserting question outside exam!';
    END IF;
END $$;

-- Test 2.1c (Vi pham): INSERT/UPDATE/DELETE tren bai_lam_id = 1 ('da_cham') va sua dap_an tren 24 ('da_nop')
DO $$
DECLARE
    v_raised BOOLEAN := FALSE;
    v_ch_1   INT;
    v_ch_24  INT;
BEGIN
    SELECT cau_hoi_id INTO v_ch_1 FROM chi_tiet_bai_lam WHERE bai_lam_id = 1 LIMIT 1;
    SELECT cau_hoi_id INTO v_ch_24 FROM chi_tiet_bai_lam WHERE bai_lam_id = 24 LIMIT 1;

    -- INSERT tren bai da_cham
    BEGIN
        INSERT INTO chi_tiet_bai_lam (bai_lam_id, cau_hoi_id, dap_an_chon)
        VALUES (1, 180, 'A');
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 2.1c INSERT tren bai_lam 1 (da_cham): %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised for INSERT on da_cham!';
    END IF;

    -- UPDATE tren bai da_cham
    v_raised := FALSE;
    BEGIN
        UPDATE chi_tiet_bai_lam
        SET dap_an_chon = 'C'
        WHERE bai_lam_id = 1 AND cau_hoi_id = v_ch_1;
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 2.1d UPDATE tren bai_lam 1 (da_cham): %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised for UPDATE on da_cham!';
    END IF;

    -- DELETE tren bai da_cham
    v_raised := FALSE;
    BEGIN
        DELETE FROM chi_tiet_bai_lam
        WHERE bai_lam_id = 1 AND cau_hoi_id = v_ch_1;
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 2.1e DELETE tren bai_lam 1 (da_cham): %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised for DELETE on da_cham!';
    END IF;

    -- UPDATE dap_an_chon tren bai da_nop (24)
    v_raised := FALSE;
    BEGIN
        UPDATE chi_tiet_bai_lam
        SET dap_an_chon = CASE WHEN dap_an_chon = 'A' THEN 'B' ELSE 'A' END
        WHERE bai_lam_id = 24 AND cau_hoi_id = v_ch_24;
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 2.1f UPDATE dap_an_chon tren bai_lam 24 (da_nop): %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised for modifying dap_an_chon on da_nop!';
    END IF;
END $$;


-- ----------------------------------------------------------------------------
-- 2.2. trg_bao_ve_cau_hoi (BEFORE UPDATE/DELETE tren cau_hoi)
-- ----------------------------------------------------------------------------
-- Doi nhip ngan de transaction NOW() cua lenh UPDATE tiep theo lon hon han ngay_cap_nhat ban dau
SELECT pg_sleep(0.02) AS nghi_20ms_kiem_tra_ngay_cap_nhat;

-- Test 2.2a (Hop le): Sua giai_thich cua cau hoi da su dung (cau_hoi_id = 1) va xoa cau hoi chua su dung
DO $$
DECLARE
    v_old_ts        TIMESTAMPTZ;
    v_new_ts        TIMESTAMPTZ;
    v_old_gt        TEXT;
    v_temp_ch_id    INT;
    v_still_exists  INT;
BEGIN
    SELECT ngay_cap_nhat, giai_thich
    INTO v_old_ts, v_old_gt
    FROM cau_hoi
    WHERE cau_hoi_id = 1;

    UPDATE cau_hoi
    SET giai_thich = COALESCE(v_old_gt, '') || ' [Da xac nhan kiem thu]'
    WHERE cau_hoi_id = 1
    RETURNING ngay_cap_nhat INTO v_new_ts;

    IF v_new_ts <= v_old_ts THEN
        RAISE EXCEPTION '[FAIL] ngay_cap_nhat khong tang sau UPDATE cau_hoi_id = 1 (old=%, new=%)',
            v_old_ts, v_new_ts;
    END IF;

    -- Khoi phuc noi dung giai_thich goc
    UPDATE cau_hoi SET giai_thich = v_old_gt WHERE cau_hoi_id = 1;

    -- Tao va xoa 1 cau hoi tam chua tung duoc su dung
    INSERT INTO cau_hoi (
        chu_de_id, muc_do, noi_dung,
        dap_an_a, dap_an_b, dap_an_c, dap_an_d,
        dap_an_dung, diem_mac_dinh, giai_thich, trang_thai
    )
    VALUES (
        1, 'de', '[TEST-TEMP-CH] Cau hoi tam thoi phuc vu kiem thu DELETE trigger',
        'Lua chon A', 'Lua chon B', 'Lua chon C', 'Lua chon D',
        'A', 0.50, 'Cau hoi tam thoi', 'nhap'
    )
    RETURNING cau_hoi_id INTO v_temp_ch_id;

    DELETE FROM cau_hoi WHERE cau_hoi_id = v_temp_ch_id;

    SELECT COUNT(*) INTO v_still_exists FROM cau_hoi WHERE cau_hoi_id = v_temp_ch_id;
    IF v_still_exists <> 0 THEN
        RAISE EXCEPTION '[FAIL] Khong xoa duoc cau hoi chua su dung ID=%', v_temp_ch_id;
    END IF;

    RAISE NOTICE '[PASS] 2.2a trg_bao_ve_cau_hoi: UPDATE giai_thich tang ngay_cap_nhat (% -> %) va DELETE cau hoi chua dung ID=% thanh cong',
        v_old_ts, v_new_ts, v_temp_ch_id;
END $$;

-- Test 2.2b (Vi pham): Sua dap_an_dung, sua muc_do va xoa cau hoi da co trong de_thi_cau_hoi (cau_hoi_id = 1)
DO $$
DECLARE
    v_raised BOOLEAN := FALSE;
BEGIN
    BEGIN
        UPDATE cau_hoi
        SET dap_an_dung = CASE WHEN dap_an_dung = 'A' THEN 'B' ELSE 'A' END
        WHERE cau_hoi_id = 1;
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 2.2b Sua dap_an_dung cau hoi da dung ID=1: %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised when updating dap_an_dung on used question!';
    END IF;

    v_raised := FALSE;
    BEGIN
        UPDATE cau_hoi
        SET muc_do = 'kho'
        WHERE cau_hoi_id = 1;
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 2.2c Sua muc_do cau hoi da dung ID=1: %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised when updating muc_do on used question!';
    END IF;

    v_raised := FALSE;
    BEGIN
        DELETE FROM cau_hoi WHERE cau_hoi_id = 1;
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 2.2d Xoa cau hoi da dung ID=1: %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised when deleting used question!';
    END IF;
END $$;


-- ----------------------------------------------------------------------------
-- 2.3. trg_dong_bo_de_thi (AFTER INSERT/UPDATE/DELETE tren de_thi_cau_hoi)
-- ----------------------------------------------------------------------------
-- Test 2.3a (Hop le + Edge case CASCADE):
--   Tao de thi tam, INSERT/UPDATE/DELETE tren de_thi_cau_hoi va kiem chung dong bo
--   tong_so_cau, diem_toi_da; sau do xoa de_thi cha qua ON DELETE CASCADE khong loi CHECK.
DO $$
DECLARE
    v_test_de_id    INT;
    v_tong_cau      INT;
    v_diem_toi_da   NUMERIC(5,2);
    v_con_de        INT;
    v_con_dtch      INT;
BEGIN
    INSERT INTO de_thi (ma_de, ma_tran_id, ten_de_thi, tong_so_cau, thoi_gian_lam_bai, diem_toi_da, trang_thai)
    VALUES ('DE_TRG_SYNC_01', 1, 'De thi tam kiem thu trg_dong_bo_de_thi', 1, 30, 1.00, 'nhap')
    RETURNING de_thi_id INTO v_test_de_id;

    -- 1) INSERT 2 cau hoi (moi cau 1.50 diem -> tong 2 cau, 3.00 diem)
    INSERT INTO de_thi_cau_hoi (de_thi_id, cau_hoi_id, thu_tu_cau, diem_cau)
    VALUES
        (v_test_de_id, 1, 1, 1.50),
        (v_test_de_id, 2, 2, 1.50);

    SELECT tong_so_cau, diem_toi_da INTO v_tong_cau, v_diem_toi_da
    FROM de_thi WHERE de_thi_id = v_test_de_id;

    IF v_tong_cau <> 2 OR v_diem_toi_da <> 3.00 THEN
        RAISE EXCEPTION '[FAIL] Sau INSERT: tong_so_cau=%, diem_toi_da=% (ky vong 2, 3.00)',
            v_tong_cau, v_diem_toi_da;
    END IF;

    -- 2) UPDATE diem_cau cua cau thu 2 thanh 2.50 -> tong 2 cau, 4.00 diem
    UPDATE de_thi_cau_hoi
    SET diem_cau = 2.50
    WHERE de_thi_id = v_test_de_id AND cau_hoi_id = 2;

    SELECT tong_so_cau, diem_toi_da INTO v_tong_cau, v_diem_toi_da
    FROM de_thi WHERE de_thi_id = v_test_de_id;

    IF v_tong_cau <> 2 OR v_diem_toi_da <> 4.00 THEN
        RAISE EXCEPTION '[FAIL] Sau UPDATE: tong_so_cau=%, diem_toi_da=% (ky vong 2, 4.00)',
            v_tong_cau, v_diem_toi_da;
    END IF;

    -- 3) DELETE cau thu 2 -> con 1 cau, 1.50 diem
    DELETE FROM de_thi_cau_hoi
    WHERE de_thi_id = v_test_de_id AND cau_hoi_id = 2;

    SELECT tong_so_cau, diem_toi_da INTO v_tong_cau, v_diem_toi_da
    FROM de_thi WHERE de_thi_id = v_test_de_id;

    IF v_tong_cau <> 1 OR v_diem_toi_da <> 1.50 THEN
        RAISE EXCEPTION '[FAIL] Sau DELETE 1 cau: tong_so_cau=%, diem_toi_da=% (ky vong 1, 1.50)',
            v_tong_cau, v_diem_toi_da;
    END IF;

    -- 4) Edge case: DELETE de_thi cha khi van con dong trong de_thi_cau_hoi (ON DELETE CASCADE)
    DELETE FROM de_thi WHERE de_thi_id = v_test_de_id;

    SELECT COUNT(*) INTO v_con_de FROM de_thi WHERE de_thi_id = v_test_de_id;
    SELECT COUNT(*) INTO v_con_dtch FROM de_thi_cau_hoi WHERE de_thi_id = v_test_de_id;

    IF v_con_de <> 0 OR v_con_dtch <> 0 THEN
        RAISE EXCEPTION '[FAIL] Xoa CASCADE de_thi that bai: con_de=%, con_dtch=%',
            v_con_de, v_con_dtch;
    END IF;

    RAISE NOTICE '[PASS] 2.3a trg_dong_bo_de_thi: Dong bo INSERT(2,3.00)->UPDATE(2,4.00)->DELETE(1,1.50) va CASCADE delete de_thi cha an toan (khong loi CHECK)';
END $$;

-- Test 2.3b (Vi pham): Chen trung cau hoi trong cung de_thi_cau_hoi va diem_cau <= 0 tren de tam
DO $$
DECLARE
    v_raised        BOOLEAN := FALSE;
    v_test_de_id    INT;
BEGIN
    INSERT INTO de_thi (ma_de, ma_tran_id, ten_de_thi, tong_so_cau, thoi_gian_lam_bai, diem_toi_da, trang_thai)
    VALUES ('DE_TRG_ERR_01', 1, 'De tam kiem thu rang buoc de_thi_cau_hoi', 1, 30, 1.00, 'nhap')
    RETURNING de_thi_id INTO v_test_de_id;

    INSERT INTO de_thi_cau_hoi (de_thi_id, cau_hoi_id, thu_tu_cau, diem_cau)
    VALUES (v_test_de_id, 1, 1, 1.00);

    BEGIN
        INSERT INTO de_thi_cau_hoi (de_thi_id, cau_hoi_id, thu_tu_cau, diem_cau)
        VALUES (v_test_de_id, 1, 2, 1.00);
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 2.3b Trung cau_hoi_id trong cung de_thi_cau_hoi: %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised for duplicate question in exam!';
    END IF;

    v_raised := FALSE;
    BEGIN
        INSERT INTO de_thi_cau_hoi (de_thi_id, cau_hoi_id, thu_tu_cau, diem_cau)
        VALUES (v_test_de_id, 2, 2, 0.00);
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 2.3c diem_cau = 0 vi pham CHECK tren de_thi_cau_hoi: %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised for diem_cau = 0!';
    END IF;

    DELETE FROM de_thi WHERE de_thi_id = v_test_de_id;
END $$;


-- ============================================================================
-- PHAN 3: KIEM THU CAC THU TUC LUU TRU (04_procedures.sql - CLO2)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 3.1. sp_tao_de_tu_ma_tran
-- ----------------------------------------------------------------------------
-- Test 3.1a (Hop le) + Test 3.1b (Loi trung ma_de)
DO $$
DECLARE
    v_de_thi_id INT;
    v_tong_cau  INT := 0;
    v_cnt_dtch  INT;
    v_raised    BOOLEAN := FALSE;
    v_err_de_id INT;
    v_err_cnt   INT := 0;
BEGIN
    CALL sp_tao_de_tu_ma_tran(
        1,
        'DE_TEST_PROC_01',
        v_de_thi_id,
        'De kiem thu sp_tao_de_tu_ma_tran',
        v_tong_cau
    );

    SELECT COUNT(*) INTO v_cnt_dtch
    FROM de_thi_cau_hoi
    WHERE de_thi_id = v_de_thi_id;

    IF v_de_thi_id IS NULL OR v_tong_cau <> 20 OR v_cnt_dtch <> 20 THEN
        RAISE EXCEPTION '[FAIL] sp_tao_de_tu_ma_tran(1): id=%, inout_cnt=%, rows=%',
            v_de_thi_id, v_tong_cau, v_cnt_dtch;
    END IF;

    RAISE NOTICE '[PASS] 3.1a sp_tao_de_tu_ma_tran(1): tao thanh cong de_thi_id=%, tong_cau=%',
        v_de_thi_id, v_tong_cau;

    -- Thu tao lai voi cung ma_de 'DE_TEST_PROC_01' -> phai bao loi duy nhat
    BEGIN
        CALL sp_tao_de_tu_ma_tran(
            1,
            'DE_TEST_PROC_01',
            v_err_de_id,
            'De trung ma',
            v_err_cnt
        );
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 3.1b Trung ma_de DE_TEST_PROC_01: %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised for duplicate ma_de!';
    END IF;

    -- Don dep de thi test thu tuc don le de bang de_thi chi con du lieu goc + 5 de DT15
    DELETE FROM de_thi WHERE de_thi_id = v_de_thi_id;
END $$;

-- Test 3.1c (Loi): Ma tran ngung ap dung (ma_tran_id = 4) va khong ton tai (9999)
DO $$
DECLARE
    v_raised    BOOLEAN := FALSE;
    v_de_id     INT;
    v_cnt       INT := 0;
BEGIN
    BEGIN
        CALL sp_tao_de_tu_ma_tran(4, 'DE_ERR_MT4', v_de_id, NULL, v_cnt);
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 3.1c sp_tao_de_tu_ma_tran(4 - ngung_ap_dung): %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised for inactive matrix ID=4!';
    END IF;

    v_raised := FALSE;
    BEGIN
        CALL sp_tao_de_tu_ma_tran(9999, 'DE_ERR_MT9999', v_de_id, NULL, v_cnt);
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 3.1d sp_tao_de_tu_ma_tran(9999): %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised for non-existent matrix ID=9999!';
    END IF;
END $$;


-- ----------------------------------------------------------------------------
-- 3.2. sp_nop_bai_va_cham_diem
-- ----------------------------------------------------------------------------
-- Test 3.2a (Hop le): Cham bai_lam_id = 24 ('da_nop') va nop + cham bai_lam_id = 25 ('dang_lam')
DO $$
DECLARE
    v_diem_24       NUMERIC;
    v_dung_24       INT;
    v_loai_24       VARCHAR;
    v_tt_24         VARCHAR(20);
    v_diem_25       NUMERIC;
    v_dung_25       INT;
    v_loai_25       VARCHAR;
    v_tt_25         VARCHAR(20);
    v_tg_nop_25     TIMESTAMPTZ;
    v_diem_fn_25    NUMERIC(6,2);
BEGIN
    -- Cham bai 24 (dang 'da_nop', dung 7/10 cau -> 7.00 diem -> 'Kha')
    CALL sp_nop_bai_va_cham_diem(
        24,
        v_diem_24,
        v_dung_24,
        v_loai_24,
        'Da cham tu dong qua sp_nop_bai_va_cham_diem'
    );

    SELECT trang_thai INTO v_tt_24 FROM bai_lam WHERE bai_lam_id = 24;

    IF v_diem_24 <> 7.00 OR v_dung_24 <> 7 OR v_loai_24 <> 'Kha' OR v_tt_24 <> 'da_cham' THEN
        RAISE EXCEPTION '[FAIL] sp_nop_bai_va_cham_diem(24): diem=%, dung=%, loai=%, trang_thai=%',
            v_diem_24, v_dung_24, v_loai_24, v_tt_24;
    END IF;

    -- Nop va cham bai 25 (dang 'dang_lam', da tra loi 5/10 cau)
    v_diem_fn_25 := fn_cham_diem_bai_lam(25);

    CALL sp_nop_bai_va_cham_diem(
        25,
        v_diem_25,
        v_dung_25,
        v_loai_25,
        'Sinh vien het gio, he thong tu dong thu bai va cham diem'
    );

    SELECT trang_thai, thoi_gian_nop
    INTO v_tt_25, v_tg_nop_25
    FROM bai_lam WHERE bai_lam_id = 25;

    IF v_tt_25 <> 'da_cham' OR v_tg_nop_25 IS NULL OR v_diem_25 <> v_diem_fn_25 OR v_dung_25 < 4 THEN
        RAISE EXCEPTION '[FAIL] sp_nop_bai_va_cham_diem(25): diem=%, fn_diem=%, dung=%, tt=%, tg_nop=%',
            v_diem_25, v_diem_fn_25, v_dung_25, v_tt_25, v_tg_nop_25;
    END IF;

    RAISE NOTICE '[PASS] 3.2a sp_nop_bai_va_cham_diem: bai_lam(24)->(diem=%, dung=%, loai=%), bai_lam(25)->(diem=%, dung=%, loai=%)',
        v_diem_24, v_dung_24, v_loai_24, v_diem_25, v_dung_25, v_loai_25;
END $$;

-- Test 3.2b (Loi): Goi tren bai_lam_id = 1 (da cham) va bai_lam_id = 9999 (khong ton tai)
DO $$
DECLARE
    v_raised    BOOLEAN := FALSE;
    v_diem      NUMERIC;
    v_dung      INT;
    v_loai      VARCHAR;
BEGIN
    BEGIN
        CALL sp_nop_bai_va_cham_diem(1, v_diem, v_dung, v_loai, NULL);
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 3.2b sp_nop_bai_va_cham_diem(1 - da_cham): %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised for already graded bai_lam_id = 1!';
    END IF;

    v_raised := FALSE;
    BEGIN
        CALL sp_nop_bai_va_cham_diem(9999, v_diem, v_dung, v_loai, NULL);
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 3.2c sp_nop_bai_va_cham_diem(9999): %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised for non-existent bai_lam_id = 9999!';
    END IF;
END $$;


-- ----------------------------------------------------------------------------
-- 3.3. sp_tao_hang_loat_de_thi (Cac ca loi; ca hop le 5 de nam o Phan 4 DT15)
-- ----------------------------------------------------------------------------
-- Test 3.3a (Loi): p_so_luong = 0, p_so_luong = 51 (> 50) va ma_tran_id = 4 ('ngung_ap_dung')
DO $$
DECLARE
    v_raised    BOOLEAN := FALSE;
    v_so_de     INT;
BEGIN
    BEGIN
        CALL sp_tao_hang_loat_de_thi(1, 'DE_ERR_QTY', v_so_de, 0);
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 3.3a sp_tao_hang_loat_de_thi(so_luong=0): %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised for p_so_luong = 0!';
    END IF;

    v_raised := FALSE;
    BEGIN
        CALL sp_tao_hang_loat_de_thi(1, 'DE_ERR_QTY', v_so_de, 51);
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 3.3b sp_tao_hang_loat_de_thi(so_luong=51): %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised for p_so_luong = 51!';
    END IF;

    v_raised := FALSE;
    BEGIN
        CALL sp_tao_hang_loat_de_thi(4, 'DE_ERR_MT4', v_so_de, 5);
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 3.3c sp_tao_hang_loat_de_thi(ma_tran_id=4): %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised for inactive matrix ID=4!';
    END IF;
END $$;


-- ============================================================================
-- PHAN 4: MINH CHUNG TRONG TAM DT15
-- "5 DE SINH RA CUNG MA TRAN, KEM TRUY VAN CHUNG MINH DE DUNG MA TRAN"
-- ============================================================================

-- 4.1. Goi thu tuc sp_tao_hang_loat_de_thi sinh 5 de tu ma_tran_id = 1 ('MT_GK_2026')
DO $$
DECLARE
    v_so_de_da_tao INT := 0;
BEGIN
    CALL sp_tao_hang_loat_de_thi(1, 'DE_MC_2026', v_so_de_da_tao, 5);

    IF v_so_de_da_tao <> 5 THEN
        RAISE EXCEPTION '[FAIL] sp_tao_hang_loat_de_thi ky vong 5 de, thuc te = %', v_so_de_da_tao;
    END IF;

    RAISE NOTICE '[PASS] 4.1 DT15: Da sinh % de thi (DE_MC_2026_01 .. DE_MC_2026_05) tu ma_tran_id = 1 (MT_GK_2026)',
        v_so_de_da_tao;
END $$;

-- 4.2. Truy van danh sach 5 de thi vua sinh (DE_MC_2026_01 .. DE_MC_2026_05)
SELECT
    dt.de_thi_id,
    dt.ma_de,
    dt.ten_de_thi,
    mtd.ma_ky_thi,
    dt.tong_so_cau,
    dt.diem_toi_da,
    COUNT(dtch.cau_hoi_id) AS so_cau_thuc_te,
    SUM(dtch.diem_cau)     AS tong_diem_thuc_te,
    MIN(dtch.thu_tu_cau)   AS thu_tu_dau,
    MAX(dtch.thu_tu_cau)   AS thu_tu_cuoi
FROM de_thi dt
JOIN ma_tran_de mtd ON mtd.ma_tran_id = dt.ma_tran_id
JOIN de_thi_cau_hoi dtch ON dtch.de_thi_id = dt.de_thi_id
WHERE dt.ma_de LIKE 'DE_MC_2026_%'
GROUP BY dt.de_thi_id, dt.ma_de, dt.ten_de_thi, mtd.ma_ky_thi, dt.tong_so_cau, dt.diem_toi_da
ORDER BY dt.ma_de;

-- 4.3. Truy van chung minh chi tiet tung o (de_thi, chu_de, muc_do): 5 de x 15 o = 75 dong
WITH de_minh_chung AS (
    SELECT dt.de_thi_id, dt.ma_de, dt.ma_tran_id
    FROM de_thi dt
    WHERE dt.ma_de LIKE 'DE_MC_2026_%'
),
yeu_cau AS (
    SELECT
        dmc.de_thi_id,
        dmc.ma_de,
        dmc.ma_tran_id,
        ct.chu_de_id,
        ct.muc_do,
        ct.so_cau_hoi AS so_cau_yeu_cau,
        (ct.so_cau_hoi * ct.diem_moi_cau)::NUMERIC(5,2) AS diem_yeu_cau_o
    FROM de_minh_chung dmc
    JOIN chi_tiet_ma_tran ct ON ct.ma_tran_id = dmc.ma_tran_id
),
thuc_te AS (
    SELECT
        dtch.de_thi_id,
        ch.chu_de_id,
        ch.muc_do,
        COUNT(*)::INT AS so_cau_thuc_te,
        SUM(dtch.diem_cau)::NUMERIC(5,2) AS diem_thuc_te_o
    FROM de_thi_cau_hoi dtch
    JOIN de_minh_chung dmc ON dmc.de_thi_id = dtch.de_thi_id
    JOIN cau_hoi ch ON ch.cau_hoi_id = dtch.cau_hoi_id
    GROUP BY dtch.de_thi_id, ch.chu_de_id, ch.muc_do
)
SELECT
    COALESCE(yc.ma_de, dmc2.ma_de)                      AS ma_de,
    mtd.ma_ky_thi,
    cd.ma_chu_de,
    cd.ten_chu_de,
    COALESCE(yc.muc_do, tt.muc_do)                      AS muc_do,
    COALESCE(yc.so_cau_yeu_cau, 0)                      AS so_cau_yeu_cau,
    COALESCE(tt.so_cau_thuc_te, 0)                      AS so_cau_thuc_te,
    COALESCE(yc.diem_yeu_cau_o, 0.00)                   AS diem_yeu_cau_o,
    COALESCE(tt.diem_thuc_te_o, 0.00)                   AS diem_thuc_te_o,
    (
        COALESCE(yc.so_cau_yeu_cau, 0) = COALESCE(tt.so_cau_thuc_te, 0)
        AND COALESCE(yc.diem_yeu_cau_o, 0.00) = COALESCE(tt.diem_thuc_te_o, 0.00)
    )                                                   AS khop_ma_tran,
    CASE
        WHEN COALESCE(yc.so_cau_yeu_cau, 0) = COALESCE(tt.so_cau_thuc_te, 0)
         AND COALESCE(yc.diem_yeu_cau_o, 0.00) = COALESCE(tt.diem_thuc_te_o, 0.00)
        THEN 'KHOP_MA_TRAN'
        ELSE 'LECH'
    END                                                 AS trang_thai_kiem_chung
FROM yeu_cau yc
FULL OUTER JOIN thuc_te tt
             ON tt.de_thi_id = yc.de_thi_id
            AND tt.chu_de_id = yc.chu_de_id
            AND tt.muc_do = yc.muc_do
JOIN de_minh_chung dmc2 ON dmc2.de_thi_id = COALESCE(yc.de_thi_id, tt.de_thi_id)
JOIN ma_tran_de mtd ON mtd.ma_tran_id = dmc2.ma_tran_id
JOIN chu_de cd ON cd.chu_de_id = COALESCE(yc.chu_de_id, tt.chu_de_id)
ORDER BY ma_de, cd.thu_tu_hien_thi,
         CASE COALESCE(yc.muc_do, tt.muc_do)
             WHEN 'de' THEN 1
             WHEN 'trung_binh' THEN 2
             ELSE 3
         END;

-- 4.4. Truy van tong hop ket luan 5 de (0 o lech + tap cau hoi ngau nhien phan biet)
WITH de_minh_chung AS (
    SELECT dt.de_thi_id, dt.ma_de, dt.ma_tran_id
    FROM de_thi dt
    WHERE dt.ma_de LIKE 'DE_MC_2026_%'
),
yeu_cau AS (
    SELECT
        dmc.de_thi_id,
        ct.chu_de_id,
        ct.muc_do,
        ct.so_cau_hoi AS so_cau_yeu_cau,
        (ct.so_cau_hoi * ct.diem_moi_cau)::NUMERIC(5,2) AS diem_yeu_cau_o
    FROM de_minh_chung dmc
    JOIN chi_tiet_ma_tran ct ON ct.ma_tran_id = dmc.ma_tran_id
),
thuc_te AS (
    SELECT
        dtch.de_thi_id,
        ch.chu_de_id,
        ch.muc_do,
        COUNT(*)::INT AS so_cau_thuc_te,
        SUM(dtch.diem_cau)::NUMERIC(5,2) AS diem_thuc_te_o
    FROM de_thi_cau_hoi dtch
    JOIN de_minh_chung dmc ON dmc.de_thi_id = dtch.de_thi_id
    JOIN cau_hoi ch ON ch.cau_hoi_id = dtch.cau_hoi_id
    GROUP BY dtch.de_thi_id, ch.chu_de_id, ch.muc_do
),
doi_chieu_o AS (
    SELECT
        COALESCE(yc.de_thi_id, tt.de_thi_id) AS de_thi_id,
        (
            COALESCE(yc.so_cau_yeu_cau, 0) = COALESCE(tt.so_cau_thuc_te, 0)
            AND COALESCE(yc.diem_yeu_cau_o, 0.00) = COALESCE(tt.diem_thuc_te_o, 0.00)
        ) AS khop
    FROM yeu_cau yc
    FULL OUTER JOIN thuc_te tt
                 ON tt.de_thi_id = yc.de_thi_id
                AND tt.chu_de_id = yc.chu_de_id
                AND tt.muc_do = yc.muc_do
),
tong_hop_o AS (
    SELECT
        de_thi_id,
        COUNT(*) AS so_o_kiem_tra,
        COUNT(*) FILTER (WHERE khop) AS so_o_khop,
        COUNT(*) FILTER (WHERE NOT khop) AS so_o_lech
    FROM doi_chieu_o
    GROUP BY de_thi_id
),
tap_cau_hoi AS (
    SELECT
        dtch.de_thi_id,
        COUNT(*) AS tong_cau_thuc_te,
        SUM(dtch.diem_cau) AS tong_diem_thuc_te,
        ARRAY_AGG(dtch.cau_hoi_id ORDER BY dtch.cau_hoi_id) AS danh_sach_cau_hoi_sap_xep
    FROM de_thi_cau_hoi dtch
    JOIN de_minh_chung dmc ON dmc.de_thi_id = dtch.de_thi_id
    GROUP BY dtch.de_thi_id
)
SELECT
    dmc.ma_de,
    tho.so_o_kiem_tra,
    tho.so_o_khop,
    tho.so_o_lech,
    tch.tong_cau_thuc_te,
    tch.tong_diem_thuc_te,
    CASE WHEN tho.so_o_lech = 0 THEN 'KHOP_MA_TRAN' ELSE 'LECH' END AS ket_luan,
    tch.danh_sach_cau_hoi_sap_xep
FROM de_minh_chung dmc
JOIN tong_hop_o tho ON tho.de_thi_id = dmc.de_thi_id
JOIN tap_cau_hoi tch ON tch.de_thi_id = dmc.de_thi_id
ORDER BY dmc.ma_de;

-- 4.5. Kiem chung tu dong (ASSERT) 5 de DE_MC_2026_01..05 dat chuan 100% va khong trung tap cau hoi
DO $$
DECLARE
    v_so_de             INT;
    v_so_tap_khac_nhau  INT;
    v_so_o_lech         INT;
    v_non_ready         INT;
BEGIN
    WITH de_minh_chung AS (
        SELECT dt.de_thi_id, dt.ma_de, dt.ma_tran_id
        FROM de_thi dt
        WHERE dt.ma_de LIKE 'DE_MC_2026_%'
    ),
    tap_cau AS (
        SELECT
            dtch.de_thi_id,
            ARRAY_AGG(dtch.cau_hoi_id ORDER BY dtch.cau_hoi_id) AS q_set
        FROM de_thi_cau_hoi dtch
        JOIN de_minh_chung dmc ON dmc.de_thi_id = dtch.de_thi_id
        GROUP BY dtch.de_thi_id
    ),
    yeu_cau AS (
        SELECT dmc.de_thi_id, ct.chu_de_id, ct.muc_do, ct.so_cau_hoi,
               (ct.so_cau_hoi * ct.diem_moi_cau)::NUMERIC(5,2) AS diem_o
        FROM de_minh_chung dmc
        JOIN chi_tiet_ma_tran ct ON ct.ma_tran_id = dmc.ma_tran_id
    ),
    thuc_te AS (
        SELECT dtch.de_thi_id, ch.chu_de_id, ch.muc_do,
               COUNT(*)::INT AS so_cau_tt, SUM(dtch.diem_cau)::NUMERIC(5,2) AS diem_o_tt
        FROM de_thi_cau_hoi dtch
        JOIN de_minh_chung dmc ON dmc.de_thi_id = dtch.de_thi_id
        JOIN cau_hoi ch ON ch.cau_hoi_id = dtch.cau_hoi_id
        GROUP BY dtch.de_thi_id, ch.chu_de_id, ch.muc_do
    )
    SELECT
        (SELECT COUNT(*) FROM de_minh_chung),
        (SELECT COUNT(DISTINCT q_set) FROM tap_cau),
        (SELECT COUNT(*)
         FROM yeu_cau yc
         FULL OUTER JOIN thuc_te tt
                      ON tt.de_thi_id = yc.de_thi_id
                     AND tt.chu_de_id = yc.chu_de_id
                     AND tt.muc_do = yc.muc_do
         WHERE COALESCE(yc.so_cau_hoi, 0) <> COALESCE(tt.so_cau_tt, 0)
            OR COALESCE(yc.diem_o, 0.00) <> COALESCE(tt.diem_o_tt, 0.00)),
        (SELECT COUNT(*)
         FROM de_thi_cau_hoi dtch
         JOIN de_minh_chung dmc ON dmc.de_thi_id = dtch.de_thi_id
         JOIN cau_hoi ch ON ch.cau_hoi_id = dtch.cau_hoi_id
         WHERE ch.trang_thai <> 'san_sang')
    INTO v_so_de, v_so_tap_khac_nhau, v_so_o_lech, v_non_ready;

    IF v_so_de <> 5 OR v_so_tap_khac_nhau <> 5 OR v_so_o_lech <> 0 OR v_non_ready <> 0 THEN
        RAISE EXCEPTION '[FAIL] DT15 Proof (sp_tao_hang_loat_de_thi): so_de=%, tap_khac_nhau=%, o_lech=%, non_ready=%',
            v_so_de, v_so_tap_khac_nhau, v_so_o_lech, v_non_ready;
    END IF;

    RAISE NOTICE '[PASS] 4.5 DT15 Proof (sp_tao_hang_loat_de_thi): Ca 5 de DE_MC_2026_01..05 khop 100%% ma tran (0 o lech / 75 o), 5 tap cau hoi phan biet';
END $$;

-- 4.6. Kiem chung bo sung: Goi fn_sinh_de_theo_ma_tran(1) 5 lan lien tiep (CLO3 + DT15)
WITH nam_lan_sinh AS MATERIALIZED (
    SELECT
        g.lan_sinh,
        q.thu_tu_cau,
        q.cau_hoi_id,
        q.chu_de_id,
        q.muc_do,
        q.diem_cau
    FROM generate_series(1, 5) AS g(lan_sinh)
    -- Tham chieu g.lan_sinh trong doi so de ngan PostgreSQL de-lateralize Function Scan
    CROSS JOIN LATERAL fn_sinh_de_theo_ma_tran(CASE WHEN g.lan_sinh > 0 THEN 1 END) AS q
),
yeu_cau AS (
    SELECT
        g.lan_sinh,
        ct.chu_de_id,
        ct.muc_do,
        ct.so_cau_hoi
    FROM generate_series(1, 5) AS g(lan_sinh)
    CROSS JOIN chi_tiet_ma_tran ct
    WHERE ct.ma_tran_id = 1
),
thuc_te AS (
    SELECT
        lan_sinh,
        chu_de_id,
        muc_do,
        COUNT(*)::INT AS so_cau_thuc_te
    FROM nam_lan_sinh
    GROUP BY lan_sinh, chu_de_id, muc_do
),
kiem_tra_o AS (
    SELECT
        COALESCE(yc.lan_sinh, tt.lan_sinh) AS lan_sinh,
        (COALESCE(yc.so_cau_hoi, 0) = COALESCE(tt.so_cau_thuc_te, 0)) AS khop
    FROM yeu_cau yc
    FULL OUTER JOIN thuc_te tt
                 ON tt.lan_sinh = yc.lan_sinh
                AND tt.chu_de_id = yc.chu_de_id
                AND tt.muc_do = yc.muc_do
),
kt_tong AS (
    SELECT
        lan_sinh,
        COUNT(*) AS so_o_kiem_tra,
        COUNT(*) FILTER (WHERE khop) AS so_o_khop,
        COUNT(*) FILTER (WHERE NOT khop) AS so_o_lech
    FROM kiem_tra_o
    GROUP BY lan_sinh
),
thong_ke_lan_sinh AS (
    SELECT
        nls.lan_sinh,
        COUNT(*) AS tong_so_cau,
        COUNT(DISTINCT nls.cau_hoi_id) AS so_cau_khong_trung,
        SUM(nls.diem_cau) AS tong_diem,
        ARRAY_AGG(nls.cau_hoi_id ORDER BY nls.cau_hoi_id) AS tap_cau_hoi
    FROM nam_lan_sinh nls
    GROUP BY nls.lan_sinh
)
SELECT
    tk.lan_sinh,
    tk.tong_so_cau,
    tk.so_cau_khong_trung,
    tk.tong_diem,
    kt.so_o_kiem_tra,
    kt.so_o_khop,
    kt.so_o_lech,
    CASE WHEN kt.so_o_lech = 0 THEN 'KHOP_MA_TRAN' ELSE 'LECH' END AS ket_luan,
    tk.tap_cau_hoi
FROM thong_ke_lan_sinh tk
JOIN kt_tong kt ON kt.lan_sinh = tk.lan_sinh
ORDER BY tk.lan_sinh;

-- 4.7. Kiem chung tu dong 5 lan goi fn_sinh_de_theo_ma_tran(1)
DO $$
DECLARE
    v_lan_hop_le        INT;
    v_so_tap_khac_nhau  INT;
    v_tong_o_lech       INT;
BEGIN
    WITH nam_lan_sinh AS MATERIALIZED (
        SELECT
            g.lan_sinh,
            q.cau_hoi_id,
            q.chu_de_id,
            q.muc_do,
            q.diem_cau
        FROM generate_series(1, 5) AS g(lan_sinh)
        -- Tham chieu g.lan_sinh trong doi so de goi ham doc lap cho tung lan_sinh 1..5
        CROSS JOIN LATERAL fn_sinh_de_theo_ma_tran(CASE WHEN g.lan_sinh > 0 THEN 1 END) AS q
    ),
    tap_cau AS (
        SELECT
            lan_sinh,
            COUNT(*) AS so_cau,
            SUM(diem_cau) AS tong_diem,
            ARRAY_AGG(cau_hoi_id ORDER BY cau_hoi_id) AS q_set
        FROM nam_lan_sinh
        GROUP BY lan_sinh
    ),
    yeu_cau AS (
        SELECT g.lan_sinh, ct.chu_de_id, ct.muc_do, ct.so_cau_hoi
        FROM generate_series(1, 5) AS g(lan_sinh)
        CROSS JOIN chi_tiet_ma_tran ct
        WHERE ct.ma_tran_id = 1
    ),
    thuc_te AS (
        SELECT lan_sinh, chu_de_id, muc_do, COUNT(*)::INT AS so_cau_tt
        FROM nam_lan_sinh
        GROUP BY lan_sinh, chu_de_id, muc_do
    )
    SELECT
        (SELECT COUNT(*) FROM tap_cau WHERE so_cau = 20 AND tong_diem = 10.00),
        (SELECT COUNT(DISTINCT q_set) FROM tap_cau),
        (SELECT COUNT(*)
         FROM yeu_cau yc
         FULL OUTER JOIN thuc_te tt
                      ON tt.lan_sinh = yc.lan_sinh
                     AND tt.chu_de_id = yc.chu_de_id
                     AND tt.muc_do = yc.muc_do
         WHERE COALESCE(yc.so_cau_hoi, 0) <> COALESCE(tt.so_cau_tt, 0))
    INTO v_lan_hop_le, v_so_tap_khac_nhau, v_tong_o_lech;

    IF v_lan_hop_le <> 5 OR v_so_tap_khac_nhau <> 5 OR v_tong_o_lech <> 0 THEN
        RAISE EXCEPTION '[FAIL] fn_sinh_de_theo_ma_tran(1) x 5: lan_hop_le=%, tap_khac_nhau=%, o_lech=%',
            v_lan_hop_le, v_so_tap_khac_nhau, v_tong_o_lech;
    END IF;

    RAISE NOTICE '[PASS] 4.7 DT15 Proof (fn_sinh_de_theo_ma_tran): 5/5 lan sinh khop ma tran (0 o lech), 5 tap cau hoi phan biet';
END $$;
```

#### 7.3.8. `src/README.md` — Hướng dẫn triển khai, chạy kiểm thử và sao lưu/phục hồi PostgreSQL 18

````markdown
# Hướng dẫn cài đặt, chạy kiểm thử và sao lưu/phục hồi CSDL — Đề tài DT15

**Đề tài DT15:** Hệ thống Thi trắc nghiệm trực tuyến  
**Hệ quản trị CSDL:** PostgreSQL 18 (SQL & PL/pgSQL)  
**Thư mục mã nguồn:** `src/`

---

## 1. Cấu trúc thư mục `src/` và thứ tự thực thi bắt buộc

Các tệp SQL phải được thực thi **đúng thứ tự từ `01` đến `07`** trên một cơ sở dữ liệu trống (encoding `UTF8`):

| Thứ tự | Tệp | Nội dung chính | Chuẩn đầu ra |
| :---: | :--- | :--- | :---: |
| 1 | `01_schema.sql` | Tạo 9 bảng (`chu_de`, `sinh_vien`, `cau_hoi`, `ma_tran_de`, `chi_tiet_ma_tran`, `de_thi`, `de_thi_cau_hoi`, `bai_lam`, `chi_tiet_bai_lam`), khóa chính/ngoại, ràng buộc `CHECK`/`UNIQUE`/`NOT NULL` và 7 chỉ mục (idempotent). | CLO1 |
| 2 | `02_data.sql` | Nạp dữ liệu mẫu: 6 chủ đề, 30 sinh viên, 4 ma trận đề (42 ô chi tiết), 186 câu hỏi (180 `san_sang`), 3 đề thi khởi tạo, 25 bài làm, 485 chi tiết bài làm và đồng bộ sequence. | CLO1 & DT15 |
| 3 | `03_queries_views.sql` | 7 truy vấn nghiệp vụ (`Q1..Q7`: `JOIN`, Subquery/`EXISTS`, `GROUP BY + HAVING`, `EXCEPT`, `CTE` + Window Function, đối chiếu ma trận), View `vw_chi_tiet_ket_qua_bai_lam` và Materialized View `mv_thong_ke_cau_hoi`. | CLO1 |
| 4 | `04_procedures.sql` | 3 thủ tục lưu trữ: `sp_tao_de_tu_ma_tran`, `sp_nop_bai_va_cham_diem`, `sp_tao_hang_loat_de_thi` (chạy trước `05_functions.sql`, không chứa lệnh `CALL` cấp tệp). | CLO2 |
| 5 | `05_functions.sql` | 4 hàm người dùng định nghĩa: `fn_sinh_de_theo_ma_tran` (`VOLATILE`), `fn_cham_diem_bai_lam` (`STABLE`), `fn_thong_ke_ty_le_dung_cau_hoi` (`STABLE`), `fn_quy_doi_xep_loai` (`IMMUTABLE`). | CLO3 & DT15 |
| 6 | `06_triggers.sql` | 3 Trigger & Trigger Function: `trg_kiem_tra_chi_tiet_bai_lam`, `trg_bao_ve_cau_hoi`, `trg_dong_bo_de_thi` (bao phủ `INSERT/UPDATE/DELETE`, `BEFORE/AFTER`, `OLD/NEW`). | CLO4 |
| 7 | `07_tests.sql` | Bộ kiểm thử tổng hợp (ca hợp lệ & vi phạm cho tất cả hàm, trigger, thủ tục) và minh chứng sinh 5 đề từ `ma_tran_id = 1` (`MT_GK_2026`) khớp 100% ma trận. | CLO2–4 & DT15 |

---

## 2. Hướng dẫn chạy tuần tự `01_schema.sql` .. `07_tests.sql`

### Cách A: Chạy bằng dòng lệnh `psql` (Windows PowerShell)

> **Lưu ý trên Windows:** Nếu `psql` chưa có trong biến môi trường `PATH`, hãy dùng đường dẫn đầy đủ tới thư mục `bin` của PostgreSQL 18 (mặc định là `C:\Program Files\PostgreSQL\18\bin`).

1. **Mở PowerShell tại thư mục gốc dự án** (`c:\NAM3\Hệ quản trị cơ sở dữ liệu`) và cấu hình UTF-8 để hiển thị tiếng Việt chính xác:

```powershell
chcp 65001
$env:PGCLIENTENCODING = "UTF8"
$pgBin = "C:\Program Files\PostgreSQL\18\bin"
```

2. **Tạo cơ sở dữ liệu trống `dt15_trac_nghiem`** (nhập mật khẩu tài khoản `postgres` khi được hỏi, hoặc đặt biến `$env:PGPASSWORD`):

```powershell
& "$pgBin\psql.exe" -h localhost -U postgres -d postgres -v ON_ERROR_STOP=1 -c "DROP DATABASE IF EXISTS dt15_trac_nghiem;"
& "$pgBin\psql.exe" -h localhost -U postgres -d postgres -v ON_ERROR_STOP=1 -c "CREATE DATABASE dt15_trac_nghiem WITH ENCODING 'UTF8';"
```

3. **Chạy tuần tự từng tệp từ `01` đến `07`** với cờ `-v ON_ERROR_STOP=1` để dừng ngay nếu có lỗi:

```powershell
$files = @(
    "src/01_schema.sql",
    "src/02_data.sql",
    "src/03_queries_views.sql",
    "src/04_procedures.sql",
    "src/05_functions.sql",
    "src/06_triggers.sql",
    "src/07_tests.sql"
)

foreach ($f in $files) {
    Write-Host "=== Dang chay $f ===" -ForegroundColor Cyan
    & "$pgBin\psql.exe" -h localhost -U postgres -d dt15_trac_nghiem -v ON_ERROR_STOP=1 -f $f
    if ($LASTEXITCODE -ne 0) { throw "Loi khi chay $f" }
}
```

Hoặc sau khi kết nối vào `psql` (`& "$pgBin\psql.exe" -h localhost -U postgres -d dt15_trac_nghiem`), chạy lần lượt bằng lệnh `\i` (luôn dùng dấu `/` trong đường dẫn trên Windows):

```sql
\set ON_ERROR_STOP on
\i src/01_schema.sql
\i src/02_data.sql
\i src/03_queries_views.sql
\i src/04_procedures.sql
\i src/05_functions.sql
\i src/06_triggers.sql
\i src/07_tests.sql
```

### Cách B: Chạy bằng giao diện `pgAdmin 4`

1. Mở **pgAdmin 4** và kết nối tới máy chủ **PostgreSQL 18**.
2. Chuột phải vào **Databases** -> **Create** -> **Database...**:
   - **Database:** `dt15_trac_nghiem`
   - Tab **Definition** -> **Encoding:** `UTF8`
   - Nhấn **Save**.
3. Chuột phải vào cơ sở dữ liệu `dt15_trac_nghiem` vừa tạo -> chọn **Query Tool**.
4. Nhấn nút **Open File** (biểu tượng thư mục) và mở **lần lượt từng tệp** theo đúng thứ tự:
   1. `src/01_schema.sql` -> nhấn **Execute / Refresh (F5)**
   2. `src/02_data.sql` -> nhấn **F5**
   3. `src/03_queries_views.sql` -> nhấn **F5**
   4. `src/04_procedures.sql` -> nhấn **F5**
   5. `src/05_functions.sql` -> nhấn **F5**
   6. `src/06_triggers.sql` -> nhấn **F5**
   7. `src/07_tests.sql` -> nhấn **F5** (xem tab **Messages** để kiểm tra toàn bộ thông báo `[PASS]` và `[PASS - Expected Error]`, và tab **Data Output** cho bảng đối chiếu 5 đề ở Phần 4).

---

## 3. Sao lưu cơ sở dữ liệu bằng `pg_dump -Fc` (tạo tệp `.backup`)

Sử dụng định dạng tùy biến **Custom (`-Fc`)** để nén dữ liệu và hỗ trợ phục hồi linh hoạt qua `pg_restore`:

```powershell
$pgBin = "C:\Program Files\PostgreSQL\18\bin"
New-Item -ItemType Directory -Force -Path backup | Out-Null

& "$pgBin\pg_dump.exe" `
    -h localhost `
    -U postgres `
    -d dt15_trac_nghiem `
    -Fc `
    -v `
    -f "backup/dt15_trac_nghiem.backup"
```

Kiểm tra mục lục bên trong tệp sao lưu vừa tạo:

```powershell
& "$pgBin\pg_restore.exe" -l "backup/dt15_trac_nghiem.backup" | Select-Object -First 30
```

---

## 4. Phục hồi bằng `pg_restore` vào một cơ sở dữ liệu trống

### Cách 1: Phục hồi vào CSDL trống đã tạo sẵn

1. Tạo một CSDL trống mới (ví dụ `dt15_restore_test`):

```powershell
$pgBin = "C:\Program Files\PostgreSQL\18\bin"
& "$pgBin\psql.exe" -h localhost -U postgres -d postgres -v ON_ERROR_STOP=1 -c "DROP DATABASE IF EXISTS dt15_restore_test;"
& "$pgBin\psql.exe" -h localhost -U postgres -d postgres -v ON_ERROR_STOP=1 -c "CREATE DATABASE dt15_restore_test WITH ENCODING 'UTF8';"
```

2. Chạy `pg_restore` nạp toàn bộ bảng, dữ liệu, View/Materialized View, Procedure, Function, Trigger và giá trị Sequence vào `dt15_restore_test`:

```powershell
& "$pgBin\pg_restore.exe" `
    -h localhost `
    -U postgres `
    -d dt15_restore_test `
    --no-owner `
    --exit-on-error `
    -v `
    "backup/dt15_trac_nghiem.backup"
```

### Cách 2: Tự động tạo CSDL từ tệp `.backup` bằng cờ `-C` (`--create`)

Nếu muốn `pg_restore` tự tạo lại đúng tên CSDL gốc (khi `dt15_trac_nghiem` chưa tồn tại), kết nối vào database bảo trì `postgres` kèm cờ `-C`:

```powershell
& "$pgBin\pg_restore.exe" `
    -h localhost `
    -U postgres `
    -d postgres `
    -C `
    --no-owner `
    --exit-on-error `
    -v `
    "backup/dt15_trac_nghiem.backup"
```

### Kiểm tra nhanh sau khi phục hồi

```powershell
& "$pgBin\psql.exe" -h localhost -U postgres -d dt15_restore_test -c "
SELECT 'chu_de' AS bang, COUNT(*) AS so_dong FROM chu_de
UNION ALL SELECT 'sinh_vien', COUNT(*) FROM sinh_vien
UNION ALL SELECT 'cau_hoi', COUNT(*) FROM cau_hoi
UNION ALL SELECT 'ma_tran_de', COUNT(*) FROM ma_tran_de
UNION ALL SELECT 'de_thi', COUNT(*) FROM de_thi
UNION ALL SELECT 'bai_lam', COUNT(*) FROM bai_lam
UNION ALL SELECT 'chi_tiet_bai_lam', COUNT(*) FROM chi_tiet_bai_lam;
"
```
````
