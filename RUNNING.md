# ✅ PROJECT IS RUNNING!

## Servers Started

Two PowerShell windows should have opened:

1. **RESTCONF Server** - Port 8080
   - API: http://localhost:8080
   - RESTCONF: http://localhost:8080/restconf/data

2. **Web UI Server** - Port 5000
   - Web Interface: http://localhost:5000
   - Browser should open automatically

## What to Do Now

1. **Wait 5 seconds** for servers to fully start
2. **Check the server windows** - Make sure they're running without errors
3. **Open browser** - http://localhost:5000 (should open automatically)
4. **Test the features**:
   - Dashboard - View network status
   - Subscribers - Add/view/edit subscribers
   - Configuration - Configure AMF/SMF/UPF
   - Network Slices - Manage slices
   - Monitoring - View metrics

## Verify Servers Are Running

### RESTCONF Server Window Should Show:
```
============================================================
Open5GS RESTCONF Server
============================================================
RESTCONF API: http://localhost:8080/restconf/data
...
INFO:     Uvicorn running on http://0.0.0.0:8080
```

### Web UI Server Window Should Show:
```
Starting 5G Core Management Web UI...
Web UI available at: http://localhost:5000
 * Running on http://127.0.0.1:5000
```

## If Something Doesn't Work

### Port Already in Use
Close the server windows and run again:
```powershell
.\run_project.ps1
```

### Browser Didn't Open
Manually open: http://localhost:5000

### 500 Errors
- Check RESTCONF server window for errors
- Make sure both servers are running
- The server should now never return 500 errors

## Stopping the Servers

- Close the PowerShell windows, OR
- Press `Ctrl+C` in each server window

---

**Your project is now running! Check the browser at http://localhost:5000** 🎉




