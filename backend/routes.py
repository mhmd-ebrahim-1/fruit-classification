"""HTTP route registration for Flask app."""

import cv2
import numpy as np
from flask import Response, jsonify, request


def register_routes(app, state, generate_frames_fn, get_logs_fn, clear_logs_fn):
    @app.route('/', methods=['GET'])
    def index():
        return jsonify(
            {
                'name': 'Fruit Classification Machine API',
                'version': '1.0',
                'endpoints': {
                    'GET /video': 'Live MJPEG video stream',
                    'GET /frame': 'Single camera frame as JPEG',
                    'GET /data': 'Get machine data and statistics',
                    'POST /control': 'Control machine (start/stop/update)',
                    'POST /settings': 'Update settings (speed, threshold)',
                    'GET /logs': 'Get classification logs',
                    'DELETE /logs': 'Clear all logs',
                    'GET /health': 'Check server health',
                },
            }
        )

    @app.route('/video', methods=['GET'])
    def video():
        return Response(
            generate_frames_fn(state),
            mimetype='multipart/x-mixed-replace; boundary=frame',
        )

    @app.route('/frame', methods=['GET'])
    def get_frame():
        with state.frame_lock:
            if state.current_frame is None:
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
                frame = state.current_frame.copy()

        ret, buffer = cv2.imencode('.jpg', frame, [cv2.IMWRITE_JPEG_QUALITY, 80])
        if not ret:
            return {'error': 'Failed to encode frame'}, 500

        return Response(buffer.tobytes(), mimetype='image/jpeg')

    @app.route('/data', methods=['GET'])
    def get_data():
        logs = get_logs_fn(100)

        total = len(logs)
        good_count = sum(1 for log in logs if log['status'] == 'good')
        bad_count = sum(1 for log in logs if log['status'] == 'bad')
        avg_score = sum(log['score'] for log in logs) / total if total > 0 else 0

        return jsonify(
            {
                'is_running': state.machine_running,
                'current_speed': state.machine_speed,
                'current_score': round(state.last_score, 4),
                'last_classification': state.last_classification,
                'last_label': state.last_label,
                'total_fruits': total,
                'good_fruits': good_count,
                'bad_fruits': bad_count,
                'status': 'running' if state.machine_running else 'stopped',
                'machineSpeed': state.machine_speed,
                'scoreThreshold': state.score_threshold,
                'stats': {
                    'totalFruits': total,
                    'goodFruits': good_count,
                    'badFruits': bad_count,
                    'averageScore': round(avg_score, 4),
                    'goodPercentage': round((good_count / total * 100) if total > 0 else 0, 1),
                    'badPercentage': round((bad_count / total * 100) if total > 0 else 0, 1),
                },
                'recentLogs': logs[:10],
            }
        )

    @app.route('/control', methods=['POST'])
    def control_machine():
        data = request.json or {}
        action = (data.get('action') or data.get('command') or '').lower()
        incoming_speed = data.get('speed')
        incoming_threshold = data.get('threshold')

        if incoming_speed is not None:
            state.machine_speed = float(incoming_speed)
        if incoming_threshold is not None:
            state.score_threshold = float(incoming_threshold)

        if action == 'start':
            state.machine_running = True
            return jsonify({'success': True, 'message': 'Machine started'})
        if action == 'stop':
            state.machine_running = False
            return jsonify({'success': True, 'message': 'Machine stopped'})
        if action == 'update':
            return jsonify(
                {
                    'success': True,
                    'message': 'Parameters updated',
                    'machineSpeed': state.machine_speed,
                    'scoreThreshold': state.score_threshold,
                }
            )

        return jsonify({'success': False, 'message': 'Invalid action'}), 400

    @app.route('/settings', methods=['POST'])
    def update_settings():
        data = request.json or {}

        if 'machineSpeed' in data:
            state.machine_speed = float(data['machineSpeed'])
        if 'scoreThreshold' in data:
            state.score_threshold = float(data['scoreThreshold'])

        return jsonify(
            {
                'success': True,
                'machineSpeed': state.machine_speed,
                'scoreThreshold': state.score_threshold,
            }
        )

    @app.route('/logs', methods=['GET'])
    def get_all_logs():
        limit = request.args.get('limit', 100, type=int)
        logs = get_logs_fn(limit)
        return jsonify({'logs': logs, 'total': len(logs)})

    @app.route('/logs', methods=['DELETE'])
    def delete_logs():
        clear_logs_fn()
        return jsonify({'success': True, 'message': 'All logs cleared'})

    @app.route('/health', methods=['GET'])
    def health_check():
        return jsonify(
            {
                'status': 'healthy',
                'camera': state.camera is not None and state.camera.isOpened(),
                'model': state.model is not None,
                'machine_running': state.machine_running,
            }
        )
