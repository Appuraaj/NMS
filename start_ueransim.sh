#!/bin/bash

# Script to start UERANSIM (gNodeB and UE)
# Run from UERANSIM directory: bash start_ueransim.sh

set -e

UERANSIM_DIR="/opt/UERANSIM"

if [ ! -d "$UERANSIM_DIR" ]; then
    echo "Error: UERANSIM not found at $UERANSIM_DIR"
    echo "Please install UERANSIM first using install_5g_env.sh"
    exit 1
fi

cd "$UERANSIM_DIR"

# Check if configuration files exist
if [ ! -f "config/open5gs-gnb.yaml" ] || [ ! -f "config/open5gs-ue.yaml" ]; then
    echo "Copying configuration files..."
    # Copy from project configs if they exist
    if [ -f "../../configs/ueransim-gnb.yaml" ]; then
        cp ../../configs/ueransim-gnb.yaml config/open5gs-gnb.yaml
    fi
    if [ -f "../../configs/ueransim-ue.yaml" ]; then
        cp ../../configs/ueransim-ue.yaml config/open5gs-ue.yaml
    fi
fi

echo "=========================================="
echo "Starting UERANSIM"
echo "=========================================="

# Start gNodeB
echo "Starting gNodeB..."
./build/nr-gnb -c config/open5gs-gnb.yaml &
GNB_PID=$!
echo "gNodeB started with PID: $GNB_PID"
sleep 3

# Start UE
echo "Starting UE..."
./build/nr-ue -c config/open5gs-ue.yaml &
UE_PID=$!
echo "UE started with PID: $UE_PID"

echo ""
echo "=========================================="
echo "UERANSIM Started!"
echo "=========================================="
echo "gNodeB PID: $GNB_PID"
echo "UE PID: $UE_PID"
echo ""
echo "To stop, run: kill $GNB_PID $UE_PID"
echo "Or use: pkill -f nr-gnb && pkill -f nr-ue"
echo "=========================================="

# Save PIDs to file
echo "$GNB_PID" > /tmp/ueransim-gnb.pid
echo "$UE_PID" > /tmp/ueransim-ue.pid




