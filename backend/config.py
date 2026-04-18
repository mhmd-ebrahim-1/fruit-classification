"""Server configuration constants."""

from pathlib import Path


# Resolve paths from the repository root, not from the shell current directory.
BASE_DIR = Path(__file__).resolve().parent.parent

MODEL_PATH = str(BASE_DIR / 'models' / 'model.h5')
DATASET_NORMAL_PATH = str(BASE_DIR / 'dataset&buildingModel' / 'data' / 'normal')
CAMERA_ID = 0
SCORE_THRESHOLD = 0.5
DATABASE_PATH = str(BASE_DIR / 'fruit_logs.db')
