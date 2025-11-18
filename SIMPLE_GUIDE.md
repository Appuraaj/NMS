# 📖 Simple Guide - How to Use This Project

## 🎯 What You Need to Know (Super Simple)

### This Project = A Website to Control a 5G Network

That's it! You use a website to:
- ✅ Add phone users
- ✅ See who's connected
- ✅ Change network settings
- ✅ Watch what's happening

---

## 🖥️ How to Use It

### Step 1: Start the Servers
```bash
# Method 1: Use the script
run_project_now.bat

# Method 2: Manual
# Terminal 1:
python restconf_server.py

# Terminal 2:
cd webui
python webui_server.py
```

### Step 2: Open Your Browser
Go to: **http://localhost:5000**

### Step 3: That's It!
You'll see a website with buttons and forms. Just click around!

---

## 🎨 What Each Page Does

### 🏠 Dashboard
- **Shows**: How many people are connected
- **Shows**: Charts and graphs
- **Shows**: Network status
- **Use it for**: Quick overview

### 👥 Subscribers
- **Shows**: List of all users
- **Does**: Add new users
- **Does**: Edit users
- **Does**: Delete users
- **Use it for**: Managing who can use the network

### ⚙️ Configuration
- **Shows**: Network settings
- **Does**: Change how network works
- **Does**: Update AMF/SMF/UPF settings
- **Use it for**: Adjusting network behavior

### 📊 Monitoring
- **Shows**: Real-time statistics
- **Shows**: CPU and memory usage
- **Shows**: Data flow
- **Use it for**: Watching network performance

---

## 🔄 Common Tasks

### Adding a New User
1. Click "Subscribers" in sidebar
2. Click "Add Subscriber" button
3. Fill in the form:
   - IMSI: `001010000000001` (required)
   - MSISDN: `1234567890` (optional)
   - APN: `internet` (optional)
4. Click "Add Subscriber"
5. Done! ✅

### Viewing Network Status
1. Click "Dashboard" in sidebar
2. See the numbers and charts
3. That's it! ✅

### Changing Settings
1. Click "Configuration" in sidebar
2. Click a tab (AMF, SMF, or UPF)
3. Change the numbers
4. Click "Save Configuration"
5. Done! ✅

---

## 🎓 Think of It Like...

### A Smartphone Settings App
- You open an app
- You see options
- You change settings
- Settings are saved
- Everything updates

### This Project is Similar:
- You open the website
- You see options
- You change settings
- Settings are saved
- Everything updates

---

## 🔧 Technical Stuff (Simplified)

### Ports (Like Door Numbers)
- **5000**: Web UI (the website)
- **8080**: RESTCONF Server (the brain)

### Files (What Does What)
- **restconf_server.py**: The brain (processes requests)
- **webui_server.py**: The website server
- **index.html**: The website pages
- **app.js**: Makes the website interactive
- **style.css**: Makes it look pretty

### Database (Where Data Lives)
- **Windows**: In computer memory (temporary)
- **Linux**: In MongoDB (permanent)

---

## ❓ FAQ (Frequently Asked Questions)

### Q: Do I need to know programming?
**A**: No! Just use the website. It's like using any other website.

### Q: What if I make a mistake?
**A**: No problem! You can always delete and re-add things.

### Q: Will it break my computer?
**A**: No! It only runs on your computer, doesn't change anything important.

### Q: Do I need internet?
**A**: No! It runs on your computer (localhost).

### Q: Can I use it on Windows?
**A**: Yes! But for full 5G network, you need Linux.

### Q: Is it safe?
**A**: Yes! It only runs on your computer, not accessible from outside.

---

## 🎯 Quick Reference

### Start Everything
```bash
run_project_now.bat
```

### Open Website
```
http://localhost:5000
```

### Stop Everything
- Close the two server windows
- Or press Ctrl+C in each

### Add User
1. Subscribers → Add Subscriber
2. Fill form → Save

### View Status
1. Dashboard → See numbers

---

## 🎉 That's All You Need!

It's really that simple:
1. **Start the servers**
2. **Open the website**
3. **Click buttons**
4. **Done!**

No complicated stuff. Just a website to manage a 5G network.

**Enjoy!** 🚀




