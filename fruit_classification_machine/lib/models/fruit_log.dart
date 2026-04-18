/// FruitLog model represents a single fruit classification log
class FruitLog {
  final int? id;
  final DateTime timestamp;
  final double score;
  final String status; // 'healthy' or 'rotten'
  final double machineSpeed;

  FruitLog({
    this.id,
    required this.timestamp,
    required this.score,
    required this.status,
    required this.machineSpeed,
  });

  /// Convert FruitLog to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'score': score,
      'status': status,
      'machine_speed': machineSpeed,
    };
  }

  /// Create FruitLog from database row
  factory FruitLog.fromMap(Map<String, dynamic> map) {
    return FruitLog(
      id: map['id'] as int?,
      timestamp: DateTime.parse(map['timestamp'] as String),
      score: (map['score'] as num).toDouble(),
      status: map['status'] as String,
      machineSpeed: (map['machine_speed'] as num).toDouble(),
    );
  }

  /// Copy with method for updating specific fields
  FruitLog copyWith({
    int? id,
    DateTime? timestamp,
    double? score,
    String? status,
    double? machineSpeed,
  }) {
    return FruitLog(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      score: score ?? this.score,
      status: status ?? this.status,
      machineSpeed: machineSpeed ?? this.machineSpeed,
    );
  }
}
