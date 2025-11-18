# ✅ Fixed: 503 Service Unavailable Error

## Problem
**Error loading subscribers: HTTP error! status: 503**

## Root Cause
The RESTCONF server (port 8080) was not running, but the Web UI server (port 5000) was running. When the Web UI tried to fetch subscribers from the RESTCONF server, it got a 503 error because the RESTCONF server wasn't available.

## Solution
Started the RESTCONF server on port 8080.

## How to Check

### Check if servers are running:
```powershell
Get-NetTCPConnection -LocalPort 8080,5000 | Select-Object LocalPort, State
```

### Expected Output:
```
LocalPort State
--------- -----
    8080 Listen  (RESTCONF Server)
    5000 Listen  (Web UI Server)
```

## How to Start Servers

### Option 1: Use PowerShell Script (Recommended)
```powershell
.\run_project.ps1
```

### Option 2: Start Manually
```powershell
# Terminal 1: RESTCONF Server
cd "C:\Users\Appu Raj\Desktop\nms1"
python restconf_server.py

# Terminal 2: Web UI Server
cd "C:\Users\Appu Raj\Desktop\nms1\webui"
python webui_server.py
```

## What the Error Means

### 503 Service Unavailable:
- **Cause**: RESTCONF server (port 8080) is not running
- **Fix**: Start the RESTCONF server
- **Check**: Verify port 8080 is listening

### Other Common Errors:

#### 500 Internal Server Error:
- Server is running but has an error
- Check server logs for details

#### 404 Not Found:
- Endpoint doesn't exist
- Check API path in code

#### Connection Refused:
- Server is not running
- Start the server

## Status Check

After starting servers, verify:
1. ✅ RESTCONF Server: http://localhost:8080 (should return JSON)
2. ✅ Web UI Server: http://localhost:5000 (should show UI)
3. ✅ Both ports listening: Check with `Get-NetTCPConnection`

## Next Steps

1. **Wait 5 seconds** after starting servers
2. **Refresh browser** (Ctrl+F5)
3. **Try loading subscribers** again
4. **Check server windows** for any errors

---

**The RESTCONF server should now be running!** 🎉




