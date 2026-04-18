"""Arduino serial communication handler for hardware control."""

import serial
import time
from typing import Optional


class ArduinoService:
    """Manages serial communication with Arduino."""

    def __init__(self, port: str = "/dev/ttyACM0", baudrate: int = 115200, timeout: float = 0.1):
        """
        Initialize Arduino service.
        
        Args:
            port: Serial port (default: /dev/ttyACM0)
            baudrate: Baud rate (default: 115200)
            timeout: Serial read timeout in seconds
        """
        self.port = port
        self.baudrate = baudrate
        self.timeout = timeout
        self.serial = None

    def connect(self) -> bool:
        """
        Establish serial connection to Arduino.
        
        Returns:
            True if connection successful, False otherwise
        """
        if self.serial is not None and self.serial.is_open:
            return True

        try:
            self.serial = serial.Serial(
                port=self.port,
                baudrate=self.baudrate,
                timeout=self.timeout,
            )
            print(f"Arduino connected on {self.port} at {self.baudrate} baud")
            return True
        except Exception as e:
            print(f"Failed to connect to Arduino on {self.port}: {e}")
            self.serial = None
            return False

    def disconnect(self) -> bool:
        """
        Close serial connection.
        
        Returns:
            True if disconnection successful, False otherwise
        """
        if self.serial is not None:
            try:
                self.serial.close()
                print(f"Arduino disconnected from {self.port}")
                return True
            except Exception as e:
                print(f"Error disconnecting Arduino: {e}")
                return False
        return True

    def send_command(self, target_speed: float, target_servo_pos: int, kp: float, ki: float, kd: float) -> bool:
        """
        Send control command to Arduino.
        
        Format: target_speed,target_servo_pos,Kp,Ki,Kd
        
        Args:
            target_speed: Desired speed in cm/s
            target_servo_pos: Servo position (0-180)
            kp: Proportional gain
            ki: Integral gain
            kd: Derivative gain
            
        Returns:
            True if send successful, False otherwise
        """
        if self.serial is None or not self.serial.is_open:
            return False

        try:
            command = f"{target_speed},{target_servo_pos},{kp},{ki},{kd}"
            self.serial.write(command.encode('utf-8'))
            time.sleep(0.0005)  # Small delay to ensure transmission
            return True
        except Exception as e:
            print(f"Error sending command to Arduino: {e}")
            return False

    def read_current_speed(self) -> Optional[str]:
        """
        Read current speed feedback from Arduino.
        
        Returns:
            Current speed as string, or None if read failed
        """
        if self.serial is None or not self.serial.is_open:
            return None

        try:
            data = self.serial.readline()
            if data:
                return str(data)[2:-1]  # Strip the b'...' wrapper
            return None
        except Exception as e:
            print(f"Error reading from Arduino: {e}")
            return None

    def is_connected(self) -> bool:
        """Check if Arduino is connected."""
        return self.serial is not None and self.serial.is_open

    def change_port(self, new_port: str) -> bool:
        """
        Change serial port at runtime.
        
        Args:
            new_port: New serial port path
            
        Returns:
            True if port changed successfully, False otherwise
        """
        if self.port == new_port and self.is_connected():
            return True

        # Disconnect from old port
        self.disconnect()

        # Update port and try to connect
        self.port = new_port
        return self.connect()
