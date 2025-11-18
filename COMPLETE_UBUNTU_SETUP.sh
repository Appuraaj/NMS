#!/bin/bash
# Complete Ubuntu Setup Script for Real-Time 5G Core Management
# This script sets up everything needed for real-time data from Open5GS
# Run with: sudo bash COMPLETE_UBUNTU_SETUP.sh

set -e  # Exit on error

echo "========================================"
echo "Complete Ubuntu Setup for Real-Time Data"
echo "========================================"
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Check if running as root for certain operations
NEED_ROOT=false
if [ "$EUID" -ne 0 ]; then 
    echo -e "${YELLOW}Note: Some operations require sudo access${NC}"
    NEED_ROOT=true
fi

# Get script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

echo -e "${BLUE}Project directory: $SCRIPT_DIR${NC}"
echo ""

# Step 1: Install Open5GS and Dependencies
echo -e "${GREEN}[1/8] Installing Open5GS and Dependencies...${NC}"
if [ -f "install_5g_env.sh" ]; then
    chmod +x install_5g_env.sh
    if [ "$NEED_ROOT" = true ]; then
        echo -e "${YELLOW}Please run with sudo: sudo bash $0${NC}"
        exit 1
    fi
    bash install_5g_env.sh
else
    echo -e "${RED}Error: install_5g_env.sh not found!${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}[2/8] Starting Open5GS Core Network...${NC}"
if [ -f "start_5g_core.sh" ]; then
    chmod +x start_5g_core.sh
    bash start_5g_core.sh
else
    echo -e "${YELLOW}Warning: start_5g_core.sh not found, starting services manually...${NC}"
    systemctl start open5gs-nrfd
    systemctl start open5gs-amfd
    systemctl start open5gs-smfd
    systemctl start open5gs-upfd
    systemctl start open5gs-ausfd
    systemctl start open5gs-udmd
    systemctl start open5gs-pcfd
fi

# Wait for services to start
echo -e "${YELLOW}Waiting for services to start...${NC}"
sleep 5

# Step 3: Verify Open5GS is Running
echo -e "${GREEN}[3/8] Verifying Open5GS Services...${NC}"
services=("open5gs-nrfd" "open5gs-amfd" "open5gs-smfd" "open5gs-upfd")
all_running=true
for service in "${services[@]}"; do
    if systemctl is-active --quiet $service; then
        echo -e "  ${GREEN}✓${NC} $service is running"
    else
        echo -e "  ${RED}✗${NC} $service is NOT running"
        all_running=false
    fi
done

if [ "$all_running" = false ]; then
    echo -e "${YELLOW}Warning: Some services are not running. Check logs:${NC}"
    echo -e "  ${YELLOW}sudo journalctl -u open5gs-amfd -f${NC}"
fi

# Step 4: Add Subscribers
echo -e "${GREEN}[4/8] Adding Subscribers...${NC}"
if command -v open5gs-dbctl &> /dev/null; then
    # Add default subscribers
    open5gs-dbctl add 001010000000001 465B5CE8B199B49FAA5F0A2EE238A6BC E8ED289DEBA952E4283B54E88E6183CA 2>/dev/null || echo "  Subscriber 001010000000001 may already exist"
    open5gs-dbctl add 001111111011111 465B5CE8B199B49FAA5F0A2EE238A6BC E8ED289DEBA952E4283B54E88E6183CA 2>/dev/null || echo "  Subscriber 001111111011111 may already exist"
    echo -e "  ${GREEN}✓${NC} Subscribers added"
else
    echo -e "  ${YELLOW}Warning: open5gs-dbctl not found${NC}"
    echo -e "  ${YELLOW}Add subscribers manually: open5gs-dbctl add <IMSI> <KEY> <OPC>${NC}"
fi

# Step 5: Install Python Dependencies
echo -e "${GREEN}[5/8] Installing Python Dependencies...${NC}"
if [ -f "requirements.txt" ]; then
    pip3 install -r requirements.txt --user
    echo -e "  ${GREEN}✓${NC} Python dependencies installed"
else
    echo -e "  ${YELLOW}Warning: requirements.txt not found${NC}"
    echo -e "  ${YELLOW}Installing basic dependencies...${NC}"
    pip3 install --user fastapi uvicorn pymongo flask flask-cors psutil requests pyyaml
fi

# Step 6: Check MongoDB Connection
echo -e "${GREEN}[6/8] Checking MongoDB Connection...${NC}"
if systemctl is-active --quiet mongod; then
    echo -e "  ${GREEN}✓${NC} MongoDB is running"
    # Test MongoDB connection
    if mongo open5gs --quiet --eval "db.subscribers.count()" &> /dev/null; then
        subscriber_count=$(mongo open5gs --quiet --eval "db.subscribers.count()")
        echo -e "  ${GREEN}✓${NC} MongoDB connected - Found $subscriber_count subscriber(s)"
    else
        echo -e "  ${YELLOW}Warning: Could not connect to MongoDB${NC}"
    fi
else
    echo -e "  ${RED}✗${NC} MongoDB is not running"
    echo -e "  ${YELLOW}Start MongoDB: sudo systemctl start mongod${NC}"
fi

# Step 7: Start UERANSIM (gNB and UE)
echo -e "${GREEN}[7/8] Starting UERANSIM (gNB and UE)...${NC}"
UERANSIM_DIR="/opt/UERANSIM"
if [ -d "$UERANSIM_DIR" ]; then
    cd "$UERANSIM_DIR"
    
    # Check if configuration files exist
    if [ ! -f "config/open5gs-gnb.yaml" ] || [ ! -f "config/open5gs-ue.yaml" ]; then
        echo -e "  ${YELLOW}Copying configuration files...${NC}"
        if [ -f "$SCRIPT_DIR/configs/ueransim-gnb.yaml" ]; then
            cp "$SCRIPT_DIR/configs/ueransim-gnb.yaml" config/open5gs-gnb.yaml
        fi
        if [ -f "$SCRIPT_DIR/configs/ueransim-ue.yaml" ]; then
            cp "$SCRIPT_DIR/configs/ueransim-ue.yaml" config/open5gs-ue.yaml
        fi
    fi
    
    # Start gNodeB in background
    echo -e "  ${YELLOW}Starting gNodeB...${NC}"
    nohup ./build/nr-gnb -c config/open5gs-gnb.yaml > /tmp/gnb.log 2>&1 &
    GNB_PID=$!
    echo "$GNB_PID" > /tmp/ueransim-gnb.pid
    echo -e "  ${GREEN}✓${NC} gNodeB started (PID: $GNB_PID)"
    
    sleep 3
    
    # Start UE in background
    echo -e "  ${YELLOW}Starting UE...${NC}"
    nohup ./build/nr-ue -c config/open5gs-ue.yaml > /tmp/ue.log 2>&1 &
    UE_PID=$!
    echo "$UE_PID" > /tmp/ueransim-ue.pid
    echo -e "  ${GREEN}✓${NC} UE started (PID: $UE_PID)"
    
    cd "$SCRIPT_DIR"
else
    echo -e "  ${RED}✗${NC} UERANSIM not found at $UERANSIM_DIR"
    echo -e "  ${YELLOW}UERANSIM will need to be installed manually${NC}"
fi

# Step 8: Start RESTCONF and Web UI Servers
echo -e "${GREEN}[8/8] Starting RESTCONF and Web UI Servers...${NC}"
cd "$SCRIPT_DIR"

# Start RESTCONF server in background
echo -e "  ${YELLOW}Starting RESTCONF server...${NC}"
nohup python3 restconf_server.py > /tmp/restconf_server.log 2>&1 &
RESTCONF_PID=$!
echo "$RESTCONF_PID" > /tmp/restconf_server.pid
echo -e "  ${GREEN}✓${NC} RESTCONF server started (PID: $RESTCONF_PID)"

# Wait for RESTCONF to start
sleep 3

# Start Web UI server in background
echo -e "  ${YELLOW}Starting Web UI server...${NC}"
cd webui
nohup python3 webui_server.py > /tmp/webui_server.log 2>&1 &
WEBUI_PID=$!
echo "$WEBUI_PID" > /tmp/webui_server.pid
echo -e "  ${GREEN}✓${NC} Web UI server started (PID: $WEBUI_PID)"

cd "$SCRIPT_DIR"

# Wait for servers to start
sleep 3

# Verify servers are running
echo ""
echo -e "${GREEN}Verifying servers are running...${NC}"
if netstat -tuln | grep -q ":8080"; then
    echo -e "  ${GREEN}✓${NC} RESTCONF server is listening on port 8080"
else
    echo -e "  ${RED}✗${NC} RESTCONF server is NOT listening on port 8080"
    echo -e "  ${YELLOW}Check logs: tail -f /tmp/restconf_server.log${NC}"
fi

if netstat -tuln | grep -q ":5000"; then
    echo -e "  ${GREEN}✓${NC} Web UI server is listening on port 5000"
else
    echo -e "  ${RED}✗${NC} Web UI server is NOT listening on port 5000"
    echo -e "  ${YELLOW}Check logs: tail -f /tmp/webui_server.log${NC}"
fi

# Check if UE is registered
echo ""
echo -e "${GREEN}Checking UE Registration...${NC}"
sleep 5  # Wait for UE to register
if mongo open5gs --quiet --eval "db.ue_contexts.count()" &> /dev/null; then
    ue_count=$(mongo open5gs --quiet --eval "db.ue_contexts.count()")
    if [ "$ue_count" -gt 0 ]; then
        echo -e "  ${GREEN}✓${NC} UE is registered! Found $ue_count UE context(s)"
        echo -e "  ${GREEN}✓${NC} Real-time location data is now available!"
    else
        echo -e "  ${YELLOW}⚠${NC} No UE registered yet. Wait a few seconds and check again."
        echo -e "  ${YELLOW}Check UE logs: tail -f /tmp/ue.log${NC}"
    fi
else
    echo -e "  ${YELLOW}⚠${NC} Could not check UE registration status"
fi

echo ""
echo "========================================"
echo -e "${GREEN}Setup Complete!${NC}"
echo "========================================"
echo ""
echo -e "${BLUE}Server URLs:${NC}"
echo -e "  RESTCONF Server: http://localhost:8080"
echo -e "  Web UI Server:   http://localhost:5000"
echo ""
echo -e "${BLUE}Process IDs:${NC}"
echo -e "  RESTCONF Server: $RESTCONF_PID"
echo -e "  Web UI Server:   $WEBUI_PID"
if [ -n "$GNB_PID" ]; then
    echo -e "  gNodeB:          $GNB_PID"
fi
if [ -n "$UE_PID" ]; then
    echo -e "  UE:              $UE_PID"
fi
echo ""
echo -e "${BLUE}Log Files:${NC}"
echo -e "  RESTCONF: tail -f /tmp/restconf_server.log"
echo -e "  Web UI:   tail -f /tmp/webui_server.log"
if [ -n "$GNB_PID" ]; then
    echo -e "  gNodeB:   tail -f /tmp/gnb.log"
fi
if [ -n "$UE_PID" ]; then
    echo -e "  UE:       tail -f /tmp/ue.log"
fi
echo ""
echo -e "${BLUE}Next Steps:${NC}"
echo -e "  1. Open browser: http://localhost:5000"
echo -e "  2. Check Dashboard for real-time metrics"
echo -e "  3. Check Subscribers for real-time location"
echo -e "  4. Verify location shows real values (not demo)"
echo ""
echo -e "${BLUE}To Stop Servers:${NC}"
echo -e "  ./stop_all_services.sh"
echo -e "  Or: kill $RESTCONF_PID $WEBUI_PID $GNB_PID $UE_PID"
echo ""
echo -e "${GREEN}Real-time data is now available!${NC}"
echo "========================================"

# Try to open browser
sleep 2
if command -v xdg-open &> /dev/null; then
    xdg-open http://localhost:5000 2>/dev/null || true
fi




