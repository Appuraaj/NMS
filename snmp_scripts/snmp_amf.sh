#!/bin/bash
# SNMP script for AMF metrics
# This script is called by snmpd via the extend directive

# Get active UE count from MongoDB
ACTIVE_UES=$(mongo open5gs --quiet --eval "db.subscribers.countDocuments({})" 2>/dev/null || echo "0")

# Get CPU usage for AMF process
CPU_USAGE=$(ps aux | grep open5gs-amfd | grep -v grep | awk '{print $3}' | head -1)
if [ -z "$CPU_USAGE" ]; then
    CPU_USAGE="0.0"
fi

# Output in SNMP format
echo "active_ues:$ACTIVE_UES"
echo "cpu_usage:$CPU_USAGE"




