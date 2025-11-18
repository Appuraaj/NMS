#!/usr/bin/env python3
"""
SNMP Monitoring Script for Open5GS 5G Core Components
This script collects metrics from Open5GS components via SNMP and exports them
to Prometheus format or displays them in the console.
"""

import time
import subprocess
import json
import os
import sys
from datetime import datetime
from pysnmp.hlapi import *
from prometheus_client import start_http_server, Gauge, Counter
import psutil
import pymongo

# Prometheus metrics
active_ues_gauge = Gauge('open5gs_active_ues', 'Number of active UEs', ['component'])
active_sessions_gauge = Gauge('open5gs_active_sessions', 'Number of active sessions', ['component'])
cpu_usage_gauge = Gauge('open5gs_cpu_usage_percent', 'CPU usage percentage', ['component'])
memory_usage_gauge = Gauge('open5gs_memory_usage_bytes', 'Memory usage in bytes', ['component'])
throughput_gauge = Gauge('open5gs_throughput_bps', 'Data throughput in bits per second', ['component', 'direction'])
session_success_rate_gauge = Gauge('open5gs_session_success_rate', 'Session establishment success rate', ['component'])

# MongoDB connection
MONGODB_URI = "mongodb://localhost:27017/"
MONGODB_DB = "open5gs"

# SNMP OIDs (custom OIDs for Open5GS monitoring)
OID_BASE = "1.3.6.1.4.1.99999"
OID_AMF_ACTIVE_UES = f"{OID_BASE}.1.1.0"
OID_SMF_ACTIVE_SESSIONS = f"{OID_BASE}.2.1.0"
OID_UPF_ACTIVE_SESSIONS = f"{OID_BASE}.3.1.0"
OID_UPF_THROUGHPUT_UL = f"{OID_BASE}.3.2.0"
OID_UPF_THROUGHPUT_DL = f"{OID_BASE}.3.3.0"

# Component process names
COMPONENTS = {
    'amf': 'open5gs-amfd',
    'smf': 'open5gs-smfd',
    'upf': 'open5gs-upfd',
    'nrf': 'open5gs-nrfd',
    'ausf': 'open5gs-ausfd',
    'udm': 'open5gs-udmd',
    'pcf': 'open5gs-pcfd'
}


def get_snmp_value(oid, community='public', host='localhost', port=161):
    """Get SNMP value for a given OID"""
    try:
        for (errorIndication, errorStatus, errorIndex, varBinds) in nextCmd(
            SnmpEngine(),
            CommunityData(community),
            UdpTransportTarget((host, port)),
            ContextData(),
            ObjectType(ObjectIdentity(oid)),
            lexicographicMode=False,
            maxRows=1
        ):
            if errorIndication:
                return None
            elif errorStatus:
                return None
            else:
                for varBind in varBinds:
                    return str(varBind[1])
    except Exception as e:
        print(f"SNMP error for OID {oid}: {e}")
        return None
    return None


def get_process_metrics(process_name):
    """Get CPU and memory usage for a process"""
    try:
        for proc in psutil.process_iter(['pid', 'name', 'cpu_percent', 'memory_info']):
            if process_name in proc.info['name']:
                return {
                    'cpu_percent': proc.info['cpu_percent'] or 0,
                    'memory_bytes': proc.info['memory_info'].rss if proc.info['memory_info'] else 0,
                    'pid': proc.info['pid']
                }
    except Exception as e:
        print(f"Error getting process metrics for {process_name}: {e}")
    return {'cpu_percent': 0, 'memory_bytes': 0, 'pid': None}


def get_mongodb_metrics():
    """Get metrics from MongoDB (Open5GS database)"""
    metrics = {
        'subscribers': 0,
        'active_ues': 0,
        'active_sessions': 0
    }
    
    try:
        client = pymongo.MongoClient(MONGODB_URI)
        db = client[MONGODB_DB]
        
        # Count subscribers
        metrics['subscribers'] = db.subscribers.count_documents({})
        
        # Count active UEs (simplified - check for registered UEs)
        # In a real implementation, you would check the actual UE registration status
        metrics['active_ues'] = metrics['subscribers']
        
        # Count active sessions
        # In a real implementation, you would check the actual session status
        metrics['active_sessions'] = metrics['subscribers']
        
        client.close()
    except Exception as e:
        print(f"MongoDB error: {e}")
    
    return metrics


def collect_metrics():
    """Collect all metrics from Open5GS components"""
    metrics = {
        'timestamp': datetime.utcnow().isoformat(),
        'components': {}
    }
    
    # Get MongoDB metrics
    db_metrics = get_mongodb_metrics()
    
    # Collect metrics for each component
    for component, process_name in COMPONENTS.items():
        comp_metrics = {
            'cpu_percent': 0,
            'memory_bytes': 0,
            'active_ues': 0,
            'active_sessions': 0,
            'throughput_ul': 0,
            'throughput_dl': 0
        }
        
        # Get process metrics
        proc_metrics = get_process_metrics(process_name)
        comp_metrics['cpu_percent'] = proc_metrics['cpu_percent']
        comp_metrics['memory_bytes'] = proc_metrics['memory_bytes']
        
        # Get SNMP metrics
        if component == 'amf':
            ues = get_snmp_value(OID_AMF_ACTIVE_UES)
            if ues:
                comp_metrics['active_ues'] = int(ues)
            else:
                comp_metrics['active_ues'] = db_metrics['active_ues']
        
        elif component == 'smf':
            sessions = get_snmp_value(OID_SMF_ACTIVE_SESSIONS)
            if sessions:
                comp_metrics['active_sessions'] = int(sessions)
            else:
                comp_metrics['active_sessions'] = db_metrics['active_sessions']
        
        elif component == 'upf':
            sessions = get_snmp_value(OID_UPF_ACTIVE_SESSIONS)
            if sessions:
                comp_metrics['active_sessions'] = int(sessions)
            
            throughput_ul = get_snmp_value(OID_UPF_THROUGHPUT_UL)
            if throughput_ul:
                comp_metrics['throughput_ul'] = int(throughput_ul)
            
            throughput_dl = get_snmp_value(OID_UPF_THROUGHPUT_DL)
            if throughput_dl:
                comp_metrics['throughput_dl'] = int(throughput_dl)
        
        metrics['components'][component] = comp_metrics
        
        # Update Prometheus metrics
        active_ues_gauge.labels(component=component).set(comp_metrics['active_ues'])
        active_sessions_gauge.labels(component=component).set(comp_metrics['active_sessions'])
        cpu_usage_gauge.labels(component=component).set(comp_metrics['cpu_percent'])
        memory_usage_gauge.labels(component=component).set(comp_metrics['memory_bytes'])
        throughput_gauge.labels(component=component, direction='uplink').set(comp_metrics['throughput_ul'])
        throughput_gauge.labels(component=component, direction='downlink').set(comp_metrics['throughput_dl'])
    
    return metrics


def print_metrics(metrics):
    """Print metrics in a formatted way"""
    print(f"\n{'='*60}")
    print(f"Open5GS Metrics - {metrics['timestamp']}")
    print(f"{'='*60}")
    
    for component, comp_metrics in metrics['components'].items():
        print(f"\n{component.upper()}:")
        print(f"  CPU Usage:        {comp_metrics['cpu_percent']:.2f}%")
        print(f"  Memory Usage:     {comp_metrics['memory_bytes'] / 1024 / 1024:.2f} MB")
        print(f"  Active UEs:       {comp_metrics['active_ues']}")
        print(f"  Active Sessions:  {comp_metrics['active_sessions']}")
        if comp_metrics['throughput_ul'] > 0 or comp_metrics['throughput_dl'] > 0:
            print(f"  Throughput UL:    {comp_metrics['throughput_ul'] / 1000000:.2f} Mbps")
            print(f"  Throughput DL:    {comp_metrics['throughput_dl'] / 1000000:.2f} Mbps")
    
    print(f"\n{'='*60}\n")


def main():
    """Main monitoring loop"""
    import argparse
    
    parser = argparse.ArgumentParser(description='Open5GS SNMP Monitor')
    parser.add_argument('--prometheus-port', type=int, default=9091,
                       help='Prometheus metrics port (default: 9091)')
    parser.add_argument('--interval', type=int, default=30,
                       help='Metrics collection interval in seconds (default: 30)')
    parser.add_argument('--prometheus', action='store_true',
                       help='Start Prometheus metrics server')
    parser.add_argument('--json', action='store_true',
                       help='Output metrics in JSON format')
    
    args = parser.parse_args()
    
    # Start Prometheus metrics server if requested
    if args.prometheus:
        start_http_server(args.prometheus_port)
        print(f"Prometheus metrics server started on port {args.prometheus_port}")
        print(f"Metrics available at: http://localhost:{args.prometheus_port}/metrics")
    
    print("Starting Open5GS SNMP Monitor...")
    print(f"Collection interval: {args.interval} seconds")
    
    try:
        while True:
            metrics = collect_metrics()
            
            if args.json:
                print(json.dumps(metrics, indent=2))
            else:
                print_metrics(metrics)
            
            time.sleep(args.interval)
    
    except KeyboardInterrupt:
        print("\nMonitoring stopped by user")
        sys.exit(0)
    except Exception as e:
        print(f"Error: {e}")
        sys.exit(1)


if __name__ == '__main__':
    main()




