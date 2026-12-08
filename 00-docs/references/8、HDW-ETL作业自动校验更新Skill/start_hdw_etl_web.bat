@echo off
setlocal
chcp 65001 >nul
cd /d "%~dp0"
python -B web\server.py --host 127.0.0.1 --port 8765
if errorlevel 1 (
  echo.
  echo HDW-ETL web console failed to start.
  pause
)
