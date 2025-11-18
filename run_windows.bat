@echo off
REM Windows batch script to run Python components of 5G Core Management
REM Note: Full 5G core requires Linux/Ubuntu

echo ==========================================
echo 5G Core Management - Windows Runner
echo ==========================================
echo.
echo This script runs the Python components that work on Windows.
echo For full functionality, use Linux/Ubuntu.
echo.

REM Check Python
python --version >nul 2>&1
if errorlevel 1 (
    echo Error: Python is not installed or not in PATH
    pause
    exit /b 1
)

REM Install dependencies
echo [1/4] Installing Python dependencies...
pip install -r requirements.txt
if errorlevel 1 (
    echo Warning: Some dependencies may have failed to install
)

REM Start RESTCONF Server
echo.
echo [2/4] Starting RESTCONF Server...
echo RESTCONF Server will run on http://localhost:8080
echo Press Ctrl+C to stop
echo.
start "RESTCONF Server" cmd /k "python restconf_server.py"

REM Wait a bit for server to start
timeout /t 3 /nobreak >nul

REM Start Web UI
echo.
echo [3/4] Starting Web UI...
echo Web UI will be available at http://localhost:5000
echo Press Ctrl+C to stop
echo.
start "Web UI" cmd /k "cd webui && python webui_server.py"

REM Wait a bit
timeout /t 3 /nobreak >nul

echo.
echo [4/4] Setup Complete!
echo.
echo ==========================================
echo Services Started:
echo ==========================================
echo RESTCONF Server: http://localhost:8080
echo Web UI: http://localhost:5000
echo.
echo Note: These are separate windows. Close them to stop the services.
echo.
echo Limitations on Windows:
echo - No MongoDB connection (subscribers won't persist)
echo - No actual 5G core network
echo - Monitoring metrics will be simulated
echo.
echo For full functionality, use Linux/Ubuntu with:
echo   sudo bash install_5g_env.sh
echo   sudo bash start_5g_core.sh
echo.
pause




