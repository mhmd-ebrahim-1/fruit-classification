import 'package:flutter/material.dart';
import 'package:fruit_classification_machine/models/statistics.dart';
import 'package:fruit_classification_machine/models/fruit_log.dart';

/// Provider for managing statistics and logging
class StatisticsController extends ChangeNotifier {
  Statistics _statistics = Statistics.empty();
  List<FruitLog> _fruitLogs = [];
  bool _isLoading = false;

  // Getters
  Statistics get statistics => _statistics;
  List<FruitLog> get fruitLogs => _fruitLogs;
  bool get isLoading => _isLoading;

  List<FruitLog> _filterLogsByHours(int hours) {
    if (hours <= 0) {
      return _fruitLogs;
    }
    final cutoff = DateTime.now().subtract(Duration(hours: hours));
    return _fruitLogs.where((log) => log.timestamp.isAfter(cutoff)).toList();
  }

  void _recalculateStats(List<FruitLog> sourceLogs) {
    if (sourceLogs.isEmpty) {
      _statistics = Statistics.empty();
      return;
    }

    final total = sourceLogs.length;
    final healthy = sourceLogs
        .where((log) => log.status.toLowerCase() == 'healthy')
        .length;
    final rotten = total - healthy;
    final avg =
        sourceLogs.map((log) => log.score).reduce((a, b) => a + b) / total;

    _statistics = Statistics(
      totalFruits: total,
      healthyFruits: healthy,
      rottenFruits: rotten,
      averageScore: avg,
    );
  }

  /// Load statistics from database
  Future<void> loadStatistics() async {
    _isLoading = true;
    notifyListeners();

    _recalculateStats(_fruitLogs);

    _isLoading = false;
    notifyListeners();
  }

  /// Load statistics from last N hours
  Future<void> loadStatisticsFromHours(int hours) async {
    _isLoading = true;
    notifyListeners();

    _recalculateStats(_filterLogsByHours(hours));

    _isLoading = false;
    notifyListeners();
  }

  /// Load all fruit logs
  Future<void> loadFruitLogs() async {
    _isLoading = true;
    notifyListeners();

    _isLoading = false;
    notifyListeners();
  }

  /// Load logs from last N hours
  Future<void> loadLogsFromHours(int hours) async {
    _isLoading = true;
    notifyListeners();

    _fruitLogs = _filterLogsByHours(hours);

    _isLoading = false;
    notifyListeners();
  }

  /// Load statistics and logs for a selected range.
  Future<void> loadForRange(int hours) async {
    if (hours <= 0) {
      await Future.wait([loadStatistics(), loadFruitLogs()]);
      return;
    }

    await Future.wait([
      loadStatisticsFromHours(hours),
      loadLogsFromHours(hours),
    ]);
  }

  /// Add a new fruit log
  Future<void> addFruitLog({
    required double score,
    required String status,
    required double machineSpeed,
  }) async {
    final log = FruitLog(
      timestamp: DateTime.now(),
      score: score,
      status: status,
      machineSpeed: machineSpeed,
    );

    _fruitLogs = [log, ..._fruitLogs];
    _recalculateStats(_fruitLogs);
    notifyListeners();
  }

  /// Clear all logs
  Future<void> clearAllLogs() async {
    _fruitLogs.clear();
    _statistics = Statistics.empty();
    notifyListeners();
  }

  /// Delete logs older than specific date
  Future<void> deleteLogsOlderThan(DateTime date) async {
    _fruitLogs = _fruitLogs
        .where((log) => log.timestamp.isAfter(date))
        .toList();
    _recalculateStats(_fruitLogs);
    notifyListeners();
  }
}
