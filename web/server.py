#!/usr/bin/env python3
"""
Web Demo Backend cho De tai DT15: He thong Thi trac nghiem truc tuyen.
Ket noi truc tiep PostgreSQL 18 (dt15_thi_trac_nghiem) thong qua psql.exe
khong can thu vien ben ngoai.
"""

from __future__ import annotations

import json
import os
import random
import re
import shutil
import subprocess
import sys
import time
from http import HTTPStatus
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from typing import Any
from urllib.parse import parse_qs, urlparse

BASE_DIR = Path(__file__).resolve().parent
INDEX_HTML_PATH = BASE_DIR / "index.html"

def _detect_psql() -> str:
    env_psql = os.environ.get("PSQL_PATH")
    if env_psql:
        return env_psql
    found = shutil.which("psql")
    if found:
        return found
    return r"C:\Program Files\PostgreSQL\18\bin\psql.exe"


PSQL_PATH = _detect_psql()
DATABASE_URL = os.environ.get("DATABASE_URL", "").strip()
PG_HOST = os.environ.get("PGHOST", "localhost")
PG_PORT = os.environ.get("PGPORT", "5432")
PG_USER = os.environ.get("PGUSER", "postgres")
PG_DB = os.environ.get("PGDATABASE", "dt15_thi_trac_nghiem")
PG_PASSWORD = os.environ.get("PGPASSWORD", "Mm938308")

_IS_CLOUD = bool(os.environ.get("PORT") or DATABASE_URL)
SERVER_HOST = os.environ.get("WEB_HOST") or ("0.0.0.0" if _IS_CLOUD else "127.0.0.1")
SERVER_PORT = int(os.environ.get("PORT") or os.environ.get("WEB_PORT") or "8765")

VALID_CHOICES = {"A", "B", "C", "D"}
VALID_VIOLATIONS = {
    "ROI_TAB",
    "MAT_FOCUS",
    "COPY_PASTE",
    "CHUOT_PHAI",
    "MO_DEVTOOLS",
    "QUA_GIO",
    "SUA_TRAI_PHEP",
}
MAX_VIOLATIONS = 3


class DatabaseError(Exception):
    """Loi truy van hoac nghiep vu tu PostgreSQL."""


class ValidationError(ValueError):
    """Loi kiem tra du lieu dau vao tu client."""


def parse_positive_int(value: Any, field_name: str) -> int:
    """Chuyen doi va kiem tra so nguyen duong an toan."""
    if isinstance(value, bool) or value is None:
        raise ValidationError(f"Tham so '{field_name}' phai la so nguyen duong.")
    if isinstance(value, int):
        parsed = value
    elif isinstance(value, str) and re.fullmatch(r"\s*\d+\s*", value):
        parsed = int(value.strip())
    else:
        raise ValidationError(f"Tham so '{field_name}' khong hop le.")
    if parsed <= 0:
        raise ValidationError(f"Tham so '{field_name}' phai lon hon 0.")
    return parsed


def parse_optional_positive_int(value: Any, field_name: str) -> int | None:
    """Chuyen doi so nguyen duong tuy chon; tra ve None neu rong."""
    if value is None or value == "":
        return None
    return parse_positive_int(value, field_name)


def sql_quote(text: str) -> str:
    """Escape chuoi an toan theo chuan SQL literal cua PostgreSQL."""
    cleaned = text.replace("\x00", "")
    return "'" + cleaned.replace("'", "''") + "'"


def run_psql(sql: str, timeout: int = 30) -> str:
    """Thuc thi SQL qua psql voi PGCLIENTENCODING=UTF8 va ON_ERROR_STOP=1."""
    if not (Path(PSQL_PATH).exists() or shutil.which(PSQL_PATH)):
        raise DatabaseError(f"Khong tim thay psql tai: {PSQL_PATH}")

    env = os.environ.copy()
    env["PGCLIENTENCODING"] = "UTF8"
    if DATABASE_URL:
        cmd = [
            PSQL_PATH,
            DATABASE_URL,
            "-X",
            "-q",
            "-t",
            "-A",
            "-v",
            "ON_ERROR_STOP=1",
        ]
    else:
        env["PGPASSWORD"] = PG_PASSWORD
        cmd = [
            PSQL_PATH,
            "-h",
            PG_HOST,
            "-p",
            str(PG_PORT),
            "-U",
            PG_USER,
            "-d",
            PG_DB,
            "-X",
            "-q",
            "-t",
            "-A",
            "-v",
            "ON_ERROR_STOP=1",
        ]

    try:
        proc = subprocess.run(
            cmd,
            input=sql.encode("utf-8"),
            capture_output=True,
            env=env,
            timeout=timeout,
            check=False,
        )
    except subprocess.TimeoutExpired as exc:
        raise DatabaseError("Truy van PostgreSQL vuot qua thoi gian cho.") from exc
    except OSError as exc:
        raise DatabaseError(f"Khong the khoi chay psql.exe: {exc}") from exc

    stdout = proc.stdout.decode("utf-8", errors="replace").strip()
    stderr = proc.stderr.decode("utf-8", errors="replace").strip()

    if proc.returncode != 0:
        msg = stderr or stdout or f"psql thoat voi ma loi {proc.returncode}"
        raise DatabaseError(msg)

    return stdout


def query_json(sql: str) -> Any:
    """Thuc thi cau lenh SQL tra ve mot chuoi JSON duy nhat va parse sang Python."""
    raw = run_psql(sql)
    if not raw:
        return None
    lines = [line.strip() for line in raw.splitlines() if line.strip()]
    if not lines:
        return None
    # Lay dong JSON cuoi cung (huu ich khi co nhieu lenh trong transaction)
    last_line = lines[-1]
    try:
        return json.loads(last_line)
    except json.JSONDecodeError as exc:
        raise DatabaseError(f"Du lieu JSON tra ve khong hop le: {last_line[:300]}") from exc


def clean_pg_error(raw_msg: str) -> str:
    """Rut gon thong bao loi PostgreSQL gon gang de hien thi cho nguoi dung."""
    lines = [line.strip() for line in raw_msg.splitlines() if line.strip()]
    for line in lines:
        if line.startswith("ERROR:"):
            return line[len("ERROR:") :].strip()
    return lines[0] if lines else raw_msg


def get_overview_data() -> dict[str, Any]:
    """Lay du lieu tong quan va doi chieu ma tran de - ngan hang cau hoi (Q6)."""
    sql = """
    WITH kpi AS (
        SELECT
            (SELECT COUNT(*) FROM chu_de) AS chu_de_total,
            (SELECT COUNT(*) FROM chu_de WHERE trang_thai = 'hoat_dong') AS chu_de_hoat_dong,
            (SELECT COUNT(*) FROM cau_hoi) AS cau_hoi_total,
            (SELECT COUNT(*) FROM cau_hoi WHERE trang_thai = 'san_sang') AS cau_hoi_san_sang,
            (SELECT COUNT(*) FROM cau_hoi WHERE trang_thai = 'nhap') AS cau_hoi_nhap,
            (SELECT COUNT(*) FROM cau_hoi WHERE trang_thai = 'ngung_su_dung') AS cau_hoi_ngung,
            (SELECT COUNT(*) FROM ma_tran_de) AS ma_tran_total,
            (SELECT COUNT(*) FROM ma_tran_de WHERE trang_thai = 'hoat_dong') AS ma_tran_hoat_dong,
            (SELECT COUNT(*) FROM de_thi) AS de_thi_total,
            (SELECT COUNT(*) FROM de_thi WHERE trang_thai = 'san_sang') AS de_thi_san_sang,
            (SELECT COUNT(*) FROM sinh_vien) AS sinh_vien_total,
            (SELECT COUNT(*) FROM bai_lam) AS bai_lam_total,
            (SELECT COUNT(*) FROM bai_lam WHERE trang_thai = 'da_cham') AS bai_lam_da_cham
    ),
    ngan_hang_san_sang AS (
        SELECT
            ch.chu_de_id,
            ch.muc_do,
            COUNT(*) AS so_cau_san_sang
        FROM cau_hoi ch
        WHERE ch.trang_thai = 'san_sang'
        GROUP BY ch.chu_de_id, ch.muc_do
    ),
    chi_tiet_doi_chieu AS (
        SELECT
            mtd.ma_tran_id,
            ctmt.chi_tiet_mt_id,
            cd.chu_de_id,
            cd.ma_chu_de,
            cd.ten_chu_de,
            cd.thu_tu_hien_thi,
            ctmt.muc_do,
            ctmt.so_cau_hoi AS so_cau_yeu_cau,
            ctmt.diem_moi_cau,
            COALESCE(nh.so_cau_san_sang, 0) AS so_cau_san_sang,
            COALESCE(nh.so_cau_san_sang, 0) - ctmt.so_cau_hoi AS chenh_lech_du_thieu,
            FLOOR(COALESCE(nh.so_cau_san_sang, 0)::NUMERIC / ctmt.so_cau_hoi)::INT AS so_de_toi_da_khong_trung,
            CASE
                WHEN COALESCE(nh.so_cau_san_sang, 0) >= ctmt.so_cau_hoi THEN 'DU_NGUON_CAU_HOI'
                ELSE 'THIEU_CAU_HOI'
            END AS trang_thai_dap_ung
        FROM chi_tiet_ma_tran ctmt
        JOIN ma_tran_de mtd ON mtd.ma_tran_id = ctmt.ma_tran_id
        JOIN chu_de cd ON cd.chu_de_id = ctmt.chu_de_id
        LEFT JOIN ngan_hang_san_sang nh
               ON nh.chu_de_id = ctmt.chu_de_id
              AND nh.muc_do = ctmt.muc_do
    ),
    matrices AS (
        SELECT
            mtd.ma_tran_id,
            mtd.ma_ky_thi,
            mtd.ten_ma_tran,
            mtd.tong_so_cau,
            mtd.thoi_gian_lam_bai,
            mtd.diem_toi_da,
            mtd.mo_ta,
            mtd.trang_thai,
            (SELECT COUNT(*) FROM de_thi dt WHERE dt.ma_tran_id = mtd.ma_tran_id) AS so_de_da_sinh,
            COALESCE((
                SELECT MIN(c.so_de_toi_da_khong_trung)
                FROM chi_tiet_doi_chieu c
                WHERE c.ma_tran_id = mtd.ma_tran_id
            ), 0) AS so_de_toi_da_khong_trung,
            COALESCE((
                SELECT json_agg(
                    json_build_object(
                        'chi_tiet_mt_id', c.chi_tiet_mt_id,
                        'chu_de_id', c.chu_de_id,
                        'ma_chu_de', c.ma_chu_de,
                        'ten_chu_de', c.ten_chu_de,
                        'muc_do', c.muc_do,
                        'so_cau_yeu_cau', c.so_cau_yeu_cau,
                        'diem_moi_cau', c.diem_moi_cau,
                        'so_cau_san_sang', c.so_cau_san_sang,
                        'chenh_lech_du_thieu', c.chenh_lech_du_thieu,
                        'so_de_toi_da_khong_trung', c.so_de_toi_da_khong_trung,
                        'trang_thai_dap_ung', c.trang_thai_dap_ung
                    )
                    ORDER BY c.thu_tu_hien_thi,
                             CASE c.muc_do WHEN 'de' THEN 1 WHEN 'trung_binh' THEN 2 ELSE 3 END
                )
                FROM chi_tiet_doi_chieu c
                WHERE c.ma_tran_id = mtd.ma_tran_id
            ), '[]'::json) AS cells
        FROM ma_tran_de mtd
        ORDER BY mtd.ma_tran_id
    ),
    topic_bank AS (
        SELECT
            cd.chu_de_id,
            cd.ma_chu_de,
            cd.ten_chu_de,
            cd.thu_tu_hien_thi,
            COUNT(ch.cau_hoi_id) AS tong_cau_hoi,
            COUNT(ch.cau_hoi_id) FILTER (WHERE ch.trang_thai = 'san_sang') AS san_sang,
            COUNT(ch.cau_hoi_id) FILTER (WHERE ch.trang_thai = 'san_sang' AND ch.muc_do = 'de') AS san_sang_de,
            COUNT(ch.cau_hoi_id) FILTER (WHERE ch.trang_thai = 'san_sang' AND ch.muc_do = 'trung_binh') AS san_sang_tb,
            COUNT(ch.cau_hoi_id) FILTER (WHERE ch.trang_thai = 'san_sang' AND ch.muc_do = 'kho') AS san_sang_kho
        FROM chu_de cd
        LEFT JOIN cau_hoi ch ON ch.chu_de_id = cd.chu_de_id
        GROUP BY cd.chu_de_id, cd.ma_chu_de, cd.ten_chu_de, cd.thu_tu_hien_thi
        ORDER BY cd.thu_tu_hien_thi
    )
    SELECT json_build_object(
        'kpi', (SELECT row_to_json(k) FROM kpi k),
        'matrices', COALESCE((SELECT json_agg(row_to_json(m)) FROM matrices m), '[]'::json),
        'topic_bank', COALESCE((SELECT json_agg(row_to_json(tb)) FROM topic_bank tb), '[]'::json)
    )::text;
    """
    return query_json(sql)


def save_batch_5(ma_tran_id: int) -> dict[str, Any]:
    """Goi sp_tao_hang_loat_de_thi voi tien to duy nhat de luu 5 de thi vao CSDL."""
    import random
    import datetime

    stamp = datetime.datetime.now().strftime("%H%M%S")
    suffix = f"{random.randint(10, 99)}"
    prefix = f"WEB_{stamp}_{suffix}"

    sql = f"""
    BEGIN;
    CREATE TEMP TABLE tmp_batch_save (
        so_de_da_tao INT,
        tien_to VARCHAR
    ) ON COMMIT DROP;

    DO $$
    DECLARE
        v_so_de INT := 0;
    BEGIN
        CALL sp_tao_hang_loat_de_thi(
            {ma_tran_id},
            {sql_quote(prefix)},
            v_so_de,
            5
        );
        INSERT INTO tmp_batch_save (so_de_da_tao, tien_to)
        VALUES (v_so_de, {sql_quote(prefix)});
    END $$;

    SELECT json_build_object(
        'ok', true,
        'prefix', (SELECT tien_to FROM tmp_batch_save),
        'so_de_da_tao', (SELECT so_de_da_tao FROM tmp_batch_save),
        'saved_exams', COALESCE((
            SELECT json_agg(row_to_json(d))
            FROM (
                SELECT
                    dt.de_thi_id,
                    dt.ma_de,
                    dt.ten_de_thi,
                    dt.ma_tran_id,
                    dt.tong_so_cau,
                    dt.thoi_gian_lam_bai,
                    dt.diem_toi_da,
                    dt.trang_thai
                FROM de_thi dt
                WHERE dt.ma_de LIKE {sql_quote(prefix + '_%')}
                ORDER BY dt.de_thi_id
            ) d
        ), '[]'::json)
    )::text;
    COMMIT;
    """
    return query_json(sql)


def generate_preview(ma_tran_id: int) -> dict[str, Any]:
    """Goi fn_sinh_de_theo_ma_tran(p_ma_tran_id) va doi chieu khop ma tran."""
    sql = f"""
    WITH generated AS (
        SELECT
            f.thu_tu_cau,
            f.cau_hoi_id,
            f.chu_de_id,
            f.muc_do,
            f.diem_cau
        FROM fn_sinh_de_theo_ma_tran({ma_tran_id}) f
    ),
    questions AS (
        SELECT
            g.thu_tu_cau,
            g.cau_hoi_id,
            g.chu_de_id,
            cd.ma_chu_de,
            cd.ten_chu_de,
            g.muc_do,
            g.diem_cau,
            ch.noi_dung,
            ch.dap_an_a,
            ch.dap_an_b,
            ch.dap_an_c,
            ch.dap_an_d,
            ch.dap_an_dung
        FROM generated g
        JOIN cau_hoi ch ON ch.cau_hoi_id = g.cau_hoi_id
        JOIN chu_de cd ON cd.chu_de_id = g.chu_de_id
        ORDER BY g.thu_tu_cau
    ),
    actual_cells AS (
        SELECT
            g.chu_de_id,
            g.muc_do,
            COUNT(*)::INT AS so_cau_thuc_te,
            COALESCE(SUM(g.diem_cau), 0.00) AS diem_thuc_te
        FROM generated g
        GROUP BY g.chu_de_id, g.muc_do
    ),
    cell_compliance AS (
        SELECT
            cd.chu_de_id,
            cd.ma_chu_de,
            cd.ten_chu_de,
            cd.thu_tu_hien_thi,
            COALESCE(ct.muc_do, ac.muc_do) AS muc_do,
            COALESCE(ct.so_cau_hoi, 0) AS so_cau_yeu_cau,
            COALESCE(ac.so_cau_thuc_te, 0) AS so_cau_thuc_te,
            COALESCE(ct.so_cau_hoi * ct.diem_moi_cau, 0.00) AS diem_ma_tran,
            COALESCE(ac.diem_thuc_te, 0.00) AS diem_thuc_te,
            (COALESCE(ct.so_cau_hoi, 0) = COALESCE(ac.so_cau_thuc_te, 0)) AS khop_ma_tran
        FROM chi_tiet_ma_tran ct
        FULL OUTER JOIN actual_cells ac
                     ON ac.chu_de_id = ct.chu_de_id
                    AND ac.muc_do = ct.muc_do
        JOIN chu_de cd ON cd.chu_de_id = COALESCE(ct.chu_de_id, ac.chu_de_id)
        WHERE ct.ma_tran_id = {ma_tran_id} OR ct.ma_tran_id IS NULL
        ORDER BY cd.thu_tu_hien_thi,
                 CASE COALESCE(ct.muc_do, ac.muc_do)
                     WHEN 'de' THEN 1 WHEN 'trung_binh' THEN 2 ELSE 3 END
    ),
    summary AS (
        SELECT
            (SELECT COUNT(*)::INT FROM generated) AS tong_so_cau,
            (SELECT COUNT(DISTINCT cau_hoi_id)::INT FROM generated) AS so_cau_khong_trung,
            (SELECT COALESCE(SUM(diem_cau), 0.00) FROM generated) AS tong_diem,
            (SELECT bool_and(khop_ma_tran) FROM cell_compliance) AS all_cells_matched
    )
    SELECT json_build_object(
        'matrix', (
            SELECT json_build_object(
                'ma_tran_id', m.ma_tran_id,
                'ma_ky_thi', m.ma_ky_thi,
                'ten_ma_tran', m.ten_ma_tran,
                'tong_so_cau', m.tong_so_cau,
                'thoi_gian_lam_bai', m.thoi_gian_lam_bai,
                'diem_toi_da', m.diem_toi_da,
                'trang_thai', m.trang_thai
            )
            FROM ma_tran_de m
            WHERE m.ma_tran_id = {ma_tran_id}
        ),
        'summary', (SELECT row_to_json(s) FROM summary s),
        'cell_compliance', COALESCE((SELECT json_agg(row_to_json(cc)) FROM cell_compliance cc), '[]'::json),
        'questions', COALESCE((SELECT json_agg(row_to_json(q)) FROM questions q), '[]'::json)
    )::text;
    """
    return query_json(sql)


def save_batch_5(ma_tran_id: int) -> dict[str, Any]:
    """Goi sp_tao_hang_loat_de_thi voi tien to duy nhat de luu 5 de thi vao CSDL."""
    import random
    import datetime

    stamp = datetime.datetime.now().strftime("%H%M%S")
    suffix = f"{random.randint(10, 99)}"
    prefix = f"WEB_{stamp}_{suffix}"

    sql = f"""
    BEGIN;
    CREATE TEMP TABLE tmp_batch_save (
        so_de_da_tao INT,
        tien_to VARCHAR
    ) ON COMMIT DROP;

    DO $$
    DECLARE
        v_so_de INT := 0;
    BEGIN
        CALL sp_tao_hang_loat_de_thi(
            {ma_tran_id},
            {sql_quote(prefix)},
            v_so_de,
            5
        );
        INSERT INTO tmp_batch_save (so_de_da_tao, tien_to)
        VALUES (v_so_de, {sql_quote(prefix)});
    END $$;

    SELECT json_build_object(
        'ok', true,
        'prefix', (SELECT tien_to FROM tmp_batch_save),
        'so_de_da_tao', (SELECT so_de_da_tao FROM tmp_batch_save),
        'saved_exams', COALESCE((
            SELECT json_agg(row_to_json(d))
            FROM (
                SELECT
                    dt.de_thi_id,
                    dt.ma_de,
                    dt.ten_de_thi,
                    dt.ma_tran_id,
                    dt.tong_so_cau,
                    dt.thoi_gian_lam_bai,
                    dt.diem_toi_da,
                    dt.trang_thai
                FROM de_thi dt
                WHERE dt.ma_de LIKE {sql_quote(prefix + '_%')}
                ORDER BY dt.de_thi_id
            ) d
        ), '[]'::json)
    )::text;
    COMMIT;
    """
    return query_json(sql)


def generate_batch_5(ma_tran_id: int) -> dict[str, Any]:
    """Sinh 5 de ngau nhien tu cung 1 ma tran bang fn_sinh_de_theo_ma_tran(CASE WHEN g.lan_sinh > 0 THEN ... END)."""
    sql = f"""
    WITH raw_batch AS (
        SELECT
            g.lan_sinh,
            f.thu_tu_cau,
            f.cau_hoi_id,
            f.chu_de_id,
            f.muc_do,
            f.diem_cau
        FROM generate_series(1, 5) AS g(lan_sinh)
        CROSS JOIN LATERAL fn_sinh_de_theo_ma_tran(
            CASE WHEN g.lan_sinh > 0 THEN {ma_tran_id} END
        ) AS f
    ),
    exam_cells AS (
        SELECT
            rb.lan_sinh,
            ct.chu_de_id,
            cd.ma_chu_de,
            cd.ten_chu_de,
            cd.thu_tu_hien_thi,
            ct.muc_do,
            ct.so_cau_hoi AS so_cau_yeu_cau,
            COUNT(rb.cau_hoi_id)::INT AS so_cau_thuc_te,
            (ct.so_cau_hoi = COUNT(rb.cau_hoi_id)) AS khop
        FROM (SELECT DISTINCT lan_sinh FROM raw_batch) ls
        CROSS JOIN chi_tiet_ma_tran ct
        JOIN chu_de cd ON cd.chu_de_id = ct.chu_de_id
        LEFT JOIN raw_batch rb
               ON rb.lan_sinh = ls.lan_sinh
              AND rb.chu_de_id = ct.chu_de_id
              AND rb.muc_do = ct.muc_do
        WHERE ct.ma_tran_id = {ma_tran_id}
        GROUP BY rb.lan_sinh, ls.lan_sinh, ct.chu_de_id, cd.ma_chu_de, cd.ten_chu_de,
                 cd.thu_tu_hien_thi, ct.muc_do, ct.so_cau_hoi
    ),
    exams AS (
        SELECT
            rb.lan_sinh,
            COUNT(*)::INT AS tong_so_cau,
            COUNT(DISTINCT rb.cau_hoi_id)::INT AS so_cau_khong_trung,
            COALESCE(SUM(rb.diem_cau), 0.00) AS tong_diem,
            COUNT(*) FILTER (WHERE rb.muc_do = 'de')::INT AS so_cau_de,
            COUNT(*) FILTER (WHERE rb.muc_do = 'trung_binh')::INT AS so_cau_tb,
            COUNT(*) FILTER (WHERE rb.muc_do = 'kho')::INT AS so_cau_kho,
            COALESCE((
                SELECT bool_and(ec.khop)
                FROM exam_cells ec
                WHERE ec.lan_sinh = rb.lan_sinh
            ), false) AS khop_ma_tran,
            ARRAY_AGG(rb.cau_hoi_id ORDER BY rb.thu_tu_cau) AS cau_hoi_ids_thu_tu,
            ARRAY_AGG(rb.cau_hoi_id ORDER BY rb.cau_hoi_id) AS cau_hoi_ids_sorted,
            COALESCE((
                SELECT json_agg(
                    json_build_object(
                        'ma_chu_de', ec.ma_chu_de,
                        'muc_do', ec.muc_do,
                        'yeu_cau', ec.so_cau_yeu_cau,
                        'thuc_te', ec.so_cau_thuc_te,
                        'khop', ec.khop
                    )
                    ORDER BY ec.thu_tu_hien_thi,
                             CASE ec.muc_do WHEN 'de' THEN 1 WHEN 'trung_binh' THEN 2 ELSE 3 END
                )
                FROM exam_cells ec
                WHERE ec.lan_sinh = rb.lan_sinh
            ), '[]'::json) AS cell_breakdown,
            COALESCE((
                SELECT json_agg(
                    json_build_object(
                        'thu_tu_cau', q.thu_tu_cau,
                        'cau_hoi_id', q.cau_hoi_id,
                        'ma_chu_de', cd.ma_chu_de,
                        'ten_chu_de', cd.ten_chu_de,
                        'muc_do', q.muc_do,
                        'diem_cau', q.diem_cau,
                        'noi_dung', ch.noi_dung,
                        'dap_an_a', ch.dap_an_a,
                        'dap_an_b', ch.dap_an_b,
                        'dap_an_c', ch.dap_an_c,
                        'dap_an_d', ch.dap_an_d,
                        'dap_an_dung', ch.dap_an_dung
                    )
                    ORDER BY q.thu_tu_cau
                )
                FROM raw_batch q
                JOIN cau_hoi ch ON ch.cau_hoi_id = q.cau_hoi_id
                JOIN chu_de cd ON cd.chu_de_id = q.chu_de_id
                WHERE q.lan_sinh = rb.lan_sinh
            ), '[]'::json) AS questions
        FROM raw_batch rb
        GROUP BY rb.lan_sinh
        ORDER BY rb.lan_sinh
    ),
    pairwise AS (
        SELECT
            a.lan_sinh AS exam_a,
            b.lan_sinh AS exam_b,
            (
                SELECT COUNT(*)::INT
                FROM unnest(a.cau_hoi_ids_sorted) AS x(id)
                JOIN unnest(b.cau_hoi_ids_sorted) AS y(id) ON x.id = y.id
            ) AS shared_count
        FROM exams a
        CROSS JOIN exams b
        ORDER BY a.lan_sinh, b.lan_sinh
    )
    SELECT json_build_object(
        'matrix', (
            SELECT json_build_object(
                'ma_tran_id', m.ma_tran_id,
                'ma_ky_thi', m.ma_ky_thi,
                'ten_ma_tran', m.ten_ma_tran,
                'tong_so_cau', m.tong_so_cau,
                'diem_toi_da', m.diem_toi_da
            )
            FROM ma_tran_de m
            WHERE m.ma_tran_id = {ma_tran_id}
        ),
        'exams', COALESCE((SELECT json_agg(row_to_json(e)) FROM exams e), '[]'::json),
        'pairwise_overlap', COALESCE((SELECT json_agg(row_to_json(p)) FROM pairwise p), '[]'::json),
        'comparison', json_build_object(
            'total_slots', (SELECT COUNT(*)::INT FROM raw_batch),
            'distinct_questions_used', (SELECT COUNT(DISTINCT cau_hoi_id)::INT FROM raw_batch),
            'all_compliant', COALESCE((SELECT bool_and(khop_ma_tran) FROM exams), false)
        )
    )::text;
    """
    return query_json(sql)


def save_batch_5(ma_tran_id: int) -> dict[str, Any]:
    """Goi sp_tao_hang_loat_de_thi voi tien to duy nhat de luu 5 de thi vao CSDL."""
    import random
    import datetime

    stamp = datetime.datetime.now().strftime("%H%M%S")
    suffix = f"{random.randint(10, 99)}"
    prefix = f"WEB_{stamp}_{suffix}"

    sql = f"""
    BEGIN;
    CREATE TEMP TABLE tmp_batch_save (
        so_de_da_tao INT,
        tien_to VARCHAR
    ) ON COMMIT DROP;

    DO $$
    DECLARE
        v_so_de INT := 0;
    BEGIN
        CALL sp_tao_hang_loat_de_thi(
            {ma_tran_id},
            {sql_quote(prefix)},
            v_so_de,
            5
        );
        INSERT INTO tmp_batch_save (so_de_da_tao, tien_to)
        VALUES (v_so_de, {sql_quote(prefix)});
    END $$;

    SELECT json_build_object(
        'ok', true,
        'prefix', (SELECT tien_to FROM tmp_batch_save),
        'so_de_da_tao', (SELECT so_de_da_tao FROM tmp_batch_save),
        'saved_exams', COALESCE((
            SELECT json_agg(row_to_json(d))
            FROM (
                SELECT
                    dt.de_thi_id,
                    dt.ma_de,
                    dt.ten_de_thi,
                    dt.ma_tran_id,
                    dt.tong_so_cau,
                    dt.thoi_gian_lam_bai,
                    dt.diem_toi_da,
                    dt.trang_thai
                FROM de_thi dt
                WHERE dt.ma_de LIKE {sql_quote(prefix + '_%')}
                ORDER BY dt.de_thi_id
            ) d
        ), '[]'::json)
    )::text;
    COMMIT;
    """
    return query_json(sql)


def get_exams_and_context() -> dict[str, Any]:
    """Lay danh sach de thi, sinh vien va cac bai lam gan day."""
    sql = """
    SELECT json_build_object(
        'exams', COALESCE((
            SELECT json_agg(row_to_json(t))
            FROM (
                SELECT
                    dt.de_thi_id,
                    dt.ma_de,
                    dt.ten_de_thi,
                    dt.ma_tran_id,
                    mtd.ma_ky_thi,
                    dt.tong_so_cau,
                    dt.thoi_gian_lam_bai,
                    dt.diem_toi_da,
                    dt.trang_thai,
                    dt.ngay_tao
                FROM de_thi dt
                JOIN ma_tran_de mtd ON mtd.ma_tran_id = dt.ma_tran_id
                ORDER BY dt.de_thi_id
            ) t
        ), '[]'::json),
        'students', COALESCE((
            SELECT json_agg(row_to_json(s))
            FROM (
                SELECT
                    sinh_vien_id,
                    ma_sv,
                    ho_ten,
                    lop_hoc,
                    khoa_hoc,
                    trang_thai
                FROM sinh_vien
                WHERE trang_thai = 'dang_hoc'
                ORDER BY sinh_vien_id
            ) s
        ), '[]'::json),
        'recent_attempts', COALESCE((
            SELECT json_agg(row_to_json(a))
            FROM (
                SELECT
                    bai_lam_id,
                    sinh_vien_id,
                    ma_sv,
                    ho_ten,
                    lop_hoc,
                    de_thi_id,
                    ma_de,
                    lan_thi,
                    so_cau_dung,
                    tong_so_cau,
                    tong_diem,
                    diem_toi_da,
                    diem_quy_doi_10,
                    xep_loai,
                    trang_thai,
                    so_lan_vi_pham,
                    thoi_gian_nop
                FROM vw_chi_tiet_ket_qua_bai_lam
                ORDER BY bai_lam_id DESC
                LIMIT 20
            ) a
        ), '[]'::json)
    )::text;
    """
    return query_json(sql)


def _session_option_perm(bai_lam_id: int, cau_hoi_id: int) -> list[str]:
    """Sinh hoan vi dap an A/B/C/D nhat quan theo (bai_lam_id, cau_hoi_id) de chong nhin bai."""
    rng = random.Random(f"DT15_OPT_{bai_lam_id}_{cau_hoi_id}")
    letters = ["A", "B", "C", "D"]
    rng.shuffle(letters)
    return letters


def _shuffle_questions_for_session(
    bai_lam_id: int, questions: list[dict[str, Any]]
) -> list[dict[str, Any]]:
    """Tron thu tu cau hoi va phuong an A/B/C/D rieng cho moi phien thi."""
    items = list(questions)
    rng = random.Random(f"DT15_QORDER_{bai_lam_id}")
    rng.shuffle(items)
    shuffled: list[dict[str, Any]] = []
    for idx, q in enumerate(items, start=1):
        perm = _session_option_perm(bai_lam_id, int(q["cau_hoi_id"]))
        # perm[0] la dap an goc cho nut A hien thi, perm[1] -> B, ...
        q_copy = dict(q)
        q_copy["thu_tu_hien_thi"] = idx
        q_copy["dap_an_a"] = q[f"dap_an_{perm[0].lower()}"]
        q_copy["dap_an_b"] = q[f"dap_an_{perm[1].lower()}"]
        q_copy["dap_an_c"] = q[f"dap_an_{perm[2].lower()}"]
        q_copy["dap_an_d"] = q[f"dap_an_{perm[3].lower()}"]
        shuffled.append(q_copy)
    return shuffled


def start_exam_session(sinh_vien_id: int, de_thi_id: int) -> dict[str, Any]:
    """
    Khoi tao hoac khoi phuc phien thi dang_lam thuc te trong PostgreSQL.
    Giu nguyen thoi_gian_bat_dau va so_lan_vi_pham neu sinh vien F5 trinh duyet.
    """
    sql = f"""
    BEGIN;
    CREATE TEMP TABLE tmp_session (
        bai_lam_id INT
    ) ON COMMIT DROP;

    DO $$
    DECLARE
        v_bl_id     INT;
        v_lan_thi   INT;
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM sinh_vien WHERE sinh_vien_id = {sinh_vien_id}) THEN
            RAISE EXCEPTION 'Khong tim thay sinh vien ID = %.', {sinh_vien_id};
        END IF;

        IF NOT EXISTS (SELECT 1 FROM de_thi WHERE de_thi_id = {de_thi_id}) THEN
            RAISE EXCEPTION 'Khong tim thay de thi ID = %.', {de_thi_id};
        END IF;

        SELECT bai_lam_id
        INTO v_bl_id
        FROM bai_lam
        WHERE sinh_vien_id = {sinh_vien_id}
          AND de_thi_id = {de_thi_id}
          AND trang_thai = 'dang_lam'
        ORDER BY bai_lam_id DESC
        LIMIT 1;

        IF v_bl_id IS NULL THEN
            SELECT COALESCE(MAX(lan_thi), 0) + 1
            INTO v_lan_thi
            FROM bai_lam
            WHERE sinh_vien_id = {sinh_vien_id}
              AND de_thi_id = {de_thi_id};

            INSERT INTO bai_lam (
                sinh_vien_id,
                de_thi_id,
                lan_thi,
                thoi_gian_bat_dau,
                trang_thai,
                ghi_chu
            )
            VALUES (
                {sinh_vien_id},
                {de_thi_id},
                v_lan_thi,
                NOW(),
                'dang_lam',
                'Phien thi giam sat chong gian lan DT15'
            )
            RETURNING bai_lam_id INTO v_bl_id;
        END IF;

        INSERT INTO tmp_session (bai_lam_id) VALUES (v_bl_id);
    END $$;

    SELECT json_build_object(
        'session', (
            SELECT json_build_object(
                'bai_lam_id', bl.bai_lam_id,
                'sinh_vien_id', bl.sinh_vien_id,
                'ma_sv', sv.ma_sv,
                'ho_ten', sv.ho_ten,
                'de_thi_id', dt.de_thi_id,
                'ma_de', dt.ma_de,
                'ten_de_thi', dt.ten_de_thi,
                'lan_thi', bl.lan_thi,
                'tong_so_cau', dt.tong_so_cau,
                'thoi_gian_lam_bai', dt.thoi_gian_lam_bai,
                'diem_toi_da', dt.diem_toi_da,
                'so_lan_vi_pham', bl.so_lan_vi_pham,
                'max_vi_pham', {MAX_VIOLATIONS},
                'elapsed_seconds', GREATEST(0, FLOOR(EXTRACT(EPOCH FROM (NOW() - bl.thoi_gian_bat_dau)))::INT),
                'remaining_seconds', GREATEST(0, (dt.thoi_gian_lam_bai * 60) - FLOOR(EXTRACT(EPOCH FROM (NOW() - bl.thoi_gian_bat_dau)))::INT)
            )
            FROM tmp_session s
            JOIN bai_lam bl ON bl.bai_lam_id = s.bai_lam_id
            JOIN sinh_vien sv ON sv.sinh_vien_id = bl.sinh_vien_id
            JOIN de_thi dt ON dt.de_thi_id = bl.de_thi_id
        ),
        'questions', COALESCE((
            SELECT json_agg(row_to_json(q))
            FROM (
                SELECT
                    dtch.thu_tu_cau,
                    ch.cau_hoi_id,
                    cd.ma_chu_de,
                    cd.ten_chu_de,
                    ch.muc_do,
                    dtch.diem_cau,
                    ch.noi_dung,
                    ch.dap_an_a,
                    ch.dap_an_b,
                    ch.dap_an_c,
                    ch.dap_an_d
                FROM tmp_session s
                JOIN bai_lam bl ON bl.bai_lam_id = s.bai_lam_id
                JOIN de_thi_cau_hoi dtch ON dtch.de_thi_id = bl.de_thi_id
                JOIN cau_hoi ch ON ch.cau_hoi_id = dtch.cau_hoi_id
                JOIN chu_de cd ON cd.chu_de_id = ch.chu_de_id
                ORDER BY dtch.thu_tu_cau
            ) q
        ), '[]'::json),
        'saved_answers', COALESCE((
            SELECT json_agg(row_to_json(a))
            FROM (
                SELECT ctbl.cau_hoi_id, ctbl.dap_an_chon
                FROM tmp_session s
                JOIN chi_tiet_bai_lam ctbl ON ctbl.bai_lam_id = s.bai_lam_id
                WHERE ctbl.dap_an_chon IS NOT NULL
            ) a
        ), '[]'::json)
    )::text;
    COMMIT;
    """
    data = query_json(sql)
    session = data["session"]
    bai_lam_id = int(session["bai_lam_id"])
    raw_questions = data.get("questions") or []
    shuffled_questions = _shuffle_questions_for_session(bai_lam_id, raw_questions)

    # Quy doi dap an da luu tu chu cai goc sang chu cai hien thi cua phien
    display_saved: dict[str, str] = {}
    for item in data.get("saved_answers") or []:
        q_id = int(item["cau_hoi_id"])
        canon = item["dap_an_chon"]
        perm = _session_option_perm(bai_lam_id, q_id)
        if canon in perm:
            display_saved[str(q_id)] = ["A", "B", "C", "D"][perm.index(canon)]

    return {
        "session": session,
        "questions": shuffled_questions,
        "saved_answers": display_saved,
    }


def save_single_answer(
    bai_lam_id: int, cau_hoi_id: int, display_choice: str | None
) -> dict[str, Any]:
    """Luu nhanh tung dap an khi thi sinh chon (chuyen tu chu cai hien thi sang chu cai goc)."""
    canon_sql = "NULL"
    if display_choice is not None and display_choice != "":
        letter = display_choice.strip().upper()
        if letter not in VALID_CHOICES:
            raise ValidationError("Lua chon dap an khong hop le.")
        perm = _session_option_perm(bai_lam_id, cau_hoi_id)
        canon = perm[["A", "B", "C", "D"].index(letter)]
        canon_sql = sql_quote(canon)

    sql = f"""
    INSERT INTO chi_tiet_bai_lam (bai_lam_id, cau_hoi_id, dap_an_chon, thoi_gian_tra_loi)
    VALUES ({bai_lam_id}, {cau_hoi_id}, {canon_sql}, NOW())
    ON CONFLICT (bai_lam_id, cau_hoi_id)
    DO UPDATE SET dap_an_chon = EXCLUDED.dap_an_chon, thoi_gian_tra_loi = NOW();

    SELECT json_build_object('ok', true, 'bai_lam_id', {bai_lam_id}, 'cau_hoi_id', {cau_hoi_id})::text;
    """
    return query_json(sql)


def log_cheat_violation(
    bai_lam_id: int, loai_vi_pham: str, mo_ta: str
) -> dict[str, Any]:
    """Ghi nhat ky vi pham quy che vao PostgreSQL; Trigger tu dong tang so_lan_vi_pham."""
    code = loai_vi_pham.strip().upper()
    if code not in VALID_VIOLATIONS:
        raise ValidationError(f"Loai vi pham khong hop le: {code}")
    desc = (mo_ta or "").strip()[:300]

    sql = f"""
    BEGIN;
    INSERT INTO nhat_ky_giam_sat (bai_lam_id, loai_vi_pham, mo_ta)
    VALUES ({bai_lam_id}, {sql_quote(code)}, {sql_quote(desc)});

    SELECT json_build_object(
        'ok', true,
        'bai_lam_id', bai_lam_id,
        'so_lan_vi_pham', so_lan_vi_pham,
        'max_vi_pham', {MAX_VIOLATIONS},
        'must_auto_submit', (so_lan_vi_pham >= {MAX_VIOLATIONS}),
        'trang_thai', trang_thai
    )::text
    FROM bai_lam
    WHERE bai_lam_id = {bai_lam_id};
    COMMIT;
    """
    return query_json(sql)


def get_exam_detail(de_thi_id: int) -> dict[str, Any] | None:
    """Lay chi tiet de thi va danh sach cau hoi de lam bai thi thu."""
    sql = f"""
    SELECT json_build_object(
        'exam', (
            SELECT json_build_object(
                'de_thi_id', dt.de_thi_id,
                'ma_de', dt.ma_de,
                'ten_de_thi', dt.ten_de_thi,
                'ma_tran_id', dt.ma_tran_id,
                'ma_ky_thi', mtd.ma_ky_thi,
                'ten_ma_tran', mtd.ten_ma_tran,
                'tong_so_cau', dt.tong_so_cau,
                'thoi_gian_lam_bai', dt.thoi_gian_lam_bai,
                'diem_toi_da', dt.diem_toi_da,
                'trang_thai', dt.trang_thai
            )
            FROM de_thi dt
            JOIN ma_tran_de mtd ON mtd.ma_tran_id = dt.ma_tran_id
            WHERE dt.de_thi_id = {de_thi_id}
        ),
        'questions', COALESCE((
            SELECT json_agg(row_to_json(q))
            FROM (
                SELECT
                    dtch.thu_tu_cau,
                    ch.cau_hoi_id,
                    cd.ma_chu_de,
                    cd.ten_chu_de,
                    ch.muc_do,
                    dtch.diem_cau,
                    ch.noi_dung,
                    ch.dap_an_a,
                    ch.dap_an_b,
                    ch.dap_an_c,
                    ch.dap_an_d
                FROM de_thi_cau_hoi dtch
                JOIN cau_hoi ch ON ch.cau_hoi_id = dtch.cau_hoi_id
                JOIN chu_de cd ON cd.chu_de_id = ch.chu_de_id
                WHERE dtch.de_thi_id = {de_thi_id}
                ORDER BY dtch.thu_tu_cau
            ) q
        ), '[]'::json)
    )::text;
    """
    result = query_json(sql)
    if not result or not result.get("exam"):
        return None
    return result


def submit_exam_attempt(
    sinh_vien_id: int | None,
    de_thi_id: int | None,
    answers: dict[str, Any],
    bai_lam_id: int | None = None,
    auto_reason: str | None = None,
) -> dict[str, Any]:
    """
    Nop bai va cham diem qua sp_nop_bai_va_cham_diem(...).
    - Neu co bai_lam_id (phien thi giam sat): giai ma dap an da tron theo bai_lam_id,
      kiem tra thoi gian may chu va cham truc tiep phien do.
    - Neu khong co bai_lam_id (demo nhanh): tao nhanh bai_lam va cham ngay.
    """
    validated_pairs: list[tuple[int, str | None]] = []
    for q_key, choice in answers.items():
        q_id = parse_positive_int(q_key, "cau_hoi_id")
        if choice is None or choice == "":
            normalized = None
        else:
            if not isinstance(choice, str) or choice.strip().upper() not in VALID_CHOICES:
                raise ValidationError(
                    f"Dap an cua cau hoi {q_id} khong hop le (chi chap nhan A, B, C, D hoac bo trong)."
                )
            letter = choice.strip().upper()
            if bai_lam_id is not None:
                perm = _session_option_perm(bai_lam_id, q_id)
                normalized = perm[["A", "B", "C", "D"].index(letter)]
            else:
                normalized = letter
        validated_pairs.append((q_id, normalized))

    values_sql = ",\n        ".join(
        f"({q_id}, {sql_quote(ans) if ans is not None else 'NULL'})"
        for q_id, ans in validated_pairs
    )
    if not values_sql:
        answers_cte = "SELECT NULL::INT AS cau_hoi_id, NULL::CHAR(1) AS dap_an_chon WHERE FALSE"
    else:
        answers_cte = f"SELECT v.cau_hoi_id, v.dap_an_chon::CHAR(1) FROM (VALUES {values_sql}) AS v(cau_hoi_id, dap_an_chon)"

    note_text = (auto_reason or "Nop bai va cham tu dong qua Phong thi DT15").strip()[:300]

    if bai_lam_id is not None:
        session_block = f"""
        v_bai_lam_id := {bai_lam_id};
        SELECT bl.de_thi_id, bl.trang_thai, bl.thoi_gian_bat_dau, dt.thoi_gian_lam_bai
        INTO v_de_thi_id, v_trang_thai, v_started_at, v_limit_min
        FROM bai_lam bl
        JOIN de_thi dt ON dt.de_thi_id = bl.de_thi_id
        WHERE bl.bai_lam_id = v_bai_lam_id;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'Khong tim thay phien thi ID = %.', v_bai_lam_id;
        END IF;

        IF v_trang_thai <> 'dang_lam' THEN
            RAISE EXCEPTION 'Phien thi ID = % da o trang thai ''%'', khong the nop lai.', v_bai_lam_id, v_trang_thai;
        END IF;

        IF NOW() > (v_started_at + make_interval(mins => v_limit_min) + INTERVAL '30 seconds') THEN
            INSERT INTO nhat_ky_giam_sat (bai_lam_id, loai_vi_pham, mo_ta)
            VALUES (v_bai_lam_id, 'QUA_GIO', 'He thong may chu phat hien nop qua thoi gian quy dinh');
        END IF;

        WITH submitted AS (
            {answers_cte}
        )
        INSERT INTO chi_tiet_bai_lam (bai_lam_id, cau_hoi_id, dap_an_chon)
        SELECT
            v_bai_lam_id,
            dtch.cau_hoi_id,
            s.dap_an_chon
        FROM de_thi_cau_hoi dtch
        LEFT JOIN submitted s ON s.cau_hoi_id = dtch.cau_hoi_id
        WHERE dtch.de_thi_id = v_de_thi_id
        ON CONFLICT (bai_lam_id, cau_hoi_id)
        DO UPDATE SET
            dap_an_chon = COALESCE(EXCLUDED.dap_an_chon, chi_tiet_bai_lam.dap_an_chon),
            thoi_gian_tra_loi = NOW();
        """
    else:
        if sinh_vien_id is None or de_thi_id is None:
            raise ValidationError("Can chon sinh vien va de thi.")
        session_block = f"""
        IF NOT EXISTS (SELECT 1 FROM sinh_vien WHERE sinh_vien_id = {sinh_vien_id}) THEN
            RAISE EXCEPTION 'Khong tim thay sinh vien ID = %.', {sinh_vien_id};
        END IF;

        IF NOT EXISTS (SELECT 1 FROM de_thi WHERE de_thi_id = {de_thi_id}) THEN
            RAISE EXCEPTION 'Khong tim thay de thi ID = %.', {de_thi_id};
        END IF;

        SELECT bai_lam_id
        INTO v_bai_lam_id
        FROM bai_lam
        WHERE sinh_vien_id = {sinh_vien_id}
          AND de_thi_id = {de_thi_id}
          AND trang_thai = 'dang_lam'
        ORDER BY bai_lam_id DESC
        LIMIT 1;

        IF v_bai_lam_id IS NULL THEN
            SELECT COALESCE(MAX(lan_thi), 0) + 1
            INTO v_lan_thi
            FROM bai_lam
            WHERE sinh_vien_id = {sinh_vien_id}
              AND de_thi_id = {de_thi_id};

            INSERT INTO bai_lam (
                sinh_vien_id,
                de_thi_id,
                lan_thi,
                thoi_gian_bat_dau,
                trang_thai,
                ghi_chu
            )
            VALUES (
                {sinh_vien_id},
                {de_thi_id},
                v_lan_thi,
                NOW() - INTERVAL '3 minutes',
                'dang_lam',
                'Nop nhanh che do Demo GV'
            )
            RETURNING bai_lam_id INTO v_bai_lam_id;
        END IF;

        WITH submitted AS (
            {answers_cte}
        )
        INSERT INTO chi_tiet_bai_lam (bai_lam_id, cau_hoi_id, dap_an_chon)
        SELECT
            v_bai_lam_id,
            dtch.cau_hoi_id,
            s.dap_an_chon
        FROM de_thi_cau_hoi dtch
        LEFT JOIN submitted s ON s.cau_hoi_id = dtch.cau_hoi_id
        WHERE dtch.de_thi_id = {de_thi_id}
        ON CONFLICT (bai_lam_id, cau_hoi_id)
        DO UPDATE SET dap_an_chon = EXCLUDED.dap_an_chon, thoi_gian_tra_loi = NOW();
        """

    sql = f"""
    BEGIN;
    CREATE TEMP TABLE tmp_submit_result (
        bai_lam_id INT,
        tong_diem NUMERIC,
        so_cau_dung INT,
        xep_loai VARCHAR
    ) ON COMMIT DROP;

    DO $$
    DECLARE
        v_lan_thi       INT;
        v_bai_lam_id    INT;
        v_de_thi_id     INT;
        v_trang_thai    VARCHAR(20);
        v_started_at    TIMESTAMPTZ;
        v_limit_min     INT;
        v_tong_diem     NUMERIC;
        v_so_cau_dung   INT;
        v_xep_loai      VARCHAR;
    BEGIN
        {session_block}

        CALL sp_nop_bai_va_cham_diem(
            v_bai_lam_id,
            v_tong_diem,
            v_so_cau_dung,
            v_xep_loai,
            {sql_quote(note_text)}
        );

        INSERT INTO tmp_submit_result (bai_lam_id, tong_diem, so_cau_dung, xep_loai)
        VALUES (v_bai_lam_id, v_tong_diem, v_so_cau_dung, v_xep_loai);
    END $$;

    SELECT json_build_object(
        'bai_lam_id', r.bai_lam_id,
        'tong_diem', r.tong_diem,
        'so_cau_dung', r.so_cau_dung,
        'xep_loai', r.xep_loai,
        'xep_loai_fn', fn_quy_doi_xep_loai(v.tong_diem, v.diem_toi_da),
        'attempt', row_to_json(v),
        'details', COALESCE((
            SELECT json_agg(row_to_json(d))
            FROM (
                SELECT
                    dtch.thu_tu_cau,
                    ch.cau_hoi_id,
                    cd.ma_chu_de,
                    ch.muc_do,
                    ch.noi_dung,
                    ctbl.dap_an_chon,
                    ch.dap_an_dung,
                    ctbl.dung_sai,
                    dtch.diem_cau,
                    ctbl.diem_dat_duoc,
                    ch.giai_thich
                FROM chi_tiet_bai_lam ctbl
                JOIN bai_lam bl ON bl.bai_lam_id = ctbl.bai_lam_id
                JOIN de_thi_cau_hoi dtch
                  ON dtch.de_thi_id = bl.de_thi_id
                 AND dtch.cau_hoi_id = ctbl.cau_hoi_id
                JOIN cau_hoi ch ON ch.cau_hoi_id = ctbl.cau_hoi_id
                JOIN chu_de cd ON cd.chu_de_id = ch.chu_de_id
                WHERE ctbl.bai_lam_id = r.bai_lam_id
                ORDER BY dtch.thu_tu_cau
            ) d
        ), '[]'::json)
    )::text
    FROM tmp_submit_result r
    JOIN vw_chi_tiet_ket_qua_bai_lam v ON v.bai_lam_id = r.bai_lam_id;
    COMMIT;
    """
    return query_json(sql)


def save_batch_5(ma_tran_id: int) -> dict[str, Any]:
    """Goi sp_tao_hang_loat_de_thi voi tien to duy nhat de luu 5 de thi vao CSDL."""
    import random
    import datetime

    stamp = datetime.datetime.now().strftime("%H%M%S")
    suffix = f"{random.randint(10, 99)}"
    prefix = f"WEB_{stamp}_{suffix}"

    sql = f"""
    BEGIN;
    CREATE TEMP TABLE tmp_batch_save (
        so_de_da_tao INT,
        tien_to VARCHAR
    ) ON COMMIT DROP;

    DO $$
    DECLARE
        v_so_de INT := 0;
    BEGIN
        CALL sp_tao_hang_loat_de_thi(
            {ma_tran_id},
            {sql_quote(prefix)},
            v_so_de,
            5
        );
        INSERT INTO tmp_batch_save (so_de_da_tao, tien_to)
        VALUES (v_so_de, {sql_quote(prefix)});
    END $$;

    SELECT json_build_object(
        'ok', true,
        'prefix', (SELECT tien_to FROM tmp_batch_save),
        'so_de_da_tao', (SELECT so_de_da_tao FROM tmp_batch_save),
        'saved_exams', COALESCE((
            SELECT json_agg(row_to_json(d))
            FROM (
                SELECT
                    dt.de_thi_id,
                    dt.ma_de,
                    dt.ten_de_thi,
                    dt.ma_tran_id,
                    dt.tong_so_cau,
                    dt.thoi_gian_lam_bai,
                    dt.diem_toi_da,
                    dt.trang_thai
                FROM de_thi dt
                WHERE dt.ma_de LIKE {sql_quote(prefix + '_%')}
                ORDER BY dt.de_thi_id
            ) d
        ), '[]'::json)
    )::text;
    COMMIT;
    """
    return query_json(sql)


def test_trigger_protection(bai_lam_id: int | None) -> dict[str, Any]:
    """
    Thu cap nhat dap_an_chon tren mot bai lam da o trang thai 'da_cham'
    de kiem chung trg_kiem_tra_chi_tiet_bai_lam chan dung quy tac nghiep vu.
    """
    if bai_lam_id is None:
        target = query_json(
            """
            SELECT json_build_object(
                'bai_lam_id', bai_lam_id,
                'ma_sv', ma_sv,
                'ho_ten', ho_ten,
                'ma_de', ma_de,
                'trang_thai', trang_thai
            )::text
            FROM vw_chi_tiet_ket_qua_bai_lam
            WHERE trang_thai = 'da_cham'
            ORDER BY bai_lam_id DESC
            LIMIT 1;
            """
        )
    else:
        target = query_json(
            f"""
            SELECT json_build_object(
                'bai_lam_id', bai_lam_id,
                'ma_sv', ma_sv,
                'ho_ten', ho_ten,
                'ma_de', ma_de,
                'trang_thai', trang_thai
            )::text
            FROM vw_chi_tiet_ket_qua_bai_lam
            WHERE bai_lam_id = {bai_lam_id};
            """
        )

    if not target:
        raise ValidationError("Khong tim thay bai lam nao de kiem thu Trigger.")

    target_id = int(target["bai_lam_id"])
    if target["trang_thai"] != "da_cham":
        raise ValidationError(
            f"Bai lam ID={target_id} dang o trang thai '{target['trang_thai']}', can chon bai lam 'da_cham'."
        )

    # Thu sua 1 dong chi_tiet_bai_lam trong transaction; neu khong bi chan thi ROLLBACK ngay
    attempt_sql = f"""
    BEGIN;
    UPDATE chi_tiet_bai_lam
    SET dap_an_chon = CASE WHEN dap_an_chon = 'A' THEN 'B' ELSE 'A' END
    WHERE chi_tiet_bl_id = (
        SELECT chi_tiet_bl_id
        FROM chi_tiet_bai_lam
        WHERE bai_lam_id = {target_id}
        ORDER BY chi_tiet_bl_id
        LIMIT 1
    );
    ROLLBACK;
    """
    try:
        run_psql(attempt_sql)
    except DatabaseError as exc:
        pg_err = clean_pg_error(str(exc))
        return {
            "trigger_blocked": True,
            "trigger_name": "trg_kiem_tra_chi_tiet_bai_lam",
            "target_attempt": target,
            "pg_error": pg_err,
            "message": (
                f"Trigger bảo vệ dữ liệu đã chặn thành công thao tác sửa đáp án trên bài làm "
                f"ID={target_id} (trạng thái 'da_cham'). Lỗi PostgreSQL: {pg_err}"
            ),
        }

    return {
        "trigger_blocked": False,
        "trigger_name": "trg_kiem_tra_chi_tiet_bai_lam",
        "target_attempt": target,
        "pg_error": None,
        "message": "Cảnh báo: Thao tác cập nhật không bị trigger chặn.",
    }


def get_stats_data(chu_de_id: int | None) -> dict[str, Any]:
    """Goi fn_thong_ke_ty_le_dung_cau_hoi va truy van mv_thong_ke_cau_hoi."""
    arg_sql = str(chu_de_id) if chu_de_id is not None else "NULL"
    where_mv = f"WHERE mv.chu_de_id = {chu_de_id}" if chu_de_id is not None else ""

    sql = f"""
    WITH fn_rows AS (
        SELECT
            f.cau_hoi_id,
            f.ma_chu_de,
            f.ten_chu_de,
            f.muc_do,
            f.so_luot_tra_loi,
            f.so_luot_dung,
            f.ty_le_dung_pct
        FROM fn_thong_ke_ty_le_dung_cau_hoi({arg_sql}) f
    ),
    mv_rows AS (
        SELECT
            mv.cau_hoi_id,
            mv.chu_de_id,
            mv.ma_chu_de,
            mv.ten_chu_de,
            mv.muc_do_khai_bao,
            mv.trang_thai_cau_hoi,
            mv.so_de_su_dung,
            mv.so_luot_tra_loi,
            mv.so_luot_dung,
            mv.so_luot_sai,
            mv.so_luot_bo_trong,
            mv.ty_le_dung_pct,
            mv.muc_do_thuc_te_uoc_luong,
            mv.kiem_tra_do_kho
        FROM mv_thong_ke_cau_hoi mv
        {where_mv}
        ORDER BY mv.so_luot_tra_loi DESC, mv.ty_le_dung_pct ASC, mv.cau_hoi_id
    )
    SELECT json_build_object(
        'topics', COALESCE((
            SELECT json_agg(row_to_json(t))
            FROM (
                SELECT chu_de_id, ma_chu_de, ten_chu_de, thu_tu_hien_thi
                FROM chu_de
                ORDER BY thu_tu_hien_thi
            ) t
        ), '[]'::json),
        'selected_chu_de_id', {arg_sql},
        'fn_stats', COALESCE((SELECT json_agg(row_to_json(f)) FROM fn_rows f), '[]'::json),
        'mv_stats', COALESCE((SELECT json_agg(row_to_json(m)) FROM mv_rows m), '[]'::json),
        'summary', json_build_object(
            'fn_total_questions', (SELECT COUNT(*)::INT FROM fn_rows),
            'fn_answered_questions', (SELECT COUNT(*)::INT FROM fn_rows WHERE so_luot_tra_loi > 0),
            'fn_avg_correct_pct', COALESCE((
                SELECT ROUND(AVG(ty_le_dung_pct), 2)
                FROM fn_rows
                WHERE so_luot_tra_loi > 0
            ), 0.00),
            'mv_total_rows', (SELECT COUNT(*)::INT FROM mv_rows),
            'mv_suitable_count', (SELECT COUNT(*)::INT FROM mv_rows WHERE kiem_tra_do_kho = 'Phu hop muc do khai bao'),
            'mv_harder_count', (SELECT COUNT(*)::INT FROM mv_rows WHERE kiem_tra_do_kho LIKE 'Kho hon du kien%'),
            'mv_easier_count', (SELECT COUNT(*)::INT FROM mv_rows WHERE kiem_tra_do_kho LIKE 'De hon du kien%')
        )
    )::text;
    """
    return query_json(sql)


def save_batch_5(ma_tran_id: int) -> dict[str, Any]:
    """Goi sp_tao_hang_loat_de_thi voi tien to duy nhat de luu 5 de thi vao CSDL."""
    import random
    import datetime

    stamp = datetime.datetime.now().strftime("%H%M%S")
    suffix = f"{random.randint(10, 99)}"
    prefix = f"WEB_{stamp}_{suffix}"

    sql = f"""
    BEGIN;
    CREATE TEMP TABLE tmp_batch_save (
        so_de_da_tao INT,
        tien_to VARCHAR
    ) ON COMMIT DROP;

    DO $$
    DECLARE
        v_so_de INT := 0;
    BEGIN
        CALL sp_tao_hang_loat_de_thi(
            {ma_tran_id},
            {sql_quote(prefix)},
            v_so_de,
            5
        );
        INSERT INTO tmp_batch_save (so_de_da_tao, tien_to)
        VALUES (v_so_de, {sql_quote(prefix)});
    END $$;

    SELECT json_build_object(
        'ok', true,
        'prefix', (SELECT tien_to FROM tmp_batch_save),
        'so_de_da_tao', (SELECT so_de_da_tao FROM tmp_batch_save),
        'saved_exams', COALESCE((
            SELECT json_agg(row_to_json(d))
            FROM (
                SELECT
                    dt.de_thi_id,
                    dt.ma_de,
                    dt.ten_de_thi,
                    dt.ma_tran_id,
                    dt.tong_so_cau,
                    dt.thoi_gian_lam_bai,
                    dt.diem_toi_da,
                    dt.trang_thai
                FROM de_thi dt
                WHERE dt.ma_de LIKE {sql_quote(prefix + '_%')}
                ORDER BY dt.de_thi_id
            ) d
        ), '[]'::json)
    )::text;
    COMMIT;
    """
    return query_json(sql)


def refresh_materialized_view() -> dict[str, Any]:
    """Chay REFRESH MATERIALIZED VIEW CONCURRENTLY mv_thong_ke_cau_hoi."""
    started = time.perf_counter()
    sql = """
    REFRESH MATERIALIZED VIEW CONCURRENTLY mv_thong_ke_cau_hoi;
    SELECT json_build_object(
        'row_count', (SELECT COUNT(*)::INT FROM mv_thong_ke_cau_hoi),
        'answered_count', (SELECT COUNT(*)::INT FROM mv_thong_ke_cau_hoi WHERE so_luot_tra_loi > 0),
        'refreshed_at', to_char(NOW() AT TIME ZONE 'Asia/Ho_Chi_Minh', 'YYYY-MM-DD HH24:MI:SS')
    )::text;
    """
    res = query_json(sql)
    elapsed_ms = round((time.perf_counter() - started) * 1000.0, 1)
    return {
        "ok": True,
        "duration_ms": elapsed_ms,
        **res,
    }


class DT15RequestHandler(BaseHTTPRequestHandler):
    """HTTP Request Handler cho giao dien web va API JSON cua DT15."""

    server_version = "DT15DemoServer/1.0"

    def log_message(self, format: str, *args: Any) -> None:
        # Ghi log gon de de theo doi trong terminal
        sys.stderr.write(f"[DT15] {self.address_string()} - {format % args}\n")

    def _send_json(self, status: int, payload: Any) -> None:
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def _send_html(self, path: Path) -> None:
        if not path.exists():
            self._send_json(HTTPStatus.NOT_FOUND, {"error": "Khong tim thay index.html"})
            return
        content = path.read_bytes()
        self.send_response(HTTPStatus.OK)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(content)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(content)

    def _read_json_body(self) -> dict[str, Any]:
        raw_len = self.headers.get("Content-Length", "0")
        try:
            length = int(raw_len)
        except ValueError as exc:
            raise ValidationError("Content-Length khong hop le.") from exc
        if length == 0:
            return {}
        if length > 2 * 1024 * 1024:
            raise ValidationError("Noi dung yeu cau vuot qua gioi han 2MB.")
        raw = self.rfile.read(length)
        try:
            data = json.loads(raw.decode("utf-8"))
        except (UnicodeDecodeError, json.JSONDecodeError) as exc:
            raise ValidationError("Body JSON khong hop le.") from exc
        if not isinstance(data, dict):
            raise ValidationError("Body JSON phai la mot object.")
        return data

    def _handle_error(self, exc: Exception) -> None:
        if isinstance(exc, ValidationError):
            self._send_json(HTTPStatus.BAD_REQUEST, {"error": str(exc)})
        elif isinstance(exc, DatabaseError):
            self._send_json(
                HTTPStatus.BAD_REQUEST,
                {"error": clean_pg_error(str(exc)), "detail": str(exc)},
            )
        else:
            self._send_json(
                HTTPStatus.INTERNAL_SERVER_ERROR,
                {"error": f"Loi he thong: {exc}"},
            )

    def do_GET(self) -> None:
        parsed = urlparse(self.path)
        path = parsed.path
        query = parse_qs(parsed.query)

        try:
            if path in ("/", "/index.html"):
                self._send_html(INDEX_HTML_PATH)
                return

            if path == "/api/overview":
                self._send_json(HTTPStatus.OK, get_overview_data())
                return

            if path == "/api/exams":
                self._send_json(HTTPStatus.OK, get_exams_and_context())
                return

            match_exam = re.fullmatch(r"/api/exam/(\d+)", path)
            if match_exam:
                de_thi_id = parse_positive_int(match_exam.group(1), "de_thi_id")
                detail = get_exam_detail(de_thi_id)
                if detail is None:
                    self._send_json(
                        HTTPStatus.NOT_FOUND,
                        {"error": f"Khong tim thay de thi ID = {de_thi_id}."},
                    )
                    return
                self._send_json(HTTPStatus.OK, detail)
                return

            if path == "/api/stats":
                raw_cd = query.get("chu_de_id", [None])[0]
                chu_de_id = parse_optional_positive_int(raw_cd, "chu_de_id")
                self._send_json(HTTPStatus.OK, get_stats_data(chu_de_id))
                return

            self._send_json(HTTPStatus.NOT_FOUND, {"error": f"Khong tim thay duong dan: {path}"})
        except Exception as exc:
            self._handle_error(exc)

    def do_POST(self) -> None:
        parsed = urlparse(self.path)
        path = parsed.path

        try:
            body = self._read_json_body()

            if path == "/api/generate-preview":
                ma_tran_id = parse_positive_int(body.get("ma_tran_id", 1), "ma_tran_id")
                self._send_json(HTTPStatus.OK, generate_preview(ma_tran_id))
                return

            if path == "/api/generate-batch-5":
                ma_tran_id = parse_positive_int(body.get("ma_tran_id", 1), "ma_tran_id")
                self._send_json(HTTPStatus.OK, generate_batch_5(ma_tran_id))
                return

            if path == "/api/save-batch-5":
                ma_tran_id = parse_positive_int(body.get("ma_tran_id", 1), "ma_tran_id")
                self._send_json(HTTPStatus.OK, save_batch_5(ma_tran_id))
                return

            if path == "/api/start-exam":
                sinh_vien_id = parse_positive_int(body.get("sinh_vien_id"), "sinh_vien_id")
                de_thi_id = parse_positive_int(body.get("de_thi_id"), "de_thi_id")
                self._send_json(HTTPStatus.OK, start_exam_session(sinh_vien_id, de_thi_id))
                return

            if path == "/api/save-answer":
                bai_lam_id = parse_positive_int(body.get("bai_lam_id"), "bai_lam_id")
                cau_hoi_id = parse_positive_int(body.get("cau_hoi_id"), "cau_hoi_id")
                choice = body.get("choice")
                self._send_json(HTTPStatus.OK, save_single_answer(bai_lam_id, cau_hoi_id, choice))
                return

            if path == "/api/log-violation":
                bai_lam_id = parse_positive_int(body.get("bai_lam_id"), "bai_lam_id")
                loai_vi_pham = str(body.get("loai_vi_pham", ""))
                mo_ta = str(body.get("mo_ta", ""))
                self._send_json(HTTPStatus.OK, log_cheat_violation(bai_lam_id, loai_vi_pham, mo_ta))
                return

            if path == "/api/submit-attempt":
                if body.get("action") == "test_trigger" or body.get("test_trigger") is True:
                    bai_lam_id = parse_optional_positive_int(
                        body.get("bai_lam_id"), "bai_lam_id"
                    )
                    self._send_json(HTTPStatus.OK, test_trigger_protection(bai_lam_id))
                    return

                raw_bl = body.get("bai_lam_id")
                bai_lam_id = parse_optional_positive_int(raw_bl, "bai_lam_id")
                sinh_vien_id = parse_optional_positive_int(body.get("sinh_vien_id"), "sinh_vien_id")
                de_thi_id = parse_optional_positive_int(body.get("de_thi_id"), "de_thi_id")
                auto_reason = body.get("auto_reason")
                answers = body.get("answers", {})
                if not isinstance(answers, dict):
                    raise ValidationError("'answers' phai la mot object anh xa cau_hoi_id -> dap_an.")
                self._send_json(
                    HTTPStatus.OK,
                    submit_exam_attempt(
                        sinh_vien_id,
                        de_thi_id,
                        answers,
                        bai_lam_id=bai_lam_id,
                        auto_reason=str(auto_reason) if auto_reason else None,
                    ),
                )
                return

            if path == "/api/refresh-mv":
                self._send_json(HTTPStatus.OK, refresh_materialized_view())
                return

            self._send_json(HTTPStatus.NOT_FOUND, {"error": f"Khong tim thay duong dan: {path}"})
        except Exception as exc:
            self._handle_error(exc)


def main() -> None:
    """Khoi dong ThreadingHTTPServer cho DT15 Web Demo."""
    ThreadingHTTPServer.allow_reuse_address = True
    server = ThreadingHTTPServer((SERVER_HOST, SERVER_PORT), DT15RequestHandler)
    db_label = "DATABASE_URL" if DATABASE_URL else f"{PG_HOST}:{PG_PORT}/{PG_DB}"
    print(
        f"DT15 Web Demo dang chay tai http://{SERVER_HOST}:{SERVER_PORT} "
        f"(PostgreSQL: {db_label})",
        flush=True,
    )
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nDang tat server...", flush=True)
    finally:
        server.server_close()


if __name__ == "__main__":
    main()
