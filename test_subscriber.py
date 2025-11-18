#!/usr/bin/env python3
"""
Test script for subscriber management via RESTCONF
"""

import requests
import json
import sys

RESTCONF_BASE = "http://localhost:8080/restconf/data/open5gs-config:subscribers"

def test_add_subscriber():
    """Test adding a subscriber"""
    subscriber = {
        "open5gs-config:subscriber": {
            "imsi": "001010000000001",
            "msisdn": "1234567890",
            "key": "465B5CE8B199B49FAA5F0A2EE238A6BC",
            "opc": "E8ED289DEBA952E4283B54E88E6183CA",
            "apn": "internet",
            "ambr-uplink": 1000000000,
            "ambr-downlink": 2000000000,
            "slice-sst": 1,
            "slice-sd": "000001",
            "default-session-type": "IPv4",
            "qos-profile": 9
        }
    }
    
    try:
        response = requests.post(
            RESTCONF_BASE,
            json=subscriber,
            headers={"Content-Type": "application/json"}
        )
        print(f"Status: {response.status_code}")
        print(f"Response: {json.dumps(response.json(), indent=2)}")
        return response.status_code == 200 or response.status_code == 201
    except Exception as e:
        print(f"Error: {e}")
        return False

def test_get_subscribers():
    """Test getting all subscribers"""
    try:
        response = requests.get(RESTCONF_BASE)
        print(f"Status: {response.status_code}")
        print(f"Response: {json.dumps(response.json(), indent=2)}")
        return response.status_code == 200
    except Exception as e:
        print(f"Error: {e}")
        return False

def test_get_subscriber(imsi):
    """Test getting a specific subscriber"""
    try:
        url = f"{RESTCONF_BASE}/subscriber={imsi}"
        response = requests.get(url)
        print(f"Status: {response.status_code}")
        print(f"Response: {json.dumps(response.json(), indent=2)}")
        return response.status_code == 200
    except Exception as e:
        print(f"Error: {e}")
        return False

def test_update_subscriber(imsi):
    """Test updating a subscriber"""
    updates = {
        "open5gs-config:subscriber": {
            "imsi": imsi,
            "apn": "internet",
            "ambr-uplink": 2000000000,
            "ambr-downlink": 4000000000
        }
    }
    
    try:
        url = f"{RESTCONF_BASE}/subscriber={imsi}"
        response = requests.put(url, json=updates, headers={"Content-Type": "application/json"})
        print(f"Status: {response.status_code}")
        print(f"Response: {json.dumps(response.json(), indent=2)}")
        return response.status_code == 200
    except Exception as e:
        print(f"Error: {e}")
        return False

def test_delete_subscriber(imsi):
    """Test deleting a subscriber"""
    try:
        url = f"{RESTCONF_BASE}/subscriber={imsi}"
        response = requests.delete(url)
        print(f"Status: {response.status_code}")
        return response.status_code == 200 or response.status_code == 204
    except Exception as e:
        print(f"Error: {e}")
        return False

def test_network_status():
    """Test getting network status"""
    try:
        url = "http://localhost:8080/restconf/data/open5gs-config:network-status"
        response = requests.get(url)
        print(f"Status: {response.status_code}")
        print(f"Response: {json.dumps(response.json(), indent=2)}")
        return response.status_code == 200
    except Exception as e:
        print(f"Error: {e}")
        return False

def main():
    print("=" * 60)
    print("RESTCONF API Test Suite")
    print("=" * 60)
    
    # Test network status
    print("\n1. Testing network status...")
    test_network_status()
    
    # Test add subscriber
    print("\n2. Testing add subscriber...")
    test_add_subscriber()
    
    # Test get subscribers
    print("\n3. Testing get all subscribers...")
    test_get_subscribers()
    
    # Test get specific subscriber
    print("\n4. Testing get specific subscriber...")
    test_get_subscriber("001010000000001")
    
    # Test update subscriber
    print("\n5. Testing update subscriber...")
    test_update_subscriber("001010000000001")
    
    # Test delete subscriber
    print("\n6. Testing delete subscriber...")
    test_delete_subscriber("001010000000001")
    
    print("\n" + "=" * 60)
    print("Test suite completed!")
    print("=" * 60)

if __name__ == '__main__':
    main()




