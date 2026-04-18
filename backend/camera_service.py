"""Camera lifecycle and frame streaming helpers."""

import time
import sys
import cv2
import numpy as np


def _open_camera(index: int):
    """Open camera with Linux-friendly backend first, fallback to default backend."""
    if sys.platform.startswith('linux'):
        cap = cv2.VideoCapture(index, cv2.CAP_V4L2)
        if cap.isOpened():
            return cap
        cap.release()

    return cv2.VideoCapture(index)


def find_available_camera(max_indices: int = 10):
    for camera_id in range(max_indices):
        cap = _open_camera(camera_id)
        if cap.isOpened():
            ret, _ = cap.read()
            cap.release()
            if ret:
                print(f'Found working camera at index {camera_id}')
                return camera_id
    print('No working camera found!')
    return None


def init_camera(state) -> bool:
    if state.camera_id is None:
        state.camera_id = find_available_camera()
        if state.camera_id is None:
            print('ERROR: No camera available!')
            return False

    print(f'Initializing camera {state.camera_id}...')
    state.camera = _open_camera(state.camera_id)
    if not state.camera.isOpened():
        print(f'Failed to open camera {state.camera_id}')
        return False

    state.camera.set(cv2.CAP_PROP_FRAME_WIDTH, 640)
    state.camera.set(cv2.CAP_PROP_FRAME_HEIGHT, 480)
    state.camera.set(cv2.CAP_PROP_FPS, 30)
    print('Camera initialized successfully!')
    return True


def _extract_fruit_roi(frame):
    """Extract likely fruit region using HSV saturation mask; fallback to full frame."""
    hsv = cv2.cvtColor(frame, cv2.COLOR_BGR2HSV)

    # Similar to the original project script: suppress low-saturation background.
    lower = np.array([0, 100, 0], dtype=np.uint8)
    upper = np.array([255, 255, 255], dtype=np.uint8)
    mask = cv2.inRange(hsv, lower, upper)

    contours, _ = cv2.findContours(mask, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    if not contours:
        return frame, None

    contour = max(contours, key=cv2.contourArea)
    if cv2.contourArea(contour) < 2000:
        return frame, None

    x, y, w, h = cv2.boundingRect(contour)
    roi = frame[y : y + h, x : x + w]
    return roi, (x, y, w, h)


def capture_frames(state, classify_fruit_fn, save_log_fn, init_camera_fn) -> None:
    retry_count = 0
    max_retries = 5

    while True:
        if state.camera is None or not state.camera.isOpened():
            retry_count += 1
            if retry_count >= max_retries:
                print('Camera retry failed, attempting to reinitialize...')
                state.camera = None
                if init_camera_fn(state):
                    retry_count = 0
                    print('Camera reinitialized successfully')
                else:
                    print('Failed to reinitialize camera, retrying in 2 seconds...')
                    time.sleep(2)
            else:
                time.sleep(0.1)
            continue

        retry_count = 0

        ret, frame = state.camera.read()
        if not ret:
            print('Failed to read frame from camera')
            time.sleep(0.1)
            continue

        roi, box = _extract_fruit_roi(frame)
        score, status, label = classify_fruit_fn(
            state.model,
            roi,
            state.score_threshold,
            state.good_class_index,
        )
        state.last_score = score
        state.last_classification = status
        state.last_label = label
        
        # Update model quality monitoring
        state.predictions_per_status[status] += 1
        healthy_pct = 100 * state.predictions_per_status['healthy'] / max(state.classificationCount + 1, 1)
        if state.classificationCount % 20 == 0:  # Log every 20 predictions
            print(f"📈 Model Distribution - Healthy: {healthy_pct:.1f}% ({state.predictions_per_status['healthy']}/{state.classificationCount})")
        
        # Update fruit statistics
        fruit_name = label.split()[0] if len(label.split()) > 0 else 'Unknown'
        if fruit_name in state.fruit_stats:
            state.fruit_stats[fruit_name][status] += 1
        state.classificationCount += 1
        if status == 'healthy':
            state.healthy_count += 1
        else:
            state.rotten_count += 1

        # Send command to Arduino hardware
        if state.arduino is not None:
            if not state.arduino.is_connected():
                # Try to reconnect
                state.arduino.connect()
            
            if state.arduino.is_connected():
                try:
                    # Determine servo position based on classification
                    if status == 'healthy':
                        target_servo_pos = state.servo_pos_healthy
                    else:
                        target_servo_pos = state.servo_pos_rotten

                    # Send command: speed, servo_pos, Kp, Ki, Kd
                    state.arduino.send_command(
                        target_speed=state.machine_speed,
                        target_servo_pos=target_servo_pos,
                        kp=state.pid_kp,
                        ki=state.pid_ki,
                        kd=state.pid_kd,
                    )

                    # Read feedback (current speed)
                    current_speed = state.arduino.read_current_speed()
                    if current_speed:
                        try:
                            state.last_current_speed = float(current_speed)
                        except (ValueError, TypeError):
                            pass

                except Exception as e:
                    print(f'Arduino communication error: {e}')
            else:
                print(f'Arduino not connected to {state.serial_port}')

        if state.machine_running:
            save_log_fn(score, status, state.machine_speed)

        # Draw detection results on frame with better visualization
        text = f'{label} | {status.upper()} - {score:.2f}'
        if status == 'healthy':
            color = (0, 255, 0)  # Green for healthy
            bgr_color = (0, 200, 100)  # Brighter green
        else:
            color = (0, 0, 255)  # Red for rotten
            bgr_color = (50, 50, 255)  # Brighter red
        
        if box is not None:
            x, y, w, h = box
            # Draw rectangle around fruit
            cv2.rectangle(frame, (x, y), (x + w, y + h), bgr_color, 3)
            # Draw label box at top of bounding box
            label_size = cv2.getTextSize(text, cv2.FONT_HERSHEY_SIMPLEX, 0.9, 2)[0]
            cv2.rectangle(
                frame,
                (x, y - label_size[1] - 10),
                (x + label_size[0] + 10, y),
                bgr_color,
                -1
            )
            # Put text on label background
            cv2.putText(
                frame,
                text,
                (x + 5, y - 5),
                cv2.FONT_HERSHEY_SIMPLEX,
                0.9,
                (255, 255, 255),
                2
            )
        else:
            # If no box detected, show text at top left
            cv2.putText(frame, text, (20, 40), cv2.FONT_HERSHEY_SIMPLEX, 1, bgr_color, 2)

        with state.frame_lock:
            state.current_frame = frame


def generate_frames(state):
    placeholder_shown = False
    while True:
        with state.frame_lock:
            if state.current_frame is None:
                if not placeholder_shown:
                    print('Creating placeholder frame - no camera stream available')
                    placeholder_shown = True
                frame = np.zeros((480, 640, 3), dtype=np.uint8)
                cv2.putText(
                    frame,
                    'Camera Not Available',
                    (150, 240),
                    cv2.FONT_HERSHEY_SIMPLEX,
                    1.5,
                    (0, 0, 255),
                    2,
                )
            else:
                placeholder_shown = False
                frame = state.current_frame.copy()

        ret, buffer = cv2.imencode('.jpg', frame)
        if not ret:
            print('Failed to encode frame')
            time.sleep(0.05)
            continue

        frame_bytes = buffer.tobytes()
        yield (
            b'--frame\r\n'
            b'Content-Type: image/jpeg\r\n'
            b'Content-Length: ' + str(len(frame_bytes)).encode() + b'\r\n\r\n' + frame_bytes + b'\r\n'
        )

        time.sleep(0.033)
