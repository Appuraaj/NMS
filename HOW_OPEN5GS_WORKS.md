# 📡 How Open5GS Works - Complete Guide

## What is Open5GS?

**Open5GS** is an open-source implementation of the 5G Core Network (5GC). It provides all the essential components needed to run a 5G network, allowing you to:
- Register mobile devices (UEs)
- Establish data sessions
- Manage network resources
- Provide 5G services

## 🏗️ 5G Core Architecture

### The 5G Core Network consists of:

```
┌─────────────────────────────────────────────────┐
│           5G Core Network (Open5GS)              │
├─────────────────────────────────────────────────┤
│                                                   │
│  ┌──────┐    ┌──────┐    ┌──────┐    ┌──────┐   │
│  │ AMF  │    │ SMF  │    │ UPF  │    │ NRF  │   │
│  └──────┘    └──────┘    └──────┘    └──────┘   │
│     │            │            │            │     │
│  ┌──────┐    ┌──────┐    ┌──────┐    ┌──────┐   │
│  │ AUSF │    │ UDM  │    │ PCF  │    │ HSS  │   │
│  └──────┘    └──────┘    └──────┘    └──────┘   │
│                                                   │
└─────────────────────────────────────────────────┘
         │                    │
         │                    │
    ┌────▼────┐          ┌────▼────┐
    │   gNB   │          │ Internet │
    │ (Radio) │          │          │
    └────┬────┘          └──────────┘
         │
    ┌────▼────┐
    │   UE    │
    │(Device) │
    └─────────┘
```

## 🔧 Core Components Explained

### 1. **AMF (Access and Mobility Management Function)**
**What it does:**
- Manages device registration and authentication
- Handles mobility (handovers between cells)
- Routes control messages to other functions
- Manages connection states

**How it works:**
1. UE sends registration request
2. AMF authenticates the subscriber
3. AMF checks subscriber database (HSS/UDM)
4. AMF establishes connection
5. AMF tracks UE location

**In your project:**
- Subscriber management connects to AMF
- Active UEs count comes from AMF
- Configuration page lets you configure AMF settings

### 2. **SMF (Session Management Function)**
**What it does:**
- Creates and manages data sessions (PDU sessions)
- Allocates IP addresses to UEs
- Manages QoS (Quality of Service)
- Controls UPF for data routing

**How it works:**
1. UE requests data session
2. SMF selects UPF for data path
3. SMF allocates IP address
4. SMF configures QoS parameters
5. SMF establishes data path

**In your project:**
- Active Sessions count comes from SMF
- Configuration page lets you configure SMF
- Network slices are managed by SMF

### 3. **UPF (User Plane Function)**
**What it does:**
- Routes actual user data traffic
- Applies QoS policies
- Measures data usage
- Connects to internet/external networks

**How it works:**
1. Receives data packets from UE
2. Applies QoS rules
3. Routes to internet or other networks
4. Measures throughput
5. Reports usage to SMF

**In your project:**
- Throughput metrics come from UPF
- Configuration page lets you configure UPF
- Data routing is handled by UPF

### 4. **NRF (Network Repository Function)**
**What it does:**
- Service discovery (like a phone book)
- Registers available network functions
- Helps components find each other

**How it works:**
1. Components register with NRF
2. Components query NRF to find services
3. NRF provides service locations
4. Components connect to each other

**In your project:**
- Component status includes NRF
- NRF enables service discovery

### 5. **AUSF (Authentication Server Function)**
**What it does:**
- Handles authentication
- Verifies subscriber credentials
- Manages security keys

**How it works:**
1. AMF requests authentication
2. AUSF checks subscriber credentials
3. AUSF generates security keys
4. AUSF confirms authentication

### 6. **UDM (Unified Data Management)**
**What it does:**
- Stores subscriber data
- Manages subscriber profiles
- Provides authentication data

**How it works:**
1. Stores subscriber information
2. Provides data to AMF/SMF
3. Manages subscriber profiles
4. Handles subscription data

### 7. **PCF (Policy Control Function)**
**What it does:**
- Defines QoS policies
- Manages network policies
- Controls resource allocation

**How it works:**
1. Defines policies for subscribers
2. Provides policies to SMF
3. Controls QoS and bandwidth
4. Manages network resources

### 8. **HSS (Home Subscriber Server)**
**What it does:**
- Legacy subscriber database
- Stores subscriber profiles
- Provides authentication data

**How it works:**
1. Stores subscriber data
2. Provides authentication info
3. Manages subscriber profiles

## 🔄 Complete Connection Flow

### Step 1: UE Registration
```
UE → gNB → AMF → AUSF/UDM
     ↓
  Authentication
     ↓
  Registration Complete
```

### Step 2: Session Establishment
```
UE → gNB → AMF → SMF → UPF
     ↓
  Session Created
     ↓
  IP Address Allocated
     ↓
  Data Path Established
```

### Step 3: Data Transfer
```
UE → gNB → UPF → Internet
     ↓
  Data Routing
     ↓
  QoS Applied
     ↓
  Throughput Measured
```

## 📊 How Your Project Connects

### Your Management System:
```
┌─────────────────────────────────┐
│   Your Web UI (Port 5000)       │
│   - Subscriber Management       │
│   - Configuration               │
│   - Monitoring                  │
└──────────────┬──────────────────┘
               │
┌──────────────▼──────────────────┐
│   RESTCONF Server (Port 8080)   │
│   - API for Management          │
│   - YANG Model                  │
└──────────────┬──────────────────┘
               │
┌──────────────▼──────────────────┐
│   MongoDB (Open5GS Database)    │
│   - Subscriber Data             │
│   - Configuration               │
└──────────────┬──────────────────┘
               │
┌──────────────▼──────────────────┐
│   Open5GS Components             │
│   - AMF, SMF, UPF, etc.         │
└──────────────────────────────────┘
```

## 🔍 How Components Interact

### When You Add a Subscriber:

1. **Your Web UI** → Sends request to RESTCONF server
2. **RESTCONF Server** → Stores subscriber in MongoDB
3. **MongoDB** → Open5GS reads subscriber data
4. **AMF** → Can now authenticate this subscriber
5. **UE** → Can register using this subscriber's IMSI

### When a UE Connects:

1. **UE** → Sends registration to gNB
2. **gNB** → Forwards to AMF
3. **AMF** → Checks MongoDB for subscriber
4. **AMF** → Authenticates with AUSF
5. **AMF** → Registers UE
6. **SMF** → Creates data session
7. **UPF** → Routes data traffic
8. **Your Monitoring** → Shows active UEs and sessions

## 🎯 Real-World Example

### Scenario: User Opens YouTube on Phone

1. **Phone (UE)** connects to 5G network
   - AMF authenticates subscriber
   - SMF creates data session
   - UPF routes traffic

2. **User opens YouTube app**
   - Data flows: Phone → gNB → UPF → Internet → YouTube
   - UPF measures throughput
   - SMF manages session

3. **Your Monitoring System**
   - Shows active UE count
   - Shows active sessions
   - Shows throughput (if monitoring UPF)
   - Shows CPU/memory usage

## 📈 How Metrics Work

### Active UEs:
- Counted by AMF
- Stored in MongoDB
- Your system reads from MongoDB
- **Real-time in your project!**

### Active Sessions:
- Counted by SMF
- Stored in MongoDB
- Your system reads from MongoDB
- **Real-time in your project!**

### CPU/Memory:
- Measured from Open5GS processes
- Using `psutil` to monitor processes
- **Real-time if Open5GS is running!**

### Throughput:
- Measured by UPF
- Can be collected via SNMP
- **Currently simulated, can be made real!**

## 🔗 How Your Project Manages Open5GS

### Subscriber Management:
- **Add Subscriber** → Stored in MongoDB → Open5GS can use it
- **Edit Subscriber** → Updates MongoDB → Open5GS sees changes
- **Delete Subscriber** → Removed from MongoDB → Open5GS can't authenticate

### Configuration:
- **AMF Config** → Controls AMF behavior
- **SMF Config** → Controls SMF behavior
- **UPF Config** → Controls UPF behavior
- Changes affect how Open5GS operates

### Monitoring:
- **Real-time metrics** from Open5GS processes
- **Subscriber counts** from MongoDB
- **Component status** from process checks
- **Network status** from component states

## 🚀 How to Run Open5GS (Full Setup)

### On Ubuntu:

1. **Install Open5GS:**
   ```bash
   ./install_5g_env.sh
   ```

2. **Start Components:**
   ```bash
   systemctl start open5gs-amfd
   systemctl start open5gs-smfd
   systemctl start open5gs-upfd
   # ... etc
   ```

3. **Add Subscribers:**
   ```bash
   open5gs-dbctl add 001010000000001
   ```

4. **Your Management System:**
   - Connects to MongoDB
   - Reads real subscriber data
   - Shows real metrics
   - Manages configuration

## 🎓 Key Concepts

### Network Slicing:
- Different slices for different services
- eMBB: High-speed internet
- URLLC: Low-latency services
- IoT: Many connections

### QoS (Quality of Service):
- AMBR: Maximum bit rate
- Priority: Service priority
- Latency: Delay requirements

### PDU Session:
- Data connection between UE and network
- Each session has an IP address
- Managed by SMF
- Routed by UPF

## 📝 Summary

**Open5GS** is the 5G Core Network that:
1. **Authenticates** devices (AMF)
2. **Creates sessions** (SMF)
3. **Routes data** (UPF)
4. **Manages resources** (PCF)
5. **Stores data** (MongoDB)

**Your Project** manages Open5GS by:
1. **Adding subscribers** to the database
2. **Configuring** components
3. **Monitoring** real-time metrics
4. **Managing** network slices

**Together**, they create a complete 5G Core Management System!

---

**This is how Open5GS works and how your project manages it!** 🎉




