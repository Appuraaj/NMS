@echo off
echo ========================================
echo Restarting 5G Core Management Servers
echo ========================================
echo.

echo Stopping existing servers...
for /f "tokens=5" %%a in ('netstat -aon ^| findstr ":8080" ^| findstr "LISTENING"') do (
    echo Killing process on port 8080: %%a
    taskkill /F /PID %%a >nul 2>&1
)

for /f "tokens=5" %%a in ('netstat -aon ^| findstr ":5000" ^| findstr "LISTENING"') do (
    echo Killing process on port 5000: %%a
    taskkill /F /PID %%a >nul 2>&1
)

timeout /t 2 /nobreak >nul

echo.
echo Starting RESTCONF server (port 8080)...
start "RESTCONF Server" cmd /k "cd /d %~dp0 && python restconf_server.py"

timeout /t 3 /nobreak >nul

echo Starting Web UI server (port 5000)...
start "Web UI Server" cmd /k "cd /d %~dp0\webui && python webui_server.py"

timeout /t 3 /nobreak >nul

echo.
echo ========================================
echo SERVERS RESTARTED!
echo ========================================
echo RESTCONF Server: http://localhost:8080
echo Web UI Server:   http://localhost:5000
echo.
echo Wait 5 seconds for servers to start, then:
echo 1. Open browser: http://localhost:5000
echo 2. Check the server windows for any errors
echo.
pause




