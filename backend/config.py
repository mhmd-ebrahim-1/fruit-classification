"""Server configuration constants."""

from pathlib import Path
import platform


# Resolve paths from the repository root, not from the shell current directory.
BASE_DIR = Path(__file__).resolve().parent.parent

# Use YOLO model (best.pt)
MODEL_PATH = str(BASE_DIR / 'newmodel' / 'best.pt')
DATASET_NORMAL_PATH = str(BASE_DIR / 'dataset&buildingModel' / 'data' / 'normal')
CAMERA_ID = 0
SCORE_THRESHOLD = 0.4  # YOLO confidence threshold
DATABASE_PATH = str(BASE_DIR / 'fruit_logs.db')

# Arduino serial port configuration
# Default: /dev/ttyACM0 on Linux, COM3 on Windows
SERIAL_PORT_DEFAULT = "/dev/ttyACM0" if platform.system() != "Windows" else "COM3"
SERIAL_BAUDRATE = 115200
SERIAL_TIMEOUT = 0.1
