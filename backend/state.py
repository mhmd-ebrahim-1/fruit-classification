"""Shared runtime state for camera/model/machine status."""

import threading


class AppState:
    def __init__(self) -> None:
        self.model = None
        self.camera = None
        self.current_frame = None
        self.machine_running = False
        self.machine_speed = 15.0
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
        self.servo_pos_healthy = 42      # Servo position for healthy fruit
        self.servo_pos_rotten = 148      # Servo position for rotten fruit
        
        # Classification counters for 28 classes (16 fruits × 2 states)
        self.classificationCount = 0
        self.healthy_count = 0
        self.rotten_count = 0
        
        # Per-fruit counters for analytics
        self.fruit_stats = {
            'Apple': {'healthy': 0, 'rotten': 0},
            'Banana': {'healthy': 0, 'rotten': 0},
            'Bellpepper': {'healthy': 0, 'rotten': 0},
            'Carrot': {'healthy': 0, 'rotten': 0},
            'Cucumber': {'healthy': 0, 'rotten': 0},
            'Grape': {'healthy': 0, 'rotten': 0},
            'Guava': {'healthy': 0, 'rotten': 0},
            'Jujube': {'healthy': 0, 'rotten': 0},
            'Mango': {'healthy': 0, 'rotten': 0},
            'Orange': {'healthy': 0, 'rotten': 0},
            'Pomegranate': {'healthy': 0, 'rotten': 0},
            'Potato': {'healthy': 0, 'rotten': 0},
            'Strawberry': {'healthy': 0, 'rotten': 0},
            'Tomato': {'healthy': 0, 'rotten': 0},
        }
        
        # Model quality monitoring
        self.predictions_per_status = {'healthy': 0, 'rotten': 0, 'unknown': 0, 'error': 0}


state = AppState()
