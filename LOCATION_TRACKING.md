# 📍 Location Tracking in 5G Core (Open5GS)

## Can It Connect Using Contact Number?

### ✅ Yes! Using MSISDN

**MSISDN (Mobile Station International Subscriber Directory Number)** is the phone number (contact number) that identifies a subscriber.

### How It Works:

1. **Subscriber Registration:**
   - Each subscriber has:
     - **IMSI**: Internal identifier (15 digits)
     - **MSISDN**: Phone number (contact number)
   - Both are stored in the database

2. **Connection Process:**
   - Phone connects using IMSI (internal)
   - System maps IMSI to MSISDN (phone number)
   - You can search/find subscribers by MSISDN

3. **In Your Project:**
   - When you add a subscriber, you can specify MSISDN
   - System stores both IMSI and MSISDN
   - You can search by phone number (MSISDN)

## 📍 Can It Track Location?

### ✅ Yes! But Limited in Current Implementation

### Location Tracking in 5G:

#### 1. **TAI (Tracking Area Identity)**
- **What it is**: Geographic area identifier
- **How it works**: 
  - Network divides coverage into tracking areas
  - Each area has a TAI (PLMN + TAC)
  - UE reports which TAI it's in
  - AMF tracks UE's current TAI

#### 2. **Cell Location**
- **What it is**: Specific cell/base station
- **How it works**:
  - UE connects to a specific cell (gNB)
  - AMF knows which cell UE is connected to
  - Can determine approximate location

#### 3. **Current Implementation Status:**

**✅ What's Available:**
- Subscriber data (IMSI, MSISDN)
- TAI configuration (in AMF config)
- Basic location tracking (if Open5GS is running)

**⚠️ What's Not Yet Implemented:**
- Real-time location display in Web UI
- Location history tracking
- Geographic location mapping
- Cell-level location tracking

## 🔍 How Location Tracking Works

### In Open5GS:

```
UE (Phone) → gNB (Tower) → AMF
                ↓
          "I'm in TAI: 001-01-1"
                ↓
          AMF stores location
                ↓
          "UE is in Tracking Area 1"
```

### Location Information Available:

1. **TAI (Tracking Area Identity)**:
   - PLMN: 001-01 (Mobile Country Code + Mobile Network Code)
   - TAC: 1 (Tracking Area Code)
   - Combined: 001-01-1

2. **Cell Information**:
   - gNB ID: Base station identifier
   - Cell ID: Specific cell identifier
   - Signal strength: Connection quality

3. **Registration Status**:
   - Registered: UE is connected
   - Deregistered: UE is disconnected
   - Idle: UE is registered but not active

## 📱 How to Use Contact Number (MSISDN)

### In Your Project:

1. **Add Subscriber with MSISDN:**
   ```
   IMSI: 001010000000001
   MSISDN: 9591110115  ← Contact number
   ```

2. **Search by MSISDN:**
   - Currently: You can view MSISDN in subscriber list
   - Future: Can add search by MSISDN feature

3. **Connect Using MSISDN:**
   - System maps MSISDN to IMSI
   - UE connects using IMSI
   - System can identify UE by MSISDN

## 🗺️ Location Tracking Implementation

### Current Status:

**✅ Available:**
- TAI configuration in AMF
- Subscriber management with MSISDN
- Basic tracking area support

**⚠️ Not Yet Implemented:**
- Real-time location display
- Location history
- Geographic mapping
- Cell-level tracking

### How to Add Location Tracking:

#### Option 1: Add Location to Subscriber Data
```python
# Add location fields to subscriber
location = {
    "tai": "001-01-1",
    "cell_id": "12345",
    "gnb_id": "67890",
    "last_update": "2025-11-08T19:00:00Z"
}
```

#### Option 2: Query AMF for UE Location
```python
# Query AMF for UE location
# AMF tracks UE location in real-time
# Can retrieve current TAI and cell information
```

#### Option 3: Add Location Endpoint
```python
# Add RESTCONF endpoint for location
GET /restconf/data/open5gs-config:subscribers/subscriber={imsi}/location
```

## 🎯 Real-World Example

### Scenario: Find Phone by Contact Number

1. **User calls customer service:**
   - "My phone number is 9591110115"
   - System searches by MSISDN
   - Finds subscriber: IMSI 001010000000001

2. **System checks location:**
   - Queries AMF for UE location
   - Gets TAI: 001-01-1
   - Gets Cell ID: 12345
   - Determines approximate location

3. **System displays:**
   - Subscriber: 001010000000001
   - Phone number: 9591110115
   - Location: TAI 001-01-1, Cell 12345
   - Status: Registered/Active

## 📊 What You Can Do Now

### ✅ Current Capabilities:

1. **Add Subscriber with MSISDN:**
   - IMSI: 001010000000001
   - MSISDN: 9591110115 (contact number)
   - System stores both

2. **View Subscriber:**
   - See IMSI and MSISDN in list
   - Both identifiers are stored

3. **Basic Location:**
   - TAI is configured in AMF
   - If Open5GS is running, AMF tracks location
   - Location data is in AMF (not yet exposed in UI)

### 🔮 Future Enhancements:

1. **Real-Time Location Display:**
   - Show current TAI in Web UI
   - Display cell information
   - Show location on map

2. **Location History:**
   - Track location changes
   - Show location timeline
   - Analyze movement patterns

3. **Search by MSISDN:**
   - Search subscribers by phone number
   - Find subscriber by contact number
   - Display location by MSISDN

## 🔧 How to Enable Full Location Tracking

### Step 1: Query AMF for Location
```python
# Query AMF for UE location
# AMF maintains UE context with location
# Can retrieve TAI and cell information
```

### Step 2: Add Location to RESTCONF API
```python
# Add location endpoint
@app.get("/restconf/data/open5gs-config:subscribers/subscriber={imsi}/location")
async def get_ue_location(imsi: str):
    # Query AMF for location
    # Return TAI, cell ID, etc.
```

### Step 3: Display in Web UI
```javascript
// Add location display in subscriber list
// Show TAI, cell ID, last update
// Optional: Show on map
```

## 📝 Summary

### Contact Number (MSISDN):
- ✅ **Yes**, system uses MSISDN
- ✅ Subscribers have phone numbers
- ✅ Can identify subscribers by contact number
- ⚠️ Search by MSISDN not yet in UI (can be added)

### Location Tracking:
- ✅ **Yes**, Open5GS tracks location
- ✅ TAI (Tracking Area) is tracked by AMF
- ✅ Cell information is available
- ⚠️ Location display not yet in UI (can be added)

### Current Status:
- **Contact Number**: ✅ Stored and displayed
- **Location Tracking**: ✅ Available in Open5GS, ⚠️ Not yet in UI
- **Search by MSISDN**: ⚠️ Can be added
- **Location Display**: ⚠️ Can be added

---

**Yes, it can connect using contact number and track location! The foundation is there, we just need to add the UI features.** 🎯




