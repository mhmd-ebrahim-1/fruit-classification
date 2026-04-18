#!/usr/bin/env python3
"""
Fruit Classification Machine - Flask Server Backend
Entry point that wires modular backend services.
"""
import threading
import socket
import os
from flask import Flask
from flask_cors import CORS

from backend.camera_service import capture_frames, generate_frames, init_camera
from backend.config import (
    CAMERA_ID,
    DATABASE_PATH,
    DATASET_NORMAL_PATH,
    MODEL_PATH,
    SCORE_THRESHOLD,
    SERIAL_PORT_DEFAULT,
    SERIAL_BAUDRATE,
)
from backend.database_service import clear_logs, get_logs, init_database, save_log
from backend.model_service import classify_fruit, infer_good_class_index, load_model
from backend.routes import register_routes
from backend.state import state
from backend.arduino_service import ArduinoService

app = Flask(__name__)
CORS(app)

# Initialize runtime defaults from config
state.camera_id = CAMERA_ID
state.score_threshold = SCORE_THRESHOLD
state.serial_port = SERIAL_PORT_DEFAULT

# Initialize Arduino service
state.arduino = ArduinoService(
    port=SERIAL_PORT_DEFAULT,
    baudrate=SERIAL_BAUDRATE,
)
# Attempt initial connection
state.arduino.connect()

# Register API routes
register_routes(
    app,
    state,
    generate_frames_fn=generate_frames,
    get_logs_fn=lambda limit=100: get_logs(DATABASE_PATH, limit),
    clear_logs_fn=lambda: clear_logs(DATABASE_PATH),
)


def _save_log(score: float, status: str, machine_speed: float) -> None:
    save_log(DATABASE_PATH, score, status, machine_speed)


def _lan_ipv4_addresses() -> list[str]:
    addresses: set[str] = set()

    try:
        for info in socket.getaddrinfo(socket.gethostname(), None, socket.AF_INET):
            ip = info[4][0]
            if not ip.startswith('127.'):
                addresses.add(ip)
    except OSError:
        pass

    # Reliable fallback: resolve the address used for outbound traffic.
    try:
        with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as sock:
            sock.connect(('8.8.8.8', 80))
            ip = sock.getsockname()[0]
            if ip and not ip.startswith('127.'):
                addresses.add(ip)
    except OSError:
        pass

    return sorted(addresses)


if __name__ == '__main__':
    init_database(DATABASE_PATH)

    state.model = load_model(MODEL_PATH)
    state.good_class_index = infer_good_class_index(state.model, DATASET_NORMAL_PATH)
    print(f'Using good class index: {state.good_class_index}')

    if not init_camera(state):
        print('Warning: Camera failed to initialize')

    capture_thread = threading.Thread(
        target=capture_frames,
        args=(state, classify_fruit, _save_log, init_camera),
        daemon=True,
    )
    capture_thread.start()
    print('Camera capture thread started')

    print('\n' + '=' * 50)
    print('Starting Fruit Classification Server...')
    print('=' * 50)
    lan_ips = _lan_ipv4_addresses()
    port = int(os.environ.get('PORT', '5000'))

    print(f'Server running at http://localhost:{port}')
    for lan_ip in lan_ips:
        print(f'Server LAN URL: http://{lan_ip}:{port}')
    print(f'Video stream at http://localhost:{port}/video')
    for lan_ip in lan_ips:
        print(f'Video stream LAN URL: http://{lan_ip}:{port}/video')
    print(f'API docs at http://localhost:{port}/')


def _save_log(score: float, status: str, machine_speed: float) -> None:
    save_log(DATABASE_PATH, score, status, machine_speed)


def _lan_ipv4_addresses() -> list[str]:
    addresses: set[str] = set()

    try:
        for info in socket.getaddrinfo(socket.gethostname(), None, socket.AF_INET):
            ip = info[4][0]
            if not ip.startswith('127.'):
                addresses.add(ip)
    except OSError:
        pass

    # Reliable fallback: resolve the address used for outbound traffic.
    try:
        with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as sock:
            sock.connect(('8.8.8.8', 80))
            ip = sock.getsockname()[0]
            if ip and not ip.startswith('127.'):
                addresses.add(ip)
    except OSError:
        pass

    return sorted(addresses)


if __name__ == '__main__':
    init_database(DATABASE_PATH)

    state.model = load_model(MODEL_PATH)
    state.good_class_index = infer_good_class_index(state.model, DATASET_NORMAL_PATH)
    print(f'Using good class index: {state.good_class_index}')

    if not init_camera(state):
        print('Warning: Camera failed to initialize')

    capture_thread = threading.Thread(
        target=capture_frames,
        args=(state, classify_fruit, _save_log, init_camera),
        daemon=True,
    )
    capture_thread.start()
    print('Camera capture thread started')

    print('\n' + '=' * 50)
    print('Starting Fruit Classification Server...')
    print('=' * 50)
    lan_ips = _lan_ipv4_addresses()
    port = int(os.environ.get('PORT', '5000'))

    print(f'Server running at http://localhost:{port}')
    for lan_ip in lan_ips:
        print(f'Server LAN URL: http://{lan_ip}:{port}')
    print(f'Video stream at http://localhost:{port}/video')
    for lan_ip in lan_ips:
        print(f'Video stream LAN URL: http://{lan_ip}:{port}/video')
    print(f'API docs at http://localhost:{port}/')
    for lan_ip in lan_ips:
        print(f'API docs LAN URL: http://{lan_ip}:{port}/')
    print('=' * 50 + '\n')

    try:
        app.run(host='0.0.0.0', port=port, debug=False, threaded=True)
    except OSError as exc:
        if 'Address already in use' in str(exc):
            print(f'Port {port} is already in use. Stop the existing server or run with PORT=<free-port> python server.py')
        raise
