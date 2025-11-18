@echo off
echo ========================================
echo STARTING 5G CORE SERVERS
echo ========================================
echo.

cd /d "%~dp0"

echo Stopping existing servers...
for /f "tokens=5" %%a in ('netstat -aon ^| findstr ":8080"') do taskkill /F /PID %%a >nul 2>&1
for /f "tokens=5" %%a in ('netstat -aon ^| findstr ":5000"') do taskkill /F /PID %%a >nul 2>&1

timeout /t 2 /nobreak >nul

echo Starting RESTCONF server on port 8080...
start "RESTCONF Server" cmd /k "cd /d %~dp0 & python restconf_server.py"

timeout /t 3 /nobreak >nul

echo Starting Web UI server on port 5000...
start "Web UI Server" cmd /k "cd /d %~dp0\webui & python webui_server.py"

timeout /t 2 /nobreak >nul

echo.
echo ========================================
echo SERVERS STARTED!
echo ========================================
echo RESTCONF Server: http://localhost:8080
echo Web UI Server: http://localhost:5000
echo.
echo Two new windows should have opened.
echo Wait a few seconds, then open: http://localhost:5000
echo.
pause

