# 🚀 How to Run the Project

## Quick Start - Choose One Method

### Method 1: PowerShell Script (Recommended)
```powershell
cd "C:\Users\Appu Raj\Desktop\nms1"
.\run_project.ps1
```

### Method 2: Batch File (Easiest)
Double-click `START.bat` in the project folder

### Method 3: Manual Start

**Terminal 1 - RESTCONF Server:**
```powershell
cd "C:\Users\Appu Raj\Desktop\nms1"
python restconf_server.py
```

**Terminal 2 - Web UI Server:**
```powershell
cd "C:\Users\Appu Raj\Desktop\nms1\webui"
python webui_server.py
```

## What Happens

1. **RESTCONF Server** starts on port 8080
   - API endpoint: http://localhost:8080
   - RESTCONF API: http://localhost:8080/restconf/data

2. **Web UI Server** starts on port 5000
   - Web Interface: http://localhost:5000
   - Opens automatically in browser

## Verify It's Working

### Check RESTCONF Server
Open: http://localhost:8080
Should see: `{"message":"Open5GS RESTCONF Server","version":"1.0.0"}`

### Check Web UI
Open: http://localhost:5000
Should see: 5G Core Management Dashboard

### Test Features
1. **Dashboard** - Shows network status and metrics
2. **Subscribers** - View, add, edit, delete subscribers
3. **Configuration** - Configure AMF, SMF, UPF
4. **Network Slices** - Manage network slices
5. **Monitoring** - View real-time metrics

## Troubleshooting

### Port Already in Use
```powershell
# Kill process on port 8080
Get-NetTCPConnection -LocalPort 8080 | Select-Object OwningProcess | ForEach-Object { Stop-Process -Id $_.OwningProcess -Force }

# Kill process on port 5000
Get-NetTCPConnection -LocalPort 5000 | Select-Object OwningProcess | ForEach-Object { Stop-Process -Id $_.OwningProcess -Force }
```

### Python Not Found
Make sure Python is installed and in PATH:
```powershell
python --version
```

### Dependencies Missing
```powershell
pip install -r requirements.txt
```

### 500 Errors
- Make sure RESTCONF server is running
- Check RESTCONF server console for errors
- The server should now never return 500 errors

## Expected Console Output

### RESTCONF Server:
```
============================================================
Open5GS RESTCONF Server
============================================================
RESTCONF API: http://localhost:8080/restconf/data
...
INFO:     Uvicorn running on http://0.0.0.0:8080
```

### Web UI Server:
```
Starting 5G Core Management Web UI...
Web UI available at: http://localhost:5000
 * Running on http://127.0.0.1:5000
```

## Stopping the Servers

- **Method 1:** Close the PowerShell/CMD windows
- **Method 2:** Press `Ctrl+C` in each server window
- **Method 3:** Use the kill commands above

---

**Just run `.\run_project.ps1` or double-click `START.bat`!** 🎉




