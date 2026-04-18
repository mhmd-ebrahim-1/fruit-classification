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


state = AppState()
