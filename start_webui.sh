#!/bin/bash

# Script to start the Web UI server
# Run with: bash start_webui.sh

echo "=========================================="
echo "Starting 5G Core Management Web UI"
echo "=========================================="

# Check if RESTCONF server is running
if ! curl -s http://localhost:8080/restconf/data/open5gs-config:network-status > /dev/null 2>&1; then
    echo "Warning: RESTCONF server is not running on port 8080"
    echo "Please start it with: python3 restconf_server.py"
    echo ""
fi

# Check if Python dependencies are installed
if ! python3 -c "import flask" 2>/dev/null; then
    echo "Installing Flask..."
    pip3 install flask flask-cors
fi

# Change to webui directory
cd webui

# Start the web UI server
echo "Starting Web UI server on http://localhost:5000"
python3 webui_server.py




