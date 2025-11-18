# 📊 Real-Time vs Dummy Data - Complete Guide

## Current Status (Windows - Open5GS Not Running)

### ✅ **REAL DATA** (Actual Values):

1. **Subscriber Data** ✅ REAL
   - IMSI, MSISDN, APN, AMBR
   - Stored in MongoDB or in-memory storage
   - **Source**: Your subscriber database
   - **Status**: Real data you added

2. **Subscriber Count** ✅ REAL
   - Number of subscribers in database
   - **Source**: MongoDB/in-memory storage
   - **Status**: Real count

### ⚠️ **DUMMY/DEMO DATA** (Simulated Values):

1. **Location Data** ⚠️ DUMMY (Demo)
   - TAI, PLMN, TAC, Cell ID, gNB ID
   - **Source**: Demo/simulated data
   - **Why**: Open5GS is not running
   - **Status**: Shows demo values for testing
   - **Log Message**: `[INFO] Open5GS not running - providing demo location data`

2. **Registration Status** ⚠️ DUMMY (Demo)
   - Shows "registered" for demo
   - **Source**: Demo data
   - **Why**: No real UE registration

3. **Network Metrics** ⚠️ MIXED
   - **Active UEs**: Real (from subscriber count)
   - **Active Sessions**: Real (from subscriber count)
   - **CPU/Memory**: Simulated (if Open5GS not running)
   - **Throughput**: Simulated

4. **Component Status** ⚠️ MIXED
   - **AMF/SMF/UPF Status**: Real (checks if processes running)
   - **If Open5GS not running**: Shows "inactive" or simulated

## How to Tell the Difference

### Check Server Logs:

**If you see:**
```
[INFO] Open5GS not running - providing demo location data
```
→ **Location is DUMMY/DEMO**

**If you see:**
```
[INFO] Getting location from ue_contexts
```
→ **Location is REAL**

### Check Dashboard:

**Real Data Indicators:**
- ✅ Subscriber count matches your database
- ✅ IMSI/MSISDN are what you entered
- ✅ Component status shows "active" if Open5GS running

**Dummy Data Indicators:**
- ⚠️ Location shows demo values (TAI: 001-01-1, Cell ID: CELL-xxxxxx)
- ⚠️ Registration status always "registered"
- ⚠️ Metrics don't change (if simulated)

## What Would Be Real-Time (With Open5GS Running)

### On Ubuntu with Open5GS:

1. **Location Data** ✅ REAL-TIME
   - TAI: Actual tracking area from AMF
   - Cell ID: Real cell from gNB
   - gNB ID: Actual base station
   - **Updates**: Real-time as UE moves

2. **Registration Status** ✅ REAL-TIME
   - "registered": UE actually registered
   - "deregistered": UE disconnected
   - "idle": UE registered but idle
   - **Updates**: Real-time status changes

3. **Network Metrics** ✅ REAL-TIME
   - **Active UEs**: Real count from AMF
   - **Active Sessions**: Real count from SMF
   - **CPU/Memory**: Real process metrics
   - **Throughput**: Real data from UPF
   - **Updates**: Real-time monitoring

4. **Component Status** ✅ REAL-TIME
   - **AMF/SMF/UPF**: Real process status
   - **Updates**: Real-time process monitoring

## Current Setup (Windows)

### What's Real:
- ✅ Subscriber data (IMSI, MSISDN, etc.)
- ✅ Subscriber count
- ✅ Configuration data

### What's Dummy:
- ⚠️ Location data (demo values)
- ⚠️ Registration status (demo)
- ⚠️ Some metrics (simulated)

### Why Dummy Data?
- Open5GS doesn't run on Windows (Linux-only)
- No real UE registration
- No real location tracking
- Demo data allows testing UI without Open5GS

## Real-Time Data Flow (With Open5GS)

```
UE (Phone) → gNB → AMF → MongoDB
                ↓
          Location stored
                ↓
          RESTCONF reads
                ↓
          Web UI displays
```

## Demo Data Flow (Current - Windows)

```
Subscriber Database → RESTCONF → Demo Location → Web UI
                                         ↓
                              (Simulated values)
```

## How to Get Real-Time Data

### Step 1: Run on Ubuntu
```bash
# Install Open5GS
sudo bash install_5g_env.sh

# Start Open5GS
sudo bash start_5g_core.sh

# Start UERANSIM
bash start_ueransim.sh
```

### Step 2: Register UE
- UE connects to network
- AMF registers UE
- Location stored in MongoDB
- Real-time data available

### Step 3: Check Dashboard
- Location shows real TAI
- Status shows real registration
- Metrics show real values
- Updates in real-time

## Summary Table

| Data Type | Windows (Current) | Ubuntu (With Open5GS) |
|-----------|-------------------|----------------------|
| Subscriber Data | ✅ Real | ✅ Real |
| Location | ⚠️ Demo | ✅ Real-Time |
| Registration Status | ⚠️ Demo | ✅ Real-Time |
| Active UEs | ✅ Real (count) | ✅ Real-Time |
| Active Sessions | ✅ Real (count) | ✅ Real-Time |
| CPU/Memory | ⚠️ Simulated | ✅ Real-Time |
| Throughput | ⚠️ Simulated | ✅ Real-Time |
| Component Status | ✅ Real (process check) | ✅ Real-Time |

## How to Verify

### Check Location:
1. **Look at server logs**: See if "demo location data" message appears
2. **Check location values**: Demo values are predictable (001-01-1, CELL-xxxxxx)
3. **Real values**: Vary based on actual UE location

### Check Metrics:
1. **Real metrics**: Change over time, reflect actual usage
2. **Simulated metrics**: Static or random, don't reflect real usage

### Check Status:
1. **Real status**: Changes when UE connects/disconnects
2. **Demo status**: Always shows same value

---

## Current Status Summary

**You're on Windows:**
- ✅ **Subscriber data**: REAL (from your database)
- ⚠️ **Location data**: DUMMY (demo values for testing)
- ⚠️ **Metrics**: MIXED (some real, some simulated)

**To get real-time data:**
- Run Open5GS on Ubuntu
- Register a UE
- Location and metrics will be real-time

---

**The system is working correctly - it shows demo data when Open5GS is not available, and real data when it is!** 🎯




