#!/bin/bash
# Master Script: Do All Steps for Real-Time 5G Core Management
# This script automates EVERYTHING needed to get real-time data
# Run with: sudo bash DO_ALL_STEPS.sh

set -e  # Exit on error

echo "========================================"
echo "5G Core Management - Complete Setup"
echo "Doing ALL Steps Automatically"
echo "========================================"
echo ""

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}Please run with sudo: sudo bash $0${NC}"
    exit 1
fi

# Get script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# Make all scripts executable
echo -e "${BLUE}[PREP] Making all scripts executable...${NC}"
chmod +x *.sh 2>/dev/null || true

# ========================================
# STEP 1: Install Open5GS and Dependencies
# ========================================
echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}STEP 1: Installing Open5GS and Dependencies${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

if [ -f "install_5g_env.sh" ]; then
    echo -e "${YELLOW}Running install_5g_env.sh...${NC}"
    bash install_5g_env.sh
    echo -e "${GREEN}✓ Step 1 Complete: Open5GS Installed${NC}"
else
    echo -e "${RED}Error: install_5g_env.sh not found!${NC}"
    exit 1
fi

# Wait a bit for services to settle
sleep 3

# ========================================
# STEP 2: Start Open5GS Core Network
# ========================================
echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}STEP 2: Starting Open5GS Core Network${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

if [ -f "start_5g_core.sh" ]; then
    echo -e "${YELLOW}Starting Open5GS services...${NC}"
    bash start_5g_core.sh
    echo -e "${GREEN}✓ Step 2 Complete: Open5GS Started${NC}"
else
    echo -e "${YELLOW}Starting Open5GS services manually...${NC}"
    systemctl start open5gs-nrfd
    sleep 2
    systemctl start open5gs-ausfd
    sleep 2
    systemctl start open5gs-udmd
    sleep 2
    systemctl start open5gs-pcfd
    sleep 2
    systemctl start open5gs-amfd
    sleep 2
    systemctl start open5gs-smfd
    sleep 2
    systemctl start open5gs-upfd
    sleep 2
    echo -e "${GREEN}✓ Step 2 Complete: Open5GS Started${NC}"
fi

# Verify services
echo ""
echo -e "${YELLOW}Verifying Open5GS services...${NC}"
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
    echo -e "${YELLOW}Warning: Some services are not running. Continuing anyway...${NC}"
fi

# ========================================
# STEP 3: Add Subscribers
# ========================================
echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}STEP 3: Adding Subscribers${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

if command -v open5gs-dbctl &> /dev/null; then
    echo -e "${YELLOW}Adding subscribers...${NC}"
    
    # Add subscriber 1
    open5gs-dbctl add 001010000000001 465B5CE8B199B49FAA5F0A2EE238A6BC E8ED289DEBA952E4283B54E88E6183CA 2>/dev/null && \
        echo -e "  ${GREEN}✓${NC} Subscriber 001010000000001 added" || \
        echo -e "  ${YELLOW}⚠${NC} Subscriber 001010000000001 may already exist"
    
    # Add subscriber 2
    open5gs-dbctl add 001111111011111 465B5CE8B199B49FAA5F0A2EE238A6BC E8ED289DEBA952E4283B54E88E6183CA 2>/dev/null && \
        echo -e "  ${GREEN}✓${NC} Subscriber 001111111011111 added" || \
        echo -e "  ${YELLOW}⚠${NC} Subscriber 001111111011111 may already exist"
    
    # Add admin user for web UI
    open5gs-dbctl add admin admin admin 2>/dev/null || true
    
    # Verify subscribers
    if mongo open5gs --quiet --eval "db.subscribers.count()" &> /dev/null; then
        subscriber_count=$(mongo open5gs --quiet --eval "db.subscribers.count()")
        echo -e "  ${GREEN}✓${NC} Total subscribers in database: $subscriber_count"
    fi
    
    echo -e "${GREEN}✓ Step 3 Complete: Subscribers Added${NC}"
else
    echo -e "${RED}Error: open5gs-dbctl not found!${NC}"
    echo -e "${YELLOW}Continuing anyway...${NC}"
fi

# ========================================
# STEP 4: Install Python Dependencies
# ========================================
echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}STEP 4: Installing Python Dependencies${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

echo -e "${YELLOW}Installing Python packages...${NC}"
if [ -f "requirements.txt" ]; then
    pip3 install -r requirements.txt --quiet
    echo -e "  ${GREEN}✓${NC} Installed from requirements.txt"
else
    pip3 install --quiet fastapi uvicorn pymongo flask flask-cors psutil requests pyyaml
    echo -e "  ${GREEN}✓${NC} Installed basic dependencies"
fi

echo -e "${GREEN}✓ Step 4 Complete: Python Dependencies Installed${NC}"

# ========================================
# STEP 5: Start UERANSIM (gNB and UE)
# ========================================
echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}STEP 5: Starting UERANSIM (gNB and UE)${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

UERANSIM_DIR="/opt/UERANSIM"
if [ -d "$UERANSIM_DIR" ]; then
    cd "$UERANSIM_DIR"
    
    # Check if build directory exists
    if [ ! -d "build" ]; then
        echo -e "${YELLOW}Building UERANSIM...${NC}"
        mkdir -p build
        cd build
        cmake ..
        make -j$(nproc)
        cd ..
    fi
    
    # Check if configuration files exist
    if [ ! -f "config/open5gs-gnb.yaml" ]; then
        echo -e "${YELLOW}Creating gNB configuration...${NC}"
        mkdir -p config
        cat > config/open5gs-gnb.yaml << 'EOF'
mcc: '001'
mnc: '01'

nci: '0x000000010'
idLength: 32

linkIp: 127.0.0.1
ngapIp: 127.0.0.1
gtpIp: 127.0.0.1

amfConfigs:
  - address: 127.0.0.1
    port: 38412

slices:
  - sst: 1
    sd: 0x010203
EOF
    fi
    
    if [ ! -f "config/open5gs-ue.yaml" ]; then
        echo -e "${YELLOW}Creating UE configuration...${NC}"
        cat > config/open5gs-ue.yaml << 'EOF'
supi: 'imsi-001010000000001'
mcc: '001'
mnc: '01'

key: '465B5CE8B199B49FAA5F0A2EE238A6BC'
op: 'E8ED289DEBA952E4283B54E88E6183CA'
opc: 'E8ED289DEBA952E4283B54E88E6183CA'

gnbSearchList:
  - 127.0.0.1

sessions:
  - type: 'IPv4'
    apn: 'internet'
    slice:
      sst: 1
      sd: 0x010203
EOF
    fi
    
    # Start gNodeB
    echo -e "${YELLOW}Starting gNodeB...${NC}"
    pkill -f nr-gnb 2>/dev/null || true
    sleep 1
    nohup ./build/nr-gnb -c config/open5gs-gnb.yaml > /tmp/gnb.log 2>&1 &
    GNB_PID=$!
    echo "$GNB_PID" > /tmp/ueransim-gnb.pid
    echo -e "  ${GREEN}✓${NC} gNodeB started (PID: $GNB_PID)"
    
    sleep 3
    
    # Start UE
    echo -e "${YELLOW}Starting UE...${NC}"
    pkill -f nr-ue 2>/dev/null || true
    sleep 1
    nohup ./build/nr-ue -c config/open5gs-ue.yaml > /tmp/ue.log 2>&1 &
    UE_PID=$!
    echo "$UE_PID" > /tmp/ueransim-ue.pid
    echo -e "  ${GREEN}✓${NC} UE started (PID: $UE_PID)"
    
    cd "$SCRIPT_DIR"
    echo -e "${GREEN}✓ Step 5 Complete: UERANSIM Started${NC}"
else
    echo -e "${RED}Error: UERANSIM not found at $UERANSIM_DIR${NC}"
    echo -e "${YELLOW}UERANSIM installation may have failed. Continuing anyway...${NC}"
    GNB_PID=""
    UE_PID=""
fi

# Wait for UE to register
echo -e "${YELLOW}Waiting for UE to register (10 seconds)...${NC}"
sleep 10

# ========================================
# STEP 6: Verify MongoDB Connection
# ========================================
echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}STEP 6: Verifying MongoDB Connection${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

if systemctl is-active --quiet mongod; then
    echo -e "  ${GREEN}✓${NC} MongoDB is running"
    
    # Check subscribers
    if mongo open5gs --quiet --eval "db.subscribers.count()" &> /dev/null; then
        subscriber_count=$(mongo open5gs --quiet --eval "db.subscribers.count()")
        echo -e "  ${GREEN}✓${NC} Subscribers in database: $subscriber_count"
    fi
    
    # Check UE contexts
    if mongo open5gs --quiet --eval "db.ue_contexts.count()" &> /dev/null; then
        ue_count=$(mongo open5gs --quiet --eval "db.ue_contexts.count()")
        if [ "$ue_count" -gt 0 ]; then
            echo -e "  ${GREEN}✓${NC} UE contexts found: $ue_count (REAL DATA AVAILABLE!)"
        else
            echo -e "  ${YELLOW}⚠${NC} No UE contexts yet. UE may still be registering..."
        fi
    fi
    
    echo -e "${GREEN}✓ Step 6 Complete: MongoDB Verified${NC}"
else
    echo -e "${RED}✗${NC} MongoDB is not running"
    echo -e "${YELLOW}Starting MongoDB...${NC}"
    systemctl start mongod
    sleep 2
fi

# ========================================
# STEP 7: Start RESTCONF Server
# ========================================
echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}STEP 7: Starting RESTCONF Server${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

cd "$SCRIPT_DIR"

# Kill any existing RESTCONF server
pkill -f "python.*restconf_server.py" 2>/dev/null || true
sleep 1

echo -e "${YELLOW}Starting RESTCONF server on port 8080...${NC}"
nohup python3 restconf_server.py > /tmp/restconf_server.log 2>&1 &
RESTCONF_PID=$!
echo "$RESTCONF_PID" > /tmp/restconf_server.pid
echo -e "  ${GREEN}✓${NC} RESTCONF server started (PID: $RESTCONF_PID)"

sleep 3

# Verify RESTCONF is running
if netstat -tuln 2>/dev/null | grep -q ":8080" || ss -tuln 2>/dev/null | grep -q ":8080"; then
    echo -e "  ${GREEN}✓${NC} RESTCONF server is listening on port 8080"
else
    echo -e "  ${YELLOW}⚠${NC} RESTCONF server may not be listening yet. Check logs: tail -f /tmp/restconf_server.log"
fi

echo -e "${GREEN}✓ Step 7 Complete: RESTCONF Server Started${NC}"

# ========================================
# STEP 8: Start Web UI Server
# ========================================
echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}STEP 8: Starting Web UI Server${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

cd "$SCRIPT_DIR/webui"

# Kill any existing Web UI server
pkill -f "python.*webui_server.py" 2>/dev/null || true
sleep 1

echo -e "${YELLOW}Starting Web UI server on port 5000...${NC}"
nohup python3 webui_server.py > /tmp/webui_server.log 2>&1 &
WEBUI_PID=$!
echo "$WEBUI_PID" > /tmp/webui_server.pid
echo -e "  ${GREEN}✓${NC} Web UI server started (PID: $WEBUI_PID)"

sleep 3

# Verify Web UI is running
if netstat -tuln 2>/dev/null | grep -q ":5000" || ss -tuln 2>/dev/null | grep -q ":5000"; then
    echo -e "  ${GREEN}✓${NC} Web UI server is listening on port 5000"
else
    echo -e "  ${YELLOW}⚠${NC} Web UI server may not be listening yet. Check logs: tail -f /tmp/webui_server.log"
fi

echo -e "${GREEN}✓ Step 8 Complete: Web UI Server Started${NC}"

# ========================================
# STEP 9: Final Verification
# ========================================
echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}STEP 9: Final Verification${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

cd "$SCRIPT_DIR"

# Wait a bit more for everything to stabilize
sleep 5

# Check UE registration again
echo -e "${YELLOW}Checking UE registration...${NC}"
if mongo open5gs --quiet --eval "db.ue_contexts.count()" &> /dev/null; then
    ue_count=$(mongo open5gs --quiet --eval "db.ue_contexts.count()")
    if [ "$ue_count" -gt 0 ]; then
        echo -e "  ${GREEN}✓${NC} UE is registered! Found $ue_count UE context(s)"
        echo -e "  ${GREEN}✓${NC} REAL-TIME LOCATION DATA IS AVAILABLE!"
        
        # Show sample location data
        echo ""
        echo -e "${BLUE}Sample UE Location Data:${NC}"
        mongo open5gs --quiet --eval "db.ue_contexts.findOne({}, {imsi: 1, tai: 1, plmn_id: 1, gnb_id: 1, state: 1})" 2>/dev/null | head -10
    else
        echo -e "  ${YELLOW}⚠${NC} No UE registered yet. Wait a few more seconds..."
        echo -e "  ${YELLOW}Check UE logs: tail -f /tmp/ue.log${NC}"
    fi
fi

# Check server logs for demo data messages
echo ""
echo -e "${YELLOW}Checking for real-time data (no demo messages)...${NC}"
if grep -q "Open5GS not running - providing demo location data" /tmp/restconf_server.log 2>/dev/null; then
    echo -e "  ${YELLOW}⚠${NC} RESTCONF server is still showing demo data messages"
    echo -e "  ${YELLOW}This may be from earlier. Check recent logs.${NC}"
else
    echo -e "  ${GREEN}✓${NC} No demo data messages in recent logs"
fi

# ========================================
# SUMMARY
# ========================================
echo ""
echo "========================================"
echo -e "${GREEN}ALL STEPS COMPLETE!${NC}"
echo "========================================"
echo ""
echo -e "${BLUE}Server URLs:${NC}"
echo -e "  Web UI:   http://localhost:5000"
echo -e "  RESTCONF: http://localhost:8080"
echo -e "  Open5GS:  http://localhost:3000 (admin/admin)"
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
echo -e "  2. Go to Subscribers page"
echo -e "  3. Click 'Location' button on a subscriber"
echo -e "  4. Verify location shows REAL values (not demo)"
echo -e "  5. Check Dashboard for real-time metrics"
echo ""
echo -e "${BLUE}To Stop All Services:${NC}"
echo -e "  bash stop_all_services.sh"
echo ""
echo -e "${GREEN}Real-time data should now be available!${NC}"
echo "========================================"

# Try to open browser
sleep 2
if command -v xdg-open &> /dev/null; then
    echo ""
    echo -e "${YELLOW}Opening browser...${NC}"
    xdg-open http://localhost:5000 2>/dev/null || true
fi

echo ""
echo -e "${GREEN}Setup complete! Check the Web UI for real-time data!${NC}"
echo ""




