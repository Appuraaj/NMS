# PowerShell script to start both servers
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Starting 5G Core Management Project" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Get the script directory
$projectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $projectDir

Write-Host "Project directory: $projectDir" -ForegroundColor Yellow
Write-Host ""

# Kill any existing processes on ports 8080 and 5000
Write-Host "Stopping existing servers..." -ForegroundColor Yellow

try {
    $processes8080 = Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique
    if ($processes8080) {
        foreach ($pid in $processes8080) {
            Write-Host "  Stopping process $pid on port 8080..." -ForegroundColor Yellow
            Stop-Process -Id $pid -Force -ErrorAction SilentlyContinue
        }
    }
} catch {
    Write-Host "  No processes found on port 8080" -ForegroundColor Gray
}

try {
    $processes5000 = Get-NetTCPConnection -LocalPort 5000 -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique
    if ($processes5000) {
        foreach ($pid in $processes5000) {
            Write-Host "  Stopping process $pid on port 5000..." -ForegroundColor Yellow
            Stop-Process -Id $pid -Force -ErrorAction SilentlyContinue
        }
    }
} catch {
    Write-Host "  No processes found on port 5000" -ForegroundColor Gray
}

Start-Sleep -Seconds 2
Write-Host ""

# Start RESTCONF server
Write-Host "Starting RESTCONF server (port 8080)..." -ForegroundColor Green
$restconfCmd = "cd '$projectDir'; python restconf_server.py; Write-Host '`nPress any key to close...'; $null = `$Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')"
Start-Process powershell -ArgumentList "-NoExit", "-Command", $restconfCmd

Start-Sleep -Seconds 3

# Start Web UI server
Write-Host "Starting Web UI server (port 5000)..." -ForegroundColor Green
$webuiCmd = "cd '$projectDir\webui'; python webui_server.py; Write-Host '`nPress any key to close...'; $null = `$Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')"
Start-Process powershell -ArgumentList "-NoExit", "-Command", $webuiCmd

Start-Sleep -Seconds 3

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "SERVERS STARTED SUCCESSFULLY!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "RESTCONF Server: http://localhost:8080" -ForegroundColor Cyan
Write-Host "Web UI Server:   http://localhost:5000" -ForegroundColor Cyan
Write-Host ""
Write-Host "Two PowerShell windows have opened:" -ForegroundColor Yellow
Write-Host "  1. RESTCONF Server window (port 8080)" -ForegroundColor Yellow
Write-Host "  2. Web UI Server window (port 5000)" -ForegroundColor Yellow
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "  1. Wait 5 seconds for servers to start" -ForegroundColor White
Write-Host "  2. Open browser: http://localhost:5000" -ForegroundColor White
Write-Host "  3. Check the server windows for any errors" -ForegroundColor White
Write-Host ""
Write-Host "To stop servers: Close the PowerShell windows or press Ctrl+C" -ForegroundColor Gray
Write-Host ""

# Try to open browser
Start-Sleep -Seconds 2
try {
    Start-Process "http://localhost:5000"
    Write-Host "Browser opened automatically!" -ForegroundColor Green
} catch {
    Write-Host "Please open browser manually: http://localhost:5000" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Press any key to exit this window..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")




