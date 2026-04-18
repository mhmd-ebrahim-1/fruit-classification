/// Statistics model for displaying aggregated data
class Statistics {
  final int totalFruits;
  final int goodFruits;
  final int badFruits;
  final double averageScore;
  final double goodPercentage;
  final double badPercentage;

  Statistics({
    required this.totalFruits,
    required this.goodFruits,
    required this.badFruits,
    required this.averageScore,
  }) : goodPercentage = totalFruits == 0 ? 0 : (goodFruits / totalFruits) * 100,
       badPercentage = totalFruits == 0 ? 0 : (badFruits / totalFruits) * 100;

  /// Create empty Statistics
  factory Statistics.empty() {
    return Statistics(
      totalFruits: 0,
      goodFruits: 0,
      badFruits: 0,
      averageScore: 0.0,
    );
  }

  /// Copy with method
  Statistics copyWith({
    int? totalFruits,
    int? goodFruits,
    int? badFruits,
    double? averageScore,
  }) {
    return Statistics(
      totalFruits: totalFruits ?? this.totalFruits,
      goodFruits: goodFruits ?? this.goodFruits,
      badFruits: badFruits ?? this.badFruits,
      averageScore: averageScore ?? this.averageScore,
    );
  }
}
