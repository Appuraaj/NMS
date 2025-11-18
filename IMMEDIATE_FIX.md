# 🚨 IMMEDIATE FIX - Subscriber Creation Error

## The Problem
RESTCONF server is returning 500 errors when adding subscribers.

## Root Cause
- Data format mismatch (kebab-case vs snake_case)
- Strict Pydantic validation
- Port 8080 might be in use

## ✅ Fixes Applied

1. **Made subscriber creation flexible** - Accepts both data formats
2. **Added lenient validation** - Sets defaults if validation fails
3. **Better error handling** - Shows detailed error messages
4. **Fixed data conversion** - Handles kebab-case ↔ snake_case conversion

## 🔧 What You Need to Do RIGHT NOW

### Step 1: Check if Port 8080 is in Use
```powershell
# Find what's using port 8080
Get-NetTCPConnection -LocalPort 8080 | Select-Object OwningProcess

# Kill the process if needed
Stop-Process -Id <PID> -Force
```

### Step 2: Restart RESTCONF Server
```bash
# Stop current server (Ctrl+C)
# Then restart:
python restconf_server.py
```

**Look for**: The server should start without "address already in use" error

### Step 3: Test Adding Subscriber
1. Open Web UI: http://localhost:5000
2. Go to Subscribers
3. Click "Add Subscriber"
4. Fill in:
   - **IMSI**: `001010000000001` (required, exactly 15 digits)
   - **APN**: `internet` (optional)
   - Other fields are optional
5. Click "Add Subscriber"

### Step 4: Check RESTCONF Server Console
You should see:
- `[WARNING]` messages if validation is lenient (this is OK)
- `[ERROR]` messages with full traceback if something fails
- Success message if it works

## Expected Results

### ✅ Success:
- Toast: "Subscriber added successfully"
- Subscriber appears in the list
- RESTCONF console shows no errors

### ❌ If Still Failing:
Check RESTCONF server console for the **exact error message**. It will show:
- What field is causing the problem
- What validation failed
- Full traceback

## Quick Test

Test the API directly:
```powershell
# Test RESTCONF server
Invoke-WebRequest -Uri "http://localhost:8080/restconf/data/open5gs-config:network-status" -Method GET
```

If this fails, the RESTCONF server isn't running properly.

## Common Issues

### "Address already in use"
- Another process is using port 8080
- Kill it or use a different port

### "IMSI is required"
- Make sure IMSI field is filled
- IMSI must be exactly 15 digits

### "Subscriber already exists"
- That IMSI is already added
- Delete it first or use different IMSI

### Still 500 error?
1. **Check RESTCONF console** - It will show the exact error
2. **Try minimal data** - Just IMSI and APN
3. **Check IMSI format** - Must be exactly 15 digits

---

**Restart RESTCONF server and try again!** The fixes are in place. 🚀




