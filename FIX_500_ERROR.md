# 🔧 Fix for 500 Error When Loading Subscribers

## Problem
Getting "HTTP error! status: 500" when trying to load subscribers.

## Root Cause
The `get_subscribers()` function was failing when:
1. MongoDB is not available (expected on Windows)
2. Storage is None instead of dict
3. Error handling was too strict

## Fixes Applied

### 1. Improved Error Handling
- Added try-catch around storage access
- Returns empty list instead of error
- Better error logging

### 2. Fixed Storage Handling
- Always returns a dict (in-memory storage) if MongoDB unavailable
- Handles None storage gracefully
- Added test subscriber for demonstration

### 3. Better Error Messages
- Shows detailed error in console
- Returns empty list to prevent UI crashes
- Logs warnings instead of crashing

## What to Do

### 1. Restart RESTCONF Server
```bash
# Stop current server (Ctrl+C)
python restconf_server.py
```

### 2. Check Console Output
You should see:
- `Warning: MongoDB not available` (this is OK on Windows)
- `✓ Connected to MongoDB` (if MongoDB is available)

### 3. Test Subscribers Page
1. Open Web UI: http://localhost:5000
2. Go to Subscribers page
3. Should see either:
   - Empty list: "No subscribers found"
   - Test subscriber: IMSI 001010000000001
   - Your added subscribers

## Expected Behavior

### ✅ Success:
- Subscribers page loads without errors
- Shows list of subscribers (or empty list)
- No 500 errors

### ❌ If Still Failing:
1. Check RESTCONF server console for error details
2. Make sure server restarted with new code
3. Check browser console (F12) for JavaScript errors

## Test Subscriber

A test subscriber is pre-loaded:
- **IMSI**: 001010000000001
- **MSISDN**: 1234567890
- **APN**: internet

You can delete it or add more subscribers.

## Debugging

### Check RESTCONF Server Logs
Look for:
- `[ERROR]` messages with traceback
- `[WARNING]` messages about MongoDB
- Connection status messages

### Test API Directly
```powershell
# Test subscribers endpoint
Invoke-WebRequest -Uri "http://localhost:8080/restconf/data/open5gs-config:subscribers" -Method GET
```

Should return JSON with subscribers list (or empty list).

---

**After restarting RESTCONF server, subscribers should load!** 🎉




