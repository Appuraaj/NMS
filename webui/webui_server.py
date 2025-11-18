#!/usr/bin/env python3
"""
Web UI Server for 5G Core Management
This server serves the web UI and proxies requests to the RESTCONF API
"""

from flask import Flask, send_from_directory, render_template, request, jsonify
from flask_cors import CORS
import requests
import os
from urllib.parse import unquote
from datetime import datetime

app = Flask(__name__, template_folder='templates', static_folder='static')
CORS(app)  # Enable CORS for API calls

# RESTCONF API base URL
RESTCONF_API = "http://localhost:8080/restconf/data/open5gs-config"
RESTCONF_BASE = "http://localhost:8080/restconf/data"

@app.route('/')
def index():
    """Serve the main web UI"""
    return render_template('index.html')

@app.route('/api/<path:path>', methods=['GET', 'POST', 'PUT', 'PATCH', 'DELETE'])
def proxy_api(path):
    """Proxy API requests to RESTCONF server"""
    # Decode URL-encoded path (in case browser encodes it)
    path = unquote(path)
    
    # Construct RESTCONF URL
    # Examples:
    #   path = "open5gs-config:subscribers" 
    #   -> url = "http://localhost:8080/restconf/data/open5gs-config:subscribers"
    #   path = "network-status"
    #   -> url = "http://localhost:8080/restconf/data/open5gs-config:network-status"
    
    # Handle different path formats
    if path.startswith('open5gs-config:'):
        # Full path with module prefix (e.g., "open5gs-config:subscribers/subscriber=123/location")
        url = f"{RESTCONF_BASE}/{path}"
    elif '/subscriber=' in path:
        # Path with subscriber parameter (e.g., "subscribers/subscriber=123/location")
        url = f"{RESTCONF_BASE}/open5gs-config:{path}"
    elif ':' in path:
        # Path contains colon but may have different format
        url = f"{RESTCONF_BASE}/{path}"
    else:
        # Simple resource name, add module prefix
        url = f"{RESTCONF_BASE}/open5gs-config:{path}"
    
    print(f"[DEBUG] {request.method} /api/{path} -> {url}")  # Debug
    
    try:
        headers = {
            'Content-Type': 'application/json',
            'Accept': 'application/json'
        }
        
        # Add authorization if present
        if 'Authorization' in request.headers:
            headers['Authorization'] = request.headers['Authorization']
        
        # Get query parameters from request
        params = dict(request.args)
        json_data = None
        
        if request.method in ['POST', 'PUT', 'PATCH']:
            if request.is_json and request.json:
                json_data = request.json
        
        if request.method == 'GET':
            response = requests.get(url, headers=headers, params=params, timeout=5)
        elif request.method == 'POST':
            response = requests.post(url, json=json_data, headers=headers, timeout=5)
        elif request.method == 'PUT':
            response = requests.put(url, json=json_data, headers=headers, timeout=5)
        elif request.method == 'PATCH':
            response = requests.patch(url, json=json_data, headers=headers, timeout=5)
        elif request.method == 'DELETE':
            response = requests.delete(url, headers=headers, timeout=5)
        
        if response.status_code == 204:  # No content
            return '', 204
        
        try:
            return jsonify(response.json()), response.status_code
        except:
            return jsonify({"message": response.text, "status_code": response.status_code}), response.status_code
    except requests.exceptions.Timeout:
        return jsonify({"error": "Request timeout"}), 504
    except requests.exceptions.ConnectionError as e:
        return jsonify({"error": f"Cannot connect to RESTCONF server on port 8080: {str(e)}"}), 503
    except requests.exceptions.RequestException as e:
        return jsonify({"error": str(e), "url": url}), 500

@app.route('/api/network-status')
def network_status():
    """Get network status - special endpoint"""
    try:
        url = "http://localhost:8080/restconf/data/open5gs-config:network-status"
        response = requests.get(url, timeout=5, headers={'Accept': 'application/json'})
        if response.status_code == 200:
            return jsonify(response.json()), response.status_code
        else:
            return jsonify({"error": f"RESTCONF server returned {response.status_code}", "detail": response.text}), response.status_code
    except requests.exceptions.ConnectionError as e:
        return jsonify({"error": f"Cannot connect to RESTCONF server on port 8080: {str(e)}"}), 503
    except requests.exceptions.RequestException as e:
        return jsonify({"error": str(e)}), 500

@app.route('/api/metrics')
def metrics():
    """Get metrics (real-time from Open5GS or simulated)"""
    try:
        # Import real-time metrics collector
        import sys
        parent_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
        if parent_dir not in sys.path:
            sys.path.insert(0, parent_dir)
        
        from realtime_metrics import get_metrics_with_fallback
        
        # Get real-time metrics (with fallback to simulated)
        metrics_data, is_real = get_metrics_with_fallback()
        
        # Add metadata about data source
        metrics_data['_metadata'] = {
            'real_time': is_real,
            'timestamp': datetime.utcnow().isoformat() + 'Z',
            'source': 'Open5GS' if is_real else 'Simulated'
        }
        
        return jsonify(metrics_data), 200
    except Exception as e:
        # Fallback to simulated if real-time collection fails
        import random
        print(f"[WARNING] Real-time metrics failed, using simulated: {e}")
        
        metrics = {
            "amf": {
                "active_ues": random.randint(0, 100),
                "cpu_percent": random.uniform(10, 60),
                "memory_mb": random.uniform(100, 600)
            },
            "smf": {
                "active_sessions": random.randint(0, 100),
                "cpu_percent": random.uniform(10, 60),
                "memory_mb": random.uniform(100, 600)
            },
            "upf": {
                "active_sessions": random.randint(0, 100),
                "cpu_percent": random.uniform(10, 60),
                "memory_mb": random.uniform(100, 600),
                "throughput_ul_mbps": random.uniform(0, 100),
                "throughput_dl_mbps": random.uniform(0, 200)
            },
            "_metadata": {
                "real_time": False,
                "timestamp": datetime.utcnow().isoformat() + 'Z',
                "source": "Simulated (fallback)"
            }
        }
        
        return jsonify(metrics), 200

if __name__ == '__main__':
    import sys
    import os
    
    # Change to webui directory if needed
    if os.path.basename(os.getcwd()) != 'webui':
        if os.path.isdir('webui'):
            os.chdir('webui')
    
    print("Starting 5G Core Management Web UI...")
    print("Web UI available at: http://localhost:5000")
    print("Make sure RESTCONF server is running at http://localhost:8080")
    print("Press Ctrl+C to stop")
    
    try:
        app.run(host='0.0.0.0', port=5000, debug=False)
    except KeyboardInterrupt:
        print("\nWeb UI stopped")
        sys.exit(0)

