# 🍎 Fruit Classification System

A complete fruit classification and quality assessment system with backend server, mobile app, and hardware integration. Uses deep learning (99% accuracy) to classify 28 fruit types (14 fruits × 2 conditions: healthy/rotten).

## 📸 Gallery

| System Architecture | Demo #1 | Demo #2 |
|---|---|---|
| ![System](images/Gemini_Generated_Image_ac3yzoac3yzoac3y.png) | ![Demo1](images/photo_2026-04-09_09-27-24.jpg) | ![Demo2](images/photo_2026-04-09_09-27-29.jpg) |

---

## 📋 Project Structure

```
fruit_programs/
├── backend/                      # Python Flask server
│   ├── config.py                # Configuration
│   ├── model_service.py         # ML model inference
│   ├── camera_service.py        # Camera handling
│   ├── database_service.py      # Database operations
│   ├── arduino_service.py       # Arduino integration
│   ├── routes.py                # API endpoints
│   └── state.py
├── fruit_classification_machine/ # Flutter mobile app
├── newmodel/                    # Pre-trained ML models
│   └── best_model.keras         # Primary model (82.6 MB, 99% accuracy)
├── data/                        # Runtime database
│   └── fruit_classification.db
├── logs/                        # Application logs
├── requirements.txt             # Python dependencies
└── server.py                    # Flask entry point
```

---

## 🚀 Quick Start

### Backend Server Setup

```bash
# Install dependencies
pip install -r requirements.txt

# Start the server
python server.py
```

**Expected Output:**
```
Starting Fruit Classification Server...
Server running at http://localhost:5000
```

### Test API Health

```bash
curl http://localhost:5000/health
```

### Start Flutter Mobile App

```bash
cd fruit_classification_machine
flutter pub get
flutter run
```

---

## 🧠 ML Model

| Model | Size | Accuracy | Input | Output |
|-------|------|----------|-------|--------|
| `best_model.keras` | 82.6 MB | 99% | 224×224 RGB | 28 classes |

### Classification System

- **Classes**: 28 (14 fruits × 2 conditions: healthy/rotten)
- **Fruits**: Apple, Banana, Bell Pepper, Carrot, Cucumber, Grape, Guava, Jujube, Mango, Orange, Pomegranate, Potato, Strawberry, Tomato
- **Input Size**: 224×224 RGB images
- **Threshold**: 0.5 confidence
- **Speed**: 50-100ms per image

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

Edit `backend/config.py`:

```python
CAMERA_ID = 0                           # Camera device ID
MODEL_PATH = 'newmodel/best_model.keras'
SCORE_THRESHOLD = 0.5
SERIAL_PORT_DEFAULT = '/dev/ttyACM0'   # Arduino port
```

---

## 🔧 System Requirements

- **Python**: 3.10+
- **TensorFlow**: 2.12+
- **OpenCV**: 4.5+
- **Flutter**: 3.10+ (for mobile)
- **Camera**: USB webcam
- **OS**: Linux/Windows/macOS

---

## 📊 Database

- **Type**: SQLite
- **Location**: `data/fruit_classification.db`
- **Auto-created** on first run
- Stores classification logs with timestamps

---

## 🐛 Troubleshooting

### Camera not opening?
```bash
ls /dev/video*
# Update CAMERA_ID in backend/config.py
```

### Model loading fails?
```bash
ls -lh newmodel/best_model.keras
python -c "import tensorflow; print(tensorflow.__version__)"
```

### Server port already in use?
```bash
kill -9 $(lsof -t -i:5000)
```

---

## 📚 Documentation

- **[ARCHITECTURE.md](ARCHITECTURE.md)** - System architecture & components

---

## 📄 Technology Stack

- **TensorFlow/Keras** - Deep learning
- **OpenCV** - Image processing
- **Flask** - Backend API
- **Flutter** - Mobile UI
- **PySerial** - Arduino communication
- **SQLite** - Database

---

**Last Updated**: April 19, 2026
# 🍎 Fruit Classification System

A complete fruit classification and quality assessment system with backend server, mobile app, and hardware integration. Uses deep learning (99% accuracy) to classify 28 fruit types (14 fruits × 2 conditions: healthy/rotten).

## 📸 Gallery

| System Architecture | Demo #1 | Demo #2 |
|---|---|---|
| ![System](images/Gemini_Generated_Image_ac3yzoac3yzoac3y.png) | ![Demo1](images/photo_2026-04-09_09-27-24.jpg) | ![Demo2](images/photo_2026-04-09_09-27-29.jpg) |

---

## 📋 Project Structure

```
fruit_programs/
├── backend/                      # Python Flask server
│   ├── config.py                # Configuration
│   ├── model_service.py         # ML model inference
│   ├── camera_service.py        # Camera handling
│   ├── database_service.py      # Database operations
│   ├── arduino_service.py       # Arduino integration
│   ├── routes.py                # API endpoints
│   └── state.py
├── fruit_classification_machine/ # Flutter mobile app
├── newmodel/                    # Pre-trained ML models
│   ├── best_model.keras         # Primary (82.6 MB, 99% accuracy)
│   ├── fruit_classifier_final.keras
│   ├── fruit_fresh_rotten_model.keras
│   └── fruit_classifier.tflite  # Mobile version (11.8 MB)
├── data/                        # Runtime database
│   └── fruit_classification.db
├── logs/                        # Application logs
└── server.py                    # Flask entry point
```

---

## 🚀 Quick Start

### Backend Server Setup

```bash
# Install dependencies
pip install -r requirements.txt

# Start the server
python server.py
```

**Expected Output:**
```
============================================================
Starting Fruit Classification Server...
============================================================
Server running at http://localhost:5000
```

### Test API Health

```bash
curl http://localhost:5000/health
```

### Start Flutter Mobile App

```bash
cd fruit_classification_machine
flutter pub get
flutter run
```

---

## 🧠 ML Models

| Model | Size | Type | Accuracy | Status |
|-------|------|------|----------|--------|
| `best_model.keras` | 82.6 MB | Keras | 99% | ✅ Primary |
| `fruit_classifier_final.keras` | 82.6 MB | Keras | 97% | ✅ Alternative |
| `fruit_fresh_rotten_model.keras` | 68.7 MB | Keras | 97% | ✅ Optimized |
| `fruit_classifier.tflite` | 11.8 MB | TFLite | 95% | ✅ Mobile |

### Classification System

- **Classes**: 28 (14 fruits × 2 conditions)
- **Fruits**: Apple, Banana, Bell Pepper, Carrot, Cucumber, Grape, Guava, Jujube, Mango, Orange, Pomegranate, Potato, Strawberry, Tomato
- **Input Size**: 224×224 RGB images
- **Threshold**: 0.5 confidence
- **Speed**: 50-100ms per image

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

Edit `backend/config.py`:

```python
CAMERA_ID = 0                           # Camera device ID
MODEL_PATH = 'newmodel/best_model.keras'
SCORE_THRESHOLD = 0.5
SERIAL_PORT_DEFAULT = '/dev/ttyACM0'   # Arduino port
```

---

## 🔧 System Requirements

- **Python**: 3.10+
- **TensorFlow**: 2.12+
- **OpenCV**: 4.5+
- **Flutter**: 3.10+ (for mobile)
- **Camera**: USB webcam
- **OS**: Linux/Windows/macOS

---

## 📊 Database

- **Type**: SQLite
- **Location**: `data/fruit_classification.db`
- **Auto-created** on first run
- Stores classification logs with timestamps

---

## 🐛 Troubleshooting

### Camera not opening?
```bash
ls /dev/video*              # Check available cameras
# Update CAMERA_ID in backend/config.py
```

### Model loading fails?
```bash
ls -lh newmodel/*.keras
python -c "import tensorflow; print(tensorflow.__version__)"
```

### Server port already in use?
```bash
kill -9 $(lsof -t -i:5000)
```

---

## 📚 Documentation

- **[PRESENTATION.md](PRESENTATION.md)** - Project overview & use cases
- **[ARCHITECTURE.md](ARCHITECTURE.md)** - System architecture & components
- **[VIDEO_IMAGE_PROMPTS.md](VIDEO_IMAGE_PROMPTS.md)** - Video/image generation guides

---

## 📄 License

This project uses:
- **TensorFlow/Keras** - Deep learning
- **OpenCV** - Image processing
- **Flask** - Backend API
- **Flutter** - Mobile UI
- **PySerial** - Arduino communication

---

**Last Updated**: April 19, 2026
# 🍎 Fruit Classification System

A complete fruit classification and quality assessment system with backend server, mobile app, and hardware integration.

---

## 📸 Project Images Gallery

| Screenshot | Description |
|-----------|-------------|
| ![System Architecture](images/Gemini_Generated_Image_ac3yzoac3yzoac3y.png) | **AI-Generated System Architecture** - Comprehensive system visualization |
| ![Demo Screenshot 1](images/photo_2026-04-09_09-27-24.jpg) | **Project Demo #1** - Live demonstration |
| ![Demo Screenshot 2](images/photo_2026-04-09_09-27-29.jpg) | **Project Demo #2** - System in action |

---

## 🎬 Project Demonstrations

### 📹 Video Walkthrough Prompt
**For creating a detailed video demonstration of the project:**

```
اعمل فيديو توضيحي شامل للمشروع يغطي:

1. مقدمة عن المشروع (30 ثانية):
   - الهدف الرئيسي: تصنيف الفواكه وتحديد جودتها
   - 14 نوع فاكهة × حالتين (سليمة/تالفة)
   - 28 فئة تصنيفية

2. المكونات الرئيسية (1 دقيقة):
   - Backend Server (Flask + TensorFlow)
   - Mobile App (Flutter)
   - Hardware Integration (Arduino + Camera)
   - Database (SQLite)

3. سير العمل التقني (1.5 دقيقة):
   - التقط صورة من الكاميرا
   - معالجة الصورة (224×224 RGB)
   - تمرير من خلال نموذج ML
   - عرض النتيجة (تصنيف + ثقة)
   - حفظ في قاعدة البيانات

4. الواجهات والاستخدام (1 دقيقة):
   - واجهة الويب والـ API
   - تطبيق الموبايل Flutter
   - لوحة التحكم والإحصائيات

5. النماذج المتاحة (30 ثانية):
   - best_model.keras (82.6 MB)
   - fruit_fresh_rotten_model.keras (68.7 MB)
   - fruit_classifier.tflite (11.8 MB للموبايل)

المدة الكلية: 4-5 دقائق
```

### 🎨 Pipeline Architecture Diagram Prompt
**For creating a visual pipeline architecture diagram:**

```
اعمل صورة/مخطط توضيحي (Flowchart/Architecture Diagram) يشرح:

Pipeline المعالجة:
┌─────────────────────────────────────────────────────────┐
│                  IMAGE INPUT SOURCES                    │
│  (USB Camera / Mobile App / Web Upload)                │
└──────────────────────┬──────────────────────────────────┘
                       ↓
┌─────────────────────────────────────────────────────────┐
│              IMAGE PREPROCESSING                       │
│  (Resize to 224×224 / Normalize / Augmentation)       │
└──────────────────────┬──────────────────────────────────┘
                       ↓
┌─────────────────────────────────────────────────────────┐
│              ML MODEL INFERENCE                         │
│  (TensorFlow/Keras / Deep Neural Network)             │
│  Select Model: best.pt / best.keras / .tflite        │
└──────────────────────┬──────────────────────────────────┘
                       ↓
┌─────────────────────────────────────────────────────────┐
│              POST-PROCESSING                            │
│  (Apply Threshold 0.5 / Extract Confidence)           │
│  Output: [Fruit Type, Condition, Confidence %]        │
└──────────────────────┬──────────────────────────────────┘
                       ↓
┌──────────────┬──────────────┬──────────────────────────┐
│              ↓              ↓                          ↓
│          Display      Database      Arduino Alert
│          Result       Storage       System
│
├─ Web Interface (Flask)
├─ Mobile App (Flutter)
└─ REST API (JSON)

المتطلبات التقنية:
- Input: RGB Image (any size)
- Processing: GPU/CPU (TensorFlow)
- Output: JSON Classification Result
- Storage: SQLite Database
```

---

## 🖼️ Project Gallery & Visual Documentation

### System Architecture & Examples

The project includes comprehensive visual and text documentation:

#### 📊 **System Architecture Diagram**
- Shows interaction between Backend, Mobile App, and Hardware
- Database schema overview
- API communication flow
- View in [ARCHITECTURE.md](ARCHITECTURE.md)

#### � **Video Walkthrough & Image Generation Prompts**
- Complete video script (4-5 minutes)
- Scene-by-scene breakdown
- AI image generation prompts (Midjourney, DALL-E)
- Video editing specifications
- View in [VIDEO_IMAGE_PROMPTS.md](VIDEO_IMAGE_PROMPTS.md)


---

## �📋 Project Structure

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

---

## 📚 Additional Documentation

### 📖 Complete Documentation Files

| File | Purpose | Audience |
|------|---------|----------|
| [PRESENTATION.md](PRESENTATION.md) | **Complete project presentation with executive summary, architecture, features, use cases** | Stakeholders, Managers, Team |
| [ARCHITECTURE.md](ARCHITECTURE.md) | **Detailed system architecture with ASCII diagrams and component interactions** | Developers, Architects |
| [VIDEO_IMAGE_PROMPTS.md](VIDEO_IMAGE_PROMPTS.md) | **Detailed prompts for creating video demos and architecture diagrams** | Content Creators, Designers |

### 🖼️ Visual Resources

- **System Architecture Diagram**: See [ARCHITECTURE.md](ARCHITECTURE.md)
- **Generated Diagrams**: See [VIDEO_IMAGE_PROMPTS.md](VIDEO_IMAGE_PROMPTS.md) for image generation prompts
- **Project Gallery**: View images above in Project Gallery section

---

## 🎯 Quick Navigation

**For Project Managers**: Start with [PRESENTATION.md](PRESENTATION.md)  
**For Developers**: Check [ARCHITECTURE.md](ARCHITECTURE.md) and [VIDEO_IMAGE_PROMPTS.md](VIDEO_IMAGE_PROMPTS.md)  
**For Content Creation**: Use [VIDEO_IMAGE_PROMPTS.md](VIDEO_IMAGE_PROMPTS.md)  
**For Technical Setup**: Review [README.md](README.md) (this file) and `backend/config.py`

---

**Last Updated**: April 19, 2026
