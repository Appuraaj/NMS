# Usage Examples

## 📝 Common Usage Scenarios

### 1. Initial Setup

```bash
# Install everything
sudo bash install_5g_env.sh

# Verify installation
bash verify_installation.sh

# Start 5G core
sudo bash start_5g_core.sh

# Add a subscriber
./add_subscriber.sh 001010000000001 465B5CE8B199B49FAA5F0A2EE238A6BC E8ED289DEBA952E4283B54E88E6183CA
```

### 2. Subscriber Management

#### Using RESTCONF API

```bash
# Start RESTCONF server
python3 restconf_server.py

# Add subscriber (in another terminal)
curl -X POST http://localhost:8080/restconf/data/open5gs-config:subscribers \
  -H "Content-Type: application/json" \
  -d @subscriber_example.json

# Get all subscribers
curl http://localhost:8080/restconf/data/open5gs-config:subscribers

# Get specific subscriber
curl http://localhost:8080/restconf/data/open5gs-config:subscribers/subscriber=001010000000001

# Update subscriber
curl -X PATCH http://localhost:8080/restconf/data/open5gs-config:subscribers/subscriber=001010000000001 \
  -H "Content-Type: application/json" \
  -d '{
    "apn": "internet",
    "ambr-uplink": 2000000000,
    "ambr-downlink": 4000000000
  }'

# Delete subscriber
curl -X DELETE http://localhost:8080/restconf/data/open5gs-config:subscribers/subscriber=001010000000001
```

#### Using NETCONF Client

```bash
# Add subscriber
python3 netconf_client.py add-subscriber \
  --imsi 001010000000001 \
  --msisdn 1234567890 \
  --key 465B5CE8B199B49FAA5F0A2EE238A6BC \
  --opc E8ED289DEBA952E4283B54E88E6183CA

# Modify subscriber
python3 netconf_client.py modify-subscriber \
  --imsi 001010000000001 \
  --apn internet \
  --ambr-uplink 2000000000 \
  --ambr-downlink 4000000000

# Get all subscribers
python3 netconf_client.py get-subscribers

# Delete subscriber
python3 netconf_client.py delete-subscriber --imsi 001010000000001
```

#### Using Web UI

1. Open http://localhost:3000
2. Login with admin/admin
3. Navigate to Subscribers
4. Add/Edit/Delete subscribers

### 3. Configuration Management

#### Modify AMF Configuration

```bash
# Using RESTCONF
curl -X PATCH http://localhost:8080/restconf/data/open5gs-config:amf \
  -H "Content-Type: application/json" \
  -d '{
    "open5gs-config:amf": {
      "max-ues": 2048,
      "ngap-port": 38412
    }
  }'

# Using NETCONF
python3 netconf_client.py modify-amf --max-ues 2048 --ngap-port 38412
```

#### Modify SMF Configuration

```bash
# Using RESTCONF
curl -X PATCH http://localhost:8080/restconf/data/open5gs-config:smf \
  -H "Content-Type: application/json" \
  -d '{
    "open5gs-config:smf": {
      "session-max": 20000,
      "dns-ipv4-primary": "8.8.8.8"
    }
  }'

# Using NETCONF
python3 netconf_client.py modify-smf --session-max 20000 --dns-primary 8.8.8.8
```

### 4. Monitoring

#### Start SNMP Monitor

```bash
# Console output
python3 snmp_monitor.py --interval 30

# With Prometheus
python3 snmp_monitor.py --prometheus --prometheus-port 9091

# JSON output
python3 snmp_monitor.py --json
```

#### Query SNMP Directly

```bash
# Get AMF active UEs
snmpwalk -v2c -c public localhost .1.3.6.1.4.1.99999.1

# Get SMF active sessions
snmpwalk -v2c -c public localhost .1.3.6.1.4.1.99999.2

# Get UPF metrics
snmpwalk -v2c -c public localhost .1.3.6.1.4.1.99999.3
```

#### Start Prometheus

```bash
/opt/prometheus/prometheus --config.file=prometheus.yml
```

Access at http://localhost:9090

#### Start Grafana

```bash
systemctl start grafana-server
systemctl status grafana-server
```

Access at http://localhost:3001

### 5. UE Simulation

#### Start UERANSIM

```bash
bash start_ueransim.sh
```

#### Check UE Registration

```bash
# Check AMF logs
tail -f /var/log/open5gs/amf.log

# Check gNodeB logs
tail -f /opt/UERANSIM/build/gnb.log

# Check UE logs
tail -f /opt/UERANSIM/build/ue.log
```

#### Stop UERANSIM

```bash
pkill -f nr-gnb
pkill -f nr-ue
```

### 6. Testing

#### Run Test Suite

```bash
# Start RESTCONF server first
python3 restconf_server.py

# In another terminal, run tests
python3 test_subscriber.py
```

#### Test NETCONF

```bash
# Check server capabilities
python3 netconf_client.py capabilities

# Get configuration
python3 netconf_client.py get-config

# Get subscribers
python3 netconf_client.py get-subscribers
```

### 7. Database Operations

#### Check Subscribers in MongoDB

```bash
# Using mongo (older versions)
mongo open5gs --eval "db.subscribers.find().pretty()"

# Using mongosh (newer versions)
mongosh open5gs --eval "db.subscribers.find().pretty()"
```

#### Add Subscriber via MongoDB

```bash
mongosh open5gs --eval "
db.subscribers.insertOne({
    imsi: '001010000000002',
    key: '465B5CE8B199B49FAA5F0A2EE238A6BC',
    opc: 'E8ED289DEBA952E4283B54E88E6183CA',
    apn: 'internet',
    'ambr-uplink': { value: 1000000000 },
    'ambr-downlink': { value: 2000000000 }
})
"
```

### 8. Service Management

#### Check Service Status

```bash
systemctl status open5gs-nrfd
systemctl status open5gs-amfd
systemctl status open5gs-smfd
systemctl status open5gs-upfd
```

#### View Service Logs

```bash
journalctl -u open5gs-amfd -n 50
journalctl -u open5gs-smfd -f
```

#### Restart Services

```bash
sudo systemctl restart open5gs-amfd
sudo systemctl restart open5gs-smfd
```

#### Stop All Services

```bash
sudo bash stop_5g_core.sh
```

### 9. Network Status

#### Get Network Status via RESTCONF

```bash
curl http://localhost:8080/restconf/data/open5gs-config:network-status
```

Response:
```json
{
  "open5gs-config:network-status": {
    "timestamp": "2024-01-01T12:00:00Z",
    "amf-status": "active",
    "smf-status": "active",
    "upf-status": "active",
    "nrf-status": "active",
    "active-ues": 1,
    "active-sessions": 1
  }
}
```

### 10. Troubleshooting

#### Check if services are running

```bash
ps aux | grep open5gs
ps aux | grep nr-gnb
ps aux | grep nr-ue
```

#### Check ports

```bash
netstat -tulpn | grep 7777
netstat -tulpn | grep 38412
netstat -tulpn | grep 8805
```

#### Check MongoDB connection

```bash
mongosh open5gs --eval "db.stats()"
```

#### Verify configuration files

```bash
cat /etc/open5gs/amf.yaml
cat /etc/open5gs/smf.yaml
```

## 🔄 Complete Workflow Example

```bash
# 1. Install
sudo bash install_5g_env.sh

# 2. Start core
sudo bash start_5g_core.sh

# 3. Add subscriber
./add_subscriber.sh 001010000000001 465B5CE8B199B49FAA5F0A2EE238A6BC E8ED289DEBA952E4283B54E88E6183CA

# 4. Start RESTCONF server
python3 restconf_server.py &

# 5. Start SNMP monitor
python3 snmp_monitor.py --prometheus &

# 6. Start Prometheus
/opt/prometheus/prometheus --config.file=prometheus.yml &

# 7. Start UERANSIM
bash start_ueransim.sh

# 8. Check UE registration
tail -f /var/log/open5gs/amf.log

# 9. View metrics in Grafana
# Open http://localhost:3001
```

## 📚 Additional Resources

- See [README.md](README.md) for detailed documentation
- See [QUICKSTART.md](QUICKSTART.md) for quick start guide
- See [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md) for project overview




