#!/bin/bash

# Script to stop all Open5GS 5G Core components
# Run with: sudo bash stop_5g_core.sh

set -e

echo "=========================================="
echo "Stopping Open5GS 5G Core Network"
echo "=========================================="

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "Please run as root (sudo)"
    exit 1
fi

# Stop Open5GS components in reverse order
echo "Stopping UPF..."
systemctl stop open5gs-upfd || true

echo "Stopping SMF..."
systemctl stop open5gs-smfd || true

echo "Stopping AMF..."
systemctl stop open5gs-amfd || true

echo "Stopping PCF..."
systemctl stop open5gs-pcfd || true

echo "Stopping UDM..."
systemctl stop open5gs-udmd || true

echo "Stopping AUSF..."
systemctl stop open5gs-ausfd || true

echo "Stopping NRF..."
systemctl stop open5gs-nrfd || true

echo ""
echo "=========================================="
echo "5G Core Network Stopped!"
echo "=========================================="




