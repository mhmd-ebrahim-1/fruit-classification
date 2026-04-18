"""Shared runtime state for camera/model/machine status."""

import threading


class AppState:
    def __init__(self) -> None:
        self.model = None
        self.camera = None
        self.current_frame = None
        self.machine_running = False
        self.machine_speed = 6.0
        self.score_threshold = 0.5
        self.last_score = 0.0
        self.last_classification = 'unknown'
        self.last_label = 'unknown'
        self.good_class_index = 1
        self.camera_id = None
        self.frame_lock = threading.Lock()
        
        # Arduino serial port management
        self.arduino = None
        self.serial_port = "/dev/ttyACM0"  # Default serial port
        self.last_current_speed = 0.0
        
        # PID and motor parameters
        self.pid_kp = 0.3
        self.pid_ki = 0.001
        self.pid_kd = 0.002
        self.servo_pos_normal = 42      # Servo position for normal fruit
        self.servo_pos_abnormal = 148   # Servo position for abnormal fruit


state = AppState()
