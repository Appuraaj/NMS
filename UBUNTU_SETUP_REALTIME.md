# 🐧 Ubuntu Setup for Real-Time Data

## Overview

This guide will help you set up the 5G Core Management System on Ubuntu to get **real-time data** from Open5GS instead of dummy data.

## Prerequisites

- Ubuntu 20.04 LTS or later
- Root/sudo access
- At least 4GB RAM
- 20GB free disk space
- Internet connection

## Step 1: Install Open5GS and Dependencies

### Run the Installation Script:

```bash
# Clone or copy the project to Ubuntu
cd ~/nms1  # or your project directory

# Make installation script executable
chmod +x install_5g_env.sh

# Run installation (takes 10-15 minutes)
sudo bash install_5g_env.sh
```

This script will:
- Install MongoDB
- Install Open5GS
- Install UERANSIM
- Install SNMP
- Configure all services
- Set up systemd services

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

## Step 4: Start UERANSIM (UE and gNodeB)

### Start gNodeB and UE:

```bash
# Start UERANSIM
bash start_ueransim.sh

# Or start manually:
# Terminal 1: Start gNodeB
cd /opt/UERANSIM/build
./nr-gnb -c ../config/open5gs-gnb.yaml

# Terminal 2: Start UE
cd /opt/UERANSIM/build
./nr-ue -c ../config/open5gs-ue.yaml
```

### Verify UE Registration:

```bash
# Check AMF logs
sudo tail -f /var/log/open5gs/amf.log

# Check UE registration status
# You should see registration messages in the logs
```

## Step 5: Start RESTCONF and Web UI Servers

### Install Python Dependencies:

```bash
# Install Python dependencies
pip3 install fastapi uvicorn pymongo flask flask-cors psutil requests pyyaml

# Or install from requirements.txt
pip3 install -r requirements.txt
```

### Start RESTCONF Server:

```bash
# Terminal 1: Start RESTCONF server
cd ~/nms1
python3 restconf_server.py
```

### Start Web UI Server:

```bash
# Terminal 2: Start Web UI server
cd ~/nms1/webui
python3 webui_server.py
```

## Step 6: Access Web UI

### Open Browser:

```bash
# Open browser to Web UI
xdg-open http://localhost:5000

# Or access from another machine
# Replace localhost with Ubuntu server IP
http://YOUR_UBUNTU_IP:5000
```

## Step 7: Verify Real-Time Data

### Check Location Data:

1. **Go to Subscribers page**
2. **Click "Location" button** on a subscriber
3. **You should see REAL location data:**
   - TAI: Real tracking area from AMF
   - Cell ID: Real cell from gNB
   - gNB ID: Real base station ID
   - Registration Status: Real status (registered/deregistered)

### Check Network Status:

1. **Go to Dashboard page**
2. **Check component status:**
   - AMF: Active (green)
   - SMF: Active (green)
   - UPF: Active (green)
   - NRF: Active (green)

### Check Metrics:

1. **Go to Monitoring page**
2. **Check real-time metrics:**
   - Active UEs: Real count from AMF
   - Active Sessions: Real count from SMF
   - CPU/Memory: Real process metrics
   - Throughput: Real data from UPF

## Real-Time Data Indicators

### ✅ Real-Time Data (With Open5GS):

**Server Logs:**
```
[INFO] Getting location from ue_contexts
[INFO] Location retrieved from MongoDB
```

**Location Data:**
- TAI: Varies based on actual UE location
- Cell ID: Real cell identifier from gNB
- gNB ID: Real base station ID
- Registration Status: Changes when UE connects/disconnects

**Metrics:**
- CPU/Memory: Real process metrics
- Throughput: Real data from UPF
- Active UEs: Real count from AMF

### ⚠️ Demo Data (Without Open5GS):

**Server Logs:**
```
[INFO] Open5GS not running - providing demo location data
```

**Location Data:**
- TAI: Always "001-01-1"
- Cell ID: "CELL-{IMSI last 6 digits}"
- gNB ID: "GNB-001"
- Registration Status: Always "registered"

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
tail -f /opt/UERANSIM/build/*.log

# Verify subscriber exists
mongo open5gs --eval "db.subscribers.find().pretty()"

# Check gNB is running
ps aux | grep nr-gnb
```

### RESTCONF Server Not Connecting:

```bash
# Check MongoDB connection
mongo open5gs --eval "db.subscribers.count()"

# Check RESTCONF server logs
# Look for MongoDB connection errors

# Verify ports
netstat -tulpn | grep 8080
netstat -tulpn | grep 5000
```

### Location Still Showing Demo Data:

```bash
# Check if Open5GS is running
ps aux | grep open5gs-amfd

# Check if UE is registered
mongo open5gs --eval "db.ue_contexts.find().pretty()"

# Check AMF logs for registration
sudo tail -f /var/log/open5gs/amf.log
```

## Complete Setup Script

### Quick Setup (All Steps):

```bash
#!/bin/bash
# Complete setup script for Ubuntu

# 1. Install Open5GS
sudo bash install_5g_env.sh

# 2. Start Open5GS
sudo bash start_5g_core.sh

# 3. Add subscribers
open5gs-dbctl add 001010000000001 465B5CE8B199B49FAA5F0A2EE238A6BC E8ED289DEBA952E4283B54E88E6183CA

# 4. Start UERANSIM (in separate terminals)
# Terminal 1: gNB
cd /opt/UERANSIM/build && ./nr-gnb -c ../config/open5gs-gnb.yaml &
# Terminal 2: UE
cd /opt/UERANSIM/build && ./nr-ue -c ../config/open5gs-ue.yaml &

# 5. Start RESTCONF server
cd ~/nms1 && python3 restconf_server.py &

# 6. Start Web UI server
cd ~/nms1/webui && python3 webui_server.py &

# 7. Open browser
xdg-open http://localhost:5000
```

## Expected Results

### With Open5GS Running:

✅ **Real-Time Location:**
- TAI: Real tracking area
- Cell ID: Real cell identifier
- gNB ID: Real base station
- Status: Real registration status

✅ **Real-Time Metrics:**
- CPU/Memory: Real process metrics
- Throughput: Real data from UPF
- Active UEs: Real count
- Active Sessions: Real count

✅ **Real-Time Status:**
- Components: Real process status
- Network: Real network state
- Updates: Real-time updates

## Next Steps

1. **Verify Open5GS is running:**
   ```bash
   sudo systemctl status open5gs-amfd
   ```

2. **Verify UE is registered:**
   - Check AMF logs
   - Check Web UI for registered UEs

3. **Check real-time data:**
   - Location should show real values
   - Metrics should show real-time data
   - Status should update in real-time

## Summary

**On Ubuntu with Open5GS:**
- ✅ All data is REAL-TIME
- ✅ Location from actual UE registration
- ✅ Metrics from real processes
- ✅ Status from real components

**The system will automatically switch from demo data to real-time data when Open5GS is detected!** 🎉

---

**Follow these steps on Ubuntu to get real-time data from Open5GS!** 🚀




