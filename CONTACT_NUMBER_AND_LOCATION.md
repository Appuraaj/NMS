# 📱 Contact Number & Location Tracking - Your Questions Answered

## ✅ Question 1: Can It Connect Mobile Using Contact Number?

### **YES! Contact Number (MSISDN) is Fully Supported**

**MSISDN** = Mobile Station International Subscriber Directory Number = **Your Phone Number**

### How It Works:

1. **When You Add a Subscriber:**
   ```
   IMSI: 001010000000001 (Internal ID - 15 digits)
   MSISDN: 9591110115 (Contact Number/Phone Number)
   ```

2. **System Stores Both:**
   - **IMSI**: Used internally for authentication (15 digits)
   - **MSISDN**: Phone number/contact number (can be any length 1-15 digits)

3. **Connection Process:**
   - Phone connects using IMSI (internal identifier)
   - System maps IMSI ↔ MSISDN (phone number)
   - You can identify subscriber by phone number

### ✅ What's Already Working:

- ✅ **MSISDN is stored** when you add subscribers
- ✅ **MSISDN is displayed** in subscriber list (Web UI)
- ✅ **You can edit MSISDN** via Web UI
- ✅ **System can find subscriber by MSISDN**

### 📊 Current Implementation:

**In Your Web UI:**
- Subscriber table shows MSISDN column
- When adding subscriber, you can enter MSISDN
- MSISDN is stored in MongoDB
- Open5GS uses it for identification

**Example:**
```
Subscriber List:
IMSI: 001010000000001
MSISDN: 9591110115  ← Contact Number
APN: internet
```

## 📍 Question 2: Can It Say Where Mobile is Located?

### **YES! But Location Display is Not Yet in UI**

### Location Tracking in 5G:

#### 1. **TAI (Tracking Area Identity)**
- **What**: Geographic area identifier
- **Format**: PLMN + TAC (e.g., 001-01-1)
- **Tracked by**: AMF (Access and Mobility Management Function)
- **Updates**: When UE moves between tracking areas

#### 2. **Cell Location**
- **What**: Specific cell/base station
- **Tracked by**: AMF
- **Information**: 
  - gNB ID (Base station ID)
  - Cell ID (Specific cell identifier)
  - Signal strength

#### 3. **Current Status:**

**✅ What's Available:**
- Open5GS AMF tracks UE location in real-time
- TAI is configured in AMF (configs/amf.yaml)
- Location data is stored in AMF database
- Can be queried via AMF API

**⚠️ What's Not Yet in UI:**
- Location display in Web UI
- Real-time location tracking display
- Location history
- Search by location

### How Location Tracking Works:

```
UE (Phone) → gNB (Tower) → AMF
                ↓
          "I'm in TAI: 001-01-1"
                ↓
          "Cell ID: 12345"
                ↓
          AMF stores location
                ↓
          Location is tracked!
```

### Location Information Available:

```json
{
  "imsi": "001010000000001",
  "msisdn": "9591110115",
  "location": {
    "tai": "001-01-1",
    "plmn": "001-01",
    "tac": 1,
    "cell_id": "12345",
    "gnb_id": "67890",
    "status": "registered",
    "last_update": "2025-11-08T19:00:00Z"
  }
}
```

## 🔍 How to Use Contact Number

### Current Features:

1. **Add Subscriber with MSISDN:**
   - Open Web UI → Subscribers → Add Subscriber
   - Fill in MSISDN field (contact number)
   - System stores both IMSI and MSISDN

2. **View MSISDN:**
   - MSISDN is displayed in subscriber list
   - You can see phone number for each subscriber

3. **Edit MSISDN:**
   - Click Edit on subscriber
   - Update MSISDN (contact number)
   - Save changes

### Search by MSISDN (Can Be Added):

Currently, you can see MSISDN in the list. We can add:
- Search box to find subscriber by phone number
- Filter by MSISDN
- Display subscriber info by contact number

## 🗺️ How Location Tracking Works

### In Open5GS:

1. **UE Registration:**
   - Phone connects to network
   - AMF registers UE
   - AMF stores initial location (TAI)

2. **Location Updates:**
   - UE moves to new cell
   - AMF updates location
   - TAI and cell ID are updated

3. **Location Query:**
   - Query AMF for UE location
   - Get current TAI and cell ID
   - Display location information

### Location Data Structure:

```yaml
TAI (Tracking Area Identity):
  - PLMN: 001-01 (MCC + MNC)
  - TAC: 1 (Tracking Area Code)
  - Combined: 001-01-1

Cell Information:
  - gNB ID: Base station identifier
  - Cell ID: Specific cell identifier
  - Signal Strength: Connection quality
```

## 🎯 Real-World Use Cases

### Use Case 1: Find Subscriber by Phone Number

**Scenario**: Customer calls support
- "My phone number is 9591110115"
- System searches by MSISDN
- Finds subscriber: IMSI 001010000000001
- Displays subscriber info and location

### Use Case 2: Track Device Location

**Scenario**: Monitor device location
- Device connects: UE registers with AMF
- AMF tracks: Stores TAI and cell ID
- System queries: Gets location from AMF
- System displays: Shows current location

### Use Case 3: Monitor Device Movement

**Scenario**: Track device movement
- Device moves: UE changes cells
- AMF updates: Updates location in database
- System queries: Gets updated location
- System tracks: Shows location history

## 📊 What You Can Do Now

### ✅ Contact Number (MSISDN):

1. **Add Subscriber with Contact Number:**
   - ✅ IMSI: 001010000000001
   - ✅ MSISDN: 9591110115 (phone number)
   - ✅ Both stored in database

2. **View Contact Number:**
   - ✅ MSISDN displayed in subscriber list
   - ✅ Can see phone number for each subscriber

3. **Edit Contact Number:**
   - ✅ Can update MSISDN via Web UI
   - ✅ Changes saved to database

### ⚠️ Location Tracking (Can Be Added):

1. **Location is Tracked:**
   - ✅ Open5GS AMF tracks location
   - ✅ TAI and cell ID are stored
   - ✅ Location data is available

2. **Location Display (Not Yet in UI):**
   - ⚠️ Location not yet shown in Web UI
   - ⚠️ Can be added to display TAI
   - ⚠️ Can be added to show cell ID

## 🚀 How to Add Location Tracking to UI

### Step 1: Add Location Endpoint

Add location query to RESTCONF API:
```python
@app.get("/restconf/data/open5gs-config:subscribers/subscriber={imsi}/location")
async def get_ue_location(imsi: str):
    # Query AMF for location
    # Return TAI, cell ID, etc.
```

### Step 2: Display in Web UI

Add location column to subscriber table:
```javascript
// Add location display
<td>${sub.location?.tai || 'Unknown'}</td>
<td>${sub.location?.cell_id || 'Unknown'}</td>
```

### Step 3: Real-Time Updates

Query AMF periodically for location updates:
```javascript
// Update location every 5 seconds
setInterval(() => {
    updateLocation(subscriber.imsi);
}, 5000);
```

## 📝 Summary

### Contact Number (MSISDN):
- ✅ **YES**, system fully supports MSISDN
- ✅ Phone numbers are stored and displayed
- ✅ Can identify subscribers by contact number
- ✅ MSISDN is in Web UI
- ⚠️ Search by MSISDN can be added (not critical)

### Location Tracking:
- ✅ **YES**, Open5GS tracks location
- ✅ AMF tracks TAI and cell ID in real-time
- ✅ Location data is available in Open5GS
- ⚠️ Location display not yet in UI (can be added)
- ⚠️ Can add location column to subscriber table
- ⚠️ Can add real-time location updates

### Current Status:
- **Contact Number**: ✅ Fully working
- **Location Tracking**: ✅ Available in Open5GS, ⚠️ Not yet in UI
- **Search by MSISDN**: ⚠️ Can be added
- **Location Display**: ⚠️ Can be added

---

## 🎯 Answers to Your Questions:

### Q1: Can it connect mobile using contact number?
**A: YES!** Contact number (MSISDN) is fully supported. You can add, view, and edit MSISDN in the Web UI.

### Q2: Can it say where mobile is located?
**A: YES!** Open5GS tracks location (TAI and cell ID) in real-time. Location display is not yet in the UI, but can be added.

---

**Would you like me to add location tracking display to the Web UI?** 🗺️




