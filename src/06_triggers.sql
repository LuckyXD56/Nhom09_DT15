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
-- Tac gia: Silaphet Thit (3120224188)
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

-- Tac gia: Silaphet Thit (3120224188)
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
-- Tac gia: Silaphet Thit (3120224188)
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

-- Tac gia: Silaphet Thit (3120224188)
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
-- Tac gia: Silaphet Thit (3120224188)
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

-- Tac gia: Silaphet Thit (3120224188)
CREATE TRIGGER trg_dong_bo_de_thi
AFTER INSERT OR UPDATE OR DELETE ON de_thi_cau_hoi
FOR EACH ROW
EXECUTE FUNCTION fn_trg_dong_bo_de_thi();


-- ============================================================================
-- 4. TRIGGER 4: Chống gian lận & bảo vệ toàn vẹn phiên thi trên bai_lam
--    (BEFORE INSERT OR UPDATE OR DELETE trên bai_lam)
--    - INSERT: Chỉ cho phép sinh viên 'dang_hoc' mở phiên thi trên đề 'san_sang';
--      chặn mở 2 phiên 'dang_lam' song song cho cùng sinh viên và đề thi.
--    - UPDATE: Cấm mọi chỉnh sửa khi bài đã chấm/hủy; cấm sửa sinh viên, đề thi,
--      lần thi hoặc lùi thoi_gian_bat_dau để kéo dài giờ làm bài; kiểm tra
--      tong_diem <= diem_toi_da và so_cau_dung <= tong_so_cau.
--    - DELETE: Chặn xóa bài làm đã chấm điểm ('da_cham').
-- ============================================================================
-- Tac gia: Silaphet Thit (3120224188)
CREATE OR REPLACE FUNCTION fn_trg_bao_ve_bai_lam()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_sv_trang_thai     VARCHAR(20);
    v_de_trang_thai     VARCHAR(20);
    v_de_tong_cau       INT;
    v_de_diem_toi_da    NUMERIC(5,2);
BEGIN
    IF TG_OP = 'DELETE' THEN
        IF OLD.trang_thai = 'da_cham' THEN
            RAISE EXCEPTION 'Khong the xoa bai lam ID=% vi da cham diem va khoa so!',
                OLD.bai_lam_id;
        END IF;
        RETURN OLD;
    END IF;

    IF TG_OP = 'INSERT' THEN
        SELECT trang_thai INTO v_sv_trang_thai
        FROM sinh_vien WHERE sinh_vien_id = NEW.sinh_vien_id;
        IF NOT FOUND THEN
            RAISE EXCEPTION 'Khong tim thay sinh vien ID=%!', NEW.sinh_vien_id;
        END IF;
        IF v_sv_trang_thai <> 'dang_hoc' THEN
            RAISE EXCEPTION 'Sinh vien ID=% dang o trang thai ''%'', khong duoc phep tham gia thi!',
                NEW.sinh_vien_id, v_sv_trang_thai;
        END IF;

        SELECT trang_thai, tong_so_cau, diem_toi_da
        INTO v_de_trang_thai, v_de_tong_cau, v_de_diem_toi_da
        FROM de_thi WHERE de_thi_id = NEW.de_thi_id;
        IF NOT FOUND THEN
            RAISE EXCEPTION 'Khong tim thay de thi ID=%!', NEW.de_thi_id;
        END IF;
        IF v_de_trang_thai <> 'san_sang' THEN
            RAISE EXCEPTION 'De thi ID=% dang o trang thai ''%'', khong the mo phien thi!',
                NEW.de_thi_id, v_de_trang_thai;
        END IF;

        IF NEW.trang_thai = 'dang_lam' AND EXISTS (
            SELECT 1 FROM bai_lam
            WHERE sinh_vien_id = NEW.sinh_vien_id
              AND de_thi_id = NEW.de_thi_id
              AND trang_thai = 'dang_lam'
        ) THEN
            RAISE EXCEPTION 'Sinh vien ID=% da co phien dang lam bai cho de thi ID=%, khong duoc mo nhieu phien dong thoi!',
                NEW.sinh_vien_id, NEW.de_thi_id;
        END IF;

        IF NEW.tong_diem > v_de_diem_toi_da OR NEW.so_cau_dung > v_de_tong_cau THEN
            RAISE EXCEPTION 'Diem (%) hoac so cau dung (%) vuot qua gioi han cua de thi!',
                NEW.tong_diem, NEW.so_cau_dung;
        END IF;

        RETURN NEW;
    END IF;

    IF TG_OP = 'UPDATE' THEN
        IF OLD.trang_thai IN ('da_cham', 'huy') THEN
            RAISE EXCEPTION 'Bai lam ID=% da o trang thai ''%'', nghiem cam chinh sua diem hoac mo khoa lai!',
                OLD.bai_lam_id, OLD.trang_thai;
        END IF;

        IF NEW.sinh_vien_id IS DISTINCT FROM OLD.sinh_vien_id
           OR NEW.de_thi_id IS DISTINCT FROM OLD.de_thi_id
           OR NEW.lan_thi IS DISTINCT FROM OLD.lan_thi
           OR NEW.thoi_gian_bat_dau IS DISTINCT FROM OLD.thoi_gian_bat_dau THEN
            RAISE EXCEPTION 'Khong duoc phep thay doi thi sinh, de thi, lan thi hoac thoi gian bat dau cua bai lam ID=%!',
                OLD.bai_lam_id;
        END IF;

        SELECT tong_so_cau, diem_toi_da
        INTO v_de_tong_cau, v_de_diem_toi_da
        FROM de_thi WHERE de_thi_id = NEW.de_thi_id;

        IF NEW.tong_diem > v_de_diem_toi_da OR NEW.so_cau_dung > v_de_tong_cau THEN
            RAISE EXCEPTION 'Diem (%) hoac so cau dung (%) vuot qua gioi han cua de thi ID=%!',
                NEW.tong_diem, NEW.so_cau_dung, NEW.de_thi_id;
        END IF;

        RETURN NEW;
    END IF;

    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS trg_bao_ve_bai_lam ON bai_lam;

-- Tac gia: Silaphet Thit (3120224188)
CREATE TRIGGER trg_bao_ve_bai_lam
BEFORE INSERT OR UPDATE OR DELETE ON bai_lam
FOR EACH ROW
EXECUTE FUNCTION fn_trg_bao_ve_bai_lam();


-- ============================================================================
-- 5. TRIGGER 5: Tự động đếm số lần vi phạm quy chế thi
--    (AFTER INSERT trên nhat_ky_giam_sat)
-- ============================================================================
-- Tac gia: Silaphet Thit (3120224188)
CREATE OR REPLACE FUNCTION fn_trg_cap_nhat_vi_pham_bai_lam()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE bai_lam
    SET so_lan_vi_pham = so_lan_vi_pham + 1
    WHERE bai_lam_id = NEW.bai_lam_id
      AND trang_thai IN ('dang_lam', 'da_nop');

    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS trg_cap_nhat_vi_pham_bai_lam ON nhat_ky_giam_sat;

-- Tac gia: Silaphet Thit (3120224188)
CREATE TRIGGER trg_cap_nhat_vi_pham_bai_lam
AFTER INSERT ON nhat_ky_giam_sat
FOR EACH ROW
EXECUTE FUNCTION fn_trg_cap_nhat_vi_pham_bai_lam();
