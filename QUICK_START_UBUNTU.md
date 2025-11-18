# 🚀 Quick Start Guide - Ubuntu Real-Time Setup

## One-Command Setup (Complete Installation)

```bash
# Step 1: Make scripts executable
chmod +x *.sh

# Step 2: Run complete setup (takes 10-15 minutes)
sudo bash COMPLETE_UBUNTU_SETUP.sh
```

**This script will:**
1. ✅ Install Open5GS
2. ✅ Install UERANSIM
3. ✅ Install all dependencies
4. ✅ Start Open5GS services
5. ✅ Add subscribers
6. ✅ Start UERANSIM (gNB + UE)
7. ✅ Start RESTCONF server
8. ✅ Start Web UI server
9. ✅ Verify real-time data

---

## Quick Start (After Installation)

```bash
# Start everything for real-time data
bash START_REALTIME.sh
```

**This script will:**
1. ✅ Start Open5GS
2. ✅ Start UERANSIM (gNB + UE)
3. ✅ Start RESTCONF server
4. ✅ Start Web UI server
5. ✅ Verify real-time data

---

## Manual Steps (Step-by-Step)

### Step 1: Install Open5GS
```bash
sudo bash install_5g_env.sh
```

### Step 2: Start Open5GS
```bash
sudo bash start_5g_core.sh
```

### Step 3: Add Subscribers
```bash
open5gs-dbctl add 001010000000001 465B5CE8B199B49FAA5F0A2EE238A6BC E8ED289DEBA952E4283B54E88E6183CA
```

### Step 4: Start UERANSIM
```bash
# Terminal 1: gNodeB
cd /opt/UERANSIM/build
./nr-gnb -c ../config/open5gs-gnb.yaml

# Terminal 2: UE
cd /opt/UERANSIM/build
./nr-ue -c ../config/open5gs-ue.yaml
```

### Step 5: Start RESTCONF Server
```bash
python3 restconf_server.py
```

### Step 6: Start Web UI
```bash
cd webui
python3 webui_server.py
```

### Step 7: Access Web UI
```bash
# Open browser
xdg-open http://localhost:5000
```

---

## Verify Real-Time Data

### Check Location Data:
1. Open Web UI: http://localhost:5000
2. Go to Subscribers page
3. Click "Location" button
4. **You should see REAL location data:**
   - ✅ TAI: Real tracking area (not "001-01-1")
   - ✅ Cell ID: Real cell identifier (not "CELL-xxxxxx")
   - ✅ gNB ID: Real base station (not "GNB-001")
   - ✅ Status: Real registration status (changes)

### Check Server Logs:
```bash
# RESTCONF server logs should show:
# [INFO] Getting location from ue_contexts
# NOT: [INFO] Open5GS not running - providing demo location data
```

### Check UE Registration:
```bash
# Check UE is registered
mongo open5gs --eval "db.ue_contexts.find().pretty()"
```

---

## Stop All Services

```bash
bash stop_all_services.sh
```

---

## Troubleshooting

### Open5GS Not Starting:
```bash
sudo systemctl status open5gs-amfd
sudo journalctl -u open5gs-amfd -f
```

### UE Not Registering:
```bash
# Check AMF logs
sudo tail -f /var/log/open5gs/amf.log

# Check UE logs
tail -f /tmp/ue.log

# Verify subscriber exists
mongo open5gs --eval "db.subscribers.find().pretty()"
```

### Location Still Showing Demo Data:
```bash
# Check if Open5GS is running
ps aux | grep open5gs-amfd

# Check if UE is registered
mongo open5gs --eval "db.ue_contexts.find().pretty()"

# Restart UERANSIM
pkill -f nr-gnb
pkill -f nr-ue
# Then start again
```

---

## Expected Results

### ✅ Real-Time Data (With Open5GS):
- **Location:** Real TAI, Cell ID, gNB ID (varies)
- **Status:** Real registration status (changes)
- **Metrics:** Real CPU, memory, throughput
- **UE Count:** Real count from AMF
- **Sessions:** Real count from SMF

### ⚠️ Demo Data (Without Open5GS):
- **Location:** Always "001-01-1", "CELL-xxxxxx", "GNB-001"
- **Status:** Always "registered"
- **Metrics:** Simulated values
- **Server Logs:** "Open5GS not running - providing demo location data"

---

## Summary

### Quick Commands:

```bash
# Complete setup (first time)
sudo bash COMPLETE_UBUNTU_SETUP.sh

# Quick start (after setup)
bash START_REALTIME.sh

# Stop all services
bash stop_all_services.sh

# Check status
sudo systemctl status open5gs-amfd
mongo open5gs --eval "db.ue_contexts.find().pretty()"
```

### Access Points:
- **Web UI:** http://localhost:5000
- **RESTCONF:** http://localhost:8080
- **Open5GS Web UI:** http://localhost:3000 (admin/admin)

---

**Follow these steps on Ubuntu to get real-time data from Open5GS!** 🚀




