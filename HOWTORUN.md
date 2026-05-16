# SaLi Resto - How To Run

Every time you restart your laptop, follow these steps in order.
Reviews will not load if the backend server is not running first.


---


## Prerequisites (One-time Setup)

Make sure these are already installed on your machine before you start:

| Tool | Purpose | How to check |
|------|---------|--------------|
| Flutter SDK | Run the mobile app | `flutter --version` |
| Node.js | Run the backend server | `node --version` |
| PostgreSQL | Database for reviews | Check pgAdmin or `psql --version` |
| Android Phone or Emulator | To run the app on | Connect phone via USB |


---


## Step 1 - Start the Backend Server

This needs to be running before you open the app on your phone.

Open a terminal and run these commands:

```bash
cd C:\Users\CATBAGAN\Documents\PROGRAMMING\SaliResto-1\backend
node server.js
```

If it started correctly, you will see:

```
SaLi Resto API running on http://localhost:3000
Database initialized
```

Leave this terminal window open. Do not close it while you are using the app.


---


## Step 2 - Connect Your Phone

1. Enable Developer Mode on your Android phone.
2. Enable USB Debugging inside Developer Options.
3. Connect your phone to the laptop with a USB cable.
4. Run this to confirm the phone is detected:

```bash
flutter devices
```

Your phone should appear in the list. If a "Trust this computer?" popup shows on your phone, tap Trust.


---


## Step 3 - Check Your Laptop's IP Address

The app on your phone connects to the backend through your laptop's Wi-Fi IP address. If the IP changes (after a router restart, for example), reviews will stop loading.

To check your current IP, run this in PowerShell:

```powershell
Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.InterfaceAlias -like 'Wi-Fi' }
```

Or in regular CMD:

```bash
ipconfig
```

Look for the Wi-Fi section and find the IPv4 Address.

Your current IP is set to `192.168.5.213` in the code. That is already configured.

If your IP has changed, open this file and update it:

```
lib/services/api_review_service.dart
```

Change line 10 to your new IP:

```dart
static const String _baseUrl = 'http://YOUR_NEW_IP:3000/api';
```

Also make sure your phone and laptop are both connected to the same Wi-Fi network.


---


## Step 4 - Run the Flutter App

Open a second terminal (keep the backend terminal from Step 1 open) and pick one of the options below depending on what you want to run on.

**Option A - Physical Android phone (recommended)**

```bash
cd C:\Users\CATBAGAN\Documents\PROGRAMMING\SaliResto-1
flutter run -d NN6LAMEAW8AQAYIR
```

If your device ID has changed, run `flutter devices` first to get the correct one, then replace `NN6LAMEAW8AQAYIR` with whatever it shows.

**Option B - Google Chrome**

```bash
cd C:\Users\CATBAGAN\Documents\PROGRAMMING\SaliResto-1
flutter run -d chrome
```

**Option C - Microsoft Edge**

```bash
cd C:\Users\CATBAGAN\Documents\PROGRAMMING\SaliResto-1
flutter run -d edge
```

Note: When running on Chrome or Edge, the app runs as a web app in your browser. Some features that rely on native Android plugins (like certain location services) may behave differently or not work at all on web. For the full experience, use the physical phone.

The app will build and launch automatically. The first build takes a bit longer.


---


## PostgreSQL - Make Sure It Is Running

The backend talks to a local PostgreSQL database. If reviews are not saving or loading even though the backend started, PostgreSQL might not be running.

You can start it through Windows Services by searching for `services.msc`, finding the `postgresql` service, and clicking Start.

Or in PowerShell:

```powershell
Start-Service -Name "postgresql*"
```

The database connection is configured in `backend/server.js` with these settings:

```
Host:     localhost
Port:     5432
Database: sali_resto
User:     postgres
Password: 1234
```


---


## Quick Recap

Every session, run these three things in order:

```
1. Start PostgreSQL if it is not already running
2. Open terminal  ->  cd backend  ->  node server.js       (keep this open)
3. Open terminal  ->  cd ..       ->  flutter run -d <id>
```


---


## Troubleshooting

| Problem | Likely Cause | What to do |
|--------|-------------|------------|
| Reviews not loading | Backend server is not running | Run `node server.js` in the `/backend` folder |
| Reviews not loading | IP address changed | Update `_baseUrl` in `api_review_service.dart` |
| App will not connect to device | USB debugging is off | Enable it in Developer Options |
| `flutter devices` shows nothing | Phone has not trusted the computer yet | Tap Trust on your phone screen |
| Backend crashes on start | PostgreSQL is not running | Start the PostgreSQL service |
| Connection refused error | Wrong IP or backend is down | Recheck your IP and restart `node server.js` |


---


## Project Structure

```
SaliResto-1/
├── backend/
│   └── server.js                      <- Node.js API server, run this every session
├── lib/
│   ├── services/
│   │   ├── api_review_service.dart    <- Wi-Fi IP address is set here
│   │   ├── auth_service.dart
│   │   └── review_service.dart
│   └── screens/
│       └── restaurant_details_screen.dart
└── HOWTORUN.md                        <- You are reading this
```


---

Last updated: May 2026
