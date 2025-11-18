# 🚀 How to Start the Servers

## Quick Start

### Option 1: Use the PowerShell Script (Easiest)
```powershell
.\restart_servers.ps1
```

This will:
- Kill any existing servers
- Start RESTCONF server (port 8080) in a new window
- Start Web UI server (port 5000) in a new window
- Open both in separate PowerShell windows

### Option 2: Manual Start (Two Terminal Windows)

#### Terminal 1: RESTCONF Server
```powershell
cd "C:\Users\Appu Raj\Desktop\nms1"
python restconf_server.py
```

#### Terminal 2: Web UI Server
```powershell
cd "C:\Users\Appu Raj\Desktop\nms1\webui"
python webui_server.py
```

## Verify Servers Are Running

### Check RESTCONF Server
Open browser: http://localhost:8080

Should see: `{"message":"Open5GS RESTCONF Server","version":"1.0.0"}`

### Check Web UI Server
Open browser: http://localhost:5000

Should see: The 5G Core Management Web UI

## Troubleshooting

### Port Already in Use
If you get "address already in use" error:
```powershell
# Kill process on port 8080
Get-NetTCPConnection -LocalPort 8080 | Select-Object OwningProcess | ForEach-Object { Stop-Process -Id $_.OwningProcess -Force }

# Kill process on port 5000
Get-NetTCPConnection -LocalPort 5000 | Select-Object OwningProcess | ForEach-Object { Stop-Process -Id $_.OwningProcess -Force }
```

### Server Not Starting
1. Make sure you're in the correct directory
2. Check if Python is installed: `python --version`
3. Check if dependencies are installed: `pip install -r requirements.txt`

### 500 Errors
If you still get 500 errors:
1. **Make sure you restarted the RESTCONF server** after the fixes
2. Check the RESTCONF server console for error messages
3. The server should now never return 500 errors (it returns empty lists instead)

## Expected Behavior

### ✅ Working:
- RESTCONF server runs on port 8080
- Web UI server runs on port 5000
- Web UI loads without errors
- Subscribers page loads (may show empty list or test subscriber)
- Network status loads
- Configuration pages load

### ❌ Not Working:
- If you see connection errors, check if servers are running
- If you see 500 errors, restart RESTCONF server
- If you see 404 errors, check API endpoint paths

---

**Use the PowerShell script for easiest startup!** 🎉




