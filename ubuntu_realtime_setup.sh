#!/bin/bash
# Complete Ubuntu Setup Script for Real-Time 5G Core Management
# This script sets up everything needed for real-time data from Open5GS

set -e  # Exit on error

echo "========================================"
echo "Ubuntu Setup for Real-Time 5G Core Data"
echo "========================================"
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Check if running as root for certain operations
if [ "$EUID" -ne 0 ]; then 
    echo -e "${YELLOW}Note: Some operations require sudo access${NC}"
fi

# Step 1: Install Open5GS and Dependencies
echo -e "${GREEN}[1/7] Installing Open5GS and Dependencies...${NC}"
if [ -f "install_5g_env.sh" ]; then
    chmod +x install_5g_env.sh
    sudo bash install_5g_env.sh
else
    echo -e "${RED}Error: install_5g_env.sh not found!${NC}"
    exit 1
fi

# Step 2: Start Open5GS Core Network
echo -e "${GREEN}[2/7] Starting Open5GS Core Network...${NC}"
if [ -f "start_5g_core.sh" ]; then
    chmod +x start_5g_core.sh
    sudo bash start_5g_core.sh
else
    echo -e "${YELLOW}Warning: start_5g_core.sh not found, starting services manually...${NC}"
    sudo systemctl start open5gs-nrfd
    sudo systemctl start open5gs-amfd
    sudo systemctl start open5gs-smfd
    sudo systemctl start open5gs-upfd
    sudo systemctl start open5gs-ausfd
    sudo systemctl start open5gs-udmd
    sudo systemctl start open5gs-pcfd
fi

# Wait for services to start
sleep 5

# Step 3: Verify Open5GS is Running
echo -e "${GREEN}[3/7] Verifying Open5GS Services...${NC}"
services=("open5gs-nrfd" "open5gs-amfd" "open5gs-smfd" "open5gs-upfd")
for service in "${services[@]}"; do
    if systemctl is-active --quiet $service; then
        echo -e "  ✅ $service is running"
    else
        echo -e "  ${RED}❌ $service is not running${NC}"
        echo -e "  ${YELLOW}Check logs: sudo journalctl -u $service -f${NC}"
    fi
done

# Step 4: Add Subscribers
echo -e "${GREEN}[4/7] Adding Subscribers...${NC}"
if command -v open5gs-dbctl &> /dev/null; then
    # Add default subscribers
    open5gs-dbctl add 001010000000001 465B5CE8B199B49FAA5F0A2EE238A6BC E8ED289DEBA952E4283B54E88E6183CA || echo "Subscriber may already exist"
    open5gs-dbctl add 001111111011111 465B5CE8B199B49FAA5F0A2EE238A6BC E8ED289DEBA952E4283B54E88E6183CA || echo "Subscriber may already exist"
    echo "  ✅ Subscribers added"
else
    echo -e "  ${YELLOW}Warning: open5gs-dbctl not found${NC}"
    echo -e "  ${YELLOW}Add subscribers manually: open5gs-dbctl add <IMSI> <KEY> <OPC>${NC}"
fi

# Step 5: Install Python Dependencies
echo -e "${GREEN}[5/7] Installing Python Dependencies...${NC}"
if [ -f "requirements.txt" ]; then
    pip3 install -r requirements.txt
    echo "  ✅ Python dependencies installed"
else
    echo -e "  ${YELLOW}Warning: requirements.txt not found${NC}"
    echo -e "  ${YELLOW}Installing basic dependencies...${NC}"
    pip3 install fastapi uvicorn pymongo flask flask-cors psutil requests pyyaml
fi

# Step 6: Check MongoDB Connection
echo -e "${GREEN}[6/7] Checking MongoDB Connection...${NC}"
if systemctl is-active --quiet mongod; then
    echo "  ✅ MongoDB is running"
    # Test MongoDB connection
    if mongo open5gs --eval "db.subscribers.count()" &> /dev/null; then
        subscriber_count=$(mongo open5gs --quiet --eval "db.subscribers.count()")
        echo "  ✅ MongoDB connected - Found $subscriber_count subscriber(s)"
    else
        echo -e "  ${YELLOW}Warning: Could not connect to MongoDB${NC}"
    fi
else
    echo -e "  ${RED}❌ MongoDB is not running${NC}"
    echo -e "  ${YELLOW}Start MongoDB: sudo systemctl start mongod${NC}"
fi

# Step 7: Start RESTCONF and Web UI Servers
echo -e "${GREEN}[7/7] Starting RESTCONF and Web UI Servers...${NC}"
echo ""
echo -e "${YELLOW}Starting servers in background...${NC}"

# Start RESTCONF server in background
cd "$(dirname "$0")"
nohup python3 restconf_server.py > restconf_server.log 2>&1 &
RESTCONF_PID=$!
echo "  ✅ RESTCONF server started (PID: $RESTCONF_PID)"

# Wait a bit for RESTCONF to start
sleep 3

# Start Web UI server in background
cd webui
nohup python3 webui_server.py > webui_server.log 2>&1 &
WEBUI_PID=$!
echo "  ✅ Web UI server started (PID: $WEBUI_PID)"

# Wait for servers to start
sleep 3

# Check if servers are running
if netstat -tuln | grep -q ":8080"; then
    echo "  ✅ RESTCONF server is listening on port 8080"
else
    echo -e "  ${RED}❌ RESTCONF server is not listening on port 8080${NC}"
    echo -e "  ${YELLOW}Check logs: tail -f restconf_server.log${NC}"
fi

if netstat -tuln | grep -q ":5000"; then
    echo "  ✅ Web UI server is listening on port 5000"
else
    echo -e "  ${RED}❌ Web UI server is not listening on port 5000${NC}"
    echo -e "  ${YELLOW}Check logs: tail -f webui/webui_server.log${NC}"
fi

echo ""
echo "========================================"
echo -e "${GREEN}Setup Complete!${NC}"
echo "========================================"
echo ""
echo "Next Steps:"
echo "  1. Start UERANSIM (gNB and UE):"
echo "     Terminal 1: cd /opt/UERANSIM/build && ./nr-gnb -c ../config/open5gs-gnb.yaml"
echo "     Terminal 2: cd /opt/UERANSIM/build && ./nr-ue -c ../config/open5gs-ue.yaml"
echo ""
echo "  2. Open Web UI:"
echo "     http://localhost:5000"
echo ""
echo "  3. Verify Real-Time Data:"
echo "     - Check location data (should show real values)"
echo "     - Check network status (components should be active)"
echo "     - Check metrics (should show real-time data)"
echo ""
echo "Server Logs:"
echo "  RESTCONF: tail -f restconf_server.log"
echo "  Web UI:   tail -f webui/webui_server.log"
echo ""
echo "To stop servers:"
echo "  kill $RESTCONF_PID $WEBUI_PID"
echo ""
echo "========================================"




