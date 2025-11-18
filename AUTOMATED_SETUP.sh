#!/bin/bash
# Automated Setup Script for Real-Time 5G Core Management on Ubuntu
# This script automates the entire setup process
# Run with: sudo bash AUTOMATED_SETUP.sh

set -e

echo "========================================"
echo "Automated Setup for Real-Time 5G Core"
echo "========================================"
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "Please run with sudo: sudo bash $0"
    exit 1
fi

# Get script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# Step 1: Install Open5GS
echo "[1/6] Installing Open5GS..."
if [ -f "install_5g_env.sh" ]; then
    bash install_5g_env.sh
else
    echo "Error: install_5g_env.sh not found!"
    exit 1
fi

# Step 2: Start Open5GS
echo "[2/6] Starting Open5GS..."
if [ -f "start_5g_core.sh" ]; then
    bash start_5g_core.sh
else
    systemctl start open5gs-nrfd open5gs-amfd open5gs-smfd open5gs-upfd
fi

sleep 5

# Step 3: Add Subscribers
echo "[3/6] Adding Subscribers..."
open5gs-dbctl add 001010000000001 465B5CE8B199B49FAA5F0A2EE238A6BC E8ED289DEBA952E4283B54E88E6183CA 2>/dev/null || true
open5gs-dbctl add 001111111011111 465B5CE8B199B49FAA5F0A2EE238A6BC E8ED289DEBA952E4283B54E88E6183CA 2>/dev/null || true

# Step 4: Install Python Dependencies
echo "[4/6] Installing Python Dependencies..."
pip3 install -r requirements.txt 2>/dev/null || pip3 install fastapi uvicorn pymongo flask flask-cors psutil requests pyyaml

# Step 5: Start UERANSIM
echo "[5/6] Starting UERANSIM..."
UERANSIM_DIR="/opt/UERANSIM"
if [ -d "$UERANSIM_DIR" ]; then
    cd "$UERANSIM_DIR"
    nohup ./build/nr-gnb -c config/open5gs-gnb.yaml > /tmp/gnb.log 2>&1 &
    sleep 3
    nohup ./build/nr-ue -c config/open5gs-ue.yaml > /tmp/ue.log 2>&1 &
    cd "$SCRIPT_DIR"
fi

# Step 6: Start RESTCONF and Web UI
echo "[6/6] Starting RESTCONF and Web UI Servers..."
cd "$SCRIPT_DIR"
nohup python3 restconf_server.py > /tmp/restconf_server.log 2>&1 &
sleep 3
cd webui
nohup python3 webui_server.py > /tmp/webui_server.log 2>&1 &

echo ""
echo "========================================"
echo "Setup Complete!"
echo "========================================"
echo "Web UI: http://localhost:5000"
echo "RESTCONF: http://localhost:8080"
echo ""
echo "Wait 10 seconds for UE to register, then check location for REAL data!"
echo "========================================"




