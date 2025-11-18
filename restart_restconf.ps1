# PowerShell script to restart RESTCONF server
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "RESTARTING RESTCONF SERVER" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Kill any existing Python processes on port 8080
Write-Host "Checking for existing processes on port 8080..." -ForegroundColor Yellow
$processes = Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique
if ($processes) {
    foreach ($pid in $processes) {
        Write-Host "Killing process $pid..." -ForegroundColor Yellow
        Stop-Process -Id $pid -Force -ErrorAction SilentlyContinue
    }
    Start-Sleep -Seconds 2
}

# Change to project directory
Set-Location "C:\Users\Appu Raj\Desktop\nms1"

# Start RESTCONF server
Write-Host "Starting RESTCONF server..." -ForegroundColor Green
Write-Host ""
Start-Process python -ArgumentList "restconf_server.py" -WindowStyle Normal

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "RESTCONF Server Started!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Server URL: http://localhost:8080" -ForegroundColor Cyan
Write-Host "Press any key to continue..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")




