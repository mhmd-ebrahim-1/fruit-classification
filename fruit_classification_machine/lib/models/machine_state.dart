/// MachineState model represents the current state of the fruit disease detection machine
class MachineState {
  final bool isRunning;
  final double currentSpeed;
  final double currentScore;
  final String lastClassification; // 'healthy', 'rotten', or 'unknown'
  final String lastLabel; // Full label like 'Apple Healthy' or 'Tomato Rotten'
  final int totalFruitsProcessed;
  final int healthyFruits;
  final int rottenFruits;
  final DateTime lastUpdate;

  MachineState({
    required this.isRunning,
    required this.currentSpeed,
    required this.currentScore,
    required this.lastClassification,
    required this.lastLabel,
    required this.totalFruitsProcessed,
    required this.healthyFruits,
    required this.rottenFruits,
    required this.lastUpdate,
  });

  /// Create MachineState from API response
  factory MachineState.fromJson(Map<String, dynamic> json) {
    return MachineState(
      isRunning: json['is_running'] as bool? ?? false,
      currentSpeed: (json['current_speed'] as num? ?? 0.0).toDouble(),
      currentScore: (json['current_score'] as num? ?? 0.0).toDouble(),
      lastClassification: json['last_classification'] as String? ?? 'unknown',
      lastLabel: json['last_label'] as String? ?? 'Unknown',
      totalFruitsProcessed: json['total_fruits'] as int? ?? 0,
      healthyFruits: json['healthy_fruits'] as int? ?? 0,
      rottenFruits: json['rotten_fruits'] as int? ?? 0,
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
      'last_label': lastLabel,
      'total_fruits': totalFruitsProcessed,
      'healthy_fruits': healthyFruits,
      'rotten_fruits': rottenFruits,
      'last_update': lastUpdate.toIso8601String(),
    };
  }

  /// Copy with method
  MachineState copyWith({
    bool? isRunning,
    double? currentSpeed,
    double? currentScore,
    String? lastClassification,
    String? lastLabel,
    int? totalFruitsProcessed,
    int? healthyFruits,
    int? rottenFruits,
    DateTime? lastUpdate,
  }) {
    return MachineState(
      isRunning: isRunning ?? this.isRunning,
      currentSpeed: currentSpeed ?? this.currentSpeed,
      currentScore: currentScore ?? this.currentScore,
      lastClassification: lastClassification ?? this.lastClassification,
      lastLabel: lastLabel ?? this.lastLabel,
      totalFruitsProcessed: totalFruitsProcessed ?? this.totalFruitsProcessed,
      healthyFruits: healthyFruits ?? this.healthyFruits,
      rottenFruits: rottenFruits ?? this.rottenFruits,
      lastUpdate: lastUpdate ?? this.lastUpdate,
    );
  }
}
