# 5G Core Management Prototype - Project Summary

## 📦 Deliverables

All required files have been created and are ready for use:

### ✅ Core Installation & Configuration
- **install_5g_env.sh** - Complete automated installation script
- **start_5g_core.sh** - Start all 5G core services
- **stop_5g_core.sh** - Stop all 5G core services
- **start_ueransim.sh** - Start UE and gNodeB simulation
- **setup_permissions.sh** - Make scripts executable

### ✅ Configuration Files
- **configs/nrf.yaml** - NRF configuration
- **configs/amf.yaml** - AMF configuration
- **configs/smf.yaml** - SMF configuration
- **configs/upf.yaml** - UPF configuration
- **configs/ausf.yaml** - AUSF configuration
- **configs/udm.yaml** - UDM configuration
- **configs/pcf.yaml** - PCF configuration
- **configs/ueransim-gnb.yaml** - gNodeB configuration
- **configs/ueransim-ue.yaml** - UE configuration

### ✅ YANG Data Model
- **open5gs-config.yang** - Complete YANG model for 5G core configuration
  - Subscriber management (IMSI, MSISDN, keys, QoS, slices)
  - AMF configuration (addresses, ports, GUAMI)
  - SMF configuration (addresses, DNS, UPF mapping)
  - UPF configuration (addresses, subnet)
  - Network slices
  - Data plans
  - Monitoring configuration

### ✅ NETCONF Client
- **netconf_client.py** - Python NETCONF client using ncclient
  - Add/modify/delete subscribers
  - Modify AMF/SMF configuration
  - Get configuration using XPath
  - View server capabilities

### ✅ RESTCONF Server
- **restconf_server.py** - FastAPI-based RESTCONF server
  - REST API for subscriber management
  - REST API for AMF/SMF/UPF configuration
  - Network status endpoint
  - MongoDB integration

### ✅ SNMP Monitoring
- **snmp_monitor.py** - SNMP metrics collector
  - Collects metrics from Open5GS components
  - Exports to Prometheus format
  - Monitors CPU, memory, active UEs, sessions, throughput
- **snmp_scripts/snmp_amf.sh** - AMF SNMP script
- **snmp_scripts/snmp_smf.sh** - SMF SNMP script
- **snmp_scripts/snmp_upf.sh** - UPF SNMP script

### ✅ Monitoring & Visualization
- **prometheus.yml** - Prometheus configuration
- **grafana_dashboard.json** - Grafana dashboard configuration
  - Active UEs visualization
  - Active sessions visualization
  - CPU usage by component
  - Memory usage by component
  - Data throughput graphs

### ✅ Testing & Utilities
- **test_subscriber.py** - RESTCONF API test suite
- **add_subscriber.sh** - Add subscriber script
- **subscriber_example.json** - Example subscriber JSON

### ✅ Documentation
- **README.md** - Comprehensive documentation
- **QUICKSTART.md** - Quick start guide
- **PROJECT_SUMMARY.md** - This file
- **requirements.txt** - Python dependencies

## 🎯 Key Features Implemented

### 1. Environment Setup ✅
- Automated installation of all dependencies
- Open5GS installation and configuration
- UERANSIM installation and configuration
- Systemd service files for all components
- MongoDB setup and configuration
- SNMP configuration

### 2. 5G Core Deployment ✅
- All 5G Core components configured (AMF, SMF, UPF, NRF, AUSF, UDM, PCF)
- YAML configuration files for each component
- Web UI enabled for subscriber management
- Service startup scripts

### 3. UE and gNodeB Simulation ✅
- UERANSIM configuration files
- gNodeB configuration
- UE configuration
- Startup scripts

### 4. YANG Data Model ✅
- Complete YANG model following standard syntax
- Namespaces properly defined
- Subscriber parameters (IMSI, MSISDN, keys, QoS, slices)
- AMF/SMF/UPF configuration parameters
- Network slice configuration
- Data plan configuration

### 5. NETCONF Implementation ✅
- Python NETCONF client using ncclient
- Add/modify/delete subscribers
- Modify AMF/SMF configuration
- XPath-based configuration retrieval
- Server capabilities inspection

### 6. RESTCONF Implementation ✅
- FastAPI-based RESTCONF server
- REST API endpoints for all operations
- Subscriber management (CRUD operations)
- Configuration management
- Network status API
- MongoDB integration

### 7. SNMP Monitoring ✅
- SNMP agent configuration
- Custom SNMP scripts for each component
- Metrics collection (CPU, memory, UEs, sessions, throughput)
- Prometheus export
- Python monitoring script

### 8. Visualization Dashboard ✅
- Grafana dashboard configuration
- Prometheus integration
- Real-time metrics visualization
- Component-wise metrics display

## 🚀 Usage Flow

1. **Installation**: Run `sudo bash install_5g_env.sh`
2. **Start Core**: Run `sudo bash start_5g_core.sh`
3. **Add Subscriber**: Use `./add_subscriber.sh` or web UI
4. **Start UE**: Run `bash start_ueransim.sh`
5. **Monitor**: Use `python3 snmp_monitor.py --prometheus`
6. **Configure**: Use NETCONF client or RESTCONF API
7. **Visualize**: Access Grafana dashboard

## 📊 Architecture

```
┌─────────────────┐
│   UERANSIM      │
│  (UE + gNodeB)  │
└────────┬────────┘
         │
         │ NGAP/GTP
         │
┌────────▼─────────────────────────────────┐
│         Open5GS 5G Core                  │
│  ┌──────┐  ┌──────┐  ┌──────┐           │
│  │ AMF  │  │ SMF  │  │ UPF  │           │
│  └──────┘  └──────┘  └──────┘           │
│  ┌──────┐  ┌──────┐  ┌──────┐           │
│  │ NRF  │  │ AUSF │  │ UDM  │           │
│  └──────┘  └──────┘  └──────┘           │
│  ┌──────┐                               │
│  │ PCF  │                               │
│  └──────┘                               │
└────────┬─────────────────────────────────┘
         │
         │ MongoDB
         │
┌────────▼─────────────────────────────────┐
│      Management & Monitoring             │
│  ┌──────────┐  ┌──────────┐             │
│  │ NETCONF  │  │ RESTCONF │             │
│  │  Client  │  │  Server  │             │
│  └──────────┘  └──────────┘             │
│  ┌──────────┐  ┌──────────┐             │
│  │   SNMP   │  │Prometheus│             │
│  │  Monitor │  │          │             │
│  └──────────┘  └──────────┘             │
│  ┌──────────┐                           │
│  │  Grafana │                           │
│  │ Dashboard│                           │
│  └──────────┘                           │
└──────────────────────────────────────────┘
```

## 🔧 Technology Stack

- **5G Core**: Open5GS
- **Simulation**: UERANSIM
- **Database**: MongoDB
- **NETCONF**: ncclient (Python)
- **RESTCONF**: FastAPI (Python)
- **SNMP**: net-snmp, pysnmp
- **Monitoring**: Prometheus, Grafana
- **YANG**: Custom YANG model

## 📝 Notes

1. **NETCONF Server**: The NETCONF client requires a NETCONF server (e.g., sysrepo, ConfD). The client is ready to connect once a server is configured.

2. **SNMP OIDs**: Custom OIDs are used (1.3.6.1.4.1.99999). In production, these should be registered with IANA.

3. **Metrics**: Some metrics (throughput, session success rate) are simulated. In a real deployment, these would be collected from actual network traffic.

4. **Security**: Default passwords and community strings should be changed in production.

5. **MongoDB**: The installation script uses `mongo` command. For newer MongoDB versions, use `mongosh` instead.

## 🎓 Educational Value

This prototype provides students with:
- Hands-on experience with 5G core networks
- Understanding of NETCONF/RESTCONF protocols
- YANG data modeling experience
- SNMP monitoring setup
- Network management and orchestration
- Real-time monitoring and visualization

## ✨ Next Steps

1. Deploy on Ubuntu system
2. Run installation script
3. Start services
4. Add subscribers
5. Connect UE
6. Test NETCONF/RESTCONF
7. Monitor metrics
8. Visualize in Grafana

---

**Project Status**: ✅ Complete
**All Deliverables**: ✅ Created
**Ready for Use**: ✅ Yes




