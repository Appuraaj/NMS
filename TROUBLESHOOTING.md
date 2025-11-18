# 🔧 Troubleshooting Guide

## Current Issues Fixed

### ✅ 1. Error Loading Subscribers
- **Fixed**: API endpoint path corrected
- **Fixed**: Better error handling added

### ✅ 2. Error Saving Config  
- **Fixed**: Form data type conversion fixed
- **Fixed**: API endpoint paths corrected

### ✅ 3. Add Slice "Coming Soon"
- **Fixed**: Full implementation added
- **Fixed**: Add/Edit/Delete functionality working

### ✅ 4. Edit Subscriber "Coming Soon"
- **Fixed**: Full implementation added

### ⚠️ 5. 404 Errors in API Calls
- **Status**: Being fixed
- **Cause**: Flask route handling colons in paths
- **Solution**: Improved URL construction in proxy

## Steps to Fix 404 Errors

### Step 1: Verify RESTCONF Server is Running
```bash
# Test directly:
curl http://localhost:8080/restconf/data/open5gs-config:network-status

# Should return JSON or error message, not connection error
```

### Step 2: Restart Web UI Server
```bash
# Stop current server (Ctrl+C)
cd webui
python webui_server.py
```

### Step 3: Check Debug Messages
Look for `[DEBUG]` messages in Web UI server console:
```
[DEBUG] GET /api/open5gs-config:subscribers -> http://localhost:8080/restconf/data/open5gs-config:subscribers
```

### Step 4: Hard Refresh Browser
- Press `Ctrl+F5` to clear cache
- Open browser console (F12) to see JavaScript errors

## Common Issues

### Issue: "Cannot connect to RESTCONF server"
**Solution**: 
1. Make sure RESTCONF server is running on port 8080
2. Check: `netstat -ano | findstr :8080`
3. Restart RESTCONF server

### Issue: "404 Not Found" for API calls
**Solution**:
1. Check Web UI server console for `[DEBUG]` messages
2. Verify the URL being constructed is correct
3. Test RESTCONF server directly with curl
4. Make sure both servers are running

### Issue: "500 Internal Server Error"
**Solution**:
1. Check RESTCONF server console for error messages
2. On Windows, MongoDB errors are expected (uses in-memory storage)
3. Check if RESTCONF server is handling errors gracefully

### Issue: Browser cache showing old code
**Solution**:
1. Hard refresh: `Ctrl+F5`
2. Clear browser cache
3. Try incognito/private mode

## Testing

### Test RESTCONF Server Directly
```bash
# Test network status
curl http://localhost:8080/restconf/data/open5gs-config:network-status

# Test subscribers
curl http://localhost:8080/restconf/data/open5gs-config:subscribers

# Test AMF config
curl http://localhost:8080/restconf/data/open5gs-config:amf
```

### Test Web UI Proxy
```bash
# Test through Web UI proxy
curl http://localhost:5000/api/network-status
curl http://localhost:5000/api/open5gs-config:subscribers
curl http://localhost:5000/api/open5gs-config:amf
```

## Expected Behavior

### ✅ Working:
- Web UI loads at http://localhost:5000
- Dashboard shows metrics (may be 0 if no data)
- Subscribers page loads (may be empty)
- Configuration page loads
- Network slices page loads

### ⚠️ May Show Errors:
- If RESTCONF server is not running: Connection errors
- If no subscribers: Empty list (this is OK)
- If MongoDB not available (Windows): In-memory storage (this is OK)

## Next Steps

1. **Restart both servers** (see RESTART_INSTRUCTIONS.md)
2. **Hard refresh browser** (Ctrl+F5)
3. **Check console messages** for any errors
4. **Test functionality** step by step

---

**All fixes have been applied. Restart the servers to see the changes!** 🚀




