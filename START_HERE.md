# 🚀 START HERE - Complete Setup in One Command

## Quick Start (Ubuntu Only)

```bash
# Step 1: Make script executable
chmod +x DO_ALL_STEPS.sh

# Step 2: Run everything (takes 10-15 minutes)
sudo bash DO_ALL_STEPS.sh
```

**That's it!** This single command will:
- ✅ Install Open5GS
- ✅ Install UERANSIM
- ✅ Start all services
- ✅ Add subscribers
- ✅ Start UE and gNodeB
- ✅ Start RESTCONF server
- ✅ Start Web UI server
- ✅ Verify real-time data

---

## What You'll Get

After running the script, you'll have:
- **Web UI:** http://localhost:5000
- **RESTCONF API:** http://localhost:8080
- **Open5GS Web UI:** http://localhost:3000 (admin/admin)
- **Real-time location data** from Open5GS
- **Real-time metrics** and monitoring

---

## Verify Real-Time Data

1. Open browser: http://localhost:5000
2. Go to **Subscribers** page
3. Click **Location** button on a subscriber
4. **You should see REAL location data:**
   - ✅ TAI: Real tracking area (varies)
   - ✅ Cell ID: Real cell identifier (varies)
   - ✅ gNB ID: Real base station (varies)
   - ✅ Status: Real registration status (changes)

**NOT demo data:**
   - ❌ Always "001-01-1"
   - ❌ Always "CELL-xxxxxx"
   - ❌ Always "GNB-001"
   - ❌ Always "registered"

---

## Troubleshooting

### If script fails:
```bash
# Check logs
tail -f /tmp/restconf_server.log
tail -f /tmp/ue.log

# Restart
sudo bash DO_ALL_STEPS.sh
```

### If location shows demo data:
```bash
# Check if Open5GS is running
systemctl status open5gs-amfd

# Check if UE is registered
mongo open5gs --eval "db.ue_contexts.find().pretty()"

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

## Need Help?

See detailed guides:
- `RUN_ALL_STEPS.md` - Detailed step-by-step guide
- `STEP_BY_STEP_UBUNTU.md` - Complete Ubuntu setup guide
- `QUICK_START_UBUNTU.md` - Quick reference

---

## Important Notes

1. **Windows Limitation:** Open5GS only runs on Linux/Ubuntu, not Windows
2. **Current Status:** You're seeing demo data because Open5GS isn't running on Windows
3. **To Get Real Data:** Run the scripts on Ubuntu

---

**Run `sudo bash DO_ALL_STEPS.sh` on Ubuntu to get real-time data!** 🚀
