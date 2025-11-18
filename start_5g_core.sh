#!/bin/bash

# Script to start all Open5GS 5G Core components
# Run with: sudo bash start_5g_core.sh

set -e

echo "=========================================="
echo "Starting Open5GS 5G Core Network"
echo "=========================================="

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "Please run as root (sudo)"
    exit 1
fi

# Create necessary directories
mkdir -p /var/run/open5gs
mkdir -p /var/log/open5gs

# Copy configuration files if they exist
if [ -d "configs" ]; then
    echo "Copying configuration files..."
    cp -f configs/*.yaml /etc/open5gs/ 2>/dev/null || true
fi

# Start MongoDB if not running
if ! systemctl is-active --quiet mongod; then
    echo "Starting MongoDB..."
    systemctl start mongod
    sleep 2
fi

# Start Open5GS components in order
echo "Starting NRF..."
systemctl start open5gs-nrfd
sleep 2

echo "Starting AUSF..."
systemctl start open5gs-ausfd
sleep 2

echo "Starting UDM..."
systemctl start open5gs-udmd
sleep 2

echo "Starting PCF..."
systemctl start open5gs-pcfd
sleep 2

echo "Starting AMF..."
systemctl start open5gs-amfd
sleep 2

echo "Starting SMF..."
systemctl start open5gs-smfd
sleep 2

echo "Starting UPF..."
systemctl start open5gs-upfd
sleep 2

# Check status
echo ""
echo "=========================================="
echo "Component Status:"
echo "=========================================="
systemctl status open5gs-nrfd --no-pager -l | grep -E "(Active|Main PID)" || true
systemctl status open5gs-amfd --no-pager -l | grep -E "(Active|Main PID)" || true
systemctl status open5gs-smfd --no-pager -l | grep -E "(Active|Main PID)" || true
systemctl status open5gs-upfd --no-pager -l | grep -E "(Active|Main PID)" || true

echo ""
echo "=========================================="
echo "5G Core Network Started!"
echo "=========================================="
echo "Web UI: http://localhost:3000 (admin/admin)"
echo "NRF:    http://127.0.0.10:7777"
echo "AMF:    http://127.0.0.5:7777"
echo "SMF:    http://127.0.0.4:7777"
echo "UPF:    http://127.0.0.7:7777"
echo "=========================================="




