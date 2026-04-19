# 🍎 Fruit Classification System

A complete fruit classification and quality assessment system with backend server, mobile app, and hardware integration.

**Features:**
- Deep learning model with 99% accuracy  
- Classifies 28 fruit types (14 fruits × 2 conditions: healthy/rotten)
- Real-time processing: 50-100ms per image
- Web interface, mobile app (Flutter), and Arduino integration
- SQLite database for classification logs

---

## 📸 Gallery

| System Architecture | Demo #1 | Demo #2 |
|---|---|---|
| ![System](images/Gemini_Generated_Image_ac3yzoac3yzoac3y.png) | ![Demo1](images/photo_2026-04-09_09-27-24.jpg) | ![Demo2](images/photo_2026-04-09_09-27-29.jpg) |

---

## 📂 Project Structure

```
fruit_programs/
├── backend/                     # Python Flask backend
│   ├── config.py               # Configuration settings
│   ├── model_service.py        # ML model inference
│   ├── camera_service.py       # Camera handling
│   ├── database_service.py     # Database operations
│   ├── arduino_service.py      # Arduino integration
│   ├── routes.py               # API endpoints
│   └── state.py
├── fruit_classification_machine/  # Flutter mobile app
├── newmodel/                    # ML models
│   └── best.pt                 # YOLOv8 model (99% accuracy)
├── data/fruit_classification.db    # SQLite database
├── logs/                        # Application logs
├── requirements.txt             # Python dependencies
└── server.py                   # Flask server entry
```

---

## 🚀 Quick Start

### Install Dependencies
```bash
pip install -r requirements.txt
```

### Start Backend Server
```bash
python server.py
```

Server runs at: `http://localhost:5000`

### Start Mobile App
```bash
cd fruit_classification_machine
flutter pub get
flutter run
```

---

## 🧠 Classification System

- **Model**: best.pt (99% accuracy)
- **Classes**: 28 (14 fruits × 2 conditions)
- **Fruits**: Apple, Banana, Bell Pepper, Carrot, Cucumber, Grape, Guava, Jujube, Mango, Orange, Pomegranate, Potato, Strawberry, Tomato
- **Input**: 224×224 RGB images
- **Processing**: 50-100ms per image
- **Threshold**: 0.5 confidence

---

## 📱 API Endpoints

| Method | Endpoint | Purpose |
|--------|----------|---------|
| GET | `/health` | Server health check |
| GET | `/video` | Live video stream |
| POST | `/classify` | Classify image |
| GET | `/api/stats` | Statistics |

---

## ⚙️ Configuration

Edit `backend/config.py`:

```python
CAMERA_ID = 0
MODEL_PATH = 'newmodel/best.pt'
SCORE_THRESHOLD = 0.5
SERIAL_PORT = '/dev/ttyACM0'
```

---

## 🔧 System Requirements

- **Python**: 3.10+
- **TensorFlow/PyTorch**: Latest
- **OpenCV**: 4.5+
- **Flutter**: 3.10+ (for mobile)
- **Camera**: USB webcam

---

## 🐛 Troubleshooting

**Camera not detected:**
```bash
ls /dev/video*
```

**Model loading failed:**
```bash
ls -lh newmodel/best.pt
```

**Port 5000 already in use:**
```bash
kill -9 $(lsof -t -i:5000)
```

---

## 📚 Documentation

- **[ARCHITECTURE.md](ARCHITECTURE.md)** - System design and architecture

---

## 🛠️ Technology Stack

- **Backend**: Flask, TensorFlow/PyTorch
- **Mobile**: Flutter (iOS/Android/Web)
- **Database**: SQLite
- **Image Processing**: OpenCV
- **Hardware**: Arduino with PySerial
- **Camera**: USB/Webcam

---

**Last Updated**: April 19, 2026
