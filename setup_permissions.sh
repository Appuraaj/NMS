#!/bin/bash
# Setup script to make all scripts executable
# Run this on Ubuntu/Linux systems

chmod +x install_5g_env.sh
chmod +x start_5g_core.sh
chmod +x stop_5g_core.sh
chmod +x start_ueransim.sh
chmod +x add_subscriber.sh
chmod +x snmp_scripts/*.sh
chmod +x test_subscriber.py
chmod +x netconf_client.py
chmod +x restconf_server.py
chmod +x snmp_monitor.py

echo "All scripts are now executable"




