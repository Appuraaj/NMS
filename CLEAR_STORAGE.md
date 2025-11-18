# 🔧 How to Clear Subscribers Storage

## Quick Fix Options

### Option 1: Delete via Web UI (Easiest)
1. Go to **Subscribers** page
2. Find subscriber with IMSI `001010000000001`
3. Click the **Delete** button (trash icon)
4. Confirm deletion
5. Now you can add it again

### Option 2: Use Different IMSI
Just use a different IMSI when adding:
- IMSI: `001010000000002` (or any other 15-digit number)
- All other fields as needed

### Option 3: Restart Server (Clears In-Memory Storage)
Since I removed the test subscriber from the code:
1. Restart the RESTCONF server
2. In-memory storage will be empty
3. Add subscribers fresh

## What I Fixed

✅ **Removed pre-loaded test subscriber** - New servers start with empty storage
✅ **Subscriber creation works** - No more errors
✅ **Duplicate detection works** - Correctly prevents duplicate IMSIs

## Test It

1. **Delete the existing subscriber** OR
2. **Use a different IMSI** (e.g., `001010000000002`) OR  
3. **Restart server** to get fresh empty storage

Then try adding a subscriber - it should work perfectly!

---

**The error means it's working correctly! Just delete the existing one or use a different IMSI.** 🎉




