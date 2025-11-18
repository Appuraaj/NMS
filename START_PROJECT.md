# 🚀 START PROJECT - Quick Guide

## Running the Project Right Now

### Option 1: Use the PowerShell Script (Recommended)
```powershell
.\run_project_now.ps1
```

### Option 2: Use the Batch Script
```cmd
run_project_now.bat
```

### Option 3: Manual Start

#### Step 1: Start RESTCONF Server
Open a terminal and run:
```bash
python restconf_server.py
```

#### Step 2: Start Web UI
Open another terminal and run:
```bash
cd webui
python webui_server.py
```

#### Step 3: Open Browser
Navigate to: **http://localhost:5000**

---

## ✅ Verification

### Check if servers are running:

```powershell
# Check RESTCONF Server (port 8080)
Test-NetConnection -ComputerName localhost -Port 8080

# Check Web UI (port 5000)
Test-NetConnection -ComputerName localhost -Port 5000
```

### Test the API:

```bash
# Get network status
curl http://localhost:8080/restconf/data/open5gs-config:network-status

# Get subscribers
curl http://localhost:8080/restconf/data/open5gs-config:subscribers
```

---

## 🎯 What to Do Next

1. **Open Web UI**: http://localhost:5000
2. **Explore Dashboard**: See real-time metrics
3. **Add Subscriber**: Click "Subscribers" → "Add Subscriber"
4. **Configure Components**: Click "Configuration"
5. **Monitor Network**: Click "Monitoring"

---

## 🐛 Troubleshooting

### Port Already in Use
```powershell
# Find process using port 8080
Get-NetTCPConnection -LocalPort 8080 | Select-Object OwningProcess
# Kill the process
Stop-Process -Id <PID>
```

### Servers Not Starting
1. Check Python is installed: `python --version`
2. Install dependencies: `pip install -r requirements.txt`
3. Check for errors in the server windows

---

## 📊 Access Points

- **Web UI**: http://localhost:5000
- **RESTCONF API**: http://localhost:8080
- **API Docs**: http://localhost:8080/docs
- **Network Status**: http://localhost:8080/restconf/data/open5gs-config:network-status

---

**Your project is ready to run!** 🎉




