# Hướng dẫn cài đặt, chạy kiểm thử và sao lưu/phục hồi CSDL — Đề tài DT15

**Đề tài DT15:** Hệ thống Thi trắc nghiệm trực tuyến  
**Hệ quản trị CSDL:** PostgreSQL 18 (SQL & PL/pgSQL)  
**Thư mục mã nguồn:** `src/`

---

## 1. Cấu trúc thư mục `src/` và thứ tự thực thi bắt buộc

Các tệp SQL phải được thực thi **đúng thứ tự từ `01` đến `07`** trên một cơ sở dữ liệu trống (encoding `UTF8`):

| Thứ tự | Tệp | Nội dung chính | Chuẩn đầu ra |
| :---: | :--- | :--- | :---: |
| 1 | `01_schema.sql` | Tạo 10 bảng (`chu_de`, `sinh_vien`, `cau_hoi`, `ma_tran_de`, `chi_tiet_ma_tran`, `de_thi`, `de_thi_cau_hoi`, `bai_lam`, `chi_tiet_bai_lam`, `nhat_ky_giam_sat`), khóa chính/ngoại, ràng buộc `CHECK`/`UNIQUE`/`NOT NULL` và 8 chỉ mục (idempotent). | CLO1 |
| 2 | `02_data.sql` | Nạp dữ liệu mẫu: 6 chủ đề, 30 sinh viên, 4 ma trận đề (42 ô chi tiết), 186 câu hỏi (180 `san_sang`), 3 đề thi khởi tạo, 25 bài làm, 485 chi tiết bài làm và đồng bộ sequence. | CLO1 & DT15 |
| 3 | `03_queries_views.sql` | 7 truy vấn nghiệp vụ (`Q1..Q7`: `JOIN`, Subquery/`EXISTS`, `GROUP BY + HAVING`, `EXCEPT`, `CTE` + Window Function, đối chiếu ma trận), View `vw_chi_tiet_ket_qua_bai_lam` và Materialized View `mv_thong_ke_cau_hoi`. | CLO1 |
| 4 | `04_procedures.sql` | 3 thủ tục lưu trữ: `sp_tao_de_tu_ma_tran`, `sp_nop_bai_va_cham_diem`, `sp_tao_hang_loat_de_thi` (chạy trước `05_functions.sql`, không chứa lệnh `CALL` cấp tệp). | CLO2 |
| 5 | `05_functions.sql` | 4 hàm người dùng định nghĩa: `fn_sinh_de_theo_ma_tran` (`VOLATILE`), `fn_cham_diem_bai_lam` (`STABLE`), `fn_thong_ke_ty_le_dung_cau_hoi` (`STABLE`), `fn_quy_doi_xep_loai` (`IMMUTABLE`). | CLO3 & DT15 |
| 6 | `06_triggers.sql` | 5 Trigger & Trigger Function: `trg_kiem_tra_chi_tiet_bai_lam`, `trg_bao_ve_cau_hoi`, `trg_dong_bo_de_thi`, `trg_bao_ve_bai_lam`, `trg_cap_nhat_vi_pham_bai_lam` (bao phủ `INSERT/UPDATE/DELETE`, `BEFORE/AFTER`, `OLD/NEW` và chống gian lận). | CLO4 |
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

2. **Tạo cơ sở dữ liệu trống `dt15_thi_trac_nghiem`** (nhập mật khẩu tài khoản `postgres` khi được hỏi, hoặc đặt biến `$env:PGPASSWORD`):

```powershell
& "$pgBin\psql.exe" -h localhost -U postgres -d postgres -v ON_ERROR_STOP=1 -c "DROP DATABASE IF EXISTS dt15_thi_trac_nghiem;"
& "$pgBin\psql.exe" -h localhost -U postgres -d postgres -v ON_ERROR_STOP=1 -c "CREATE DATABASE dt15_thi_trac_nghiem WITH ENCODING 'UTF8';"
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
    & "$pgBin\psql.exe" -h localhost -U postgres -d dt15_thi_trac_nghiem -v ON_ERROR_STOP=1 -f $f
    if ($LASTEXITCODE -ne 0) { throw "Loi khi chay $f" }
}
```

Hoặc sau khi kết nối vào `psql` (`& "$pgBin\psql.exe" -h localhost -U postgres -d dt15_thi_trac_nghiem`), chạy lần lượt bằng lệnh `\i` (luôn dùng dấu `/` trong đường dẫn trên Windows):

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
   - **Database:** `dt15_thi_trac_nghiem`
   - Tab **Definition** -> **Encoding:** `UTF8`
   - Nhấn **Save**.
3. Chuột phải vào cơ sở dữ liệu `dt15_thi_trac_nghiem` vừa tạo -> chọn **Query Tool**.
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
    -d dt15_thi_trac_nghiem `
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

Nếu muốn `pg_restore` tự tạo lại đúng tên CSDL gốc (khi `dt15_thi_trac_nghiem` chưa tồn tại), kết nối vào database bảo trì `postgres` kèm cờ `-C`:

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
UNION ALL SELECT 'chi_tiet_bai_lam', COUNT(*) FROM chi_tiet_bai_lam
UNION ALL SELECT 'nhat_ky_giam_sat', COUNT(*) FROM nhat_ky_giam_sat;
"
```
