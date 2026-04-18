# 🍎 Fruit Classification System

A complete fruit classification and quality assessment system with backend server, mobile app, and hardware integration.

---

## 📋 Project Structure

```
fruit_programs/
├── backend/              # Python Flask server (main backend logic)
│   ├── config.py         # Configuration & model paths
│   ├── model_service.py  # Model loading & inference
│   ├── camera_service.py # Camera capture & streaming
│   ├── database_service.py
│   ├── arduino_service.py
│   ├── routes.py         # API endpoints
│   └── state.py
├── fruit_classification_machine/  # Flutter mobile app
│   ├── lib/              # Dart source code
│   ├── android/          # Android build
│   ├── ios/              # iOS build
│   └── pubspec.yaml      # Flutter dependencies
├── newmodel/             # Pre-trained ML models
│   ├── best_model.keras  # Primary model (28 classes)
│   ├── fruit_classifier_final.keras
│   ├── fruit_fresh_rotten_model.keras
│   └── fruit_classifier.tflite  # TensorFlow Lite version
├── dataset&buildingModel/  # Model training materials
│   ├── build_model.ipynb # Model training notebook
│   └── data/             # Training dataset
├── data/                 # Runtime data
│   └── fruit_classification.db
├── logs/                 # Application logs
└── server.py             # Flask server entry point
```

---

## 🚀 Quick Start

### 1️⃣ Backend Server Setup

```bash
# Navigate to project directory
cd /run/media/techno/Work/fruit_programs

# Install Python dependencies
pip install flask flask-cors opencv-python tensorflow pillow pyserial

# Start the server
python server.py
```

**Expected Output:**
```
============================================================
Starting Fruit Classification Server...
============================================================
Server running at http://localhost:5000
Video stream at http://localhost:5000/video
```

### 2️⃣ Test API Health

```bash
curl http://localhost:5000/health
```

**Response:**
```json
{
  "status": "healthy",
  "camera": true,
  "model": true
}
```

### 3️⃣ Start Flutter Mobile App

```bash
cd fruit_classification_machine

# Install dependencies
flutter pub get

# Run on device/emulator
flutter run
```

---

## 🧠 ML Models

### Available Models

| Model | Size | Type | Status |
|-------|------|------|--------|
| `best_model.keras` | 82.6 MB | Keras | ✅ Primary |
| `fruit_classifier_final.keras` | 82.6 MB | Keras | ✅ Alternative |
| `fruit_fresh_rotten_model.keras` | 68.7 MB | Keras | ✅ Optimized |
| `fruit_classifier.tflite` | 11.8 MB | TFLite | ✅ Mobile |

### Classification Output

- **28 Classes**: 14 Fruits × 2 States (Healthy/Rotten)
- **Fruits**: Apple, Banana, Bell Pepper, Carrot, Cucumber, Grape, Guava, Jujube, Mango, Orange, Pomegranate, Potato, Strawberry, Tomato
- **Input Size**: 224×224 RGB images
- **Threshold**: 0.5 confidence

---

## 📱 API Endpoints

| Method | Endpoint | Purpose |
|--------|----------|---------|
| GET | `/health` | Server health check |
| GET | `/video` | Live video stream |
| POST | `/classify` | Classify image |
| GET | `/api/stats` | Classification statistics |

---

## ⚙️ Configuration

Edit `backend/config.py` to customize:

```python
# Camera settings
CAMERA_ID = 0

# Model selection
MODEL_PATH = 'newmodel/best_model.keras'

# Classification threshold
SCORE_THRESHOLD = 0.5

# Serial port (if using Arduino)
SERIAL_PORT_DEFAULT = '/dev/ttyACM0'
```

---

## 🔧 System Requirements

- **Python**: 3.10 or higher
- **TensorFlow**: 2.12+
- **OpenCV**: 4.5+
- **Flutter**: 3.10+ (for mobile app)
- **Camera**: USB webcam
- **OS**: Linux/Windows/macOS

---

## 📊 Database

- **Location**: `data/fruit_classification.db`
- **Schema**: Classification logs with timestamps
- **Auto-created** on first run

---

## 🐛 Troubleshooting

### Camera not opening?
```bash
# Check available cameras
ls /dev/video*

# Update config
# CAMERA_ID = 0  # Change to appropriate device number
```

### Model loading fails?
```bash
# Verify model exists
ls -lh newmodel/*.keras

# Check TensorFlow installation
python -c "import tensorflow; print(tensorflow.__version__)"
```

### Server won't start?
```bash
# Check if port 5000 is in use
lsof -i :5000

# Kill existing process
kill -9 $(lsof -t -i:5000)
```

---

## 📝 Development Notes

### Adding New Models
1. Place `.keras` or `.tflite` files in `newmodel/` directory
2. Update model path in `backend/config.py`
3. Restart server

### Training New Models
- Use `dataset&buildingModel/build_model.ipynb`
- Training dataset in `dataset&buildingModel/data/`
- Generated models saved automatically

---

## 📄 License & Attribution

This project uses:
- **TensorFlow/Keras** for deep learning
- **OpenCV** for image processing
- **Flask** for backend REST API
- **Flutter** for mobile UI

---

## 📞 Support

For issues or questions:
1. Check logs in `logs/` directory
2. Review `backend/config.py` settings
3. Verify all dependencies installed correctly

---

**Last Updated**: April 18, 2026
