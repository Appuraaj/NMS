# 🚀 SIMPLE START - Just Double-Click!

## Easiest Way to Start

### Option 1: Double-Click `START.bat`
Just double-click the `START.bat` file in the project folder.
It will automatically:
- Stop old servers
- Start RESTCONF server
- Start Web UI server
- Open both in separate windows

### Option 2: PowerShell Script
```powershell
.\restart_servers.ps1
```

### Option 3: Manual (If scripts don't work)

#### Step 1: Open Terminal 1
```powershell
cd "C:\Users\Appu Raj\Desktop\nms1"
python restconf_server.py
```

#### Step 2: Open Terminal 2 (New Window)
```powershell
cd "C:\Users\Appu Raj\Desktop\nms1\webui"
python webui_server.py
```

## ✅ Verify It's Working

1. **Wait 5 seconds** for servers to start
2. **Open browser**: http://localhost:5000
3. **Check Subscribers page** - Should load without errors

## 🎯 What You Should See

### RESTCONF Server Window:
```
============================================================
Open5GS RESTCONF Server
============================================================
RESTCONF API: http://localhost:8080/restconf/data
...
INFO:     Uvicorn running on http://0.0.0.0:8080
```

### Web UI Server Window:
```
Starting 5G Core Management Web UI...
Web UI available at: http://localhost:5000
 * Running on http://127.0.0.1:5000
```

### Browser (http://localhost:5000):
- Dashboard loads
- Subscribers page loads
- No errors in console

## 🔧 If Something Doesn't Work

### Port Already in Use
If you see "address already in use":
1. Close all server windows
2. Run `START.bat` again

### Can't Find Files
Make sure you're in the project root:
```powershell
cd "C:\Users\Appu Raj\Desktop\nms1"
```

### Still Getting 500 Errors
1. Make sure RESTCONF server was restarted
2. Check RESTCONF server window for error messages
3. The new code should NEVER return 500 errors

---

**Just double-click START.bat and you're done!** 🎉




