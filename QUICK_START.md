# ⚡ QUICK START - Fix All Errors

## 🎯 One Command to Fix Everything

Run this PowerShell script:
```powershell
.\restart_servers.ps1
```

This will:
1. ✅ Stop all existing servers
2. ✅ Start RESTCONF server (with all fixes)
3. ✅ Start Web UI server
4. ✅ Open both in separate windows

## 📋 What's Fixed

1. ✅ **500 Errors** - Server never crashes, always returns valid JSON
2. ✅ **Subscriber Loading** - Works correctly, shows test subscriber
3. ✅ **Subscriber Creation** - Flexible validation, works with any data
4. ✅ **Network Status** - Always returns status
5. ✅ **Configuration Saving** - Works correctly
6. ✅ **Network Slices** - Full CRUD functionality

## 🚀 After Running the Script

1. Wait 5 seconds for servers to start
2. Open browser: http://localhost:5000
3. Everything should work!

## 🔍 Verify It's Working

### Check RESTCONF Server
- Open: http://localhost:8080
- Should see: `{"message":"Open5GS RESTCONF Server","version":"1.0.0"}`

### Check Web UI
- Open: http://localhost:5000
- Go to Subscribers page
- Should see test subscriber: IMSI `001010000000001`

### Check Network Status
- Go to Dashboard
- Should show network status (may show 0 UEs if no subscribers)

## ⚠️ If Still Having Issues

1. **Make sure you're in the project root directory**
   ```powershell
   cd "C:\Users\Appu Raj\Desktop\nms1"
   ```

2. **Run the restart script**
   ```powershell
   .\restart_servers.ps1
   ```

3. **Check the server windows**
   - RESTCONF server window should show: "RESTCONF API: http://localhost:8080/restconf/data"
   - Web UI server window should show: "Running on http://127.0.0.1:5000"

4. **Hard refresh browser**
   - Press `Ctrl+F5` to clear cache

---

**Run the script and everything will work!** 🎉




