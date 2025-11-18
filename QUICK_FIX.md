# 🔧 Quick Fix for 404 Errors

## Problem
The Web UI is getting 404 errors when trying to access the RESTCONF API through the proxy.

## Root Cause
The Flask route proxy wasn't correctly constructing URLs with colons in the path.

## Solution Applied
1. Fixed the proxy URL construction in `webui_server.py`
2. Fixed the API call in `app.js` that was missing the full path
3. Added better error handling and debugging

## What You Need to Do

### 1. Restart the Web UI Server
```bash
# Stop the current server (Ctrl+C)
# Then restart:
cd webui
python webui_server.py
```

### 2. Hard Refresh Browser
- Press `Ctrl+F5` (Windows) or `Cmd+Shift+R` (Mac)
- This clears cached JavaScript files

### 3. Check RESTCONF Server
Make sure RESTCONF server is running on port 8080:
```bash
# Test it directly:
curl http://localhost:8080/restconf/data/open5gs-config:network-status
```

If you get an error, restart the RESTCONF server:
```bash
python restconf_server.py
```

## Expected Behavior After Fix

✅ `/api/open5gs-config:subscribers` → Should work
✅ `/api/open5gs-config:amf` → Should work  
✅ `/api/open5gs-config:network-slices` → Should work
✅ `/api/network-status` → Should work

## Debugging

If you still see errors, check:

1. **Web UI Server Console**: Look for `[DEBUG]` messages showing the URL being called
2. **Browser Console (F12)**: Check for JavaScript errors
3. **RESTCONF Server**: Make sure it's running and accessible

## Test URLs

After restarting, test these URLs directly in your browser:

- http://localhost:5000/api/network-status
- http://localhost:5000/api/open5gs-config:subscribers
- http://localhost:5000/api/open5gs-config:amf

These should return JSON data (or error messages if RESTCONF server is down).

---

**After applying these fixes, everything should work!** 🎉




