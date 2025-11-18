#!/usr/bin/env python3
"""
Quick test script to verify RESTCONF API is working
"""
import requests
import json

RESTCONF_BASE = "http://localhost:8080/restconf/data/open5gs-config"

def test_api():
    print("Testing RESTCONF API...")
    print("=" * 60)
    
    # Test network status
    try:
        print("\n1. Testing network-status...")
        response = requests.get(f"{RESTCONF_BASE}:network-status", timeout=5)
        print(f"   Status: {response.status_code}")
        if response.status_code == 200:
            print(f"   Response: {json.dumps(response.json(), indent=2)}")
        else:
            print(f"   Error: {response.text}")
    except Exception as e:
        print(f"   Error: {e}")
    
    # Test subscribers
    try:
        print("\n2. Testing subscribers...")
        response = requests.get(f"{RESTCONF_BASE}:subscribers", timeout=5)
        print(f"   Status: {response.status_code}")
        if response.status_code == 200:
            data = response.json()
            print(f"   Response: {json.dumps(data, indent=2)}")
        else:
            print(f"   Error: {response.text}")
    except Exception as e:
        print(f"   Error: {e}")
    
    # Test AMF config
    try:
        print("\n3. Testing AMF config...")
        response = requests.get(f"{RESTCONF_BASE}:amf", timeout=5)
        print(f"   Status: {response.status_code}")
        if response.status_code == 200:
            print(f"   Response: {json.dumps(response.json(), indent=2)}")
        else:
            print(f"   Error: {response.text}")
    except Exception as e:
        print(f"   Error: {e}")
    
    # Test network slices
    try:
        print("\n4. Testing network-slices...")
        response = requests.get(f"{RESTCONF_BASE}:network-slices", timeout=5)
        print(f"   Status: {response.status_code}")
        if response.status_code == 200:
            print(f"   Response: {json.dumps(response.json(), indent=2)}")
        else:
            print(f"   Error: {response.text}")
    except Exception as e:
        print(f"   Error: {e}")
    
    print("\n" + "=" * 60)
    print("Test complete!")

if __name__ == '__main__':
    test_api()




