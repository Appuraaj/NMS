# 📱 Contact Number & Location Tracking - Complete Guide

## ✅ Contact Number (MSISDN) Support

### Yes, Your System Uses Contact Numbers!

**MSISDN** = Mobile Station International Subscriber Directory Number = **Phone Number**

### How It Works:

1. **When You Add a Subscriber:**
   ```
   IMSI: 001010000000001 (Internal ID)
   MSISDN: 9591110115 (Contact Number/Phone Number)
   ```

2. **System Storage:**
   - Both IMSI and MSISDN are stored
   - IMSI is used for authentication
   - MSISDN is the phone number

3. **Connection Process:**
   - Phone connects using IMSI (internal)
   - System maps IMSI ↔ MSISDN
   - You can identify by phone number

### In Your Project:
- ✅ **MSISDN is stored** when you add subscribers
- ✅ **MSISDN is displayed** in subscriber list
- ✅ **You can edit MSISDN** via Web UI
- ⚠️ **Search by MSISDN** - Can be added to UI

## 📍 Location Tracking

### Yes, Open5GS Tracks Location!

### How Location Tracking Works:

#### 1. **TAI (Tracking Area Identity)**
- **What**: Geographic area identifier
- **Format**: PLMN + TAC (e.g., 001-01-1)
- **Tracked by**: AMF
- **Updates**: When UE moves between areas

#### 2. **Cell Location**
- **What**: Specific cell/base station
- **Tracked by**: AMF
- **Information**: gNB ID, Cell ID
- **Updates**: Real-time

#### 3. **Current Status:**

**✅ What's Available:**
- Open5GS AMF tracks UE location
- TAI is configured in AMF
- Location data is in AMF database
- Can be queried via AMF API

**⚠️ What's Not in UI Yet:**
- Location display in Web UI
- Real-time location tracking
- Location history
- Search by location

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
   - Fill in MSISDN field when adding subscriber
   - System stores both IMSI and MSISDN
   - Phone number is associated with subscriber

2. **View MSISDN:**
   - MSISDN is displayed in subscriber list
   - You can see phone number for each subscriber

3. **Edit MSISDN:**
   - Can edit MSISDN via Web UI
   - Updates subscriber phone number

### Future Enhancement (Search by MSISDN):

```javascript
// Can add search functionality
function searchByMSISDN(msisdn) {
    // Search subscribers by phone number
    // Return subscriber with location
}
```

## 🗺️ How to Enable Location Tracking

### Option 1: Query AMF Directly

If Open5GS is running, you can query AMF for UE location:

```python
# Query AMF for UE location
# AMF maintains UE context with:
# - Current TAI
# - Cell ID
# - gNB ID
# - Registration status
```

### Option 2: Add Location Endpoint

Add location tracking to RESTCONF API:

```python
@app.get("/restconf/data/open5gs-config:subscribers/subscriber={imsi}/location")
async def get_ue_location(imsi: str):
    # Query AMF for location
    # Return TAI, cell ID, etc.
```

### Option 3: Display in Web UI

Add location column to subscriber table:

```javascript
// Add location display
<td>${sub.location?.tai || 'Unknown'}</td>
<td>${sub.location?.cell_id || 'Unknown'}</td>
```

## 📊 Real-World Use Cases

### Use Case 1: Find Subscriber by Phone Number

1. **User calls**: "My number is 9591110115"
2. **System searches**: Finds subscriber by MSISDN
3. **System displays**: Subscriber info and location
4. **Result**: Found subscriber with location

### Use Case 2: Track Device Location

1. **Device connects**: UE registers with AMF
2. **AMF tracks**: Stores TAI and cell ID
3. **System queries**: Gets location from AMF
4. **System displays**: Shows current location

### Use Case 3: Monitor Device Movement

1. **Device moves**: UE changes cells
2. **AMF updates**: Updates location in database
3. **System queries**: Gets updated location
4. **System tracks**: Shows location history

## 🎯 What You Can Do Now

### ✅ Current Capabilities:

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

### ⚠️ Not Yet in UI (Can Be Added):

1. **Search by MSISDN:**
   - Can search subscribers by phone number
   - Find subscriber by contact number

2. **Location Display:**
   - Show TAI in subscriber list
   - Display cell information
   - Show location on map

3. **Real-Time Location:**
   - Query AMF for current location
   - Update location in real-time
   - Track location changes

## 📝 Summary

### Contact Number (MSISDN):
- ✅ **Yes**, system supports MSISDN
- ✅ Phone numbers are stored
- ✅ Can identify subscribers by phone number
- ✅ MSISDN is displayed in UI
- ⚠️ Search by MSISDN can be added

### Location Tracking:
- ✅ **Yes**, Open5GS tracks location
- ✅ AMF tracks TAI and cell ID
- ✅ Location data is available
- ⚠️ Location display not yet in UI
- ⚠️ Can be added to Web UI

### How to Add:

1. **Search by MSISDN**: Add search function
2. **Location Display**: Add location endpoint
3. **Real-Time Tracking**: Query AMF for location
4. **Location History**: Store location updates

---

**Yes, it can connect using contact number and track location! The foundation is there - we can add the UI features if you want.** 🎯




