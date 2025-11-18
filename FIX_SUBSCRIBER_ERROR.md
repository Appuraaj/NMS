# 🔧 Fix for "Failed to add subscriber" Error

## Problem
The RESTCONF server is returning 500 errors when trying to add subscribers.

## Root Cause
1. **Data Format Mismatch**: Web UI sends kebab-case (`ambr-uplink`) but Pydantic expects snake_case (`ambr_uplink`)
2. **Validation Errors**: Strict Pydantic validation was rejecting valid data
3. **Error Handling**: Errors weren't being properly caught and reported

## Fixes Applied

### 1. Made Subscriber Creation More Flexible
- Accepts both kebab-case and snake_case field names
- Converts between formats automatically
- Uses lenient validation (sets defaults if validation fails)
- Better error messages

### 2. Improved Error Handling
- Added global exception handler
- Better error logging
- More descriptive error messages
- Proper traceback printing for debugging

### 3. Fixed Data Conversion
- Converts kebab-case to snake_case for Pydantic
- Converts back to kebab-case for storage
- Handles missing optional fields gracefully

## What to Do

### 1. Restart RESTCONF Server
```bash
# Stop current server (Ctrl+C)
# Then restart:
python restconf_server.py
```

### 2. Test Adding Subscriber
1. Open Web UI: http://localhost:5000
2. Go to Subscribers page
3. Click "Add Subscriber"
4. Fill in:
   - IMSI: `001010000000001` (required, 15 digits)
   - MSISDN: `1234567890` (optional)
   - Key: `465B5CE8B199B49FAA5F0A2EE238A6BC` (optional)
   - OPC: `E8ED289DEBA952E4283B54E88E6183CA` (optional)
   - APN: `internet` (optional, defaults to internet)
5. Click "Add Subscriber"

### 3. Check for Errors
- **If successful**: You'll see "Subscriber added successfully" toast
- **If error**: Check RESTCONF server console for detailed error message

## Expected Behavior

### ✅ Success:
- Subscriber appears in the list
- Success toast message
- No errors in console

### ❌ If Still Failing:
1. Check RESTCONF server console for error details
2. Check browser console (F12) for JavaScript errors
3. Verify IMSI is exactly 15 digits
4. Try with minimal data (just IMSI)

## Debugging

### Check RESTCONF Server Logs
Look for:
- `[ERROR]` messages with full traceback
- `[WARNING]` messages about validation
- Any exception details

### Test Directly
```bash
# Test RESTCONF API directly:
curl -X POST http://localhost:8080/restconf/data/open5gs-config:subscribers \
  -H "Content-Type: application/json" \
  -d '{
    "open5gs-config:subscriber": {
      "imsi": "001010000000001",
      "apn": "internet"
    }
  }'
```

## Common Issues

### "IMSI is required"
- Make sure IMSI field is filled
- IMSI must be exactly 15 digits

### "Subscriber already exists"
- That IMSI is already in the database
- Delete it first or use a different IMSI

### Still getting 500 error?
1. Check RESTCONF server console for detailed error
2. Make sure server restarted with new code
3. Try with minimal data (just IMSI and APN)

---

**After restarting RESTCONF server, subscriber creation should work!** 🎉




