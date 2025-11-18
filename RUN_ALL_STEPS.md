# 🚀 Run All Steps - Complete Setup Guide

## Quick Start: One Command Does Everything

```bash
# Make script executable
chmod +x DO_ALL_STEPS.sh

# Run complete setup (does ALL steps automatically)
sudo bash DO_ALL_STEPS.sh
```

**This single command will:**
1. ✅ Install Open5GS and all dependencies
2. ✅ Start Open5GS Core Network (AMF, SMF, UPF, etc.)
3. ✅ Add subscribers to database
4. ✅ Install Python dependencies
5. ✅ Start UERANSIM (gNodeB + UE)
6. ✅ Verify MongoDB connection
7. ✅ Start RESTCONF server
8. ✅ Start Web UI server
9. ✅ Verify real-time data is available

**Total time:** 10-15 minutes (mostly installation)

---

## What Happens in Each Step

### Step 1: Install Open5GS
- Updates system packages
- Installs MongoDB
- Installs Open5GS
- Installs UERANSIM
- Installs SNMP tools
- Configures all services

### Step 2: Start Open5GS
- Starts NRF (Network Repository Function)
- Starts AUSF (Authentication Server Function)
- Starts UDM (Unified Data Management)
- Starts PCF (Policy Control Function)
- Starts AMF (Access and Mobility Management)
- Starts SMF (Session Management Function)
- Starts UPF (User Plane Function)
- Verifies all services are running

### Step 3: Add Subscribers
- Adds subscriber 001010000000001
- Adds subscriber 001111111011111
- Adds admin user for Open5GS Web UI
- Verifies subscribers in database

### Step 4: Install Python Dependencies
- Installs FastAPI, Uvicorn
- Installs Flask, Flask-CORS
- Installs Pymongo
- Installs psutil, requests, pyyaml
- Installs all other required packages

### Step 5: Start UERANSIM
- Creates gNB configuration
- Creates UE configuration
- Starts gNodeB (base station)
- Starts UE (user equipment)
- Waits for UE to register

### Step 6: Verify MongoDB
- Checks MongoDB is running
- Verifies subscribers in database
- Checks for UE contexts (real-time data)

### Step 7: Start RESTCONF Server
- Starts RESTCONF server on port 8080
- Verifies server is listening
- Checks for real-time data connections

### Step 8: Start Web UI Server
- Starts Web UI server on port 5000
- Verifies server is listening
- Ready to serve web interface

### Step 9: Final Verification
- Checks UE registration status
- Verifies real-time location data
- Confirms no demo data messages
- Shows summary and next steps

---

## Expected Output

### During Installation:
```
========================================
5G Core Management - Complete Setup
Doing ALL Steps Automatically
========================================

[PREP] Making all scripts executable...

========================================
STEP 1: Installing Open5GS and Dependencies
========================================
Running install_5g_env.sh...
✓ Step 1 Complete: Open5GS Installed

========================================
STEP 2: Starting Open5GS Core Network
========================================
Starting Open5GS services...
✓ open5gs-nrfd is running
✓ open5gs-amfd is running
✓ open5gs-smfd is running
✓ open5gs-upfd is running
✓ Step 2 Complete: Open5GS Started

... (continues for all steps)
```

### Final Summary:
```
========================================
ALL STEPS COMPLETE!
========================================

Server URLs:
  Web UI:   http://localhost:5000
  RESTCONF: http://localhost:8080
  Open5GS:  http://localhost:3000 (admin/admin)

Process IDs:
  RESTCONF Server: 12345
  Web UI Server:   12346
  gNodeB:          12347
  UE:              12348

Real-time data should now be available!
```

---

## Verification

### Check Real-Time Data:

1. **Open Web UI:** http://localhost:5000
2. **Go to Subscribers page**
3. **Click "Location" button** on a subscriber
4. **Verify location shows REAL values:**
   - ✅ TAI: Real tracking area (not always "001-01-1")
   - ✅ Cell ID: Real cell identifier (not "CELL-xxxxxx")
   - ✅ gNB ID: Real base station (not "GNB-001")
   - ✅ Status: Real registration status (changes)

### Check Server Logs:

```bash
# RESTCONF server logs (should NOT show demo messages)
tail -f /tmp/restconf_server.log

# Should see:
# [INFO] Getting location from ue_contexts
# NOT: [INFO] Open5GS not running - providing demo location data
```

### Check UE Registration:

```bash
# Check UE is registered
mongo open5gs --eval "db.ue_contexts.find().pretty()"

# Should show:
# {
#   "imsi": "001010000000001",
#   "tai": "001-01-1",
#   "plmn_id": "001-01",
#   "gnb_id": "...",
#   "state": "REGISTERED"
# }
```

---

## Troubleshooting

### If Open5GS Installation Fails:

```bash
# Check installation logs
sudo journalctl -u open5gs-amfd -f

# Re-run installation
sudo bash install_5g_env.sh
```

### If UE Not Registering:

```bash
# Check AMF logs
sudo tail -f /var/log/open5gs/amf.log

# Check UE logs
tail -f /tmp/ue.log

# Check gNB logs
tail -f /tmp/gnb.log

# Restart UERANSIM
pkill -f nr-gnb
pkill -f nr-ue
cd /opt/UERANSIM/build
./nr-gnb -c ../config/open5gs-gnb.yaml &
./nr-ue -c ../config/open5gs-ue.yaml &
```

### If Servers Not Starting:

```bash
# Check RESTCONF server logs
tail -f /tmp/restconf_server.log

# Check Web UI server logs
tail -f /tmp/webui_server.log

# Check if ports are in use
netstat -tulpn | grep 8080
netstat -tulpn | grep 5000

# Kill existing processes
pkill -f "python.*restconf_server.py"
pkill -f "python.*webui_server.py"
```

### If Location Still Shows Demo Data:

```bash
# Check if Open5GS is running
systemctl status open5gs-amfd

# Check if UE is registered
mongo open5gs --eval "db.ue_contexts.count()"

# Check MongoDB connection
mongo open5gs --eval "db.subscribers.count()"

# Restart everything
sudo bash DO_ALL_STEPS.sh
```

---

## Stop All Services

```bash
# Stop all services
bash stop_all_services.sh

# Or manually:
pkill -f "python.*restconf_server.py"
pkill -f "python.*webui_server.py"
pkill -f nr-gnb
pkill -f nr-ue
sudo systemctl stop open5gs-*
```

---

## Restart Everything

```bash
# Stop all services
bash stop_all_services.sh

# Run all steps again
sudo bash DO_ALL_STEPS.sh
```

---

## Summary

### One Command Setup:
```bash
sudo bash DO_ALL_STEPS.sh
```

### What You Get:
- ✅ Complete Open5GS installation
- ✅ All services running
- ✅ UE registered and connected
- ✅ Real-time location data
- ✅ Web UI accessible
- ✅ RESTCONF API ready

### Access Points:
- **Web UI:** http://localhost:5000
- **RESTCONF:** http://localhost:8080
- **Open5GS Web UI:** http://localhost:3000 (admin/admin)

---

**Run `sudo bash DO_ALL_STEPS.sh` to do everything automatically!** 🚀



