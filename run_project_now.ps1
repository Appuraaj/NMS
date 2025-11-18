# PowerShell script to run the entire 5G Core Management project
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Starting 5G Core Management Project" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# Change to script directory
Set-Location $PSScriptRoot

# Check if Python is available
try {
    $pythonVersion = python --version 2>&1
    Write-Host "[OK] Python found: $pythonVersion" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] Python is not installed or not in PATH" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

# Check if ports are available
$port8080 = Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue
$port5000 = Get-NetTCPConnection -LocalPort 5000 -ErrorAction SilentlyContinue

if ($port8080) {
    Write-Host "[WARNING] Port 8080 is already in use" -ForegroundColor Yellow
    Write-Host "  Process: $($port8080.OwningProcess)" -ForegroundColor Yellow
}

if ($port5000) {
    Write-Host "[WARNING] Port 5000 is already in use" -ForegroundColor Yellow
    Write-Host "  Process: $($port5000.OwningProcess)" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "[1/2] Starting RESTCONF Server on port 8080..." -ForegroundColor Yellow
Start-Process python -ArgumentList "restconf_server.py" -WindowStyle Normal

# Wait for server to start
Start-Sleep -Seconds 3

Write-Host "[2/2] Starting Web UI on port 5000..." -ForegroundColor Yellow
Start-Process python -ArgumentList "webui_server.py" -WorkingDirectory "webui" -WindowStyle Normal

# Wait a bit
Start-Sleep -Seconds 3

Write-Host ""
Write-Host "==========================================" -ForegroundColor Green
Write-Host "Project Started Successfully!" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Services running:" -ForegroundColor Cyan
Write-Host "  - RESTCONF Server: http://localhost:8080" -ForegroundColor White
Write-Host "  - Web UI: http://localhost:5000" -ForegroundColor White
Write-Host "  - API Docs: http://localhost:8080/docs" -ForegroundColor White
Write-Host ""
Write-Host "Two windows have opened:" -ForegroundColor Cyan
Write-Host "  1. RESTCONF Server (keep it open)" -ForegroundColor White
Write-Host "  2. Web UI Server (keep it open)" -ForegroundColor White
Write-Host ""
Write-Host "Opening Web UI in your browser..." -ForegroundColor Yellow
Start-Sleep -Seconds 2
Start-Process "http://localhost:5000"

Write-Host ""
Write-Host "==========================================" -ForegroundColor Green
Write-Host "Ready to Use!" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green
Write-Host ""
Write-Host "To stop the servers:" -ForegroundColor Cyan
Write-Host "  - Close the two command windows, OR" -ForegroundColor White
Write-Host "  - Press Ctrl+C in each window" -ForegroundColor White
Write-Host ""
Write-Host "Enjoy your 5G Core Management System!" -ForegroundColor Green
Write-Host ""
Read-Host "Press Enter to exit"




