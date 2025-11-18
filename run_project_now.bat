@echo off
REM Quick script to run the entire project on Windows
echo ==========================================
echo Starting 5G Core Management Project
echo ==========================================
echo.

cd /d "%~dp0"

REM Check if Python is available
python --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Python is not installed or not in PATH
    pause
    exit /b 1
)

echo [1/2] Starting RESTCONF Server on port 8080...
start "RESTCONF Server - Port 8080" cmd /k "python restconf_server.py"

REM Wait for server to start
timeout /t 3 /nobreak >nul

echo [2/2] Starting Web UI on port 5000...
start "Web UI Server - Port 5000" cmd /k "cd webui && python webui_server.py"

REM Wait a bit
timeout /t 3 /nobreak >nul

echo.
echo ==========================================
echo Project Started Successfully!
echo ==========================================
echo.
echo Services running:
echo   - RESTCONF Server: http://localhost:8080
echo   - Web UI: http://localhost:5000
echo   - API Docs: http://localhost:8080/docs
echo.
echo Two windows have opened:
echo   1. RESTCONF Server (keep it open)
echo   2. Web UI Server (keep it open)
echo.
echo Opening Web UI in your browser...
timeout /t 2 /nobreak >nul
start http://localhost:5000

echo.
echo ==========================================
echo Ready to Use!
echo ==========================================
echo.
echo To stop the servers:
echo   - Close the two command windows, OR
echo   - Press Ctrl+C in each window
echo.
echo Enjoy your 5G Core Management System!
echo.
pause




