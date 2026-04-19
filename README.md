# 🍎 Fruit Classification System

> **Automated fruit quality assessment using Deep Learning**

An intelligent system that automatically classifies fruits and determines their quality status (healthy or rotten) in real-time. Perfect for agricultural production lines and quality control operations.

---

## ⚡ Key Features

✅ **99% Accuracy** - Deep learning model trained on thousands of fruit images  
✅ **28 Fruit Types** - 14 fruits × 2 conditions (healthy/rotten)  
✅ **Real-Time Processing** - 50-100ms per image classification  
✅ **Multiple Interfaces** - Web, Mobile (Flutter), and Hardware (Arduino) integration  
✅ **Database Logging** - Complete audit trail of all classifications  
✅ **Easy Setup** - Simple installation with pip and configuration files  

---

## 📊 System Visualization

### Architecture Diagram
![Architecture](images/digram.png)

### Pipeline Flow
![Pipeline](images/digram2.png)

### Live Demo Screenshots
| System Architecture | Demo #1 | Demo #2 |
|---|---|---|
| ![System](images/Gemini_Generated_Image_ac3yzoac3yzoac3y.png) | ![Demo1](images/photo_2026-04-09_09-27-24.jpg) | ![Demo2](images/photo_2026-04-09_09-27-29.jpg) |

---

## 🎯 Supported Fruits

**14 Fruit Types** (each with Healthy & Rotten classification):

🍎 Apple | 🍌 Banana | 🫑 Bell Pepper | 🥕 Carrot | 🥒 Cucumber | 🍇 Grape | 🍈 Guava | 📍 Jujube | 🥭 Mango | 🍊 Orange | 🍒 Pomegranate | 🥔 Potato | 🍓 Strawberry | 🍅 Tomato

---

## 📂 Project Structure

```
fruit_programs/
│
├── 📁 backend/                          # Flask Server (Port 5000)
│   ├── config.py                       # Configuration & settings
│   ├── server.py                       # Main Flask app
│   ├── routes.py                       # API endpoints
│   ├── model_service.py                # ML model loading & inference
│   ├── camera_service.py               # Camera capture & streaming
│   ├── database_service.py             # SQLite operations
│   ├── arduino_service.py              # Arduino/Hardware control
│   └── state.py                        # Application state
│
├── 📁 fruit_classification_machine/     # Flutter Mobile App
│   ├── lib/                            # Dart source code
│   ├── android/                        # Android build
│   ├── ios/                            # iOS build
│   └── pubspec.yaml                    # Dependencies
│
├── 📁 newmodel/                        # ML Models
│   └── best.pt                         # YOLOv8 Model (99% accuracy)
│
├── 📁 data/
│   └── fruit_classification.db         # SQLite Database (auto-created)
│
├── 📁 logs/                            # Application logs
├── requirements.txt                    # Python dependencies
└── README.md                           # This file
```

---

## 🚀 Getting Started

### Step 1: Install Python Dependencies

```bash
# Clone the repository
git clone https://github.com/AbdoTechno/fruit-classification.git
cd fruit-classification

# Install required packages
pip install -r requirements.txt
```

### Step 2: Start the Backend Server

```bash
python server.py
```

✅ **Success!** Server will start at: `http://localhost:5000`

You should see:
```
Starting Fruit Classification Server...
Server running at http://localhost:5000
Live video at http://localhost:5000/video
```

### Step 3: Test the Server (Optional)

```bash
# Check if server is healthy
curl http://localhost:5000/health

# Expected response:
# {"status": "healthy", "camera": true, "model": true}
```

### Step 4: Start Mobile App (Optional)

```bash
cd fruit_classification_machine
flutter pub get
flutter run
```

---

## 📱 How to Use

### Via Web Browser
1. Open: `http://localhost:5000`
2. Click "Capture" or upload an image
3. View instant classification result
4. Check confidence score and fruit condition

### Via Mobile App (Flutter)
1. Launch the Flutter app
2. Point camera at fruit
3. Tap "Classify" button
4. See result: Fruit Type + Condition + Confidence %

### Via API (Programmatic)

```bash
# Send image for classification
curl -X POST http://localhost:5000/classify \
  -F "image=@fruit_image.jpg"

# Response:
# {
#   "fruit_type": "Apple",
#   "condition": "Healthy",
#   "confidence": 0.9876,
#   "processing_time_ms": 75
# }
```

---

## 🔧 Configuration

Edit `backend/config.py` to customize:

```python
# Camera settings
CAMERA_ID = 0                           # USB camera device ID (0 = first camera)

# Model settings
MODEL_PATH = 'newmodel/best.pt'         # Path to YOLOv8 model
SCORE_THRESHOLD = 0.5                   # Minimum confidence threshold

# Hardware settings
SERIAL_PORT = '/dev/ttyACM0'            # Arduino port (Linux/Mac)
# SERIAL_PORT = 'COM3'                  # Windows equivalent

# Server settings
HOST = '0.0.0.0'
PORT = 5000
DEBUG = False
```

---

## 📊 API Reference

### Health Check
```
GET /health
Response: {"status": "healthy", "camera": true, "model": true}
```

### Live Video Stream
```
GET /video
Returns: JPEG video stream for web display
```

### Classify Image
```
POST /classify
Body: multipart/form-data with image file
Response: JSON with fruit_type, condition, confidence, processing_time_ms
```

### Get Statistics
```
GET /api/stats
Response: JSON with total_classifications, accuracy_stats, etc.
```

---

## 🔧 System Requirements

| Requirement | Version | Notes |
|---|---|---|
| **Python** | 3.10+ | Required for backend |
| **TensorFlow/PyTorch** | Latest | For model inference |
| **OpenCV** | 4.5+ | Image processing |
| **Flutter** | 3.10+ | Mobile app (optional) |
| **Camera** | USB Webcam | Any standard USB camera works |
| **OS** | Linux/Windows/macOS | Cross-platform compatible |
| **RAM** | 4GB+ | Recommended |
| **Disk** | 100MB+ | For models and database |

---

## 🧠 Classification Model

| Property | Value |
|---|---|
| **Model Type** | YOLOv8 (Object Detection) |
| **Accuracy** | 99% |
| **Input Size** | 224×224 RGB images |
| **Output Classes** | 28 (14 fruits × 2 conditions) |
| **Processing Speed** | 50-100ms per image |
| **Confidence Threshold** | 0.5 (50%) |
| **Model Size** | ~100MB |
| **Framework** | PyTorch |

---

## 🐛 Troubleshooting

### ❌ "Camera not found" error

```bash
# Check available cameras
ls /dev/video*              # Linux/Mac
# OR
# Use Device Manager → Imaging Devices  # Windows

# Solution: Update CAMERA_ID in config.py
# If multiple cameras: try CAMERA_ID = 0, 1, 2, etc.
```

### ❌ "Model loading failed" error

```bash
# Verify model file exists
ls -lh newmodel/best.pt

# Check PyTorch installation
python -c "import torch; print(torch.__version__)"

# Reinstall if needed
pip install --upgrade torch
```

### ❌ "Port 5000 already in use" error

```bash
# Find and kill the process using port 5000
lsof -i :5000              # List processes
kill -9 <PID>              # Kill the process

# OR use different port - Edit config.py: PORT = 8080
```

### ❌ "ImportError: No module named 'cv2'" (OpenCV)

```bash
# Install OpenCV
pip install opencv-python opencv-contrib-python
```

### ❌ Database errors

```bash
# Database is auto-created on first run
# If corrupted, delete it:
rm data/fruit_classification.db

# Server will recreate it automatically
```

---

## 📈 Performance Metrics

| Metric | Value |
|---|---|
| **Accuracy** | 99% |
| **Processing Time** | 50-100ms per image |
| **Throughput** | 10-20 images/second |
| **Memory Usage** | ~500MB at runtime |
| **Database Size** | Grows by ~1KB per classification |
| **Model Load Time** | ~2-3 seconds on startup |

---

## 📚 Documentation

- **[ARCHITECTURE.md](ARCHITECTURE.md)** - Detailed system architecture and component descriptions
- **[requirements.txt](requirements.txt)** - Complete list of Python dependencies

---

## 🛠️ Technology Stack

| Component | Technology |
|---|---|
| **Backend Framework** | Flask 2.3+ |
| **ML Framework** | PyTorch / TensorFlow |
| **Model** | YOLOv8 |
| **Image Processing** | OpenCV 4.5+ |
| **Database** | SQLite |
| **Mobile App** | Flutter 3.10+ |
| **Hardware Integration** | PySerial (Arduino) |
| **Python Version** | 3.10+ |

---

## 💡 Tips & Best Practices

✅ **Good Image Capture:**
- Ensure good lighting (at least 500 lux)
- Capture fruit against plain background
- Position fruit directly under camera
- Ensure full fruit is visible in frame

✅ **For Best Results:**
- Keep camera clean and focused
- Update models regularly if needed
- Monitor confidence scores
- Review low-confidence classifications

✅ **Maintenance:**
- Clean camera lens weekly
- Check database size monthly
- Update dependencies periodically
- Monitor logs for errors

---

## 📞 Support

**Having issues?**

1. Check the [Troubleshooting](#-troubleshooting) section
2. Review logs in `logs/` directory
3. Verify `backend/config.py` settings
4. Ensure all dependencies are installed: `pip install -r requirements.txt`

---

## 📄 License & Attribution

This project uses:
- **PyTorch** - Deep learning framework
- **OpenCV** - Computer vision library
- **Flask** - Web framework
- **Flutter** - Mobile framework
- **YOLOv8** - Object detection model

---

## 📅 Version History

| Version | Date | Notes |
|---|---|---|
| v1.0 | April 19, 2026 | Initial release |

---

## 🎯 Quick Reference Card

| Task | Command |
|---|---|
| **Install deps** | `pip install -r requirements.txt` |
| **Start server** | `python server.py` |
| **Test API** | `curl http://localhost:5000/health` |
| **Check camera** | `ls /dev/video*` |
| **View logs** | `tail -f logs/app.log` |
| **Start Flutter app** | `cd fruit_classification_machine && flutter run` |
| **Database location** | `data/fruit_classification.db` |
| **Config file** | `backend/config.py` |

---

**Last Updated:** April 19, 2026  
**Repository:** https://github.com/AbdoTechno/fruit-classification  
**Python Version:** 3.10+  
**Status:** ✅ Production Ready
