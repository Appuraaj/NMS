# 🔍 Why Location Shows "Unknown" - Explained

## Current Situation

You're seeing "Unknown" for location fields because:

### 1. **Open5GS Not Running**
- Open5GS is a Linux application and doesn't run on Windows
- Location data comes from Open5GS AMF (Access and Mobility Management Function)
- Without Open5GS running, there's no real location data to fetch

### 2. **No UE Registered**
- Even if Open5GS were running, location data comes from registered UEs
- A UE (User Equipment/simulated phone) needs to be connected via UERANSIM
- Without a registered UE, there's no location to track

### 3. **MongoDB Not Connected**
- Location data is stored in MongoDB's `ue_contexts` collection
- On Windows, MongoDB might not be running or accessible
- Without MongoDB connection, location can't be retrieved

## What's Working

✅ **MSISDN is shown correctly** (9591110115)
- This is stored in the subscriber database
- It's static data, not dependent on Open5GS running

✅ **Location feature is working**
- The UI is correctly fetching and displaying location
- The system is working as designed

## Solution: Demo Location Data

I've updated the code to provide **demo/simulated location data** when Open5GS is not running. This allows you to:

1. **See how location tracking works** in the UI
2. **Test the location feature** without needing Open5GS
3. **Demonstrate the system** to others

### Demo Location Data Includes:
- **TAI**: 001-01-1 (demo tracking area)
- **PLMN**: 001-01 (demo network)
- **TAC**: 1 (demo tracking area code)
- **Cell ID**: CELL-{last 6 digits of IMSI} (demo cell)
- **gNB ID**: GNB-001 (demo base station)
- **Status**: Registered (demo status)
- **Last Update**: Current timestamp

## To Get Real Location Data

To see **real location data** (not "Unknown"), you need:

### On Ubuntu/Linux:

1. **Start Open5GS:**
   ```bash
   sudo systemctl start open5gs-amfd open5gs-smfd open5gs-upfd
   # Or use: sudo bash start_5g_core.sh
   ```

2. **Start UERANSIM:**
   ```bash
   bash start_ueransim.sh
   ```

3. **Register a UE:**
   - UE connects to gNB
   - gNB forwards registration to AMF
   - AMF stores location in MongoDB
   - Location data becomes available

4. **Check Location:**
   - Refresh subscriber list
   - Click "Location" button
   - See real TAI, Cell ID, etc.

## Current Behavior (After Fix)

Now when you click "Location":
- ✅ Shows demo location data (not "Unknown")
- ✅ Demonstrates how location tracking works
- ✅ Allows testing without Open5GS running
- ✅ Shows real data when Open5GS is available

## Summary

**Why "Unknown"?**
- Open5GS not running (Linux-only)
- No UE registered
- No real location data available

**Solution:**
- Added demo location data for testing
- Shows realistic location information
- Works on Windows without Open5GS

**To get real data:**
- Run Open5GS on Ubuntu
- Register a UE
- Location will show real values

---

**The location feature now shows demo data instead of "Unknown"!** 🎉




