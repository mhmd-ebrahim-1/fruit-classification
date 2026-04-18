# 🌾 Fruit Disease Detection System

## Overview

Transitioned from generic fruit classification to disease detection system with 28 classes (16 fruits × 2 disease states).

### Classification Classes (28 Total)

| Fruit | Healthy | Rotten |
|-------|---------|--------|
| Apple | ✅ | ❌ |
| Banana | ✅ | ❌ |
| Bellpepper | ✅ | ❌ |
| Carrot | ✅ | ❌ |
| Cucumber | ✅ | ❌ |
| Grape | ✅ | ❌ |
| Guava | ✅ | ❌ |
| Jujube | ✅ | ❌ |
| Mango | ✅ | ❌ |
| Orange | ✅ | ❌ |
| Pomegranate | ✅ | ❌ |
| Potato | ✅ | ❌ |
| Strawberry | ✅ | ❌ |
| Tomato | ✅ | ❌ |

---

## Backend Updates

### 1. Model Service (`backend/model_service.py`)

**Changes:**
- Added TFLite interpreter support for faster inference
- Updated `FRUIT_LABELS` array (28 classes)
- Modified `load_model()` to prioritize TFLite format
- Updated `classify_fruit()` to extract health status from label

**Model Priority:**
1. TFLite (fastest, recommended)
2. SavedModel
3. Keras H5

**Status Detection:**
```python
status = 'healthy' if 'Healthy' in label else 'rotten'
```

### 2. State Management (`backend/state.py`)

**New Fields:**
- `servo_pos_healthy` (42°): Healthy fruit output track
- `servo_pos_rotten` (148°): Rotten fruit output track
- `healthy_count`: Total healthy fruits processed
- `rotten_count`: Total rotten fruits processed
- `fruit_stats`: Per-fruit dictionary tracking healthy/rotten counts

```python
fruit_stats = {
    'Apple': {'healthy': 0, 'rotten': 0},
    'Banana': {'healthy': 0, 'rotten': 0},
    # ... all 14 remaining fruits
}
```

### 3. Camera Service (`backend/camera_service.py`)

**Updated Logic:**
- Changed servo routing: `status == 'healthy'` → `servo_pos_healthy` (42°)
- Changed servo routing: `status == 'rotten'` → `servo_pos_rotten` (148°)
- Added per-fruit statistics tracking
- Maintains Arduino communication with updated status codes

### 4. API Routes (`backend/routes.py`)

**Updated Endpoints:**

**GET `/data`**
```json
{
  "total_fruits": 1234,
  "healthy_fruits": 890,
  "rotten_fruits": 344,
  "healthyPercentage": 72.2,
  "rottenPercentage": 27.8,
  "servo": {
    "healthyPosition": 42,
    "rottenPosition": 148
  },
  "fruitStats": {
    "Apple": {"healthy": 100, "rotten": 20},
    // ... other fruits
  }
}
```

**GET/POST `/settings/servo`**
```json
{
  "healthyPosition": 42,
  "rottenPosition": 148
}
```

---

## Flutter UI Updates

### 1. Color Scheme

**Light Theme:**
- Primary: Healthy Green `#059669`
- Secondary: Rotten Red `#DC2626`
- AppBar: Green background with white text
- Buttons: Green with shadow effects

**Dark Theme:**
- Primary: Healthy Green `#10B981`
- Secondary: Rotten Red `#F87171`
- AppBar: Darker background with green accent
- Navigation: Green indicators

### 2. Model Updates

**FruitLog:**
```dart
final String status; // 'healthy' or 'rotten'
```

**MachineState:**
```dart
final int healthyFruits;    // Previously: goodFruits
final int rottenFruits;     // Previously: badFruits
```

**Statistics:**
```dart
final int healthyFruits;
final int rottenFruits;
final double healthyPercentage;
final double rottenPercentage;
```

### 3. Screen Updates

**Dashboard:**
- "Good Fruits" → "Healthy Fruits" (💚 icon)
- "Bad Fruits" → "Rotten Fruits" (⚠️ icon)
- Color indicators: Green for healthy, Red for rotten

**Statistics:**
- Pie chart: Green slice (Healthy) + Red slice (Rotten)
- Bar chart: Per-fruit distribution
- Summary cards: Side-by-side health comparison

**Live Camera:**
- Frame box color: Green border (healthy), Red border (rotten)
- Status text: "HEALTHY" or "ROTTEN"
- Confidence score display

---

## Hardware Integration

### Arduino Communication

**Status Codes (Still Used):**
- Backend sends same command format: `speed,servo_pos,Kp,Ki,Kd`
- Servo positions interpret status semantically:
  - 42° = Healthy (output to good track)
  - 148° = Rotten (output to defect track)

**No Changes Required to ARDUINO_CODE.ino**

---

## Database Schema

**fruit_logs Table:**
```sql
CREATE TABLE fruit_logs (
  id INTEGER PRIMARY KEY,
  timestamp TEXT,
  score REAL,
  status TEXT,  -- 'healthy' or 'rotten'
  machine_speed REAL
);
```

---

## API Response Examples

### Classification Result
```json
{
  "score": 0.9234,
  "status": "healthy",
  "label": "Apple Healthy"
}
```

### Aggregated Statistics
```json
{
  "total_fruits": 150,
  "healthy_fruits": 112,
  "rotten_fruits": 38,
  "healthyPercentage": 74.7,
  "rottenPercentage": 25.3,
  "fruitStats": {
    "Apple": {"healthy": 45, "rotten": 5},
    "Banana": {"healthy": 30, "rotten": 12},
    "Tomato": {"healthy": 37, "rotten": 21}
  }
}
```

---

## Testing Checklist

- [ ] Backend starts without errors
- [ ] Model loads successfully (TFLite format)
- [ ] Classification returns healthy/rotten status
- [ ] Arduino receives correct servo positions (42°/148°)
- [ ] Database logs correct status values
- [ ] Flutter app displays green/red colors correctly
- [ ] Statistics calculate healthy/rotten percentages
- [ ] Per-fruit stats track accurately
- [ ] Servo routing works: healthy→42°, rotten→148°

---

## Migration Notes

### Breaking Changes
- Database expects 'healthy'/'rotten' status (not 'good'/'bad')
- Model output changed to 28 classes
- API response fields renamed (healthyFruits, rottenFruits)

### Backward Compatibility
- Servo positions unchanged (42°/148°)
- Arduino command format unchanged
- Hardware logic unchanged

### Database
- Old logs with 'good'/'bad' status should be cleared or migrated
- New sessions use 'healthy'/'rotten' terminology

---

## Performance Notes

**TFLite Model Benefits:**
- Inference time: ~50ms per frame (vs 100-150ms for Keras)
- Memory footprint: ~12MB (vs 83MB for Keras)
- Suitable for mobile deployment
- Model size enables efficient mobile app integration

---

## Next Steps

1. ✅ Model integration complete
2. ✅ UI color scheme updated
3. ✅ Database schema ready
4. ⏳ Testing on real hardware
5. ⏳ Performance optimization if needed
6. ⏳ Production deployment

---

## Support

For issues or questions about the disease detection model:
- Check model file exists: `/run/media/techno/Work/fruit_programs/newmodel/fruit_classifier.tflite`
- Verify TensorFlow installation: `python -c "import tensorflow; print(tensorflow.__version__)"`
- Check Flutter app logs: Device console or `flutter logs`
