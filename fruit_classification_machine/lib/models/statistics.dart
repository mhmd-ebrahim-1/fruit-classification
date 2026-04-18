/// Statistics model for displaying aggregated disease detection data
class Statistics {
  final int totalFruits;
  final int healthyFruits;
  final int rottenFruits;
  final double averageScore;
  final double healthyPercentage;
  final double rottenPercentage;

  Statistics({
    required this.totalFruits,
    required this.healthyFruits,
    required this.rottenFruits,
    required this.averageScore,
  }) : healthyPercentage = totalFruits == 0
           ? 0
           : (healthyFruits / totalFruits) * 100,
       rottenPercentage = totalFruits == 0 ? 0 : (rottenFruits / totalFruits) * 100;

  /// Create empty Statistics
  factory Statistics.empty() {
    return Statistics(
      totalFruits: 0,
      healthyFruits: 0,
      rottenFruits: 0,
      averageScore: 0.0,
    );
  }

  /// Copy with method
  Statistics copyWith({
    int? totalFruits,
    int? healthyFruits,
    int? rottenFruits,
    double? averageScore,
  }) {
    return Statistics(
      totalFruits: totalFruits ?? this.totalFruits,
      healthyFruits: healthyFruits ?? this.healthyFruits,
      rottenFruits: rottenFruits ?? this.rottenFruits,
      averageScore: averageScore ?? this.averageScore,
    );
  }
}
