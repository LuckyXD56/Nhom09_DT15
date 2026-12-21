# NHẬT KÝ LÀM VIỆC NHÓM — ĐỀ TÀI DT15

**Môn học:** Hệ quản trị Cơ sở dữ liệu (`31241283`)  
**Đề tài:** DT15 — Thi trắc nghiệm trực tuyến (PostgreSQL 18)  
**Thời gian thực hiện:** `[Từ ngày .../.../2026 đến ngày .../.../2026]`

---

## 1. Thông tin liên hệ và vai trò thành viên

| STT | Họ và tên (MSSV) | Vai trò trong nhóm | Phụ trách chính | Ghi chú |
| :-: | :--- | :--- | :--- | :--- |
| 1 | `[Thành viên 1 (MSSV)]` | Nhóm trưởng | Phân tích nghiệp vụ, `01_schema.sql`, `02_data.sql` | |
| 2 | `[Thành viên 2 (MSSV)]` | Thành viên | Truy vấn, `VIEW`, `MATERIALIZED VIEW` (`03_queries_views.sql`) | |
| 3 | `[Thành viên 3 (MSSV)]` | Thành viên | Thủ tục lưu trữ (`04_procedures.sql`) | |
| 4 | `[Thành viên 4 (MSSV)]` | Thành viên | Hàm định nghĩa (`05_functions.sql` — sinh đề & chấm điểm) | |
| 5 | `[Thành viên 5 (MSSV)]` | Thành viên | Bẫy sự kiện / Trigger (`06_triggers.sql`) | |
| 6 | `[Thành viên 6 (MSSV)]` | Thành viên | Kiểm thử (`07_tests.sql`), `pg_dump`/`pg_restore`, Báo cáo & Slide | |

---

## 2. Nhật ký tiến độ theo tuần

### Tuần 1 (`[dd/mm - dd/mm/2026]`): Khởi động, phân tích nghiệp vụ & quy tắc `R1`–`R12`
- **Mục tiêu tuần:** Thống nhất phạm vi đề tài DT15, xác định thực thể, quy tắc nghiệp vụ và phân công công việc.
- **Thành viên tham gia:** Cả nhóm (`[Thành viên 1..6]`).
- **Công việc đã hoàn thành:**
  - `[ ]` Đọc kỹ yêu cầu đề tài DT15 và chuẩn đầu ra CLO1–CLO4.
  - `[ ]` Thảo luận quy trình thi trắc nghiệm theo ma trận chủ đề & độ khó.
  - `[ ]` Chốt danh sách quy tắc nghiệp vụ `R1`–`R12` và phân công phụ trách từng tệp `.sql`.
- **Vấn đề gặp phải & hướng giải quyết:** `[Ghi nhận nếu có, ví dụ: thống nhất thang điểm mỗi câu chia theo tổng điểm ma trận hay lấy điểm mặc định câu hỏi]`.
- **Minh chứng / Tài liệu:** Khung mục 1, mục 2 trong `docs/BaoCao_DT15.md`.

### Tuần 2 (`[dd/mm - dd/mm/2026]`): Thiết kế CSDL, vẽ ERD & tạo dữ liệu mẫu (`CLO1`)
- **Mục tiêu tuần:** Hoàn thiện lược đồ CSDL (`01_schema.sql`), vẽ ERD và sinh dữ liệu mẫu đủ lớn (`02_data.sql`).
- **Thành viên tham gia:** `[Thành viên 1]`, `[Thành viên 6]` (rà soát), cả nhóm góp ý.
- **Công việc đã hoàn thành:**
  - `[ ]` Cài đặt cấu trúc bảng, khóa chính, khóa ngoại, `CHECK`, `UNIQUE` trong `src/01_schema.sql`.
  - `[ ]` Nạp ngân hàng câu hỏi (`>= 120` câu phân bổ đủ mọi chủ đề/độ khó), sinh viên, ma trận đề và dữ liệu bài làm trong `src/02_data.sql`.
  - `[ ]` Chạy thử trên PostgreSQL 18 sạch không phát sinh lỗi.
- **Vấn đề gặp phải & hướng giải quyết:** `[Ví dụ: cân đối số câu ở từng ô (chủ đề, độ khó) để đảm bảo đủ nguồn sinh 5 đề liên tiếp từ cùng 1 ma trận]`.
- **Minh chứng / Tài liệu:** `src/01_schema.sql`, `src/02_data.sql`.

### Tuần 3 (`[dd/mm - dd/mm/2026]`): Cài đặt Truy vấn, View & Thủ tục lưu trữ (`CLO1` & `CLO2`)
- **Mục tiêu tuần:** Hoàn thiện các truy vấn phân tích, khung nhìn và thủ tục lưu trữ.
- **Thành viên tham gia:** `[Thành viên 2]`, `[Thành viên 3]`.
- **Công việc đã hoàn thành:**
  - `[ ]` Xây dựng các truy vấn đa bảng, `VIEW` và `MATERIALIZED VIEW` trong `src/03_queries_views.sql`.
  - `[ ]` Xây dựng các `PROCEDURE` nghiệp vụ trong `src/04_procedures.sql`.
- **Vấn đề gặp phải & hướng giải quyết:** `[Ghi nhận cụ thể]`.
- **Minh chứng / Tài liệu:** `src/03_queries_views.sql`, `src/04_procedures.sql`.

### Tuần 4 (`[dd/mm - dd/mm/2026]`): Cài đặt Hàm định nghĩa (`CLO3` — Trọng tâm DT15) & Trigger (`CLO4`)
- **Mục tiêu tuần:** Hoàn thiện hàm sinh đề ngẫu nhiên theo ma trận, hàm chấm điểm bài thi và hệ thống Trigger.
- **Thành viên tham gia:** `[Thành viên 4]`, `[Thành viên 5]`.
- **Công việc đã hoàn thành:**
  - `[ ]` Xây dựng các hàm với phân loại chính xác `IMMUTABLE / STABLE / VOLATILE` trong `src/05_functions.sql`.
  - `[ ]` Thử nghiệm sinh 5 đề từ cùng 1 ma trận mẫu và viết truy vấn đối chứng.
  - `[ ]` Xây dựng Trigger & Trigger Function trong `src/06_triggers.sql`.
- **Vấn đề gặp phải & hướng giải quyết:** `[Ví dụ: xử lý thứ tự cài đặt Trigger tránh xung đột với quy trình chấm điểm tự động]`.
- **Minh chứng / Tài liệu:** `src/05_functions.sql`, `src/06_triggers.sql`.

### Tuần 5 (`[dd/mm - dd/mm/2026]`): Kiểm thử toàn hệ thống, Sao lưu & Phục hồi (`07_tests.sql`)
- **Mục tiêu tuần:** Chạy kiểm thử end-to-end toàn bộ kịch bản hợp lệ, vi phạm và kiểm chứng `pg_dump` / `pg_restore`.
- **Thành viên tham gia:** `[Thành viên 6]` chủ trì, toàn nhóm sửa lỗi nếu có.
- **Công việc đã hoàn thành:**
  - `[ ]` Viết và chạy `src/07_tests.sql` bao phủ mọi đối tượng (`VIEW`, `PROCEDURE`, `FUNCTION`, `TRIGGER`) với ít nhất 2 ca/đối tượng.
  - `[ ]` Xuất file sao lưu `pg_dump -Fc` và phục hồi kiểm chứng trên CSDL mới bằng `pg_restore`.
  - `[ ]` Cập nhật kết quả thực tế vào `docs/BaoCao_DT15.md`.
- **Vấn đề gặp phải & hướng giải quyết:** `[Ghi nhận lỗi phát hiện trong quá trình test và cách khắc phục]`.
- **Minh chứng / Tài liệu:** `src/07_tests.sql`, `src/README.md`, nhật ký chạy `psql`.

### Tuần 6 (`[dd/mm - dd/mm/2026]`): Hoàn thiện Báo cáo, Slide & Tập duyệt Demo
- **Mục tiêu tuần:** Rà soát chéo toàn bộ báo cáo, hoàn thiện slide và chạy thử kịch bản demo 5 phút.
- **Thành viên tham gia:** Cả nhóm (`[Thành viên 1..6]`).
- **Công việc đã hoàn thành:**
  - `[ ]` Rà soát chính tả, định dạng, trích dẫn tài liệu PostgreSQL 18 trong `docs/BaoCao_DT15.md`.
  - `[ ]` Hoàn thiện slide từ `docs/Slide_Outline.md` và phân vai trình bày, demo, trả lời Q&A.
  - `[ ]` Tập duyệt đúng khung thời gian 20 phút (10' trình bày + 5' demo + 5' Q&A).
- **Vấn đề gặp phải & hướng giải quyết:** `[Ghi nhận nếu có]`.
- **Minh chứng / Tài liệu:** `docs/BaoCao_DT15.md`, `docs/Slide_Outline.md`.

---

## 3. Tổng kết đánh giá đóng góp cuối kỳ

| Thành viên | Tỷ lệ hoàn thành công việc được giao | Đúng hạn | Đóng góp (%) | Chữ ký / Xác nhận |
| :--- | :---: | :---: | :---: | :---: |
| `[Thành viên 1 (MSSV)]` | `[100%]` | `[Có/Không]` | 18% | |
| `[Thành viên 2 (MSSV)]` | `[100%]` | `[Có/Không]` | 16% | |
| `[Thành viên 3 (MSSV)]` | `[100%]` | `[Có/Không]` | 16% | |
| `[Thành viên 4 (MSSV)]` | `[100%]` | `[Có/Không]` | 20% | |
| `[Thành viên 5 (MSSV)]` | `[100%]` | `[Có/Không]` | 16% | |
| `[Thành viên 6 (MSSV)]` | `[100%]` | `[Có/Không]` | 14% | |
