"""Model loading and inference helpers."""

from collections import Counter
from pathlib import Path
from typing import Any

import cv2
import numpy as np


_TENSORFLOW_IMPORT_ERROR: Exception | None = None


def _get_tensorflow() -> Any | None:
    global _TENSORFLOW_IMPORT_ERROR

    try:
        import tensorflow as tf

        return tf
    except Exception as exc:
        if _TENSORFLOW_IMPORT_ERROR is None:
            _TENSORFLOW_IMPORT_ERROR = exc
            print(f'TensorFlow is unavailable: {exc}')
        return None


def _softmax(values: np.ndarray) -> np.ndarray:
    shifted = values - np.max(values)
    exp_values = np.exp(shifted)
    return exp_values / np.sum(exp_values)


FRUIT_LABELS = [
    'Apple Healthy',
    'Apple Rotten',
    'Banana Healthy',
    'Banana Rotten',
    'Bellpepper Healthy',
    'Bellpepper Rotten',
    'Carrot Healthy',
    'Carrot Rotten',
    'Cucumber Healthy',
    'Cucumber Rotten',
    'Grape Healthy',
    'Grape Rotten',
    'Guava Healthy',
    'Guava Rotten',
    'Jujube Healthy',
    'Jujube Rotten',
    'Mango Healthy',
    'Mango Rotten',
    'Orange Healthy',
    'Orange Rotten',
    'Pomegranate Healthy',
    'Pomegranate Rotten',
    'Potato Healthy',
    'Potato Rotten',
    'Strawberry Healthy',
    'Strawberry Rotten',
    'Tomato Healthy',
    'Tomato Rotten',
]


def _get_target_size(model) -> tuple[int, int]:
    tf = _get_tensorflow()
    if tf is None:
        input_shape = getattr(model, 'input_shape', None)
        if input_shape and len(input_shape) == 4 and input_shape[1] and input_shape[2]:
            return int(input_shape[1]), int(input_shape[2])
        return 180, 180

    if hasattr(model, 'signatures') and 'serving_default' in model.signatures:
        signature = model.signatures['serving_default']
        _, inputs = signature.structured_input_signature
        if inputs:
            first_spec = next(iter(inputs.values()))
            if len(first_spec.shape) == 4 and first_spec.shape[1] and first_spec.shape[2]:
                return int(first_spec.shape[1]), int(first_spec.shape[2])

    input_shape = getattr(model, 'input_shape', None)
    if input_shape and len(input_shape) == 4 and input_shape[1] and input_shape[2]:
        return int(input_shape[1]), int(input_shape[2])

    return 180, 180


def _is_keras_h5_model(model) -> bool:
    return not hasattr(model, 'signatures') and hasattr(model, 'predict')


def load_model(model_path: str):
    requested = Path(model_path)
    project_root = Path(__file__).resolve().parent.parent

    candidates = [
        requested,
        project_root / 'newmodel' / 'fruit_classifier.tflite',
        project_root / 'newmodel' / 'fruit_classifier_final.keras',
        project_root / 'newmodel' / 'best_model.keras',
        Path.cwd() / 'models' / 'model.h5',
        project_root / 'models' / 'model.h5',
        project_root / 'models' / 'lemon_quality',
    ]

    resolved = None
    for candidate in candidates:
        if candidate.exists():
            resolved = candidate
            print(f'Found model: {candidate}')
            break

    load_target = str(resolved if resolved is not None else requested)
    print(f'Loading model from {load_target}...')

    # Try TFLite first (fastest)
    try:
        import tensorflow as tf
        interpreter = tf.lite.Interpreter(model_path=load_target)
        interpreter.allocate_tensors()
        print('Model loaded successfully as TFLite!')
        return interpreter
    except Exception as e:
        print(f'Failed to load as TFLite: {e}')

    # Try SavedModel
    tf = _get_tensorflow()
    if tf is not None:
        try:
            model = tf.saved_model.load(load_target)
            print('Model loaded successfully as SavedModel!')
            return model
        except Exception as e:
            print(f'Failed to load as SavedModel: {e}')
    
    # Try Keras
    try:
        import keras
        model = keras.models.load_model(load_target)
        print('Model loaded successfully using Keras!')
        return model
    except Exception as e:
        print(f'Failed to load with Keras: {e}')

    if tf is not None:
        try:
            model = tf.keras.models.load_model(load_target)
            print('Model loaded successfully as H5 format!')
            return model
        except Exception as e:
            print(f'Failed to load model: {e}')

    print('WARNING: Running without model - all predictions will be default!')
    return None


def classify_fruit(model, frame, score_threshold: float, good_class_index: int = 1) -> tuple[float, str, str]:
    if model is None:
        return 0.5, 'unknown', 'unknown'

    try:
        tf = _get_tensorflow()
        
        # Handle TFLite interpreter
        if hasattr(model, 'get_input_details'):
            input_details = model.get_input_details()
            output_details = model.get_output_details()
            
            target_size = (input_details[0]['shape'][1], input_details[0]['shape'][2])
            img = cv2.resize(frame, target_size)
            img = np.array(img, dtype=np.float32) / 255.0
            img = np.expand_dims(img, axis=0)
            
            model.set_tensor(input_details[0]['index'], img)
            model.invoke()
            output = model.get_tensor(output_details[0]['index'])[0]
        else:
            target_size = _get_target_size(model)
            use_rgb = _is_keras_h5_model(model)

            img = cv2.resize(frame, target_size)
            if use_rgb:
                img = cv2.cvtColor(img, cv2.COLOR_BGR2RGB)
            img = np.array(img, dtype=np.float32) / 255.0
            img = np.expand_dims(img, axis=0)

            try:
                if tf is not None and hasattr(model, 'signatures'):
                    concrete_func = model.signatures['serving_default']
                    prediction = concrete_func(tf.convert_to_tensor(img))
                    output_key = list(prediction.keys())[0]
                    output = prediction[output_key].numpy()[0]
                else:
                    prediction = model.predict(img, verbose=0)
                    output = prediction[0]
            except Exception:
                if tf is None:
                    prediction = model(img)
                    output = np.asarray(prediction)[0]
                else:
                    prediction = model(tf.convert_to_tensor(img))
                    if isinstance(prediction, tf.Tensor):
                        output = prediction.numpy()[0]
                    else:
                        output = prediction[0]

        output = np.asarray(output).reshape(-1)

        if output.size == 1:
            score = float(output[0])
            status = 'healthy' if score >= score_threshold else 'rotten'
            label = 'Healthy' if status == 'healthy' else 'Rotten'
        else:
            # Some SavedModels return logits, not probabilities.
            if (output.min() < 0) or (output.max() > 1.0) or not np.isclose(output.sum(), 1.0, atol=1e-2):
                output = tf.nn.softmax(output).numpy() if tf is not None else _softmax(output)

            idx = int(np.argmax(output))
            score = float(output[idx])
            
            # ⚠️ WORKAROUND: If model has only 16 outputs (8 fruits × 2 states) but we expect 28
            # Adjust labels based on actual output size
            if len(output) == 16:
                # Model format: pairs of healthy/rotten (Apple H/R, Banana H/R, ...)
                FRUIT_LABELS_16 = [
                    'Apple Healthy', 'Apple Rotten',
                    'Banana Healthy', 'Banana Rotten',
                    'Bellpepper Healthy', 'Bellpepper Rotten',
                    'Carrot Healthy', 'Carrot Rotten',
                    'Cucumber Healthy', 'Cucumber Rotten',
                    'Grape Healthy', 'Grape Rotten',
                    'Guava Healthy', 'Guava Rotten',
                    'Jujube Healthy', 'Jujube Rotten',
                ]
                label = FRUIT_LABELS_16[idx] if idx < len(FRUIT_LABELS_16) else f'class_{idx}'
            else:
                label = FRUIT_LABELS[idx] if idx < len(FRUIT_LABELS) else f'class_{idx}'
            
            # Extract disease status from label (e.g., "Apple Healthy" or "Banana Rotten")
            status = 'healthy' if 'Healthy' in label else 'rotten'
            
            # ⚠️ DEBUG: Log predictions to detect if model is always predicting one class
            print(f'📊 Prediction - Top 3 classes: {sorted(enumerate(output), key=lambda x: x[1], reverse=True)[:3]}')

        return score, status, label
    except Exception as e:
        print(f'Classification error: {e}')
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
