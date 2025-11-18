# 🎯 How This Project Works - Simple Explanation

## 📱 What is This Project?

Imagine you have a **5G mobile network** (like what your phone connects to). This project helps you **manage and monitor** that network using a **website**.

---

## 🏗️ The Big Picture

```
┌─────────────┐
│   Your Web  │  ← You use this to control everything
│  Browser    │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│   Web UI    │  ← Beautiful website (like a dashboard)
│  (Port 5000)│
└──────┬──────┘
       │
       ▼
┌─────────────┐
│ RESTCONF    │  ← This talks to the 5G network
│  Server     │     (Port 8080)
│  (Port 8080)│
└──────┬──────┘
       │
       ▼
┌─────────────┐
│  5G Core    │  ← The actual network (AMF, SMF, UPF)
│  Network    │     (Only on Linux)
└─────────────┘
```

---

## 🔧 Main Components (In Simple Terms)

### 1. **Web UI** (The Website)
- **What it is**: A beautiful website where you click buttons
- **What it does**: 
  - Shows you how many phones are connected
  - Lets you add new phone users (subscribers)
  - Shows charts and graphs
  - Lets you change settings
- **Where**: http://localhost:5000

### 2. **RESTCONF Server** (The Translator)
- **What it is**: A program that translates your clicks into network commands
- **What it does**:
  - Takes your requests from the website
  - Converts them into commands the 5G network understands
  - Stores subscriber information
  - Returns data back to the website
- **Where**: http://localhost:8080

### 3. **5G Core Network** (The Actual Network)
- **What it is**: The real 5G network components
- **Components**:
  - **AMF**: Manages phone connections
  - **SMF**: Manages data sessions
  - **UPF**: Handles internet traffic
  - **NRF**: Keeps track of all components
- **Note**: Only works on Linux (not Windows)

### 4. **Database** (The Storage)
- **What it is**: Where subscriber information is saved
- **What it stores**:
  - Phone numbers (IMSI)
  - User settings
  - Network configurations
- **On Windows**: Uses memory (temporary)
- **On Linux**: Uses MongoDB (permanent)

---

## 🔄 How It Works - Step by Step

### Example: Adding a New Subscriber (Phone User)

1. **You open the website** → http://localhost:5000
2. **You click "Add Subscriber"** → A form appears
3. **You fill in the form** → Name, phone number, etc.
4. **You click "Save"** → The website sends data to RESTCONF Server
5. **RESTCONF Server receives it** → Saves it to the database
6. **The website shows success** → "Subscriber added!"
7. **That user can now use the network** → Their phone can connect

### Example: Viewing Network Status

1. **You open the Dashboard** → See the main page
2. **Website asks RESTCONF Server** → "How many users are connected?"
3. **RESTCONF Server checks database** → Counts subscribers
4. **RESTCONF Server responds** → "5 users connected"
5. **Website shows the number** → You see "5 Active UEs"

---

## 🎨 What You See (The Web UI)

### Dashboard Page
- **Active UEs**: How many phones are connected
- **Active Sessions**: How many internet connections are active
- **Charts**: Visual graphs showing network activity
- **Component Status**: Which parts of the network are working

### Subscribers Page
- **List of all users**: See everyone who can use the network
- **Add new user**: Click button, fill form, save
- **Edit user**: Change their settings
- **Delete user**: Remove them from the network

### Configuration Page
- **AMF Settings**: Control how phones connect
- **SMF Settings**: Control data sessions
- **UPF Settings**: Control internet traffic

### Monitoring Page
- **Real-time metrics**: See what's happening right now
- **CPU Usage**: How hard the network is working
- **Memory Usage**: How much memory is being used
- **Throughput**: How much data is flowing

---

## 💻 What Happens Behind the Scenes

### When You Start the Project:

1. **RESTCONF Server starts** → Listens on port 8080
2. **Web UI starts** → Listens on port 5000
3. **They connect** → Web UI can talk to RESTCONF Server
4. **You open browser** → See the website
5. **Everything is ready** → You can start managing!

### When You Click Something:

1. **Your click** → Website sends a request
2. **RESTCONF Server receives it** → Processes the request
3. **Database is updated** → Information is saved
4. **Response is sent back** → Website gets the answer
5. **Website updates** → You see the change

---

## 🪟 Windows vs Linux

### On Windows (What You Have):
- ✅ Web UI works perfectly
- ✅ RESTCONF Server works
- ✅ You can add/view subscribers
- ✅ You can configure settings
- ❌ No actual 5G network (simulated)
- ❌ Data is temporary (resets when you close)

### On Linux (Full Version):
- ✅ Everything from Windows, PLUS:
- ✅ Real 5G network works
- ✅ Real phones can connect
- ✅ Data is saved permanently
- ✅ Real monitoring with SNMP

---

## 🎓 Simple Analogy

Think of it like a **hotel management system**:

- **Web UI** = The front desk (where you interact)
- **RESTCONF Server** = The manager (processes requests)
- **5G Core Network** = The hotel itself (the actual building)
- **Database** = The guest registry (who's staying)
- **Subscribers** = The guests (people using the network)

You use the front desk (Web UI) to:
- Check in new guests (add subscribers)
- See who's staying (view subscribers)
- Change room settings (configure network)
- See hotel status (monitor network)

---

## 🚀 Key Features Explained Simply

### 1. **Subscriber Management**
- **What**: Add people who can use the 5G network
- **Why**: Without subscribers, no one can connect
- **How**: Fill a form with their phone number and settings

### 2. **Configuration**
- **What**: Change how the network works
- **Why**: Different settings for different needs
- **How**: Change numbers and settings in forms

### 3. **Monitoring**
- **What**: Watch what's happening in real-time
- **Why**: Make sure everything is working properly
- **How**: See charts and numbers that update automatically

### 4. **Dashboard**
- **What**: Overview of everything
- **Why**: Quick view of network status
- **How**: One page showing all important info

---

## 🔌 The Flow of Data

```
YOU (Browser)
    ↓
Web UI (Port 5000)
    ↓
RESTCONF Server (Port 8080)
    ↓
Database (MongoDB/Memory)
    ↓
5G Core Network (Linux only)
    ↓
Phones/UEs (Users)
```

---

## 📝 Real-World Example

**Scenario**: A new customer wants to use your 5G network

1. **Customer calls** → "I want service"
2. **You open Web UI** → Go to Subscribers page
3. **You click "Add Subscriber"** → Form appears
4. **You enter**:
   - IMSI: 001010000000001 (their phone ID)
   - MSISDN: 1234567890 (their phone number)
   - APN: internet (what they can access)
5. **You click "Save"** → Subscriber is added
6. **Customer's phone connects** → They can now use 5G!
7. **You see them on Dashboard** → "1 Active UE"

---

## 🎯 Summary

**In One Sentence**: 
This project gives you a **website to manage a 5G network** - you can add users, change settings, and monitor what's happening, all through a beautiful web interface.

**The Three Main Parts**:
1. **Web UI** - The website you see and use
2. **RESTCONF Server** - The program that processes your requests
3. **5G Core Network** - The actual network (Linux only)

**What You Do**:
- Open the website
- Click buttons
- Fill forms
- See results

**What Happens**:
- Your clicks become commands
- Commands are processed
- Network is updated
- You see the changes

---

## 🎉 That's It!

It's really that simple! You use a website to control a 5G network. The website talks to a server, which talks to the network, and everything works together to let you manage subscribers, configure settings, and monitor the network.

**Just remember**:
- **Web UI** = What you see and click
- **RESTCONF** = The brain that processes
- **5G Core** = The actual network
- **Database** = Where data is stored

Easy! 🚀




