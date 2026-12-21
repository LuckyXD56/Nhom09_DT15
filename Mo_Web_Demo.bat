@echo off
chcp 65001 >nul
cd /d "%~dp0"
set PYTHONUTF8=1
set PGCLIENTENCODING=UTF8

echo ============================================================================
echo   DT15 - He thong Thi trac nghiem truc tuyen (PostgreSQL 18 Web Demo)
echo   http://127.0.0.1:8765
echo ============================================================================
echo.

netstat -ano | findstr ":8765 " | findstr "LISTENING" >nul 2>&1
if %errorlevel%==0 (
    echo [INFO] Web Demo dang chay san tai http://127.0.0.1:8765
    echo [INFO] Dang mo trinh duyet...
    start "" "http://127.0.0.1:8765"
    timeout /t 2 /nobreak >nul
    exit /b 0
)

echo [INFO] Dang khoi dong may chu Web Demo...
start "" /b cmd /c "timeout /t 2 /nobreak >nul & start "" "http://127.0.0.1:8765""
python web\server.py
if %errorlevel% neq 0 (
    echo.
    echo [LOI] Khong the khoi dong Web Demo. Hay kiem tra Python 3 va PostgreSQL 18.
    pause
)
