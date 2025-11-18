# 5G Core Management Prototype

An End-to-End 5G Core Management Prototype built on Ubuntu using Open5GS, NETCONF/RESTCONF, YANG Models, and SNMP Monitoring. This project provides students with practical hands-on experience in managing and monitoring 5G core networks.

## 🎯 Project Overview

This prototype implements a complete 5G Core Network management system with:

- **Open5GS**: 5G Core Network Functions (AMF, SMF, UPF, NRF, AUSF, UDM, PCF)
- **UERANSIM**: UE and gNodeB simulation
- **NETCONF/RESTCONF**: Configuration management using YANG models
- **SNMP Monitoring**: Real-time metrics collection
- **Grafana Dashboard**: Visualization of network metrics
- **Prometheus**: Metrics storage and querying

## 📋 Prerequisites

- Ubuntu 20.04 LTS or later
- Root/sudo access
- At least 4GB RAM
- 20GB free disk space
- Internet connection

## 🚀 Quick Start

### 1. Installation

Clone this repository and run the installation script:

```bash
git clone <repository-url>
cd 5g-core-management
sudo bash install_5g_env.sh
```

### 2. Start Web UI (Recommended)

The project includes a modern web-based user interface:

```bash
# Install web UI dependencies
pip3 install flask flask-cors

# Start RESTCONF server (in one terminal)
python3 restconf_server.py

# Start Web UI (in another terminal)
bash start_webui.sh
```

Access the Web UI at: **http://localhost:5000**

The Web UI provides:
- 📊 Real-time dashboard with metrics and charts
- 👥 Subscriber management (add, edit, delete)
- ⚙️ Configuration management for AMF/SMF/UPF
- 📈 Monitoring and metrics visualization
- 🗺️ Network slice management

The installation script will:
- Install all dependencies (MongoDB, libraries, tools)
- Build and install Open5GS
- Build and install UERANSIM
- Configure systemd services
- Set up SNMP monitoring
- Install Prometheus and Grafana

**Note**: Installation may take 30-60 minutes depending on your system.

### 3. Configure Open5GS

Copy the configuration files to the Open5GS directory:

```bash
sudo cp configs/*.yaml /etc/open5gs/
```

### 4. Start 5G Core Network

```bash
sudo bash start_5g_core.sh
```

Verify services are running:

```bash
systemctl status open5gs-nrfd
systemctl status open5gs-amfd
systemctl status open5gs-smfd
systemctl status open5gs-upfd
```

### 5. Access Web UIs

**Modern Web UI (Recommended):**
- URL: http://localhost:5000
- Start with: `bash start_webui.sh`
- Features: Dashboard, subscriber management, configuration, monitoring

**Open5GS Web UI:**
- URL: http://localhost:3000
- Username: `admin`
- Password: `admin`
- Features: Basic subscriber management

### 6. Add a Subscriber

Using the web UI or command line:

```bash
# Using Open5GS database tool
open5gs-dbctl add 001010000000001 465B5CE8B199B49FAA5F0A2EE238A6BC E8ED289DEBA952E4283B54E88E6183CA
```

Or using RESTCONF API:

```bash
curl -X POST http://localhost:8080/restconf/data/open5gs-config:subscribers \
  -H "Content-Type: application/json" \
  -d '{
    "open5gs-config:subscriber": {
      "imsi": "001010000000001",
      "key": "465B5CE8B199B49FAA5F0A2EE238A6BC",
      "opc": "E8ED289DEBA952E4283B54E88E6183CA",
      "apn": "internet"
    }
  }'
```

### 7. Start UERANSIM (UE and gNodeB)

```bash
bash start_ueransim.sh
```

This will start:
- gNodeB (5G base station simulator)
- UE (User Equipment simulator)

Check logs to verify UE registration:

```bash
tail -f /opt/UERANSIM/build/*.log
```

## 📁 Project Structure

```
5g-core-management/
├── install_5g_env.sh          # Installation script
├── start_5g_core.sh           # Start 5G core services
├── stop_5g_core.sh            # Stop 5G core services
├── start_ueransim.sh          # Start UE and gNodeB
├── open5gs-config.yang        # YANG data model
├── netconf_client.py          # NETCONF client
├── restconf_server.py         # RESTCONF server
├── snmp_monitor.py            # SNMP monitoring script
├── prometheus.yml             # Prometheus configuration
├── grafana_dashboard.json     # Grafana dashboard
├── configs/                   # Configuration files
│   ├── nrf.yaml
│   ├── amf.yaml
│   ├── smf.yaml
│   ├── upf.yaml
│   ├── ausf.yaml
│   ├── udm.yaml
│   ├── pcf.yaml
│   ├── ueransim-gnb.yaml
│   └── ueransim-ue.yaml
└── snmp_scripts/              # SNMP helper scripts
    ├── snmp_amf.sh
    ├── snmp_smf.sh
    └── snmp_upf.sh
```

## 🔧 Configuration Management

### NETCONF Client

The NETCONF client allows you to manage configuration using the NETCONF protocol:

```bash
# Add a subscriber
python3 netconf_client.py add-subscriber --imsi 001010000000001 --msisdn 1234567890 --key 465B5CE8B199B49FAA5F0A2EE238A6BC

# Modify subscriber
python3 netconf_client.py modify-subscriber --imsi 001010000000001 --apn internet --ambr-uplink 2000000000

# Get all subscribers
python3 netconf_client.py get-subscribers

# Modify AMF configuration
python3 netconf_client.py modify-amf --max-ues 2048

# Get configuration
python3 netconf_client.py get-config --xpath "/open5gs-config:subscribers"
```

### RESTCONF Server

Start the RESTCONF server:

```bash
python3 restconf_server.py
```

The server will be available at `http://localhost:8080/restconf/data`

**RESTCONF API Examples**:

```bash
# Get all subscribers
curl http://localhost:8080/restconf/data/open5gs-config:subscribers

# Get specific subscriber
curl http://localhost:8080/restconf/data/open5gs-config:subscribers/subscriber=001010000000001

# Create subscriber
curl -X POST http://localhost:8080/restconf/data/open5gs-config:subscribers \
  -H "Content-Type: application/json" \
  -d @subscriber.json

# Update subscriber
curl -X PUT http://localhost:8080/restconf/data/open5gs-config:subscribers/subscriber=001010000000001 \
  -H "Content-Type: application/json" \
  -d @subscriber.json

# Delete subscriber
curl -X DELETE http://localhost:8080/restconf/data/open5gs-config:subscribers/subscriber=001010000000001

# Get network status
curl http://localhost:8080/restconf/data/open5gs-config:network-status

# Update AMF configuration
curl -X PATCH http://localhost:8080/restconf/data/open5gs-config:amf \
  -H "Content-Type: application/json" \
  -d '{"open5gs-config:amf": {"max-ues": 2048}}'
```

## 📊 Monitoring

### SNMP Monitoring

Start the SNMP monitor:

```bash
# Console output
python3 snmp_monitor.py --interval 30

# With Prometheus metrics server
python3 snmp_monitor.py --prometheus --prometheus-port 9091

# JSON output
python3 snmp_monitor.py --json
```

The monitor collects:
- Active UE count
- Active session count
- CPU usage per component
- Memory usage per component
- Data throughput (uplink/downlink)

### Prometheus

Start Prometheus:

```bash
/opt/prometheus/prometheus --config.file=prometheus.yml
```

Access Prometheus UI at: http://localhost:9090

### Grafana

1. Start Grafana (if not already running):
   ```bash
   systemctl start grafana-server
   ```

2. Access Grafana UI at: http://localhost:3001
   - Default username: `admin`
   - Default password: `admin`

3. Add Prometheus data source:
   - URL: `http://localhost:9090`
   - Access: Server

4. Import dashboard:
   - Go to Dashboards → Import
   - Upload `grafana_dashboard.json`
   - Select Prometheus data source

## 🧪 Testing

### Test UE Registration

1. Start 5G Core:
   ```bash
   sudo bash start_5g_core.sh
   ```

2. Add subscriber:
   ```bash
   open5gs-dbctl add 001010000000001 465B5CE8B199B49FAA5F0A2EE238A6BC E8ED289DEBA952E4283B54E88E6183CA
   ```

3. Start UERANSIM:
   ```bash
   bash start_ueransim.sh
   ```

4. Check logs:
   ```bash
   # AMF logs
   tail -f /var/log/open5gs/amf.log

   # gNodeB logs
   tail -f /opt/UERANSIM/build/gnb.log

   # UE logs
   tail -f /opt/UERANSIM/build/ue.log
   ```

### Test NETCONF

```bash
# Connect to NETCONF server
python3 netconf_client.py capabilities

# Add subscriber via NETCONF
python3 netconf_client.py add-subscriber --imsi 001010000000002 --msisdn 1234567891

# Get subscribers
python3 netconf_client.py get-subscribers
```

### Test RESTCONF

```bash
# Start RESTCONF server
python3 restconf_server.py

# In another terminal, test API
curl http://localhost:8080/restconf/data/open5gs-config:subscribers

# Get network status
curl http://localhost:8080/restconf/data/open5gs-config:network-status
```

## 🔍 Troubleshooting

### Services not starting

Check service status:
```bash
systemctl status open5gs-nrfd
journalctl -u open5gs-nrfd -n 50
```

Check logs:
```bash
tail -f /var/log/open5gs/*.log
```

### MongoDB connection issues

```bash
# Check MongoDB status
systemctl status mongod

# Restart MongoDB
sudo systemctl restart mongod

# Check MongoDB logs
journalctl -u mongod -n 50
```

### UE not registering

1. Verify subscriber exists in database:
   ```bash
   mongo open5gs --eval "db.subscribers.find()"
   ```

2. Check AMF logs:
   ```bash
   tail -f /var/log/open5gs/amf.log
   ```

3. Verify gNodeB configuration matches AMF:
   - AMF IP: `127.0.0.5`
   - AMF Port: `38412`

### NETCONF/RESTCONF not working

1. Check if NETCONF server is running (if using separate NETCONF server)
2. Verify YANG model is loaded
3. Check RESTCONF server logs
4. Verify MongoDB connection

## 📚 YANG Model

The `open5gs-config.yang` file defines the data model for:
- Subscribers (IMSI, MSISDN, keys, QoS, slices)
- AMF configuration (addresses, ports, GUAMI)
- SMF configuration (addresses, DNS, UPF mapping)
- UPF configuration (addresses, subnet)
- Network slices
- Data plans
- Monitoring configuration

## 🔐 Security Notes

- Default passwords should be changed in production
- NETCONF should use TLS in production
- RESTCONF should use HTTPS in production
- SNMP community strings should be changed
- MongoDB should be secured with authentication

## 📖 Additional Resources

- [Open5GS Documentation](https://open5gs.org/open5gs/docs/)
- [UERANSIM Documentation](https://github.com/aligungr/UERANSIM)
- [YANG Model Guide](https://datatracker.ietf.org/doc/html/rfc6020)
- [NETCONF Protocol](https://datatracker.ietf.org/doc/html/rfc6241)
- [RESTCONF Protocol](https://datatracker.ietf.org/doc/html/rfc8040)

## 🐛 Known Issues

1. NETCONF server requires a separate NETCONF server implementation (e.g., sysrepo, ConfD)
2. SNMP OIDs are custom and need to be registered
3. Some metrics are simulated (throughput, session success rate)
4. UE registration may require multiple attempts
5. MongoDB: Newer versions use `mongosh` instead of `mongo`. Update SNMP scripts if needed.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

## 📄 License

This project is provided as-is for educational purposes.

## 👥 Authors

Created for educational use in 5G Core Network management courses.

## 🙏 Acknowledgments

- Open5GS project team
- UERANSIM project team
- Open source community

---

**Note**: This is a prototype for educational purposes. For production use, additional security, scalability, and reliability considerations are required.

