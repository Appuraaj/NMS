#!/bin/bash

# Complete runner script for Linux/Ubuntu
# This script starts all components of the 5G Core Management system

set -e

echo "=========================================="
echo "5G Core Management - Complete Runner"
echo "=========================================="
echo ""

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Check if running as root for some operations
if [ "$EUID" -ne 0 ]; then 
    echo -e "${YELLOW}Warning: Not running as root. Some operations may require sudo.${NC}"
    ROOT_MODE=0
else
    ROOT_MODE=1
fi

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to check if a service is running
service_running() {
    if [ $ROOT_MODE -eq 1 ]; then
        systemctl is-active --quiet "$1" 2>/dev/null
    else
        pgrep -f "$1" >/dev/null
    fi
}

# Function to start service
start_service() {
    if [ $ROOT_MODE -eq 1 ] && systemctl list-unit-files | grep -q "$1"; then
        if ! service_running "$1"; then
            echo -e "${YELLOW}Starting $1...${NC}"
            systemctl start "$1"
            sleep 2
        else
            echo -e "${GREEN}$1 is already running${NC}"
        fi
    fi
}

echo "[1/8] Checking prerequisites..."
echo ""

# Check Python
if ! command_exists python3; then
    echo -e "${RED}Error: Python 3 is not installed${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Python 3 installed${NC}"

# Check MongoDB
if command_exists mongod || command_exists mongosh; then
    echo -e "${GREEN}✓ MongoDB installed${NC}"
    if [ $ROOT_MODE -eq 1 ]; then
        start_service mongod
    fi
else
    echo -e "${YELLOW}⚠ MongoDB not found (optional for testing)${NC}"
fi

# Check Open5GS
if command_exists open5gs-amfd || [ -f /usr/bin/open5gs-amfd ]; then
    echo -e "${GREEN}✓ Open5GS installed${NC}"
else
    echo -e "${YELLOW}⚠ Open5GS not found. Run install_5g_env.sh first${NC}"
    echo -e "${YELLOW}  Continuing with Python components only...${NC}"
fi

echo ""
echo "[2/8] Installing Python dependencies..."
pip3 install -q -r requirements.txt || echo -e "${YELLOW}⚠ Some dependencies may have failed${NC}"

echo ""
echo "[3/8] Starting 5G Core Services..."
if [ $ROOT_MODE -eq 1 ] && command_exists open5gs-nrfd; then
    start_service open5gs-nrfd
    start_service open5gs-ausfd
    start_service open5gs-udmd
    start_service open5gs-pcfd
    start_service open5gs-amfd
    start_service open5gs-smfd
    start_service open5gs-upfd
    echo -e "${GREEN}✓ 5G Core services started${NC}"
else
    echo -e "${YELLOW}⚠ Skipping 5G Core services (not installed or no root)${NC}"
fi

echo ""
echo "[4/8] Adding test subscriber..."
if command_exists open5gs-dbctl && [ $ROOT_MODE -eq 1 ]; then
    open5gs-dbctl add 001010000000001 465B5CE8B199B49FAA5F0A2EE238A6BC E8ED289DEBA952E4283B54E88E6183CA 2>/dev/null || \
    echo -e "${YELLOW}⚠ Subscriber may already exist${NC}"
else
    echo -e "${YELLOW}⚠ Skipping subscriber addition (use add_subscriber.sh manually)${NC}"
fi

echo ""
echo "[5/8] Starting RESTCONF Server..."
if pgrep -f "restconf_server.py" >/dev/null; then
    echo -e "${YELLOW}⚠ RESTCONF server is already running${NC}"
else
    python3 restconf_server.py > /tmp/restconf.log 2>&1 &
    RESTCONF_PID=$!
    echo $RESTCONF_PID > /tmp/restconf.pid
    sleep 3
    echo -e "${GREEN}✓ RESTCONF server started (PID: $RESTCONF_PID)${NC}"
fi

echo ""
echo "[6/8] Starting Web UI..."
if pgrep -f "webui_server.py" >/dev/null; then
    echo -e "${YELLOW}⚠ Web UI server is already running${NC}"
else
    cd webui
    python3 webui_server.py > /tmp/webui.log 2>&1 &
    WEBUI_PID=$!
    echo $WEBUI_PID > /tmp/webui.pid
    cd ..
    sleep 3
    echo -e "${GREEN}✓ Web UI started (PID: $WEBUI_PID)${NC}"
fi

echo ""
echo "[7/8] Starting UERANSIM (if available)..."
if [ -f /opt/UERANSIM/build/nr-gnb ] && [ $ROOT_MODE -eq 0 ]; then
    cd /opt/UERANSIM
    ./build/nr-gnb -c config/open5gs-gnb.yaml > /tmp/gnb.log 2>&1 &
    GNB_PID=$!
    echo $GNB_PID > /tmp/gnb.pid
    
    ./build/nr-ue -c config/open5gs-ue.yaml > /tmp/ue.log 2>&1 &
    UE_PID=$!
    echo $UE_PID > /tmp/ue.pid
    cd - >/dev/null
    echo -e "${GREEN}✓ UERANSIM started (gNB PID: $GNB_PID, UE PID: $UE_PID)${NC}"
else
    echo -e "${YELLOW}⚠ UERANSIM not available or requires manual start${NC}"
fi

echo ""
echo "[8/8] Starting SNMP Monitor (optional)..."
if pgrep -f "snmp_monitor.py" >/dev/null; then
    echo -e "${YELLOW}⚠ SNMP monitor is already running${NC}"
else
    python3 snmp_monitor.py --prometheus > /tmp/snmp_monitor.log 2>&1 &
    SNMP_PID=$!
    echo $SNMP_PID > /tmp/snmp_monitor.pid
    sleep 2
    echo -e "${GREEN}✓ SNMP monitor started (PID: $SNMP_PID)${NC}"
fi

echo ""
echo "=========================================="
echo -e "${GREEN}Setup Complete!${NC}"
echo "=========================================="
echo ""
echo "Services running:"
echo "  - RESTCONF Server: http://localhost:8080"
echo "  - Web UI: http://localhost:5000"
echo "  - SNMP Monitor: http://localhost:9091/metrics"
echo ""
echo "Logs:"
echo "  - RESTCONF: /tmp/restconf.log"
echo "  - Web UI: /tmp/webui.log"
echo "  - gNodeB: /tmp/gnb.log"
echo "  - UE: /tmp/ue.log"
echo "  - SNMP Monitor: /tmp/snmp_monitor.log"
echo ""
echo "To stop all services:"
echo "  bash stop_all.sh"
echo ""
echo "Or manually:"
echo "  kill \$(cat /tmp/restconf.pid)"
echo "  kill \$(cat /tmp/webui.pid)"
echo "  kill \$(cat /tmp/snmp_monitor.pid)"
echo ""

# Open browser (if possible)
if command_exists xdg-open; then
    read -p "Open Web UI in browser? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        xdg-open http://localhost:5000
    fi
elif command_exists open; then
    read -p "Open Web UI in browser? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        open http://localhost:5000
    fi
fi

echo ""
echo "Press Ctrl+C to view logs, or exit to keep services running"
echo ""




