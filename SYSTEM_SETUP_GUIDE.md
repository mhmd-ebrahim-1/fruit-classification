# 🍋 Fruit Classification Machine - Complete System Setup

**Production-Ready System with Flask Backend, Flutter Mobile App, and Arduino Integration**

---

## 📋 Table of Contents

1. [System Architecture](#system-architecture)
2. [Prerequisites](#prerequisites)
3. [Backend Setup (Flask)](#backend-setup-flask)
4. [Mobile App Setup (Flutter)](#mobile-app-setup-flutter)
5. [Arduino Setup](#arduino-setup)
6. [Network Configuration](#network-configuration)
7. [Running the System](#running-the-system)
8. [API Documentation](#api-documentation)
9. [Troubleshooting](#troubleshooting)

---

## 🏗️ System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Fruit Classification System              │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌──────────────────┐         ┌──────────────────────┐      │
│  │  Arduino Uno     │         │   Computer/Pi        │      │
│  │                  │◄───────►│   Flask Backend      │      │
│  │ • Motor Driver   │ Serial  │ • Camera Feed        │      │
│  │ • Servo Motor    │  (9600) │ • AI Model           │      │
│  │ • PID Control    │         │ • Database           │      │
│  └──────────────────┘         │ • REST API           │      │
│                               └──────────────────────┘      │
│                                        ▲                     │
│                                  HTTP  │                     │
│                                 (5000) │                     │
│                                        ▼                     │
│                          ┌─────────────────────┐             │
│                          │  Flutter Mobile App │             │
│                          │ • Dashboard         │             │
│                          │ • Control Panel     │             │
│                          │ • Analytics         │             │
│                          └─────────────────────┘             │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

---

## ✅ Prerequisites

### General
- Local Network (WiFi or Ethernet)
- IP address discovery capability
- USB cables for Arduino and camera

### Backend Requirements
- Python 3.8 or higher
- OpenCV compatible camera
- TensorFlow 2.13+ (pre-installed)
- Arduino (optional, system runs in simulation mode)

### Mobile App Requirements
- Android device with Flutter (3.0+) or iOS
- Camera permission enabled
- Network connectivity

### Arduino Requirements
- Arduino Uno / Mega
- L298N Motor Driver
- SG90 Servo Motor
- 12V Power Supply
- ArduinoJson library

---

## 🚀 Backend Setup (Flask)

### Step 1: Install Python Dependencies

```bash
cd backend
python -m venv venv

# Windows
venv\Scripts\activate

# Linux/Mac
source venv/bin/activate

pip install -r requirements.txt
```

### Step 2: Configure Environment

```bash
cp .env.example .env
```

Edit `.env`:
```env
FLASK_ENV=development
CAMERA_SOURCE=0
ARDUINO_PORT=COM3        # or /dev/ttyUSB0 on Linux
CAMERA_WIDTH=640
CAMERA_HEIGHT=480
MODEL_PATH=./models/lemon_quality
```

### Step 3: Create Data Directories

```bash
mkdir -p data
mkdir -p logs
```

### Step 4: Start Backend Server

```bash
python app.py
```

**Expected Output:**
```
============================================================
🚀 Fruit Classification Machine - Backend Server
============================================================
Environment: development
Local IP: 192.168.1.100
Port: 5000
URL: http://192.168.1.100:5000

API Endpoints:
  - Video Feed: http://192.168.1.100:5000/api/video_feed
  - Predict: http://192.168.1.100:5000/api/predict
  - Stats: http://192.168.1.100:5000/api/stats
  - Health: http://192.168.1.100:5000/api/health
============================================================
```

✅ Backend is running if you see "✓ Camera service started"

---

## 📱 Mobile App Setup (Flutter)

### Step 1: Install Flutter

Download from [flutter.dev](https://flutter.dev/docs/get-started/install)

```bash
flutter --version
```

### Step 2: Install Dependencies

```bash
cd fruit_app
flutter pub get
```

### Step 3: Configure Server IP

Edit `lib/core/appconstants/app_constants.dart`:
```dart
static const String defaultServerIP = '192.168.1.100';
```

### Step 4: Run on Device/Emulator

```bash
# List devices
flutter devices

# Run on Android device
flutter run -d android

# Run on iOS device
flutter run -d ios

# Run on desktop (Windows/Linux)
flutter run -d windows
```

### Step 5: Configure Server in App

1. Open the app
2. Go to **Settings** tab
3. Enter Flask backend IP address
4. Press **Confirm**

---

## 🔌 Arduino Setup

### Step 1: Install Arduino IDE

Download from [arduino.cc](https://www.arduino.cc/en/software)

### Step 2: Install Libraries

In Arduino IDE:
- **Sketch** → **Include Library** → **Manage Libraries**
- Search and install: `ArduinoJson` (v6.19.0+)

### Step 3: Hardware Connections

**Motor Driver (L298N):**
```
L298N  →  Arduino
IN1    →  Pin 7
IN2    →  Pin 8
ENA    →  Pin 9 (PWM)
GND    →  GND
12V    →  +12V Power
```

**Servo (SG90):**
```
Servo    →  Arduino
Signal   →  Pin 10
+5V      →  +5V
GND      →  GND
```

**Status LED (Optional):**
```
LED     →  Arduino
Anode   →  Pin 13
Cathode →  GND (via resistor)
```

### Step 4: Upload Code

1. Open `ARDUINO_CODE.ino` in Arduino IDE
2. Select **Tools** → **Board** → **Arduino Uno**
3. Select **Tools** → **Port** → COM3 (or your port)
4. Click **Upload** (→)

### Step 5: Verify Upload

- Open **Tools** → **Serial Monitor**
- Set baud rate to **9600**
- You should see: `{"status":"ready"}`
- LED should blink 3 times on startup

---

## 🌐 Network Configuration

### Finding Your Computer's IP Address

**Windows:**
```cmd
ipconfig
# Look for "IPv4 Address" (e.g., 192.168.1.100)
```

**Linux/Mac:**
```bash
ifconfig
# or
hostname -I
```

### Verifying Connection

Test from mobile app or curl:
```bash
curl http://192.168.1.100:5000/api/health
```

Expected response:
```json
{
  "status": "healthy",
  "timestamp": "2024-04-18T10:30:45.123456"
}
```

### Firewall Configuration

**Windows Firewall:**
- Allow Python to access the network
- Or disable firewall for testing (not recommended for production)

**Linux/Mac:**
```bash
sudo ufw allow 5000
```

---

## ▶️ Running the System

### Quick Start (3 Steps)

**Terminal 1 - Start Backend:**
```bash
cd backend
python app.py
```

**Terminal 2 - Arduino Connection (if available):**
- Upload Arduino code using Arduino IDE
- Should auto-connect via COM port

**Terminal 3 - Start Flutter App:**
```bash
cd fruit_app
flutter run
```

### System Check

All systems running when you see:
- ✅ Flask backend: "✓ Camera service started"
- ✅ Arduino: LED blinking (if connected)
- ✅ Mobile app: Connected status shown

---

## 📡 API Documentation

### Key Endpoints

**Health Check:**
```
GET /api/health
Response: {"status": "healthy", "timestamp": "..."}
```

**Video Stream:**
```
GET /api/video_feed
Response: MJPEG binary stream (display in img src)
```

**Get Prediction:**
```
GET /api/predict
Response: {
  "fruit_type": "lemon_normal",
  "confidence": 0.9234,
  "quality": "Good",
  "timestamp": "2024-04-18T10:30:45.123456"
}
```

**Set Motor Speed:**
```
POST /api/control/motor
Body: {"speed": 150}
Response: {"status": "success", "speed": 150}
```

**Set Servo Angle:**
```
POST /api/control/servo
Body: {"angle": 90}
Response: {"status": "success", "angle": 90}
```

**Set PID Values:**
```
POST /api/control/pid
Body: {"Kp": 1.2, "Ki": 0.1, "Kd": 0.3}
Response: {"status": "success", "pid": {...}}
```

**Get Statistics:**
```
GET /api/stats
Response: {
  "total_processed": 523,
  "fruit_distribution": {"lemon_normal": 412, ...},
  "avg_confidence": 0.8756
}
```

---

## 🐛 Troubleshooting

### Backend Issues

**"Camera not found"**
- Check camera is connected
- Try different camera index (0, 1, 2) in .env
- Linux: `ls /dev/video*`

**"Model loading error"**
- Verify path to model in .env
- Check model directory exists
- Ensure TensorFlow version matches

**"Arduino connection failed"**
- System runs in simulation mode automatically
- Check COM port in .env (Windows) or /dev/ttyUSB0 (Linux)
- Try different baud rates if custom Arduino code

**"Port 5000 already in use"**
```bash
# Windows
netstat -ano | findstr :5000
taskkill /PID [PID] /F

# Linux/Mac
lsof -i :5000
kill -9 [PID]
```

### Mobile App Issues

**"Cannot connect to server"**
- Verify Flask backend is running
- Check IP address is correct
- Both devices must be on same network
- Disable firewall temporarily for testing

**"Video stream not showing"**
- Check video stream endpoint: `http://IP:5000/api/video_feed`
- Verify camera is working
- Check camera permissions on computer

**"App crashes on startup"**
- Check Flutter dependencies: `flutter pub get`
- Run: `flutter clean` then `flutter run`
- Check Android/iOS SDK versions

### Arduino Issues

**"No response from Arduino"**
- Check baud rate (should be 9600)
- Verify COM port selection
- Try re-uploading code
- Check USB cable connection

**"Motor not moving"**
- Verify power supply (12V)
- Check motor driver connections
- Test with Arduino serial monitor directly
- Verify PWM pin (9) is working

**"Servo not responding"**
- Check servo pin connection (Pin 10)
- Verify +5V supply to servo
- Check servo voltage (should be 5V, not 12V)
- Test with standard servo example

---

## 📞 Support & Documentation

- **Backend README**: `backend/README.md`
- **API Examples**: Check `backend/README.md` for full endpoint documentation
- **Arduino Code**: Comments in `ARDUINO_CODE.ino`
- **Flutter Code**: Inline comments in source files

---

## 🔐 Security Notes

Before production deployment:
- [ ] Add authentication to API
- [ ] Enable HTTPS/SSL
- [ ] Set strong passwords
- [ ] Implement rate limiting
- [ ] Validate all inputs
- [ ] Use environment variables for secrets
- [ ] Enable firewall rules

---

## 📦 Project Files

```
programs/
├── backend/                    # Flask backend
│   ├── app.py
│   ├── config/
│   ├── services/
│   ├── routes/
│   ├── utils/
│   ├── requirements.txt
│   └── README.md
├── fruit_app/                  # Flutter app
│   ├── lib/
│   │   ├── main.dart
│   │   ├── core/
│   │   └── features/
│   ├── pubspec.yaml
│   └── README.md
├── ARDUINO_CODE.ino           # Arduino firmware
├── SYSTEM_SETUP_GUIDE.md      # This file
└── README.md                  # Quick start
```

---

## ✨ What's Next?

- ✅ System is ready for development
- 🔄 Optimize performance for production
- 📊 Add more analytics and reporting
- 🔐 Implement user authentication
- ☁️ Deploy to cloud if needed
- 📈 Scale to handle more cameras/devices

---

**Happy Classifying! 🍋**

For issues or questions, refer to individual README files in each module.
