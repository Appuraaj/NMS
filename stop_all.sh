#!/bin/bash

# Script to stop all 5G Core Management services

echo "=========================================="
echo "Stopping 5G Core Management Services"
echo "=========================================="
echo ""

# Stop RESTCONF server
if [ -f /tmp/restconf.pid ]; then
    PID=$(cat /tmp/restconf.pid)
    if kill -0 $PID 2>/dev/null; then
        kill $PID
        echo "✓ Stopped RESTCONF server (PID: $PID)"
    fi
    rm -f /tmp/restconf.pid
fi

# Stop Web UI
if [ -f /tmp/webui.pid ]; then
    PID=$(cat /tmp/webui.pid)
    if kill -0 $PID 2>/dev/null; then
        kill $PID
        echo "✓ Stopped Web UI (PID: $PID)"
    fi
    rm -f /tmp/webui.pid
fi

# Stop SNMP Monitor
if [ -f /tmp/snmp_monitor.pid ]; then
    PID=$(cat /tmp/snmp_monitor.pid)
    if kill -0 $PID 2>/dev/null; then
        kill $PID
        echo "✓ Stopped SNMP monitor (PID: $PID)"
    fi
    rm -f /tmp/snmp_monitor.pid
fi

# Stop UERANSIM
if [ -f /tmp/gnb.pid ]; then
    PID=$(cat /tmp/gnb.pid)
    if kill -0 $PID 2>/dev/null; then
        kill $PID
        echo "✓ Stopped gNodeB (PID: $PID)"
    fi
    rm -f /tmp/gnb.pid
fi

if [ -f /tmp/ue.pid ]; then
    PID=$(cat /tmp/ue.pid)
    if kill -0 $PID 2>/dev/null; then
        kill $PID
        echo "✓ Stopped UE (PID: $PID)"
    fi
    rm -f /tmp/ue.pid
fi

# Stop 5G Core services (if running as root)
if [ "$EUID" -eq 0 ]; then
    echo ""
    echo "Stopping 5G Core services..."
    systemctl stop open5gs-upfd 2>/dev/null && echo "✓ Stopped UPF"
    systemctl stop open5gs-smfd 2>/dev/null && echo "✓ Stopped SMF"
    systemctl stop open5gs-amfd 2>/dev/null && echo "✓ Stopped AMF"
    systemctl stop open5gs-pcfd 2>/dev/null && echo "✓ Stopped PCF"
    systemctl stop open5gs-udmd 2>/dev/null && echo "✓ Stopped UDM"
    systemctl stop open5gs-ausfd 2>/dev/null && echo "✓ Stopped AUSF"
    systemctl stop open5gs-nrfd 2>/dev/null && echo "✓ Stopped NRF"
fi

# Kill any remaining processes
pkill -f "restconf_server.py" 2>/dev/null
pkill -f "webui_server.py" 2>/dev/null
pkill -f "snmp_monitor.py" 2>/dev/null
pkill -f "nr-gnb" 2>/dev/null
pkill -f "nr-ue" 2>/dev/null

echo ""
echo "=========================================="
echo "All services stopped!"
echo "=========================================="




