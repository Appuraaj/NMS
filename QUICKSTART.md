# Quick Start Guide

## 🚀 Fast Setup (5 minutes)

### 1. Install Everything

```bash
sudo bash install_5g_env.sh
```

**Wait for installation to complete** (30-60 minutes)

### 2. Start 5G Core

```bash
sudo bash start_5g_core.sh
```

### 3. Start Web UI (Recommended)

```bash
# Install web UI dependencies
pip3 install flask flask-cors

# Start RESTCONF server (terminal 1)
python3 restconf_server.py

# Start Web UI (terminal 2)
bash start_webui.sh
```

Access Web UI at: **http://localhost:5000**

### 4. Add a Subscriber

```bash
./add_subscriber.sh 001010000000001 465B5CE8B199B49FAA5F0A2EE238A6BC E8ED289DEBA952E4283B54E88E6183CA
```

### 5. Start UE Simulation

```bash
bash start_ueransim.sh
```

### 6. Use Web UI

The Web UI provides:
- 📊 **Dashboard**: Real-time metrics and charts
- 👥 **Subscribers**: Add, edit, delete subscribers
- ⚙️ **Configuration**: Configure AMF/SMF/UPF
- 📈 **Monitoring**: View metrics and performance
- 🗺️ **Network Slices**: Manage slices

### 7. Check Status

```bash
# Check logs
tail -f /var/log/open5gs/amf.log

# Check UE registration
tail -f /opt/UERANSIM/build/ue.log
```

## 🎯 Common Tasks

### Start RESTCONF Server

```bash
python3 restconf_server.py
```

Then test:
```bash
curl http://localhost:8080/restconf/data/open5gs-config:subscribers
```

### Start SNMP Monitor

```bash
python3 snmp_monitor.py --prometheus
```

### Start Prometheus

```bash
/opt/prometheus/prometheus --config.file=prometheus.yml
```

### Access Grafana

1. Open http://localhost:3001
2. Login: admin/admin
3. Add Prometheus data source: http://localhost:9090
4. Import dashboard: grafana_dashboard.json

## 🐛 Troubleshooting

### Service not starting?

```bash
systemctl status open5gs-amfd
journalctl -u open5gs-amfd -n 50
```

### UE not registering?

1. Check subscriber exists:
   ```bash
   mongo open5gs --eval "db.subscribers.find()"
   ```

2. Check AMF logs:
   ```bash
   tail -f /var/log/open5gs/amf.log
   ```

### MongoDB issues?

```bash
sudo systemctl restart mongod
sudo systemctl status mongod
```

## 📚 Next Steps

- Read the full [README.md](README.md) for detailed documentation
- Explore NETCONF client: `python3 netconf_client.py --help`
- Test RESTCONF API: `python3 test_subscriber.py`
- Monitor metrics: `python3 snmp_monitor.py`

