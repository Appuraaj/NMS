# ⚡ Quick Guide: Real-Time Monitoring with Open5GS

## ✅ What's Been Done

1. **Created `realtime_metrics.py`** - Real-time metrics collector
2. **Updated `webui_server.py`** - Uses real-time metrics
3. **Updated `restconf_server.py`** - Real-time component status
4. **Added `psutil`** - Process monitoring library

## 🚀 How to Use

### Step 1: Install Dependencies (if needed)
```bash
pip install psutil
```

### Step 2: Restart Servers
```bash
# Restart RESTCONF server
python restconf_server.py

# Restart Web UI server  
cd webui
python webui_server.py
```

### Step 3: Check Real-Time Status

#### If Open5GS is Running:
- ✅ **Component Status**: Shows "active" for running components
- ✅ **CPU/Memory**: Real values from Open5GS processes
- ✅ **Active UEs**: Real count from MongoDB/subscriber storage
- ✅ **Active Sessions**: Real count from MongoDB/subscriber storage

#### If Open5GS is NOT Running:
- ⚠️ **Component Status**: Shows "inactive" or "unknown"
- ⚠️ **CPU/Memory**: Simulated values (fallback)
- ✅ **Active UEs**: Still real from subscriber storage
- ✅ **Active Sessions**: Still real from subscriber storage

## 📊 What's Real-Time Now

| Metric | Real-Time? | Source |
|--------|-----------|--------|
| Active UEs | ✅ Always | Subscriber database |
| Active Sessions | ✅ Always | Subscriber database |
| Component Status | ✅ Yes | Process check (psutil) |
| CPU Usage | ✅ If Open5GS running | Process monitoring |
| Memory Usage | ✅ If Open5GS running | Process monitoring |
| Throughput | ⚠️ Simulated | Can add SNMP later |

## 🔍 How to Verify

### Check Component Status:
1. Go to Dashboard
2. Look at Component Status section
3. If Open5GS is running: Shows "active"
4. If not running: Shows "inactive"

### Check Metrics:
1. Go to Monitoring page
2. Check CPU/Memory values
3. If Open5GS is running: Real values
4. If not: Simulated values

### Check Subscriber Count:
1. Add/delete subscribers
2. Check Dashboard → Active UEs
3. Should update in real-time

## 🎯 Next Steps

### For Full Real-Time (with Open5GS):
1. Install Open5GS on Ubuntu
2. Run Open5GS components
3. Connect MongoDB
4. Metrics will be fully real-time

### For Current Setup (Windows):
- Subscriber counts are real-time
- Component status checks if processes exist
- CPU/Memory will be real if Open5GS is running
- Falls back to simulated if not available

---

**The system now automatically uses real-time data when available!** 🎉




