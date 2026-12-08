@echo off
setlocal

set "ROOT_DIR=%~dp0"
cd /d "%ROOT_DIR%"

set "PYTHONUTF8=1"
set "PYTHON_EXE="

if exist "%ROOT_DIR%python-embed\python.exe" (
  set "PYTHON_EXE=%ROOT_DIR%python-embed\python.exe"
  goto prepare_config
)

set "PYTHON_CMD="
where py >nul 2>nul
if %errorlevel%==0 set "PYTHON_CMD=py -3"

if not defined PYTHON_CMD (
  where python >nul 2>nul
  if %errorlevel%==0 set "PYTHON_CMD=python"
)

if not defined PYTHON_CMD (
  echo [ERROR] Python was not found. Install Python 3.10 or newer and add python.exe to PATH.
  pause
  exit /b 1
)

if not exist "%ROOT_DIR%.venv\Scripts\python.exe" (
  echo [INFO] Creating the local Python virtual environment...
  %PYTHON_CMD% -m venv "%ROOT_DIR%.venv"
  if errorlevel 1 (
    echo [ERROR] Failed to create the virtual environment.
    pause
    exit /b 1
  )
)

set "PYTHON_EXE=%ROOT_DIR%.venv\Scripts\python.exe"

if not exist "%ROOT_DIR%.venv\.deps-installed" (
  echo [INFO] Installing Python dependencies. Network access to a pip index is required...
  "%PYTHON_EXE%" -m pip install --upgrade pip
  if errorlevel 1 (
    echo [ERROR] Failed to upgrade pip.
    pause
    exit /b 1
  )
  "%PYTHON_EXE%" -m pip install -r "%ROOT_DIR%requirements-windows.txt"
  if errorlevel 1 (
    echo [ERROR] Failed to install dependencies. Check the network and pip index.
    pause
    exit /b 1
  )
  type nul > "%ROOT_DIR%.venv\.deps-installed"
)

:prepare_config
if not exist "%ROOT_DIR%config\datasource.json" (
  if exist "%ROOT_DIR%config\datasource.example.json" copy /Y "%ROOT_DIR%config\datasource.example.json" "%ROOT_DIR%config\datasource.json" >nul
)

if not exist "%ROOT_DIR%config\script_source.json" (
  if exist "%ROOT_DIR%config\script_source.example.json" copy /Y "%ROOT_DIR%config\script_source.example.json" "%ROOT_DIR%config\script_source.json" >nul
)

if not exist "%ROOT_DIR%config\environments.json" (
  if exist "%ROOT_DIR%config\environments.example.json" copy /Y "%ROOT_DIR%config\environments.example.json" "%ROOT_DIR%config\environments.json" >nul
)

if not exist "%ROOT_DIR%output" mkdir "%ROOT_DIR%output"

if "%PORT%"=="" set "PORT=8765"
set "PYTHONPATH=%ROOT_DIR%"

echo [INFO] Starting BI canvas validation tool...
echo [INFO] URL: http://127.0.0.1:%PORT%/
start "" "http://127.0.0.1:%PORT%/"

"%PYTHON_EXE%" -m app.server --host 127.0.0.1 --port %PORT% --config "%ROOT_DIR%config\datasource.json" --script-source-config "%ROOT_DIR%config\script_source.json" --environment-config "%ROOT_DIR%config\environments.json" --output "%ROOT_DIR%output"

echo.
echo [INFO] The service has stopped.
pause
endlocal
