# 🐧 Step-by-Step Ubuntu Setup for Real-Time Data

## Complete Guide to Get Real-Time Data from Open5GS

### Prerequisites
- Ubuntu 20.04 LTS or later
- Root/sudo access
- At least 4GB RAM
- 20GB free disk space
- Internet connection

---

## Step 1: Install Open5GS and Dependencies

### Run Installation Script:

```bash
# Make script executable
chmod +x install_5g_env.sh

# Run installation (requires sudo, takes 10-15 minutes)
sudo bash install_5g_env.sh
```

**What this does:**
- Updates system packages
- Installs MongoDB
- Installs Open5GS
- Installs UERANSIM
- Installs SNMP
- Configures all services
- Sets up systemd services

**Expected output:**
- ✅ MongoDB installed and running
- ✅ Open5GS installed
- ✅ UERANSIM installed
- ✅ SNMP configured
- ✅ Services configured

---

## Step 2: Start Open5GS Core Network

### Start All Open5GS Components:

```bash
# Start 5G Core services
sudo bash start_5g_core.sh

# Or start individually:
sudo systemctl start open5gs-nrfd
sudo systemctl start open5gs-amfd
sudo systemctl start open5gs-smfd
sudo systemctl start open5gs-upfd
sudo systemctl start open5gs-ausfd
sudo systemctl start open5gs-udmd
sudo systemctl start open5gs-pcfd
```

### Verify Services are Running:

```bash
# Check status of all services
sudo systemctl status open5gs-nrfd
sudo systemctl status open5gs-amfd
sudo systemctl status open5gs-smfd
sudo systemctl status open5gs-upfd

# Or check all at once
sudo systemctl status open5gs-*
```

**Expected output:**
- ✅ All services show "active (running)"
- ✅ No errors in status

---

## Step 3: Add Subscribers

### Add Subscriber to Open5GS Database:

```bash
# Add subscriber with IMSI, KEY, and OPC
open5gs-dbctl add 001010000000001 465B5CE8B199B49FAA5F0A2EE238A6BC E8ED289DEBA952E4283B54E88E6183CA

# Add another subscriber
open5gs-dbctl add 001111111011111 465B5CE8B199B49FAA5F0A2EE238A6BC E8ED289DEBA952E4283B54E88E6183CA

# Verify subscribers
mongo open5gs --eval "db.subscribers.find().pretty()"
```

**Expected output:**
- ✅ Subscribers added successfully
- ✅ Subscribers visible in MongoDB

---

## Step 4: Start UERANSIM (UE and gNodeB)

### Start gNodeB (Base Station):

```bash
# Terminal 1: Start gNodeB
cd /opt/UERANSIM/build
./nr-gnb -c ../config/open5gs-gnb.yaml
```

**Expected output:**
- ✅ gNodeB starts
- ✅ Connects to AMF
- ✅ Shows connection messages

### Start UE (User Equipment):

```bash
# Terminal 2: Start UE
cd /opt/UERANSIM/build
./nr-ue -c ../config/open5gs-ue.yaml
```

**Expected output:**
- ✅ UE starts
- ✅ Connects to gNodeB
- ✅ Registers with AMF
- ✅ Shows registration success

### Verify UE Registration:

```bash
# Check AMF logs
sudo tail -f /var/log/open5gs/amf.log

# Check UE registration in MongoDB
mongo open5gs --eval "db.ue_contexts.find().pretty()"
```

**Expected output:**
- ✅ UE context in MongoDB
- ✅ Registration status: REGISTERED
- ✅ Location data (TAI, Cell ID) stored

---

## Step 5: Start RESTCONF Server

### Install Python Dependencies:

```bash
# Install Python dependencies
pip3 install fastapi uvicorn pymongo flask flask-cors psutil requests pyyaml

# Or install from requirements.txt
pip3 install -r requirements.txt
```

### Start RESTCONF Server:

```bash
# Terminal 3: Start RESTCONF server
cd ~/nms1
python3 restconf_server.py
```

**Expected output:**
- ✅ RESTCONF server starts on port 8080
- ✅ No "demo location data" messages
- ✅ Real location data from MongoDB

---

## Step 6: Start Web UI Server

### Start Web UI Server:

```bash
# Terminal 4: Start Web UI server
cd ~/nms1/webui
python3 webui_server.py
```

**Expected output:**
- ✅ Web UI server starts on port 5000
- ✅ Server ready message

---

## Step 7: Access Web UI

### Open Browser:

```bash
# Open browser to Web UI
xdg-open http://localhost:5000

# Or access from another machine
# Replace localhost with Ubuntu server IP
http://YOUR_UBUNTU_IP:5000
```

---

## Step 8: Verify Real-Time Data

### Check Location Data:

1. **Go to Subscribers page**
2. **Click "Location" button** on a subscriber
3. **You should see REAL location data:**
   - ✅ TAI: Real tracking area from AMF (not always "001-01-1")
   - ✅ Cell ID: Real cell identifier from gNB (not "CELL-xxxxxx")
   - ✅ gNB ID: Real base station ID (not "GNB-001")
   - ✅ Registration Status: Real status (changes when UE connects/disconnects)

### Check Network Status:

1. **Go to Dashboard page**
2. **Check component status:**
   - ✅ AMF: Active (green)
   - ✅ SMF: Active (green)
   - ✅ UPF: Active (green)
   - ✅ NRF: Active (green)

### Check Metrics:

1. **Go to Monitoring page**
2. **Check real-time metrics:**
   - ✅ Active UEs: Real count from AMF
   - ✅ Active Sessions: Real count from SMF
   - ✅ CPU/Memory: Real process metrics
   - ✅ Throughput: Real data from UPF

### Check Server Logs:

**RESTCONF Server logs should show:**
```
[INFO] Getting location from ue_contexts
[INFO] Location retrieved from MongoDB
```

**NOT:**
```
[INFO] Open5GS not running - providing demo location data
```

---

## Quick Setup (All Steps at Once)

### Option 1: Complete Setup Script

```bash
# Run complete setup script
sudo bash COMPLETE_UBUNTU_SETUP.sh
```

This script:
- ✅ Installs Open5GS
- ✅ Starts Open5GS
- ✅ Adds subscribers
- ✅ Starts UERANSIM
- ✅ Starts RESTCONF and Web UI
- ✅ Verifies everything is running

### Option 2: Quick Start Script

```bash
# Run quick start script (if already installed)
bash START_REALTIME.sh
```

This script:
- ✅ Starts Open5GS
- ✅ Starts UERANSIM
- ✅ Starts RESTCONF and Web UI
- ✅ Verifies real-time data

---

## Real-Time Data Indicators

### ✅ Real-Time Data (With Open5GS):

**Server Logs:**
- ✅ No "demo location data" messages
- ✅ Shows real MongoDB queries
- ✅ Shows real UE context retrieval

**Location Data:**
- ✅ TAI: Varies based on actual UE location
- ✅ Cell ID: Real cell identifier (not predictable)
- ✅ gNB ID: Real base station ID (not "GNB-001")
- ✅ Registration Status: Changes (registered/deregistered/idle)

**Metrics:**
- ✅ CPU/Memory: Real process metrics
- ✅ Throughput: Real data from UPF
- ✅ Active UEs: Real count from AMF
- ✅ Active Sessions: Real count from SMF

---

## Troubleshooting

### Open5GS Not Starting:

```bash
# Check Open5GS logs
sudo journalctl -u open5gs-amfd -f
sudo journalctl -u open5gs-smfd -f

# Check MongoDB is running
sudo systemctl status mongod

# Restart Open5GS services
sudo systemctl restart open5gs-*
```

### UE Not Registering:

```bash
# Check AMF logs
sudo tail -f /var/log/open5gs/amf.log

# Check UE logs
tail -f /tmp/ue.log

# Verify subscriber exists
mongo open5gs --eval "db.subscribers.find().pretty()"

# Check gNB is running
ps aux | grep nr-gnb
```

### Location Still Showing Demo Data:

```bash
# Check if Open5GS is running
ps aux | grep open5gs-amfd

# Check if UE is registered
mongo open5gs --eval "db.ue_contexts.find().pretty()"

# Check AMF logs for registration
sudo tail -f /var/log/open5gs/amf.log

# Restart UERANSIM
pkill -f nr-gnb
pkill -f nr-ue
# Then start again
```

### RESTCONF Server Not Connecting:

```bash
# Check MongoDB connection
mongo open5gs --eval "db.subscribers.count()"

# Check RESTCONF server logs
tail -f /tmp/restconf_server.log

# Verify ports
netstat -tulpn | grep 8080
netstat -tulpn | grep 5000
```

---

## Expected Results

### With Open5GS Running:

✅ **Real-Time Location:**
- TAI: Real tracking area (varies)
- Cell ID: Real cell identifier (varies)
- gNB ID: Real base station (varies)
- Status: Real registration status (changes)

✅ **Real-Time Metrics:**
- CPU/Memory: Real process metrics
- Throughput: Real data from UPF
- Active UEs: Real count
- Active Sessions: Real count

✅ **Real-Time Status:**
- Components: Real process status
- Network: Real network state
- Updates: Real-time updates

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

### Verification:

1. ✅ Open5GS services running
2. ✅ UE registered in MongoDB
3. ✅ Location shows real values (not demo)
4. ✅ No "demo location data" messages in logs
5. ✅ Metrics show real-time data

---

**Follow these steps on Ubuntu to get real-time data from Open5GS!** 🚀




