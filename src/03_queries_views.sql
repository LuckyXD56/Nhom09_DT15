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
    bl.so_lan_vi_pham,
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
