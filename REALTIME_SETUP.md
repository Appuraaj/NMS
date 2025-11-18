# 🚀 Real-Time Monitoring Setup with Open5GS

## What's Been Updated

### ✅ Real-Time Metrics Collection
- **New file**: `realtime_metrics.py` - Collects real metrics from Open5GS
- **Updated**: `webui_server.py` - Uses real-time metrics instead of random
- **Updated**: `restconf_server.py` - Checks if Open5GS components are running
- **Updated**: `requirements.txt` - Added `psutil` for process monitoring

## How It Works

### Real-Time Data Sources

1. **Subscriber Count (Active UEs)**
   - ✅ Real-time from MongoDB (Open5GS database)
   - ✅ Falls back to in-memory storage if MongoDB unavailable

2. **Active Sessions**
   - ✅ Real-time from MongoDB
   - ✅ Matches subscriber count

3. **CPU Usage**
   - ✅ Real-time from Open5GS process monitoring (psutil)
   - ✅ Falls back to simulated if processes not found

4. **Memory Usage**
   - ✅ Real-time from Open5GS process monitoring (psutil)
   - ✅ Falls back to simulated if processes not found

5. **Component Status**
   - ✅ Real-time check if Open5GS processes are running
   - ✅ Shows "active" if running, "inactive" if not

6. **Throughput**
   - ⚠️ Simulated (requires network monitoring tools)
   - Can be enhanced with SNMP or network interface monitoring

## Installation

### Step 1: Install Dependencies
```bash
pip install -r requirements.txt
```

This installs:
- `psutil` - For process monitoring
- `pymongo` - For MongoDB connection
- Other existing dependencies

### Step 2: Ensure Open5GS is Running (Optional)

#### On Ubuntu/Linux:
```bash
# Check if Open5GS is running
systemctl status open5gs-amfd
systemctl status open5gs-smfd
systemctl status open5gs-upfd

# Or check processes
ps aux | grep open5gs
```

#### On Windows:
- Open5GS typically runs on Linux/Ubuntu
- If using WSL, ensure Open5GS is running in WSL
- The system will fall back to simulated data if not available

### Step 3: Restart Servers
```bash
# Restart RESTCONF server
python restconf_server.py

# Restart Web UI server
cd webui
python webui_server.py
```

## How Real-Time Detection Works

### Automatic Detection:
1. **Checks MongoDB** for subscriber count
2. **Checks processes** for Open5GS components (amfd, smfd, upfd, etc.)
3. **Uses real data** if found
4. **Falls back to simulated** if not found

### Real-Time Indicators:
- **Dashboard**: Shows actual subscriber count
- **Monitoring**: Shows real CPU/memory if Open5GS is running
- **Component Status**: Shows "active" or "inactive" based on process check

## Testing Real-Time Features

### Test 1: Check Subscriber Count
1. Add a subscriber via Web UI
2. Check Dashboard - Active UEs should update
3. Delete a subscriber
4. Check Dashboard - Active UEs should decrease

### Test 2: Check Component Status
1. If Open5GS is running: Status shows "active"
2. If Open5GS is not running: Status shows "inactive" or "unknown"

### Test 3: Check Process Metrics
1. If Open5GS processes are running: Real CPU/memory shown
2. If not running: Simulated values shown

## Current Status

| Feature | Real-Time? | Source |
|---------|-----------|--------|
| Active UEs | ✅ Yes | MongoDB/Storage |
| Active Sessions | ✅ Yes | MongoDB/Storage |
| Component Status | ✅ Yes | Process check (psutil) |
| CPU Usage | ✅ Yes* | Process monitoring (psutil) |
| Memory Usage | ✅ Yes* | Process monitoring (psutil) |
| Throughput | ⚠️ Simulated | Can add SNMP/network monitoring |

*Real-time if Open5GS is running, simulated if not

## Next Steps for Full Real-Time

### Option 1: Add SNMP Monitoring
1. Configure SNMP agents on Open5GS components
2. Update `realtime_metrics.py` to query SNMP
3. Get real throughput and detailed metrics

### Option 2: Add Network Interface Monitoring
1. Use `psutil.net_io_counters()` for network stats
2. Calculate throughput from interface statistics
3. Display real network throughput

### Option 3: Connect to Prometheus
1. Run Prometheus with Open5GS exporters
2. Query Prometheus API for metrics
3. Display real-time metrics from Prometheus

## Troubleshooting

### Metrics Still Showing Random Values?
1. **Check if Open5GS is running**: `ps aux | grep open5gs`
2. **Check MongoDB connection**: Ensure MongoDB is accessible
3. **Check psutil installation**: `pip install psutil`
4. **Restart servers**: Restart both RESTCONF and Web UI servers

### Component Status Shows "unknown"?
- Open5GS processes not found
- psutil not installed
- Process names don't match

### CPU/Memory Always Zero?
- Open5GS processes not running
- Process names don't match expected names
- Check process names: `ps aux | grep open5gs`

---

**The system now automatically detects and uses real-time data when available!** 🎉




