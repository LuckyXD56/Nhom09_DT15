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
-- Tac gia: Phimmasone Khamphouvanh (3120224192)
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
-- Tac gia: Phimmasone Khamphouvanh (3120224192)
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
-- Tac gia: Phimmasone Khamphouvanh (3120224192)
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
-- Tac gia: Phimmasone Khamphouvanh (3120224192)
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
