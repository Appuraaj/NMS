#!/bin/bash

# Script to add a subscriber to Open5GS database
# Usage: ./add_subscriber.sh <IMSI> <KEY> <OPC> [MSISDN] [APN]

if [ $# -lt 3 ]; then
    echo "Usage: $0 <IMSI> <KEY> <OPC> [MSISDN] [APN]"
    echo "Example: $0 001010000000001 465B5CE8B199B49FAA5F0A2EE238A6BC E8ED289DEBA952E4283B54E88E6183CA 1234567890 internet"
    exit 1
fi

IMSI=$1
KEY=$2
OPC=$3
MSISDN=${4:-""}
APN=${5:-"internet"}

echo "Adding subscriber:"
echo "  IMSI: $IMSI"
echo "  KEY: $KEY"
echo "  OPC: $OPC"
echo "  MSISDN: $MSISDN"
echo "  APN: $APN"

# Use open5gs-dbctl if available
if command -v open5gs-dbctl &> /dev/null; then
    if [ -n "$MSISDN" ]; then
        open5gs-dbctl add $IMSI $KEY $OPC $MSISDN
    else
        open5gs-dbctl add $IMSI $KEY $OPC
    fi
    echo "Subscriber added successfully using open5gs-dbctl"
else
    # Use MongoDB directly
    echo "Using MongoDB directly..."
    mongo open5gs --eval "
    db.subscribers.insertOne({
        imsi: '$IMSI',
        key: '$KEY',
        opc: '$OPC',
        msisdn: '$MSISDN',
        apn: '$APN',
        'ambr-uplink': { value: 1000000000 },
        'ambr-downlink': { value: 2000000000 },
        'slice-sst': 1,
        'slice-sd': '000001',
        'default-session-type': 'IPv4',
        'qos-profile': 9
    })
    "
    echo "Subscriber added successfully using MongoDB"
fi




