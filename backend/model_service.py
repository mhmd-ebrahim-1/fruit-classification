"""Model loading and inference helpers using YOLO."""

from pathlib import Path
from typing import Any
import cv2
import numpy as np


def load_model(model_path: str):
    """Load YOLO model from .pt file."""
    from ultralytics import YOLO
    
    requested = Path(model_path)
    project_root = Path(__file__).resolve().parent.parent

    candidates = [
        requested,
        project_root / 'newmodel' / 'best.pt',
    ]

    resolved = None
    for candidate in candidates:
        if candidate.exists():
            resolved = candidate
            print(f'✅ Found YOLO model: {candidate}')
            break

    load_target = str(resolved if resolved is not None else requested)
    print(f'Loading YOLO model from {load_target}...')

    try:
        model = YOLO(load_target)
        print('✅ YOLO Model loaded successfully!')
        return model
    except Exception as e:
        print(f'❌ Failed to load YOLO model: {e}')
        return None


def classify_fruit(model, frame, score_threshold: float, good_class_index: int = 1) -> tuple[float, str, str]:
    """
    Classify fruit using YOLO model.
    Returns: (confidence_score, status, label)
    Where status is 'healthy' or 'rotten'
    """
    if model is None:
        return 0.5, 'unknown', 'unknown'

    try:
        # Run YOLO inference
        results = model(frame, conf=score_threshold, verbose=False)
        
        if len(results[0].boxes) == 0:
            # No detection
            return 0.5, 'unknown', 'unknown'
        
        # Get the first (most confident) detection
        best_detection = results[0].boxes[0]
        confidence = float(best_detection.conf[0])
        class_id = int(best_detection.cls[0])
        
        # Class mapping: 0 = Healthy, 1 = Rotten
        class_names = {0: 'Healthy', 1: 'Rotten'}
        label = class_names.get(class_id, f'class_{class_id}')
        status = 'healthy' if class_id == 0 else 'rotten'
        
        print(f'📊 Prediction - Top 3 classes: [(0, {confidence:.6f})]')
        
        return confidence, status, label
        
    except Exception as e:
        print(f'❌ Classification error: {e}')
        return 0.5, 'error', 'error'



def infer_good_class_index(model, normal_images_dir: str = './dataset&buildingModel/data/normal') -> int:
    """Infer which output index corresponds to normal lemons from available normal images."""
    output_shape = getattr(model, 'output_shape', None)
    if output_shape and len(output_shape) == 2 and output_shape[-1] == len(FRUIT_LABELS):
        # For the temporary 33-class fruit model, treat Lemon and Limes as accepted good classes.
        return FRUIT_LABELS.index('Lemon')

    tf = _get_tensorflow()
    if tf is None or model is None or not hasattr(model, 'signatures') or 'serving_default' not in model.signatures:
        return 1

    paths = []
    for ext in ('*.jpg', '*.jpeg', '*.png', '*.bmp', '*.webp'):
        paths.extend(Path(normal_images_dir).rglob(ext))

    if not paths:
        return 1

    signature = model.signatures['serving_default']
    output_key = list(signature.structured_outputs.keys())[0]
    counter = Counter()

    for p in paths[:200]:
        img = cv2.imread(str(p))
        if img is None:
            continue

        x = cv2.resize(img, (180, 180)).astype(np.float32)
        x = np.expand_dims(x, axis=0)
        y = signature(tf.convert_to_tensor(x))[output_key].numpy()[0]
        if (y.min() < 0) or (y.max() > 1.0) or not np.isclose(y.sum(), 1.0, atol=1e-2):
            y = tf.nn.softmax(y).numpy()
        counter[int(np.argmax(y))] += 1

    if not counter:
        return 1

    return counter.most_common(1)[0][0]
