#!/bin/bash

# Verification script for 5G Core Management Prototype
# This script verifies that all components are properly installed and configured

echo "=========================================="
echo "5G Core Management Prototype - Verification"
echo "=========================================="

ERRORS=0
WARNINGS=0

# Check if running as root for some checks
if [ "$EUID" -ne 0 ]; then
    echo "Warning: Not running as root. Some checks may be skipped."
    ROOT_MODE=0
else
    ROOT_MODE=1
fi

# Function to check command
check_command() {
    if command -v $1 &> /dev/null; then
        echo "✓ $1 is installed"
        return 0
    else
        echo "✗ $1 is NOT installed"
        ((ERRORS++))
        return 1
    fi
}

# Function to check service
check_service() {
    if [ $ROOT_MODE -eq 1 ]; then
        if systemctl is-active --quiet $1; then
            echo "✓ $1 is running"
            return 0
        else
            echo "⚠ $1 is NOT running (this is OK if not started yet)"
            ((WARNINGS++))
            return 1
        fi
    else
        echo "⚠ Cannot check service $1 (requires root)"
        return 1
    fi
}

# Function to check file
check_file() {
    if [ -f "$1" ]; then
        echo "✓ $1 exists"
        return 0
    else
        echo "✗ $1 does NOT exist"
        ((ERRORS++))
        return 1
    fi
}

# Function to check directory
check_directory() {
    if [ -d "$1" ]; then
        echo "✓ $1 exists"
        return 0
    else
        echo "✗ $1 does NOT exist"
        ((ERRORS++))
        return 1
    fi
}

echo ""
echo "=== Checking Required Commands ==="
check_command python3
check_command pip3
check_command git
check_command cmake
check_command mongod || check_command mongosh

echo ""
echo "=== Checking Python Packages ==="
python3 -c "import ncclient" 2>/dev/null && echo "✓ ncclient installed" || (echo "✗ ncclient NOT installed" && ((ERRORS++)))
python3 -c "import fastapi" 2>/dev/null && echo "✓ fastapi installed" || (echo "✗ fastapi NOT installed" && ((ERRORS++)))
python3 -c "import pymongo" 2>/dev/null && echo "✓ pymongo installed" || (echo "✗ pymongo NOT installed" && ((ERRORS++)))
python3 -c "import pysnmp" 2>/dev/null && echo "✓ pysnmp installed" || (echo "✗ pysnmp NOT installed" && ((ERRORS++)))
python3 -c "import psutil" 2>/dev/null && echo "✓ psutil installed" || (echo "✗ psutil NOT installed" && ((ERRORS++)))

echo ""
echo "=== Checking Open5GS ==="
check_command open5gs-amfd || check_file /usr/bin/open5gs-amfd
check_command open5gs-smfd || check_file /usr/bin/open5gs-smfd
check_command open5gs-upfd || check_file /usr/bin/open5gs-upfd
check_command open5gs-nrfd || check_file /usr/bin/open5gs-nrfd
check_directory /opt/open5gs || check_directory /usr/share/open5gs

echo ""
echo "=== Checking UERANSIM ==="
check_directory /opt/UERANSIM
check_file /opt/UERANSIM/build/nr-gnb
check_file /opt/UERANSIM/build/nr-ue

echo ""
echo "=== Checking Configuration Files ==="
check_file configs/amf.yaml
check_file configs/smf.yaml
check_file configs/upf.yaml
check_file configs/nrf.yaml
check_file configs/ueransim-gnb.yaml
check_file configs/ueransim-ue.yaml

echo ""
echo "=== Checking Project Files ==="
check_file install_5g_env.sh
check_file start_5g_core.sh
check_file stop_5g_core.sh
check_file start_ueransim.sh
check_file open5gs-config.yang
check_file netconf_client.py
check_file restconf_server.py
check_file snmp_monitor.py
check_file prometheus.yml
check_file grafana_dashboard.json

echo ""
echo "=== Checking Services ==="
if [ $ROOT_MODE -eq 1 ]; then
    check_service mongod
    check_service snmpd
    check_service open5gs-nrfd
    check_service open5gs-amfd
    check_service open5gs-smfd
    check_service open5gs-upfd
fi

echo ""
echo "=== Checking Directories ==="
if [ $ROOT_MODE -eq 1 ]; then
    check_directory /etc/open5gs
    check_directory /var/log/open5gs
    check_directory /var/run/open5gs
    check_directory /opt/open5gs-monitor
fi

echo ""
echo "=== Checking SNMP Scripts ==="
if [ $ROOT_MODE -eq 1 ]; then
    check_file /opt/open5gs-monitor/snmp_amf.sh
    check_file /opt/open5gs-monitor/snmp_smf.sh
    check_file /opt/open5gs-monitor/snmp_upf.sh
else
    check_file snmp_scripts/snmp_amf.sh
    check_file snmp_scripts/snmp_smf.sh
    check_file snmp_scripts/snmp_upf.sh
fi

echo ""
echo "=========================================="
echo "Verification Complete"
echo "=========================================="
echo "Errors: $ERRORS"
echo "Warnings: $WARNINGS"

if [ $ERRORS -eq 0 ]; then
    echo ""
    echo "✓ All critical components are installed!"
    if [ $WARNINGS -gt 0 ]; then
        echo "⚠ Some services are not running (this is OK if you haven't started them yet)"
    fi
    exit 0
else
    echo ""
    echo "✗ Some components are missing. Please run install_5g_env.sh"
    exit 1
fi




