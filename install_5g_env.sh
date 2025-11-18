#!/bin/bash

# 5G Core Management Prototype - Installation Script
# This script installs and configures Open5GS, UERANSIM, and all dependencies
# Run with: sudo bash install_5g_env.sh

set -e  # Exit on error

echo "=========================================="
echo "5G Core Management Prototype Installation"
echo "=========================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}Please run as root (sudo)${NC}"
    exit 1
fi

# Update system
echo -e "${YELLOW}[1/15] Updating system packages...${NC}"
apt-get update -y
apt-get upgrade -y

# Install basic dependencies
echo -e "${YELLOW}[2/15] Installing basic dependencies...${NC}"
apt-get install -y \
    build-essential \
    git \
    cmake \
    pkg-config \
    libssl-dev \
    libyaml-dev \
    libmongoc-dev \
    libbson-dev \
    libcurl4-gnutls-dev \
    libgnutls28-dev \
    libgcrypt-dev \
    libidn11-dev \
    libmicrohttpd-dev \
    libsctp-dev \
    libtins-dev \
    libnghttp2-dev \
    libc-ares-dev \
    libsctp-dev \
    iproute2 \
    iptables \
    net-tools \
    iputils-ping \
    tcpdump \
    curl \
    wget \
    vim \
    python3 \
    python3-pip \
    python3-dev

# Install MongoDB
echo -e "${YELLOW}[3/15] Installing MongoDB...${NC}"
if ! command -v mongod &> /dev/null; then
    curl -fsSL https://www.mongodb.org/static/pgp/server-6.0.asc | gpg -o /usr/share/keyrings/mongodb-server-6.0.gpg --dearmor
    echo "deb [ arch=amd64,arm64 signed-by=/usr/share/keyrings/mongodb-server-6.0.gpg ] https://repo.mongodb.org/apt/ubuntu jammy/mongodb-org/6.0 multiverse" | tee /etc/apt/sources.list.d/mongodb-org-6.0.list
    apt-get update -y
    apt-get install -y mongodb-org
    systemctl enable mongod
    systemctl start mongod
    echo -e "${GREEN}MongoDB installed and started${NC}"
else
    echo -e "${GREEN}MongoDB already installed${NC}"
fi

# Install Python dependencies
echo -e "${YELLOW}[4/15] Installing Python dependencies...${NC}"
pip3 install --upgrade pip
pip3 install \
    ncclient \
    flask \
    fastapi \
    uvicorn \
    pymongo \
    pysnmp \
    requests \
    pyyaml \
    netaddr \
    prometheus-client

# Install SNMP tools
echo -e "${YELLOW}[5/15] Installing SNMP tools...${NC}"
apt-get install -y snmp snmpd snmp-mibs-downloader libsnmp-dev

# Install Prometheus and Grafana (optional)
echo -e "${YELLOW}[6/15] Installing Prometheus and Grafana...${NC}"
# Prometheus
if [ ! -d "/opt/prometheus" ]; then
    mkdir -p /opt/prometheus
    cd /opt/prometheus
    wget https://github.com/prometheus/prometheus/releases/download/v2.45.0/prometheus-2.45.0.linux-amd64.tar.gz
    tar xvfz prometheus-2.45.0.linux-amd64.tar.gz
    mv prometheus-2.45.0.linux-amd64/* .
    rm -rf prometheus-2.45.0.linux-amd64
    cd -
fi

# Grafana
if ! command -v grafana-server &> /dev/null; then
    apt-get install -y software-properties-common
    add-apt-repository "deb https://packages.grafana.com/oss/deb stable main"
    wget -q -O - https://packages.grafana.com/gpg.key | apt-key add -
    apt-get update -y
    apt-get install -y grafana
    systemctl enable grafana-server
    systemctl start grafana-server
fi

# Install Open5GS dependencies
echo -e "${YELLOW}[7/15] Installing Open5GS dependencies...${NC}"
apt-get install -y \
    libmongo-c-driver-dev \
    libyaml-dev \
    libssl-dev \
    libc-ares-dev \
    libtins-dev \
    libsctp-dev \
    libgnutls28-dev \
    libidn11-dev \
    libmicrohttpd-dev \
    libcurl4-gnutls-dev \
    meson \
    ninja-build

# Clone and build Open5GS
echo -e "${YELLOW}[8/15] Cloning Open5GS...${NC}"
if [ ! -d "/opt/open5gs" ]; then
    cd /opt
    git clone https://github.com/open5gs/open5gs.git
    cd open5gs
    git checkout v2.7.1  # Use stable version
    meson build --prefix=/usr
    ninja -C build
    ninja -C build install
    ldconfig
    cd -
    echo -e "${GREEN}Open5GS installed${NC}"
else
    echo -e "${GREEN}Open5GS already cloned${NC}"
fi

# Clone and build UERANSIM
echo -e "${YELLOW}[9/15] Cloning UERANSIM...${NC}"
if [ ! -d "/opt/UERANSIM" ]; then
    cd /opt
    git clone https://github.com/aligungr/UERANSIM.git
    cd UERANSIM
    git checkout v3.2.6  # Use stable version
    make
    cd -
    echo -e "${GREEN}UERANSIM installed${NC}"
else
    echo -e "${GREEN}UERANSIM already cloned${NC}"
fi

# Create systemd service files for Open5GS components
echo -e "${YELLOW}[10/15] Creating systemd service files...${NC}"
cat > /etc/systemd/system/open5gs-nrfd.service << 'EOF'
[Unit]
Description=Open5GS 5G NRF (Network Repository Function)
After=network.target mongod.service

[Service]
Type=simple
ExecStart=/usr/bin/open5gs-nrfd
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

cat > /etc/systemd/system/open5gs-scpd.service << 'EOF'
[Unit]
Description=Open5GS 5G SCPD (Service Communication Proxy)
After=network.target mongod.service

[Service]
Type=simple
ExecStart=/usr/bin/open5gs-scpd
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

cat > /etc/systemd/system/open5gs-ausfd.service << 'EOF'
[Unit]
Description=Open5GS 5G AUSF (Authentication Server Function)
After=network.target mongod.service nrfd.service

[Service]
Type=simple
ExecStart=/usr/bin/open5gs-ausfd
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

cat > /etc/systemd/system/open5gs-udmd.service << 'EOF'
[Unit]
Description=Open5GS 5G UDM (Unified Data Management)
After=network.target mongod.service nrfd.service

[Service]
Type=simple
ExecStart=/usr/bin/open5gs-udmd
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

cat > /etc/systemd/system/open5gs-pcfd.service << 'EOF'
[Unit]
Description=Open5GS 5G PCF (Policy Control Function)
After=network.target mongod.service nrfd.service

[Service]
Type=simple
ExecStart=/usr/bin/open5gs-pcfd
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

cat > /etc/systemd/system/open5gs-nssfd.service << 'EOF'
[Unit]
Description=Open5GS 5G NSSF (Network Slice Selection Function)
After=network.target mongod.service nrfd.service

[Service]
Type=simple
ExecStart=/usr/bin/open5gs-nssfd
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

cat > /etc/systemd/system/open5gs-bsfd.service << 'EOF'
[Unit]
Description=Open5GS 5G BSF (Binding Support Function)
After=network.target mongod.service nrfd.service

[Service]
Type=simple
ExecStart=/usr/bin/open5gs-bsfd
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

cat > /etc/systemd/system/open5gs-udrd.service << 'EOF'
[Unit]
Description=Open5GS 5G UDR (Unified Data Repository)
After=network.target mongod.service nrfd.service

[Service]
Type=simple
ExecStart=/usr/bin/open5gs-udrd
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

cat > /etc/systemd/system/open5gs-amfd.service << 'EOF'
[Unit]
Description=Open5GS 5G AMF (Access and Mobility Management Function)
After=network.target mongod.service nrfd.service

[Service]
Type=simple
ExecStart=/usr/bin/open5gs-amfd
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

cat > /etc/systemd/system/open5gs-smfd.service << 'EOF'
[Unit]
Description=Open5GS 5G SMF (Session Management Function)
After=network.target mongod.service nrfd.service

[Service]
Type=simple
ExecStart=/usr/bin/open5gs-smfd
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

cat > /etc/systemd/system/open5gs-upfd.service << 'EOF'
[Unit]
Description=Open5GS 5G UPF (User Plane Function)
After=network.target

[Service]
Type=simple
ExecStart=/usr/bin/open5gs-upfd
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

# Configure IP forwarding for UPF
echo -e "${YELLOW}[11/15] Configuring network settings...${NC}"
echo "net.ipv4.ip_forward=1" >> /etc/sysctl.conf
echo "net.ipv6.conf.all.forwarding=1" >> /etc/sysctl.conf
sysctl -p

# Create Open5GS web UI user
echo -e "${YELLOW}[12/15] Setting up Open5GS web UI...${NC}"
if command -v open5gs-dbctl &> /dev/null; then
    # Add admin user for web UI (password: admin)
    open5gs-dbctl add admin admin admin
    echo -e "${GREEN}Open5GS web UI admin user created (username: admin, password: admin)${NC}"
fi

# Configure SNMP
echo -e "${YELLOW}[13/15] Configuring SNMP...${NC}"
# Create SNMP scripts directory first
mkdir -p /opt/open5gs-monitor

# Create SNMP scripts if they don't exist
cat > /opt/open5gs-monitor/snmp_amf.sh << 'EOFAMF'
#!/bin/bash
# SNMP script for AMF metrics
ACTIVE_UES=$(mongo open5gs --quiet --eval "db.subscribers.countDocuments({})" 2>/dev/null || echo "0")
CPU_USAGE=$(ps aux | grep open5gs-amfd | grep -v grep | awk '{print $3}' | head -1)
if [ -z "$CPU_USAGE" ]; then
    CPU_USAGE="0.0"
fi
echo "active_ues:$ACTIVE_UES"
echo "cpu_usage:$CPU_USAGE"
EOFAMF

cat > /opt/open5gs-monitor/snmp_smf.sh << 'EOFSMF'
#!/bin/bash
# SNMP script for SMF metrics
ACTIVE_SESSIONS=$(mongo open5gs --quiet --eval "db.subscribers.countDocuments({})" 2>/dev/null || echo "0")
CPU_USAGE=$(ps aux | grep open5gs-smfd | grep -v grep | awk '{print $3}' | head -1)
if [ -z "$CPU_USAGE" ]; then
    CPU_USAGE="0.0"
fi
echo "active_sessions:$ACTIVE_SESSIONS"
echo "cpu_usage:$CPU_USAGE"
EOFSMF

cat > /opt/open5gs-monitor/snmp_upf.sh << 'EOFUPF'
#!/bin/bash
# SNMP script for UPF metrics
ACTIVE_SESSIONS=$(mongo open5gs --quiet --eval "db.subscribers.countDocuments({})" 2>/dev/null || echo "0")
CPU_USAGE=$(ps aux | grep open5gs-upfd | grep -v grep | awk '{print $3}' | head -1)
if [ -z "$CPU_USAGE" ]; then
    CPU_USAGE="0.0"
fi
THROUGHPUT_UL=0
THROUGHPUT_DL=0
echo "active_sessions:$ACTIVE_SESSIONS"
echo "cpu_usage:$CPU_USAGE"
echo "throughput_ul:$THROUGHPUT_UL"
echo "throughput_dl:$THROUGHPUT_DL"
EOFUPF

chmod +x /opt/open5gs-monitor/*.sh

cat > /etc/snmp/snmpd.conf << 'EOF'
# Allow access from localhost
rocommunity public 127.0.0.1
rocommunity public localhost

# Allow access from all (for monitoring)
rocommunity public

# System information
sysLocation    "5G Core Lab"
sysContact     "admin@5gcore.local"

# Enable agent
agentAddress udp:161

# Enable extend scripts
extend .1.3.6.1.4.1.99999.1 open5gs-amf /opt/open5gs-monitor/snmp_amf.sh
extend .1.3.6.1.4.1.99999.2 open5gs-smf /opt/open5gs-monitor/snmp_smf.sh
extend .1.3.6.1.4.1.99999.3 open5gs-upf /opt/open5gs-monitor/snmp_upf.sh
EOF

systemctl enable snmpd
systemctl restart snmpd

# Create directories for configuration and scripts
echo -e "${YELLOW}[14/15] Creating project directories...${NC}"
mkdir -p /etc/open5gs
mkdir -p /opt/open5gs-monitor
mkdir -p /var/log/open5gs
mkdir -p /var/run/open5gs
mkdir -p /opt/5g-core-management

# Copy SNMP scripts if they exist
if [ -d "snmp_scripts" ]; then
    cp -r snmp_scripts/* /opt/open5gs-monitor/
    chmod +x /opt/open5gs-monitor/*.sh
fi

# Copy configuration files (will be created by user)
echo -e "${YELLOW}[15/15] Finalizing installation...${NC}"

# Reload systemd
systemctl daemon-reload

echo -e "${GREEN}=========================================="
echo "Installation completed successfully!"
echo "=========================================="
echo ""
echo "Next steps:"
echo "1. Copy configuration files to /etc/open5gs/"
echo "2. Start Open5GS services: systemctl start open5gs-nrfd open5gs-amfd open5gs-smfd open5gs-upfd"
echo "3. Access web UI at http://localhost:3000 (admin/admin)"
echo "4. Run UERANSIM to connect UE and gNodeB"
echo "==========================================${NC}"

