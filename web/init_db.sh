#!/bin/sh
set -e

if [ -n "${DATABASE_URL:-}" ]; then
  echo "[init_db] Checking cloud PostgreSQL schema..."
  HAS_TABLE="$(psql "$DATABASE_URL" -X -t -A -c "SELECT to_regclass('public.chu_de') IS NOT NULL;" 2>/dev/null || echo "f")"
  if [ "$HAS_TABLE" != "t" ]; then
    echo "[init_db] Empty database detected — initializing src/01..06..."
    export PGCLIENTENCODING=UTF8
    for f in \
      /app/src/01_schema.sql \
      /app/src/02_data.sql \
      /app/src/03_queries_views.sql \
      /app/src/04_procedures.sql \
      /app/src/05_functions.sql \
      /app/src/06_triggers.sql
    do
      echo "[init_db] Running $f"
      psql "$DATABASE_URL" -X -q -v ON_ERROR_STOP=1 -f "$f" > /dev/null
    done
    echo "[init_db] Generating 5 initial exams (DE_MC_2026_01..05)..."
    psql "$DATABASE_URL" -X -q -v ON_ERROR_STOP=1 -c "CALL sp_tao_hang_loat_de_thi(1, 'DE_MC_2026', NULL, 5);" > /dev/null
    echo "[init_db] Refreshing materialized view..."
    psql "$DATABASE_URL" -X -q -v ON_ERROR_STOP=1 -c "REFRESH MATERIALIZED VIEW mv_thong_ke_cau_hoi;" > /dev/null
    echo "[init_db] Initialization complete."
  else
    echo "[init_db] Schema already exists — skipping initialization."
  fi
fi

exec python3 /app/web/server.py
