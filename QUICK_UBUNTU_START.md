# ⚡ Quick Start on Ubuntu - Real-Time Data

## Fast Setup (5 Minutes)

### 1. Install and Start Open5GS:

```bash
# Install Open5GS (takes 10-15 minutes)
sudo bash install_5g_env.sh

# Start Open5GS
sudo bash start_5g_core.sh

# Add subscriber
open5gs-dbctl add 001010000000001 465B5CE8B199B49FAA5F0A2EE238A6BC E8ED289DEBA952E4283B54E88E6183CA
```

### 2. Start UERANSIM (UE and gNodeB):

```bash
# Terminal 1: Start gNodeB
cd /opt/UERANSIM/build
./nr-gnb -c ../config/open5gs-gnb.yaml

# Terminal 2: Start UE
cd /opt/UERANSIM/build
./nr-ue -c ../config/open5gs-ue.yaml
```

### 3. Start RESTCONF and Web UI:

```bash
# Terminal 3: Start RESTCONF server
cd ~/nms1
python3 restconf_server.py

# Terminal 4: Start Web UI server
cd ~/nms1/webui
python3 webui_server.py
```

### 4. Open Web UI:

```bash
# Open browser
xdg-open http://localhost:5000
```

## Verify Real-Time Data

### ✅ Real-Time Indicators:

1. **Server Logs:**
   - Should NOT show "demo location data"
   - Should show real MongoDB queries

2. **Location Data:**
   - TAI: Real tracking area (not always "001-01-1")
   - Cell ID: Real cell identifier
   - Registration Status: Changes when UE connects/disconnects

3. **Metrics:**
   - CPU/Memory: Real process metrics
   - Throughput: Real data from UPF
   - Active UEs: Real count from AMF

## Troubleshooting

### Open5GS Not Running:

```bash
# Check status
sudo systemctl status open5gs-amfd

# Check logs
sudo journalctl -u open5gs-amfd -f
```

### UE Not Registering:

```bash
# Check AMF logs
sudo tail -f /var/log/open5gs/amf.log

# Verify subscriber exists
mongo open5gs --eval "db.subscribers.find().pretty()"
```

### Location Still Demo:

```bash
# Check if UE is registered
mongo open5gs --eval "db.ue_contexts.find().pretty()"

# Restart UERANSIM
# Stop and restart gNB and UE
```

## Expected Results

**With Open5GS Running:**
- ✅ Real-time location data
- ✅ Real-time metrics
- ✅ Real-time component status
- ✅ Updates in real-time

**The system automatically detects Open5GS and switches to real-time data!** 🎉




