-- ============================================================================
-- DE TAI DT15: HE THONG THI TRAC NGHIEM TRUC TUYEN
-- Tep: src/07_tests.sql
-- Muc tieu (CLO2, CLO3, CLO4 + DT15):
--   Bo kiem thu tong hop chay tuan tu sau 01_schema.sql .. 06_triggers.sql
--   tren co so du lieu sach voi 0 loi chua duoc xu ly (zero unhandled errors).
--   Bao gom:
--     - Phan 1: Kiem thu 4 ham trong 05_functions.sql (>= 2 ca: hop le + loi)
--     - Phan 2: Kiem thu 5 trigger trong 06_triggers.sql (hop le + vi pham + CASCADE + chong gian lan)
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


-- ----------------------------------------------------------------------------
-- 2.4. trg_bao_ve_bai_lam & trg_cap_nhat_vi_pham_bai_lam (Chong gian lan)
-- ----------------------------------------------------------------------------
-- Test 2.4a (Hop le): Ghi nhat ky giam sat tang so_lan_vi_pham va xoa phien dang_lam tam
DO $$
DECLARE
    v_tmp_bl_id     INT;
    v_vi_pham       INT;
BEGIN
    INSERT INTO bai_lam (sinh_vien_id, de_thi_id, lan_thi, trang_thai, ghi_chu)
    VALUES (2, 3, 99, 'dang_lam', 'Phien test chong gian lan')
    RETURNING bai_lam_id INTO v_tmp_bl_id;

    INSERT INTO nhat_ky_giam_sat (bai_lam_id, loai_vi_pham, mo_ta)
    VALUES (v_tmp_bl_id, 'ROI_TAB', 'Sinh vien chuyen tab trinh duyet lan 1');

    SELECT so_lan_vi_pham INTO v_vi_pham FROM bai_lam WHERE bai_lam_id = v_tmp_bl_id;
    IF v_vi_pham <> 1 THEN
        RAISE EXCEPTION '[FAIL] Ky vong so_lan_vi_pham = 1 sau khi ghi nhat ky, thuc te = %', v_vi_pham;
    END IF;

    DELETE FROM bai_lam WHERE bai_lam_id = v_tmp_bl_id;
    RAISE NOTICE '[PASS] 2.4a trg_cap_nhat_vi_pham_bai_lam: Ghi nhan vi pham va tang so_lan_vi_pham = 1';
END $$;

-- Test 2.4b (Vi pham chong gian lan):
--   (1) Gian lan sua tong_diem bai da cham ID=1
--   (2) Lui thoi_gian_bat_dau cua bai dang_lam ID=25
--   (3) Mo phien thi khi sinh vien dang bao_luu (ID=28)
--   (4) Mo 2 phien dang_lam song song cho cung sinh vien & de thi (bai 25 da co)
DO $$
DECLARE
    v_raised BOOLEAN := FALSE;
BEGIN
    BEGIN
        UPDATE bai_lam SET tong_diem = 10.00 WHERE bai_lam_id = 1;
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 2.4b Gian lan sua tong_diem bai da cham: %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised when tampering tong_diem on graded bai_lam!';
    END IF;

    v_raised := FALSE;
    BEGIN
        UPDATE bai_lam SET thoi_gian_bat_dau = thoi_gian_bat_dau - INTERVAL '1 hour' WHERE bai_lam_id = 25;
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 2.4c Gian lan lui thoi_gian_bat_dau: %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised when altering thoi_gian_bat_dau!';
    END IF;

    v_raised := FALSE;
    BEGIN
        INSERT INTO bai_lam (sinh_vien_id, de_thi_id, lan_thi, trang_thai)
        VALUES (28, 1, 1, 'dang_lam');
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 2.4d Sinh vien bao_luu mo phien thi: %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised for suspended student!';
    END IF;

    v_raised := FALSE;
    BEGIN
        INSERT INTO bai_lam (sinh_vien_id, de_thi_id, lan_thi, trang_thai)
        VALUES (23, 3, 2, 'dang_lam');
    EXCEPTION
        WHEN OTHERS THEN
            v_raised := TRUE;
            RAISE NOTICE '[PASS - Expected Error] 2.4e Mo 2 phien dang_lam song song: %', SQLERRM;
    END;
    IF NOT v_raised THEN
        RAISE EXCEPTION '[FAIL] Expected error was not raised for duplicate concurrent dang_lam session!';
    END IF;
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
