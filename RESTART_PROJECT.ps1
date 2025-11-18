# PowerShell script to restart the entire project
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Restarting 5G Core Management Project" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Get the script directory
$projectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $projectDir

Write-Host "Project directory: $projectDir" -ForegroundColor Yellow
Write-Host ""

# Step 1: Stop all existing servers
Write-Host "Step 1: Stopping existing servers..." -ForegroundColor Yellow

# Stop processes on port 8080 (RESTCONF)
try {
    $connections8080 = Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue
    if ($connections8080) {
        $pids8080 = $connections8080 | Select-Object -ExpandProperty OwningProcess -Unique
        foreach ($pid in $pids8080) {
            Write-Host "  Stopping process $pid on port 8080 (RESTCONF)..." -ForegroundColor Yellow
            Stop-Process -Id $pid -Force -ErrorAction SilentlyContinue
        }
        Write-Host "  ✓ RESTCONF server stopped" -ForegroundColor Green
    } else {
        Write-Host "  No process found on port 8080" -ForegroundColor Gray
    }
} catch {
    Write-Host "  No process found on port 8080" -ForegroundColor Gray
}

# Stop processes on port 5000 (Web UI)
try {
    $connections5000 = Get-NetTCPConnection -LocalPort 5000 -ErrorAction SilentlyContinue
    if ($connections5000) {
        $pids5000 = $connections5000 | Select-Object -ExpandProperty OwningProcess -Unique
        foreach ($pid in $pids5000) {
            Write-Host "  Stopping process $pid on port 5000 (Web UI)..." -ForegroundColor Yellow
            Stop-Process -Id $pid -Force -ErrorAction SilentlyContinue
        }
        Write-Host "  ✓ Web UI server stopped" -ForegroundColor Green
    } else {
        Write-Host "  No process found on port 5000" -ForegroundColor Gray
    }
} catch {
    Write-Host "  No process found on port 5000" -ForegroundColor Gray
}

# Wait for ports to be released
Write-Host ""
Write-Host "Waiting for ports to be released..." -ForegroundColor Yellow
Start-Sleep -Seconds 3

# Verify ports are free
$port8080Free = $true
$port5000Free = $true
try {
    $test8080 = Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue
    if ($test8080) { $port8080Free = $false }
} catch { }
try {
    $test5000 = Get-NetTCPConnection -LocalPort 5000 -ErrorAction SilentlyContinue
    if ($test5000) { $port5000Free = $false }
} catch { }

if ($port8080Free -and $port5000Free) {
    Write-Host "  ✓ All ports are free" -ForegroundColor Green
} else {
    Write-Host "  ⚠ Some ports may still be in use" -ForegroundColor Yellow
}

Write-Host ""

# Step 2: Start RESTCONF server
Write-Host "Step 2: Starting RESTCONF server (port 8080)..." -ForegroundColor Green
$restconfCmd = "cd '$projectDir'; python restconf_server.py"
Start-Process powershell -ArgumentList "-NoExit", "-Command", $restconfCmd -WindowStyle Normal
Write-Host "  ✓ RESTCONF server starting..." -ForegroundColor Green

# Wait for RESTCONF to start
Start-Sleep -Seconds 5

# Step 3: Start Web UI server
Write-Host "Step 3: Starting Web UI server (port 5000)..." -ForegroundColor Green
$webuiCmd = "cd '$projectDir\webui'; python webui_server.py"
Start-Process powershell -ArgumentList "-NoExit", "-Command", $webuiCmd -WindowStyle Normal
Write-Host "  ✓ Web UI server starting..." -ForegroundColor Green

# Wait for Web UI to start
Start-Sleep -Seconds 5

Write-Host ""

# Step 4: Verify servers are running
Write-Host "Step 4: Verifying servers are running..." -ForegroundColor Yellow
Start-Sleep -Seconds 2

$restconfRunning = $false
$webuiRunning = $false

try {
    $restconfCheck = Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue -State Listen
    if ($restconfCheck) {
        $restconfRunning = $true
        Write-Host "  ✓ RESTCONF server is running on port 8080" -ForegroundColor Green
    } else {
        Write-Host "  ✗ RESTCONF server is NOT running on port 8080" -ForegroundColor Red
    }
} catch {
    Write-Host "  ✗ RESTCONF server is NOT running on port 8080" -ForegroundColor Red
}

try {
    $webuiCheck = Get-NetTCPConnection -LocalPort 5000 -ErrorAction SilentlyContinue -State Listen
    if ($webuiCheck) {
        $webuiRunning = $true
        Write-Host "  ✓ Web UI server is running on port 5000" -ForegroundColor Green
    } else {
        Write-Host "  ✗ Web UI server is NOT running on port 5000" -ForegroundColor Red
    }
} catch {
    Write-Host "  ✗ Web UI server is NOT running on port 5000" -ForegroundColor Red
}

Write-Host ""

# Step 5: Summary
Write-Host "========================================" -ForegroundColor Cyan
if ($restconfRunning -and $webuiRunning) {
    Write-Host "PROJECT RESTARTED SUCCESSFULLY!" -ForegroundColor Green
} else {
    Write-Host "PROJECT RESTARTED (Some servers may need manual start)" -ForegroundColor Yellow
}
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Server URLs:" -ForegroundColor Cyan
Write-Host "  RESTCONF Server: http://localhost:8080" -ForegroundColor White
Write-Host "  Web UI Server:   http://localhost:5000" -ForegroundColor White
Write-Host ""
Write-Host "PowerShell Windows:" -ForegroundColor Yellow
Write-Host "  1. RESTCONF Server window (port 8080)" -ForegroundColor White
Write-Host "  2. Web UI Server window (port 5000)" -ForegroundColor White
Write-Host ""
Write-Host "Next Steps:" -ForegroundColor Yellow
Write-Host "  1. Wait 5-10 seconds for servers to fully start" -ForegroundColor White
Write-Host "  2. Open browser: http://localhost:5000" -ForegroundColor White
Write-Host "  3. Check server windows for any errors" -ForegroundColor White
Write-Host "  4. Verify subscribers are loading correctly" -ForegroundColor White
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




