# Running the 5G Core Management Project

## 🖥️ Platform Considerations

### Windows (Current Environment)
- ✅ Can run: Web UI, RESTCONF Server, NETCONF Client, SNMP Monitor (Python components)
- ❌ Cannot run: Open5GS, UERANSIM (require Linux)
- 📝 Note: Full 5G core functionality requires Ubuntu Linux

### Linux/Ubuntu (Full Functionality)
- ✅ Can run: All components including Open5GS and UERANSIM

## 🚀 Running on Windows (Limited Functionality)

### Step 1: Install Python Dependencies

```bash
pip install -r requirements.txt
```

### Step 2: Start RESTCONF Server

```bash
# Terminal 1
python restconf_server.py
```

The server will start on `http://localhost:8080`

### Step 3: Start Web UI

```bash
# Terminal 2
cd webui
python webui_server.py
```

Access Web UI at: `http://localhost:5000`

### Step 4: Test the Setup

```bash
# Terminal 3 - Test RESTCONF API
python test_subscriber.py

# Or use curl
curl http://localhost:8080/restconf/data/open5gs-config:network-status
```

### Limitations on Windows
- No MongoDB connection (Open5GS database)
- No actual 5G core network
- Subscriber management will work but won't connect to real 5G core
- Monitoring metrics will be simulated

## 🐧 Running on Linux/Ubuntu (Full Functionality)

### Prerequisites Check

```bash
# Check if you're on Ubuntu
lsb_release -a

# Check Python version
python3 --version

# Check if MongoDB is installed
mongod --version
```

### Complete Setup and Run

#### Option 1: Automated Setup (Recommended)

```bash
# 1. Install everything
sudo bash install_5g_env.sh

# 2. Verify installation
bash verify_installation.sh

# 3. Start 5G Core
sudo bash start_5g_core.sh

# 4. Add a subscriber
./add_subscriber.sh 001010000000001 465B5CE8B199B49FAA5F0A2EE238A6BC E8ED289DEBA952E4283B54E88E6183CA

# 5. Start RESTCONF Server (Terminal 1)
python3 restconf_server.py

# 6. Start Web UI (Terminal 2)
bash start_webui.sh

# 7. Start UERANSIM (Terminal 3)
bash start_ueransim.sh

# 8. Start SNMP Monitor (Terminal 4, optional)
python3 snmp_monitor.py --prometheus
```

#### Option 2: Manual Step-by-Step

### Step 1: Install Dependencies

```bash
sudo apt-get update
sudo apt-get install -y python3-pip mongodb git build-essential
pip3 install -r requirements.txt
```

### Step 2: Start MongoDB

```bash
sudo systemctl start mongod
sudo systemctl enable mongod
```

### Step 3: Start 5G Core Services

```bash
# Start NRF first
sudo systemctl start open5gs-nrfd

# Start other components
sudo systemctl start open5gs-ausfd
sudo systemctl start open5gs-udmd
sudo systemctl start open5gs-pcfd
sudo systemctl start open5gs-amfd
sudo systemctl start open5gs-smfd
sudo systemctl start open5gs-upfd

# Check status
systemctl status open5gs-amfd
```

### Step 4: Add Subscriber

```bash
# Using script
./add_subscriber.sh 001010000000001 465B5CE8B199B49FAA5F0A2EE238A6BC E8ED289DEBA952E4283B54E88E6183CA

# Or using Open5GS tool
open5gs-dbctl add 001010000000001 465B5CE8B199B49FAA5F0A2EE238A6BC E8ED289DEBA952E4283B54E88E6183CA
```

### Step 5: Start RESTCONF Server

```bash
python3 restconf_server.py
```

### Step 6: Start Web UI

```bash
bash start_webui.sh
```

Access at: `http://localhost:5000`

### Step 7: Start UERANSIM (UE and gNodeB)

```bash
bash start_ueransim.sh
```

### Step 8: Start Monitoring (Optional)

```bash
# SNMP Monitor
python3 snmp_monitor.py --prometheus

# Prometheus (in another terminal)
/opt/prometheus/prometheus --config.file=prometheus.yml

# Grafana (if installed)
sudo systemctl start grafana-server
```

## 🔍 Verification Steps

### 1. Check 5G Core Services

```bash
systemctl status open5gs-nrfd
systemctl status open5gs-amfd
systemctl status open5gs-smfd
systemctl status open5gs-upfd
```

### 2. Check RESTCONF API

```bash
curl http://localhost:8080/restconf/data/open5gs-config:network-status
```

### 3. Check Web UI

Open browser: `http://localhost:5000`

### 4. Check UE Registration

```bash
# View AMF logs
tail -f /var/log/open5gs/amf.log

# View UE logs
tail -f /opt/UERANSIM/build/ue.log
```

### 5. Check Subscribers

```bash
# Using RESTCONF
curl http://localhost:8080/restconf/data/open5gs-config:subscribers

# Using MongoDB
mongosh open5gs --eval "db.subscribers.find().pretty()"
```

## 🐛 Troubleshooting

### Services Not Starting

```bash
# Check logs
journalctl -u open5gs-amfd -n 50

# Check configuration
cat /etc/open5gs/amf.yaml

# Restart service
sudo systemctl restart open5gs-amfd
```

### RESTCONF Server Not Starting

```bash
# Check if port 8080 is in use
sudo netstat -tulpn | grep 8080

# Check Python dependencies
pip3 list | grep fastapi

# Check MongoDB connection
python3 -c "import pymongo; pymongo.MongoClient('mongodb://localhost:27017/')"
```

### Web UI Not Loading

```bash
# Check if Flask is installed
python3 -c "import flask"

# Check if RESTCONF server is running
curl http://localhost:8080/

# Check browser console for errors (F12)
```

### UE Not Registering

```bash
# Verify subscriber exists
mongosh open5gs --eval "db.subscribers.find()"

# Check AMF configuration
cat /etc/open5gs/amf.yaml

# Check gNodeB configuration
cat /opt/UERANSIM/config/open5gs-gnb.yaml

# Check UE configuration
cat /opt/UERANSIM/config/open5gs-ue.yaml
```

## 📊 Monitoring the System

### View Real-Time Metrics

```bash
# SNMP Monitor
python3 snmp_monitor.py

# With Prometheus export
python3 snmp_monitor.py --prometheus --prometheus-port 9091
```

### Access Monitoring Dashboards

- **Web UI**: http://localhost:5000 (Monitoring page)
- **Grafana**: http://localhost:3001 (if installed)
- **Prometheus**: http://localhost:9090 (if running)

## 🔄 Complete Workflow Example

```bash
# Terminal 1: 5G Core Services
sudo bash start_5g_core.sh

# Terminal 2: RESTCONF Server
python3 restconf_server.py

# Terminal 3: Web UI
bash start_webui.sh

# Terminal 4: UERANSIM
bash start_ueransim.sh

# Terminal 5: Monitoring
python3 snmp_monitor.py --prometheus
```

## 🎯 Quick Test Commands

```bash
# Test RESTCONF API
curl http://localhost:8080/restconf/data/open5gs-config:subscribers

# Test NETCONF Client
python3 netconf_client.py get-subscribers

# Test Web UI
curl http://localhost:5000

# Test SNMP
snmpwalk -v2c -c public localhost .1.3.6.1.4.1.99999.1
```

## 📝 Notes

1. **Windows Users**: Use WSL2 or a Linux VM for full functionality
2. **Linux Users**: Ensure you have sudo privileges for installation
3. **Network**: Some components use localhost (127.0.0.x) addresses
4. **Ports**: Make sure ports 8080 (RESTCONF), 5000 (Web UI), 7777 (Open5GS) are available
5. **MongoDB**: Required for full functionality on Linux

## 🚀 Next Steps

After running the project:

1. Access Web UI and explore the dashboard
2. Add subscribers via Web UI
3. Configure AMF/SMF/UPF settings
4. Monitor network metrics
5. Test UE registration with UERANSIM
6. Explore NETCONF client commands
7. View Grafana dashboards (if installed)

---

**Enjoy running your 5G Core Management System!** 🎉




