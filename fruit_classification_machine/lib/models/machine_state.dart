/// MachineState model represents the current state of the fruit classification machine
class MachineState {
  final bool isRunning;
  final double currentSpeed;
  final double currentScore;
  final String lastClassification; // 'good', 'bad', or 'unknown'
  final int totalFruitsProcessed;
  final int goodFruits;
  final int badFruits;
  final DateTime lastUpdate;

  MachineState({
    required this.isRunning,
    required this.currentSpeed,
    required this.currentScore,
    required this.lastClassification,
    required this.totalFruitsProcessed,
    required this.goodFruits,
    required this.badFruits,
    required this.lastUpdate,
  });

  /// Create MachineState from API response
  factory MachineState.fromJson(Map<String, dynamic> json) {
    return MachineState(
      isRunning: json['is_running'] as bool? ?? false,
      currentSpeed: (json['current_speed'] as num? ?? 0.0).toDouble(),
      currentScore: (json['current_score'] as num? ?? 0.0).toDouble(),
      lastClassification: json['last_classification'] as String? ?? 'unknown',
      totalFruitsProcessed: json['total_fruits'] as int? ?? 0,
      goodFruits: json['good_fruits'] as int? ?? 0,
      badFruits: json['bad_fruits'] as int? ?? 0,
      lastUpdate: DateTime.now(),
    );
  }

  /// Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'is_running': isRunning,
      'current_speed': currentSpeed,
      'current_score': currentScore,
      'last_classification': lastClassification,
      'total_fruits': totalFruitsProcessed,
      'good_fruits': goodFruits,
      'bad_fruits': badFruits,
      'last_update': lastUpdate.toIso8601String(),
    };
  }

  /// Copy with method
  MachineState copyWith({
    bool? isRunning,
    double? currentSpeed,
    double? currentScore,
    String? lastClassification,
    int? totalFruitsProcessed,
    int? goodFruits,
    int? badFruits,
    DateTime? lastUpdate,
  }) {
    return MachineState(
      isRunning: isRunning ?? this.isRunning,
      currentSpeed: currentSpeed ?? this.currentSpeed,
      currentScore: currentScore ?? this.currentScore,
      lastClassification: lastClassification ?? this.lastClassification,
      totalFruitsProcessed: totalFruitsProcessed ?? this.totalFruitsProcessed,
      goodFruits: goodFruits ?? this.goodFruits,
      badFruits: badFruits ?? this.badFruits,
      lastUpdate: lastUpdate ?? this.lastUpdate,
    );
  }
}
