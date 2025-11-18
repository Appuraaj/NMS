@echo off
REM Quick start script for Windows - Runs Python components only

echo ==========================================
echo 5G Core Management - Quick Start (Windows)
echo ==========================================
echo.

REM Check Python
python --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Python is not installed or not in PATH
    echo Please install Python 3.8+ from https://www.python.org/
    pause
    exit /b 1
)

echo [OK] Python found
python --version

echo.
echo [1/3] Installing/Updating dependencies...
pip install -q fastapi uvicorn flask flask-cors requests pymongo pydantic pyyaml
if errorlevel 1 (
    echo [WARNING] Some dependencies failed to install
    echo Continuing anyway...
)

echo.
echo [2/3] Starting RESTCONF Server...
echo.
echo RESTCONF Server will start on http://localhost:8080
echo Keep this window open!
echo.
start "RESTCONF Server" cmd /k "python restconf_server.py"

REM Wait for server to start
timeout /t 5 /nobreak >nul

echo.
echo [3/3] Starting Web UI...
echo.
echo Web UI will start on http://localhost:5000
echo Keep this window open!
echo.
start "Web UI" cmd /k "cd webui && python webui_server.py"

REM Wait a bit
timeout /t 3 /nobreak >nul

echo.
echo ==========================================
echo Setup Complete!
echo ==========================================
echo.
echo Services started in separate windows:
echo   - RESTCONF Server: http://localhost:8080
echo   - Web UI: http://localhost:5000
echo.
echo Open your browser and navigate to:
echo   http://localhost:5000
echo.
echo IMPORTANT NOTES:
echo   - These services are running in separate windows
echo   - Close the windows to stop the services
echo   - On Windows, MongoDB and 5G core are not available
echo   - Subscriber data will be simulated/in-memory
echo   - For full functionality, use Linux/Ubuntu
echo.
echo Press any key to open the Web UI in your browser...
pause >nul

REM Try to open browser
start http://localhost:5000

echo.
echo Web UI should open in your browser.
echo If not, manually navigate to: http://localhost:5000
echo.
pause




