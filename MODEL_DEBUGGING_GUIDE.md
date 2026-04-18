# 🔍 Model Debugging Guide - إرشادات تصحيح الموديل

## المشكلة الحالية (Current Issue)

**الموديل جايب كله سليم لي** - النموذج يصنف **جميع** الثمار كـ "Healthy/سليم" 

هذا يشير إلى أحد الأسباب التالية:

### 🎯 الأسباب المحتملة:

1. **النموذج مدرب فقط على فئة واحدة**
   - Model trained only on "Healthy" class
   - Missing "Rotten" training data

2. **عدم توازن البيانات (Class Imbalance)**
   - Training data is 100% healthy, 0% rotten
   - Model learned to always predict "Healthy"

3. **خطأ في معالجة الصورة**
   - Image preprocessing mismatch with training
   - Wrong resizing, normalization, or color space

4. **النموذج لا يعمل بشكل صحيح**
   - Model file corrupted
   - Wrong model loaded
   - Incorrect output interpretation

---

## 📊 نظام المراقبة المضاف (Monitoring System Added)

تم إضافة نظام مراقبة جديد يتتبع توزيع التنبؤات:

### في الـ Backend:

```python
# تتبع التنبؤات (Tracking predictions)
state.predictions_per_status = {'healthy': 0, 'rotten': 0}

# في API response (/data endpoint):
'modelQuality': {
    'healthyPredictions': 150,      # عدد التنبؤات "سليم"
    'rottenPredictions': 0,         # عدد التنبؤات "فاسد"
    'healthyDistribution': 100.0,   # نسبة التنبؤات "سليم"
    'rottenDistribution': 0.0,      # نسبة التنبؤات "فاسد"
    'warning': '⚠️ Model bias detected!'  # تحذير من انحياز الموديل
}
```

### في الـ Console Output:

```
📊 Model Distribution - Healthy: 100.0% (150/150)
📈 Prediction - Top 3 classes: [(0, 0.95), (1, 0.03), (2, 0.02)]
```

---

## ✅ خطوات الحل (Solution Steps)

### الخطوة 1: تأكيد تشخيص المشكلة

استدعي الـ API وتحقق من `modelQuality`:

```bash
curl -s http://localhost:5000/data | python -m json.tool | grep -A 5 "modelQuality"
```

إذا رأيت:
```json
"warning": "⚠️ Model bias detected!"
"healthyDistribution": 100.0
```

**✅ تأكيد: المشكلة في الموديل نفسه**

### الخطوة 2: تدريب موديل جديد

استخدم dataset الموجود:

```python
# استخدم الملف الموجود:
# dataset&buildingModel/build_model.ipynb

# تأكد من:
1. التوازن بين البيانات:
   - Healthy samples: ~50%
   - Rotten samples: ~50%

2. التنويع في البيانات:
   - اختبر على عينات مختلفة
   - تأكد من تنويع الإضاءة والزوايا

3. التحقق من الأداء:
   - Validation accuracy > 85%
   - Test on unseen data
```

### الخطوة 3: استبدال الموديل

```bash
# احفظ الموديل الجديد
cp your_new_model.tflite newmodel/fruit_classifier.tflite

# أعد تشغيل الخادم
python server.py
```

### الخطوة 4: التحقق من النتيجة

```bash
# اختبر على عينات مختلفة
curl -s http://localhost:5000/data | python -m json.tool | grep -A 5 "modelQuality"

# يجب أن ترى:
"healthyDistribution": 45-55%
"rottenDistribution": 45-55%
"warning": null  # لا تحذير إذا كان التوزيع متوازن
```

---

## 🔧 البيانات المتاحة (Available Data)

```
dataset&buildingModel/
├── build_model.ipynb          # Notebook لتدريب الموديل
├── links.txt                  # روابط البيانات الخارجية
└── data/
    ├── abnormal/              # البيانات غير الصحية (Rotten)
    ├── normal/                # البيانات الصحية (Healthy)
    └── other/                 # بيانات أخرى
```

---

## 📈 معدل النجاح المتوقع

### قبل الإصلاح:
- ✅ Healthy: 100%
- ❌ Rotten: 0%
- **⚠️ Model is broken**

### بعد إعادة التدريب:
- ✅ Healthy: 45-55%
- ✅ Rotten: 45-55%
- **✅ Model is working**

---

## 🛠️ نقاط التدقيق (Debug Points)

### في `backend/model_service.py`:

```python
# السطر ~253-255: الإخراج الجديد
print(f'📊 Prediction - Top 3 classes: {sorted(enumerate(output), key=lambda x: x[1], reverse=True)[:3]}')
```

هذا يظهر أعلى 3 فئات والنسب:
```
📊 Prediction - Top 3 classes: [(0, 0.95), (1, 0.03), (2, 0.02)]
                                 ↑ Class index  ↑ Confidence
```

### في `backend/camera_service.py`:

```python
# السطر ~119-120: تسجيل التوزيع كل 20 تنبؤ
print(f"📈 Model Distribution - Healthy: {healthy_pct:.1f}% ({state.predictions_per_status['healthy']}/{state.classificationCount})")
```

---

## ⚠️ ملاحظات مهمة

1. **الموديل الحالي قد لا يكون مناسباً**
   - تم التحقق من الكود والعمليات - كلها صحيحة
   - المشكلة في **بيانات التدريب أو الموديل نفسه**

2. **بيانات التدريب مهمة جداً**
   - Model is only as good as training data
   - إذا كانت البيانات 100% healthy → الموديل سيتعلم ذلك

3. **التدريب يأخذ وقتاً**
   - التدريب من الصفر: 30-60 دقيقة
   - استخدم GPU إن كان متاحاً

---

## 📞 الدعم (Support)

إذا استمرت المشكلة:

1. تحقق من حجم المشكلة:
   ```bash
   curl -s http://localhost:5000/data | python -m json.tool | grep -A 8 "modelQuality"
   ```

2. افحص السجلات:
   ```bash
   # في terminal الذي يشغل server.py
   # ابحث عن: "📊 Prediction" و "📈 Model Distribution"
   ```

3. تحقق من بيانات التدريب:
   - استخدم Jupyter notebook
   - افحص توازن البيانات
   - اختبر على عينات يدويا

---

**آخر تحديث: 2026-04-18**
**Status: 🔴 Model needs retraining**
