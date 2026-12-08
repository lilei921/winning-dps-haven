@echo off
setlocal
set ROOT_DIR=%~dp0
cd /d "%ROOT_DIR%"
set PYTHONPATH=%ROOT_DIR%
if exist "%ROOT_DIR%python-embed\python.exe" (
  "%ROOT_DIR%python-embed\python.exe" -m app.check_layers %*
) else if exist "%ROOT_DIR%.venv\Scripts\python.exe" (
  "%ROOT_DIR%.venv\Scripts\python.exe" -m app.check_layers %*
) else (
  python -m app.check_layers %*
)
endlocal
