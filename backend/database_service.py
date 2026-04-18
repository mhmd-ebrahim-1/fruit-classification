"""SQLite persistence helpers."""

from datetime import datetime
import sqlite3


def init_database(database_path: str) -> None:
    conn = sqlite3.connect(database_path)
    cursor = conn.cursor()
    cursor.execute(
        '''
        CREATE TABLE IF NOT EXISTS fruit_logs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            timestamp TEXT NOT NULL,
            score REAL NOT NULL,
            status TEXT NOT NULL,
            machine_speed REAL NOT NULL
        )
        '''
    )
    conn.commit()
    conn.close()


def save_log(database_path: str, score: float, status: str, machine_speed: float) -> None:
    conn = sqlite3.connect(database_path)
    cursor = conn.cursor()
    cursor.execute(
        '''
        INSERT INTO fruit_logs (timestamp, score, status, machine_speed)
        VALUES (?, ?, ?, ?)
        ''',
        (datetime.now().isoformat(), score, status, machine_speed),
    )
    conn.commit()
    conn.close()


def get_logs(database_path: str, limit: int = 100) -> list[dict]:
    conn = sqlite3.connect(database_path)
    cursor = conn.cursor()
    cursor.execute('SELECT * FROM fruit_logs ORDER BY timestamp DESC LIMIT ?', (limit,))
    logs = cursor.fetchall()
    conn.close()

    return [
        {
            'id': log[0],
            'timestamp': log[1],
            'score': log[2],
            'status': log[3],
            'machineSpeed': log[4],
        }
        for log in logs
    ]


def clear_logs(database_path: str) -> None:
    conn = sqlite3.connect(database_path)
    cursor = conn.cursor()
    cursor.execute('DELETE FROM fruit_logs')
    conn.commit()
    conn.close()
