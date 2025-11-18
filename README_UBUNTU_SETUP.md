# 🐧 Ubuntu Setup - Complete Guide

## One-Command Setup

```bash
sudo bash DO_ALL_STEPS.sh
```

This script does **EVERYTHING** automatically:
1. Installs Open5GS
2. Installs UERANSIM
3. Starts all services
4. Adds subscribers
5. Starts UE and gNodeB
6. Starts RESTCONF server
7. Starts Web UI server
8. Verifies real-time data

---

## Manual Setup (Alternative)

If you prefer to do steps manually:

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

---

## Verify Real-Time Data

### Check Location Data:
1. Open: http://localhost:5000
2. Go to Subscribers
3. Click Location button
4. **Should show REAL values:**
   - TAI: Varies (not always "001-01-1")
   - Cell ID: Varies (not "CELL-xxxxxx")
   - gNB ID: Varies (not "GNB-001")
   - Status: Changes (not always "registered")

### Check Server Logs:
```bash
# Should NOT show:
# [INFO] Open5GS not running - providing demo location data

# Should show:
# [INFO] Getting location from ue_contexts
```

### Check UE Registration:
```bash
mongo open5gs --eval "db.ue_contexts.find().pretty()"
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
tail -f /tmp/ue.log
tail -f /tmp/gnb.log
sudo tail -f /var/log/open5gs/amf.log
```

### Location Shows Demo Data:
```bash
# Check if Open5GS is running
systemctl status open5gs-amfd

# Check if UE is registered
mongo open5gs --eval "db.ue_contexts.count()"

# Restart UERANSIM
pkill -f nr-gnb
pkill -f nr-ue
cd /opt/UERANSIM/build
./nr-gnb -c ../config/open5gs-gnb.yaml &
./nr-ue -c ../config/open5gs-ue.yaml &
```

---

## Stop All Services

```bash
bash stop_all_services.sh
```

---

## Restart Everything

```bash
bash stop_all_services.sh
sudo bash DO_ALL_STEPS.sh
```

---

## Files Created

- `DO_ALL_STEPS.sh` - Master script (does everything)
- `COMPLETE_UBUNTU_SETUP.sh` - Alternative setup script
- `START_REALTIME.sh` - Quick start (after installation)
- `stop_all_services.sh` - Stop all services
- `RUN_ALL_STEPS.md` - Detailed guide
- `STEP_BY_STEP_UBUNTU.md` - Complete Ubuntu guide
- `QUICK_START_UBUNTU.md` - Quick reference

---

**Run `sudo bash DO_ALL_STEPS.sh` to get real-time data!** 🚀



