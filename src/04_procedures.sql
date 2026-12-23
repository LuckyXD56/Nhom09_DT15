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

-- Tac gia: Vongsena Sauphasith (3120224186)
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

-- Tac gia: Vongsena Sauphasith (3120224186)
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

-- Tac gia: Vongsena Sauphasith (3120224186)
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
