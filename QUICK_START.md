# 🚀 Quick Start: Disease Detection System

## Prerequisites

```bash
# Python 3.10+
python --version

# TensorFlow with TFLite support
pip install tensorflow>=2.12

# Flutter 3.10+
flutter --version
```

---

## Backend Setup & Execution

### 1. Install Python Dependencies

```bash
cd /run/media/techno/Work/fruit_programs
pip install -r requirements.txt  # If exists
# OR
pip install flask flask-cors pyserial tensorflow pillow opencv-python
```

### 2. Start Server

```bash
python server.py
```

**Expected Output:**
```
Loading disease detection model...
Disease detection model loaded successfully!
============================================================
Starting Fruit Disease Detection Server...
============================================================
Server running at http://localhost:5000
Video stream at http://localhost:5000/video
API docs at http://localhost:5000/
Models: 16 Fruit Types × 2 States (Healthy/Rotten) = 28 Classes
============================================================
```

### 3. Verify Server Health

```bash
curl http://localhost:5000/health
```

**Expected Response:**
```json
{
  "status": "healthy",
  "camera": true,
  "model": true,
  "machine_running": false,
  "arduino": false,
  "serialPort": "/dev/ttyACM0"
}
```

---

## Flutter Mobile App

### 1. Build Android APK

```bash
cd fruit_classification_machine
flutter pub get
flutter build apk --release
```

**Output:** `build/app/outputs/flutter-apk/app-release.apk`

### 2. Install on Device

```bash
flutter install
```

### 3. Run in Development

```bash
flutter run
```

### 4. Configuration

**In Settings Screen:**
1. Set Backend IP: `http://[YOUR_LINUX_IP]:5000`
2. Configure Serial Port (if using Arduino): `/dev/ttyACM0`
3. Adjust PID parameters if needed
4. Test Arduino connection

---

## Hardware Setup

### Arduino Connection

```bash
# Check available ports
ls /dev/tty* | grep -E 'ACM|USB'

# Update server config if needed
# Edit backend/config.py: SERIAL_PORT_DEFAULT = "/dev/ttyACM0"
```

### Servo Positions

| Status | Angle | Track |
|--------|-------|-------|
| Healthy | 42° | Good output |
| Rotten | 148° | Defect output |

---

## System Architecture

```
┌─────────────────────────────────────────────────┐
│        Flutter Mobile App (Android)              │
│  • Live video stream display                    │
│  • Statistics dashboard                         │
│  • Control panel (start/stop)                   │
│  • Settings (serial port, PID, servo)          │
└────────────────┬────────────────────────────────┘
                 │ HTTP/REST API
                 ↓
┌─────────────────────────────────────────────────┐
│      Flask Backend Server (Python)              │
│  • Camera capture + inference                  │
│  • Model: 28 classes (disease detection)       │
│  • Database logging                            │
│  • Arduino serial communication                │
└────────────────┬────────────────────────────────┘
                 │ USB Serial
                 ↓
┌─────────────────────────────────────────────────┐
│           Arduino + Hardware                     │
│  • Motor speed control (PID)                   │
│  • Servo position control                      │
│  • Current speed feedback                      │
└─────────────────────────────────────────────────┘
```

---

## Key API Endpoints

### Video Stream
```
GET http://localhost:5000/video
# MJPEG stream for live display
```

### Current Status
```
GET http://localhost:5000/data
# JSON: machine state, statistics, classification counts
```

### Control Machine
```
POST http://localhost:5000/control
{
  "action": "start|stop|update",
  "speed": 6.0,
  "threshold": 0.5
}
```

### Settings
```
GET/POST http://localhost:5000/settings/servo
GET/POST http://localhost:5000/settings/pid
GET/POST http://localhost:5000/settings/serial-port
```

### Arduino Test
```
POST http://localhost:5000/arduino/test
# Tests connection and servo response
```

---

## Troubleshooting

### Model Not Loading

```bash
# Check model file
ls -lh newmodel/fruit_classifier.tflite
# Expected: ~12MB

# Verify TensorFlow
python -c "import tensorflow as tf; tf.lite.Interpreter('newmodel/fruit_classifier.tflite')"
```

### Camera Issues

```bash
# List available cameras
ls /dev/video*

# Check camera permissions
sudo chmod 666 /dev/video0
```

### Arduino Not Detected

```bash
# List serial ports
python -c "import serial.tools.list_ports; print([p.device for p in serial.tools.list_ports.comports()])"

# Check permissions
sudo usermod -a -G dialout $USER
# Logout and login to apply
```

### Flutter Cannot Connect

```bash
# In Flutter app Settings:
1. Get Linux machine IP: ip addr show | grep inet
2. Update Backend URL: http://[IP]:5000
3. Check firewall: sudo ufw allow 5000/tcp
```

### Database Locked

```bash
# Clear old logs if needed
rm fruit_logs.db
# Server will recreate on next run
```

---

## Performance Optimization

### Inference Speed
- TFLite model: ~50ms per frame
- Target: 20 FPS (50ms per frame)
- Typical: 15-20 FPS on CPU

### Memory Usage
- Model: ~12MB
- Runtime: ~50-100MB
- Camera buffer: ~5-10MB

### Recommendations
- Use GPU if available (Android/Raspberry Pi)
- Quantize model further for edge deployment
- Consider model distillation for mobile

---

## Monitoring

### View Server Logs

```bash
# Follow server logs
python server.py 2>&1 | tee server.log

# Check database
sqlite3 fruit_logs.db "SELECT COUNT(*) FROM fruit_logs; SELECT status, COUNT(*) FROM fruit_logs GROUP BY status;"
```

### Mobile App Logs

```bash
# Flutter logs
flutter logs

# Device logs
adb logcat | grep -i fruit
```

---

## Next: Production Deployment

1. Use WSGI server (gunicorn) instead of Flask dev server
2. Enable HTTPS/TLS for mobile-backend communication
3. Implement authentication for API endpoints
4. Deploy model on edge device (Raspberry Pi, Jetson Nano)
5. Set up monitoring and alerting
6. Configure data backup and analytics pipeline

---

## Support Files

- Model: `newmodel/fruit_classifier.tflite` (12MB)
- Config: `backend/config.py`
- Database: `fruit_logs.db` (auto-created)
- Logs: `server.log` (if redirected)

**Status:** ✅ Complete & Ready for Testing
