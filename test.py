import cv2
from ultralytics import YOLO

# =========================
# Load Model
# =========================
MODEL_PATH = "newmodel/best.pt"
model = YOLO(MODEL_PATH)

# =========================
# Class Names (سليم أو فاسد)
# =========================
class_names = {
    0: 'Healthy',  # سليم
    1: 'Rotten'    # فاسد
}
# =========================
# Settings
# =========================
CONFIDENCE_THRESHOLD = 0.4

# =========================
# Start Camera
# =========================
cap = cv2.VideoCapture(0)

if not cap.isOpened():
    print("❌ Camera not opened")
    exit()

print("🎥 Camera Started... Press Q to quit")

while True:
    ret, frame = cap.read()
    if not ret:
        break

    # =========================
    # YOLO Detection & Classification
    # =========================
    results = model(frame, conf=CONFIDENCE_THRESHOLD)

    # Draw results on frame
    annotated_frame = results[0].plot()
    
    # Get detections
    if len(results[0].boxes) > 0:
        for box in results[0].boxes:
            # Get class
            class_id = int(box.cls[0])
            confidence = float(box.conf[0])
            label = class_names.get(class_id, "Unknown")
            
            # Print info
            print(f"Detected: {label} | Confidence: {confidence*100:.1f}%")

    cv2.imshow("YOLO Fruit Classifier (Healthy/Rotten)", annotated_frame)

    # =========================
    # Exit
    # =========================
    if cv2.waitKey(1) & 0xFF == ord('q'):
        break

cap.release()
cv2.destroyAllWindows()