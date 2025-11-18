#!/bin/bash
# SNMP script for UPF metrics
# This script is called by snmpd via the extend directive

# Get active session count
ACTIVE_SESSIONS=$(mongo open5gs --quiet --eval "db.subscribers.countDocuments({})" 2>/dev/null || echo "0")

# Get CPU usage for UPF process
CPU_USAGE=$(ps aux | grep open5gs-upfd | grep -v grep | awk '{print $3}' | head -1)
if [ -z "$CPU_USAGE" ]; then
    CPU_USAGE="0.0"
fi

# Get network throughput (simplified - in real implementation, use iftop or similar)
THROUGHPUT_UL=0
THROUGHPUT_DL=0

# Output in SNMP format
echo "active_sessions:$ACTIVE_SESSIONS"
echo "cpu_usage:$CPU_USAGE"
echo "throughput_ul:$THROUGHPUT_UL"
echo "throughput_dl:$THROUGHPUT_DL"




