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
                    'POST /motor/speed': 'Set motor speed immediately',
                    'POST /settings': 'Update settings (speed, threshold)',
                    'GET /settings/serial-port': 'Get current serial port',
                    'POST /settings/serial-port': 'Update serial port',
                    'GET /settings/pid': 'Get PID parameters',
                    'POST /settings/pid': 'Update PID parameters',
                    'GET /settings/servo': 'Get servo positions',
                    'POST /settings/servo': 'Update servo positions',
                    'GET /arduino/ports': 'List available serial ports',
                    'POST /arduino/test': 'Test Arduino connection',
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
        healthy_count = sum(1 for log in logs if log['status'] == 'healthy')
        rotten_count = sum(1 for log in logs if log['status'] == 'rotten')
        avg_score = sum(log['score'] for log in logs) / total if total > 0 else 0

        return jsonify(
            {
                'is_running': state.machine_running,
                'current_speed': state.machine_speed,
                'current_score': round(state.last_score, 4),
                'last_classification': state.last_classification,
                'last_label': state.last_label,
                'total_fruits': state.classificationCount,
                'healthy_fruits': state.healthy_count,
                'rotten_fruits': state.rotten_count,
                'status': 'running' if state.machine_running else 'stopped',
                'machineSpeed': state.machine_speed,
                'scoreThreshold': state.score_threshold,
                'serialPort': state.serial_port,
                'currentSpeed': state.last_current_speed,
                'pid': {
                    'kp': state.pid_kp,
                    'ki': state.pid_ki,
                    'kd': state.pid_kd,
                },
                'servo': {
                    'healthyPosition': state.servo_pos_healthy,
                    'rottenPosition': state.servo_pos_rotten,
                },
                'stats': {
                    'totalFruits': state.classificationCount,
                    'healthyFruits': state.healthy_count,
                    'rottenFruits': state.rotten_count,
                    'averageScore': round(avg_score, 4),
                    'healthyPercentage': round((state.healthy_count / state.classificationCount * 100) if state.classificationCount > 0 else 0, 1),
                    'rottenPercentage': round((state.rotten_count / state.classificationCount * 100) if state.classificationCount > 0 else 0, 1),
                },
                'modelQuality': {
                    'healthyPredictions': state.predictions_per_status['healthy'],
                    'rottenPredictions': state.predictions_per_status['rotten'],
                    'healthyDistribution': round((state.predictions_per_status['healthy'] / max(state.classificationCount, 1) * 100), 1),
                    'rottenDistribution': round((state.predictions_per_status['rotten'] / max(state.classificationCount, 1) * 100), 1),
                    'warning': '⚠️ Model bias detected!' if (state.predictions_per_status['healthy'] / max(state.classificationCount, 1) > 0.95 or state.predictions_per_status['rotten'] / max(state.classificationCount, 1) > 0.95) and state.classificationCount > 50 else None,
                },
                'fruitStats': state.fruit_stats,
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

    @app.route('/settings/serial-port', methods=['GET'])
    def get_serial_port():
        """Get current serial port configuration."""
        return jsonify(
            {
                'serialPort': state.serial_port,
                'isConnected': state.arduino is not None and state.arduino.is_connected(),
            }
        )

    @app.route('/settings/serial-port', methods=['POST'])
    def set_serial_port():
        """Update serial port and reconnect Arduino."""
        data = request.json or {}
        new_port = data.get('serialPort', '').strip()

        if not new_port:
            return jsonify({'success': False, 'error': 'Serial port cannot be empty'}), 400

        # Update state
        state.serial_port = new_port

        # Try to connect Arduino to new port
        if state.arduino is not None:
            connected = state.arduino.change_port(new_port)
            message = f'Connected to {new_port}' if connected else f'Failed to connect to {new_port}'
            return jsonify(
                {
                    'success': connected,
                    'message': message,
                    'serialPort': state.serial_port,
                    'isConnected': connected,
                }
            )

        return jsonify(
            {
                'success': True,
                'message': f'Serial port updated to {new_port}',
                'serialPort': state.serial_port,
            }
        )

    @app.route('/settings/pid', methods=['GET'])
    def get_pid_settings():
        """Get current PID parameters."""
        return jsonify(
            {
                'kp': state.pid_kp,
                'ki': state.pid_ki,
                'kd': state.pid_kd,
            }
        )

    @app.route('/settings/pid', methods=['POST'])
    def set_pid_settings():
        """Update PID parameters."""
        data = request.json or {}

        if 'kp' in data:
            state.pid_kp = float(data['kp'])
        if 'ki' in data:
            state.pid_ki = float(data['ki'])
        if 'kd' in data:
            state.pid_kd = float(data['kd'])

        return jsonify(
            {
                'success': True,
                'kp': state.pid_kp,
                'ki': state.pid_ki,
                'kd': state.pid_kd,
            }
        )

    @app.route('/settings/servo', methods=['GET'])
    def get_servo_settings():
        """Get servo positions for healthy and rotten fruit."""
        return jsonify(
            {
                'healthyPosition': state.servo_pos_healthy,
                'rottenPosition': state.servo_pos_rotten,
            }
        )

    @app.route('/settings/servo', methods=['POST'])
    def set_servo_settings():
        """Update servo positions for healthy and rotten fruit."""
        data = request.json or {}

        if 'healthyPosition' in data:
            state.servo_pos_healthy = int(data['healthyPosition'])
        if 'rottenPosition' in data:
            state.servo_pos_rotten = int(data['rottenPosition'])

        return jsonify(
            {
                'success': True,
                'healthyPosition': state.servo_pos_healthy,
                'rottenPosition': state.servo_pos_rotten,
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
        arduino_connected = state.arduino is not None and state.arduino.is_connected()
        return jsonify(
            {
                'status': 'healthy',
                'camera': state.camera is not None and state.camera.isOpened(),
                'model': state.model is not None,
                'machine_running': state.machine_running,
                'arduino': arduino_connected,
                'arduinoPort': state.serial_port,
                'serialPort': state.serial_port,
            }
        )

    @app.route('/arduino/test', methods=['POST'])
    def test_arduino():
        """Test Arduino connection and connectivity."""
        if state.arduino is None:
            return jsonify(
                {
                    'success': False,
                    'error': 'Arduino service not initialized',
                }
            ), 500

        try:
            # Try to connect
            connected = state.arduino.connect()

            if connected:
                # Try to send a test command
                state.arduino.send_command(
                    target_speed=0,
                    target_servo_pos=90,
                    kp=state.pid_kp,
                    ki=state.pid_ki,
                    kd=state.pid_kd,
                )

                return jsonify(
                    {
                        'success': True,
                        'message': f'Arduino connected and responding on {state.serial_port}',
                        'port': state.serial_port,
                    }
                )
            else:
                return jsonify(
                    {
                        'success': False,
                        'error': f'Failed to connect to Arduino on {state.serial_port}',
                        'port': state.serial_port,
                    }
                ), 500

        except Exception as e:
            return jsonify(
                {
                    'success': False,
                    'error': str(e),
                    'port': state.serial_port,
                }
            ), 500

    @app.route('/arduino/ports', methods=['GET'])
    def list_arduino_ports():
        """List available serial ports."""
        try:
            import serial.tools.list_ports

            ports = serial.tools.list_ports.comports()
            available_ports = [
                {'port': p.device, 'description': p.description, 'manufacturer': p.manufacturer}
                for p in ports
            ]

            return jsonify(
                {
                    'success': True,
                    'ports': available_ports,
                    'currentPort': state.serial_port,
                }
            )
        except Exception as e:
            return jsonify(
                {
                    'success': False,
                    'error': str(e),
                    'currentPort': state.serial_port,
                }
            ), 500

    @app.route('/motor/speed', methods=['POST'])
    def set_motor_speed():
        """
        Set motor speed immediately without waiting for frame processing.
        Endpoint: POST /motor/speed
        Body: { "speed": 5.5 }
        """
        data = request.json or {}
        speed = data.get('speed')

        if speed is None:
            return jsonify({'success': False, 'error': 'Speed parameter required'}), 400

        try:
            speed = float(speed)
            state.machine_speed = speed

            # Send command to Arduino immediately
            if state.arduino is not None:
                if not state.arduino.is_connected():
                    state.arduino.connect()

                if state.arduino.is_connected():
                    try:
                        # Determine servo position
                        if state.last_classification == 'healthy':
                            target_servo_pos = state.servo_pos_healthy
                        else:
                            target_servo_pos = state.servo_pos_rotten

                        state.arduino.send_command(
                            target_speed=speed,
                            target_servo_pos=target_servo_pos,
                            kp=state.pid_kp,
                            ki=state.pid_ki,
                            kd=state.pid_kd,
                        )

                        return jsonify(
                            {
                                'success': True,
                                'message': f'Motor speed updated to {speed}',
                                'currentSpeed': speed,
                                'arduinoConnected': True,
                            }
                        )
                    except Exception as e:
                        return jsonify(
                            {
                                'success': False,
                                'error': f'Failed to send command to Arduino: {str(e)}',
                                'currentSpeed': speed,
                                'arduinoConnected': False,
                            }
                        ), 500
                else:
                    return jsonify(
                        {
                            'success': False,
                            'error': f'Arduino not connected on {state.serial_port}',
                            'currentSpeed': speed,
                            'arduinoConnected': False,
                        }
                    ), 500
            else:
                return jsonify(
                    {
                        'success': False,
                        'error': 'Arduino service not initialized',
                        'currentSpeed': speed,
                        'arduinoConnected': False,
                    }
                ), 500

        except ValueError:
            return jsonify({'success': False, 'error': 'Speed must be a valid number'}), 400
