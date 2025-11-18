# 🔄 Restart Instructions - Fix 404 Errors

## Quick Fix Steps

### 1. Stop Current Servers
- Press `Ctrl+C` in both server windows to stop them

### 2. Restart RESTCONF Server
```bash
cd "C:\Users\Appu Raj\Desktop\nms1"
python restconf_server.py
```
**Keep this window open!**

### 3. Restart Web UI Server  
```bash
cd "C:\Users\Appu Raj\Desktop\nms1\webui"
python webui_server.py
```
**Keep this window open!**

### 4. Hard Refresh Browser
- Press `Ctrl+F5` to clear cache
- Or close and reopen browser

### 5. Test
- Open: http://localhost:5000
- Check browser console (F12) for errors
- Check Web UI server console for `[DEBUG]` messages

## What Was Fixed

✅ Fixed API proxy URL construction
✅ Fixed subscriber loading endpoint
✅ Fixed configuration saving
✅ Implemented add/edit/delete slices
✅ Implemented edit subscriber
✅ Added better error handling

## Expected Console Output

### Web UI Server should show:
```
[DEBUG] GET /api/open5gs-config:subscribers -> http://localhost:8080/restconf/data/open5gs-config:subscribers
[DEBUG] GET /api/network-status -> http://localhost:8080/restconf/data/open5gs-config:network-status
```

### If you see connection errors:
- Make sure RESTCONF server is running on port 8080
- Check if port 8080 is accessible: `curl http://localhost:8080/`

## Troubleshooting

### Still getting 404?
1. Check Web UI server console for `[DEBUG]` messages
2. Verify the URL being constructed is correct
3. Test RESTCONF server directly: `curl http://localhost:8080/restconf/data/open5gs-config:network-status`

### Still getting 500?
1. Check RESTCONF server console for error messages
2. Make sure MongoDB is not required (Windows uses in-memory storage)
3. Check RESTCONF server is handling errors gracefully

### Browser cache issues?
1. Hard refresh: `Ctrl+F5`
2. Clear browser cache
3. Try incognito/private mode

---

**After restarting, everything should work!** 🎉




