# PowerShell script to restart both RESTCONF and Web UI servers
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "RESTARTING 5G CORE SERVERS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Get the script directory
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $scriptDir

Write-Host "Project directory: $scriptDir" -ForegroundColor Yellow
Write-Host ""

# Kill any existing processes on ports 8080 and 5000
Write-Host "Stopping existing servers..." -ForegroundColor Yellow

# Port 8080 (RESTCONF)
$processes8080 = Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique
if ($processes8080) {
    foreach ($pid in $processes8080) {
        Write-Host "  Killing process $pid on port 8080..." -ForegroundColor Yellow
        Stop-Process -Id $pid -Force -ErrorAction SilentlyContinue
    }
}

# Port 5000 (Web UI)
$processes5000 = Get-NetTCPConnection -LocalPort 5000 -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique
if ($processes5000) {
    foreach ($pid in $processes5000) {
        Write-Host "  Killing process $pid on port 5000..." -ForegroundColor Yellow
        Stop-Process -Id $pid -Force -ErrorAction SilentlyContinue
    }
}

Start-Sleep -Seconds 2
Write-Host ""

# Start RESTCONF server
Write-Host "Starting RESTCONF server on port 8080..." -ForegroundColor Green
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$scriptDir'; python restconf_server.py" -WindowStyle Normal

Start-Sleep -Seconds 3

# Start Web UI server
Write-Host "Starting Web UI server on port 5000..." -ForegroundColor Green
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$scriptDir\webui'; python webui_server.py" -WindowStyle Normal

Start-Sleep -Seconds 2

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "SERVERS STARTED!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "RESTCONF Server: http://localhost:8080" -ForegroundColor Cyan
Write-Host "Web UI Server: http://localhost:5000" -ForegroundColor Cyan
Write-Host ""
Write-Host "Two new PowerShell windows should have opened." -ForegroundColor Yellow
Write-Host "Wait a few seconds for servers to start, then:" -ForegroundColor Yellow
Write-Host "1. Open browser: http://localhost:5000" -ForegroundColor Yellow
Write-Host "2. Check if both servers are running" -ForegroundColor Yellow
Write-Host ""
Write-Host "Press any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")




