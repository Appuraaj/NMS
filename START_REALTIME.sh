#!/bin/bash
# Quick Start Script for Real-Time 5G Core Management
# This script starts everything needed for real-time data
# Run with: bash START_REALTIME.sh

set -e

echo "========================================"
echo "Starting Real-Time 5G Core Management"
echo "========================================"
echo ""

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

# Get script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# Step 1: Start Open5GS
echo -e "${GREEN}[1/5] Starting Open5GS Core Network...${NC}"
if [ -f "start_5g_core.sh" ]; then
    sudo bash start_5g_core.sh
else
    echo -e "${YELLOW}Starting Open5GS services manually...${NC}"
    sudo systemctl start open5gs-nrfd
    sudo systemctl start open5gs-amfd
    sudo systemctl start open5gs-smfd
    sudo systemctl start open5gs-upfd
    sudo systemctl start open5gs-ausfd
    sudo systemctl start open5gs-udmd
    sudo systemctl start open5gs-pcfd
fi

sleep 3

# Step 2: Verify Open5GS is Running
echo -e "${GREEN}[2/5] Verifying Open5GS Services...${NC}"
services=("open5gs-nrfd" "open5gs-amfd" "open5gs-smfd" "open5gs-upfd")
for service in "${services[@]}"; do
    if systemctl is-active --quiet $service; then
        echo -e "  ${GREEN}✓${NC} $service is running"
    else
        echo -e "  ${RED}✗${NC} $service is NOT running"
    fi
done

# Step 3: Start UERANSIM
echo -e "${GREEN}[3/5] Starting UERANSIM (gNB and UE)...${NC}"
UERANSIM_DIR="/opt/UERANSIM"
if [ -d "$UERANSIM_DIR" ]; then
    cd "$UERANSIM_DIR"
    
    # Start gNodeB
    echo -e "  ${YELLOW}Starting gNodeB...${NC}"
    nohup ./build/nr-gnb -c config/open5gs-gnb.yaml > /tmp/gnb.log 2>&1 &
    GNB_PID=$!
    echo "$GNB_PID" > /tmp/ueransim-gnb.pid
    echo -e "  ${GREEN}✓${NC} gNodeB started (PID: $GNB_PID)"
    
    sleep 3
    
    # Start UE
    echo -e "  ${YELLOW}Starting UE...${NC}"
    nohup ./build/nr-ue -c config/open5gs-ue.yaml > /tmp/ue.log 2>&1 &
    UE_PID=$!
    echo "$UE_PID" > /tmp/ueransim-ue.pid
    echo -e "  ${GREEN}✓${NC} UE started (PID: $UE_PID)"
    
    cd "$SCRIPT_DIR"
else
    echo -e "  ${RED}✗${NC} UERANSIM not found at $UERANSIM_DIR"
fi

# Step 4: Start RESTCONF Server
echo -e "${GREEN}[4/5] Starting RESTCONF Server...${NC}"
cd "$SCRIPT_DIR"
nohup python3 restconf_server.py > /tmp/restconf_server.log 2>&1 &
RESTCONF_PID=$!
echo "$RESTCONF_PID" > /tmp/restconf_server.pid
echo -e "  ${GREEN}✓${NC} RESTCONF server started (PID: $RESTCONF_PID)"

sleep 3

# Step 5: Start Web UI Server
echo -e "${GREEN}[5/5] Starting Web UI Server...${NC}"
cd "$SCRIPT_DIR/webui"
nohup python3 webui_server.py > /tmp/webui_server.log 2>&1 &
WEBUI_PID=$!
echo "$WEBUI_PID" > /tmp/webui_server.pid
echo -e "  ${GREEN}✓${NC} Web UI server started (PID: $WEBUI_PID)"

cd "$SCRIPT_DIR"

# Wait for everything to start
sleep 5

# Verify everything is running
echo ""
echo -e "${GREEN}Verifying Services...${NC}"

# Check RESTCONF
if netstat -tuln | grep -q ":8080"; then
    echo -e "  ${GREEN}✓${NC} RESTCONF server is running on port 8080"
else
    echo -e "  ${RED}✗${NC} RESTCONF server is NOT running"
fi

# Check Web UI
if netstat -tuln | grep -q ":5000"; then
    echo -e "  ${GREEN}✓${NC} Web UI server is running on port 5000"
else
    echo -e "  ${RED}✗${NC} Web UI server is NOT running"
fi

# Check UE registration
echo ""
echo -e "${GREEN}Checking UE Registration...${NC}"
sleep 5
if mongo open5gs --quiet --eval "db.ue_contexts.count()" &> /dev/null; then
    ue_count=$(mongo open5gs --quiet --eval "db.ue_contexts.count()")
    if [ "$ue_count" -gt 0 ]; then
        echo -e "  ${GREEN}✓${NC} UE is registered! Found $ue_count UE context(s)"
        echo -e "  ${GREEN}✓${NC} Real-time location data is available!"
    else
        echo -e "  ${YELLOW}⚠${NC} No UE registered yet. Wait a few seconds..."
        echo -e "  ${YELLOW}Check UE logs: tail -f /tmp/ue.log${NC}"
    fi
fi

echo ""
echo "========================================"
echo -e "${GREEN}Real-Time 5G Core Management Started!${NC}"
echo "========================================"
echo ""
echo -e "${BLUE}Access Points:${NC}"
echo -e "  Web UI:   http://localhost:5000"
echo -e "  RESTCONF: http://localhost:8080"
echo ""
echo -e "${BLUE}Process IDs:${NC}"
echo -e "  RESTCONF: $RESTCONF_PID"
echo -e "  Web UI:   $WEBUI_PID"
if [ -n "$GNB_PID" ]; then
    echo -e "  gNodeB:   $GNB_PID"
fi
if [ -n "$UE_PID" ]; then
    echo -e "  UE:       $UE_PID"
fi
echo ""
echo -e "${BLUE}Log Files:${NC}"
echo -e "  RESTCONF: tail -f /tmp/restconf_server.log"
echo -e "  Web UI:   tail -f /tmp/webui_server.log"
echo -e "  gNodeB:   tail -f /tmp/gnb.log"
echo -e "  UE:       tail -f /tmp/ue.log"
echo ""
echo -e "${BLUE}Next Steps:${NC}"
echo -e "  1. Open browser: http://localhost:5000"
echo -e "  2. Check Dashboard for real-time metrics"
echo -e "  3. Check Subscribers - location should show REAL values"
echo -e "  4. Verify no 'demo location data' messages in logs"
echo ""
echo -e "${GREEN}Real-time data is now available!${NC}"
echo "========================================"

# Open browser
sleep 2
if command -v xdg-open &> /dev/null; then
    xdg-open http://localhost:5000 2>/dev/null || true
fi




