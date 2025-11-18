#!/bin/bash
# Stop all 5G Core Management services
# Run with: bash stop_all_services.sh

echo "========================================"
echo "Stopping 5G Core Management Services"
echo "========================================"
echo ""

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Stop RESTCONF server
if [ -f "/tmp/restconf_server.pid" ]; then
    RESTCONF_PID=$(cat /tmp/restconf_server.pid)
    if kill -0 $RESTCONF_PID 2>/dev/null; then
        echo -e "${YELLOW}Stopping RESTCONF server (PID: $RESTCONF_PID)...${NC}"
        kill $RESTCONF_PID
        rm /tmp/restconf_server.pid
        echo -e "${GREEN}✓${NC} RESTCONF server stopped"
    fi
fi

# Stop Web UI server
if [ -f "/tmp/webui_server.pid" ]; then
    WEBUI_PID=$(cat /tmp/webui_server.pid)
    if kill -0 $WEBUI_PID 2>/dev/null; then
        echo -e "${YELLOW}Stopping Web UI server (PID: $WEBUI_PID)...${NC}"
        kill $WEBUI_PID
        rm /tmp/webui_server.pid
        echo -e "${GREEN}✓${NC} Web UI server stopped"
    fi
fi

# Stop UERANSIM
if [ -f "/tmp/ueransim-gnb.pid" ]; then
    GNB_PID=$(cat /tmp/ueransim-gnb.pid)
    if kill -0 $GNB_PID 2>/dev/null; then
        echo -e "${YELLOW}Stopping gNodeB (PID: $GNB_PID)...${NC}"
        kill $GNB_PID
        rm /tmp/ueransim-gnb.pid
        echo -e "${GREEN}✓${NC} gNodeB stopped"
    fi
fi

if [ -f "/tmp/ueransim-ue.pid" ]; then
    UE_PID=$(cat /tmp/ueransim-ue.pid)
    if kill -0 $UE_PID 2>/dev/null; then
        echo -e "${YELLOW}Stopping UE (PID: $UE_PID)...${NC}"
        kill $UE_PID
        rm /tmp/ueransim-ue.pid
        echo -e "${GREEN}✓${NC} UE stopped"
    fi
fi

# Stop Open5GS services (optional)
read -p "Stop Open5GS services? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}Stopping Open5GS services...${NC}"
    sudo systemctl stop open5gs-upfd
    sudo systemctl stop open5gs-smfd
    sudo systemctl stop open5gs-amfd
    sudo systemctl stop open5gs-pcfd
    sudo systemctl stop open5gs-udmd
    sudo systemctl stop open5gs-ausfd
    sudo systemctl stop open5gs-nrfd
    echo -e "${GREEN}✓${NC} Open5GS services stopped"
fi

echo ""
echo -e "${GREEN}All services stopped!${NC}"
echo "========================================"




