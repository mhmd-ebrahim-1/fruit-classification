import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fruit_classification_machine/screens/statistics/controller/statistics_controller.dart';
import 'package:fruit_classification_machine/widgets/stat_cards.dart';
import 'widgets/statistics_body.dart';

/// Statistics screen showing detailed data and charts
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  late Future<void> _initFuture;
  int _selectedHours = 0;

  @override
  void initState() {
    super.initState();
    _initFuture = Future.microtask(() async {
      if (!mounted) return;
      await context.read<StatisticsController>().loadForRange(_selectedHours);
    });
  }

  Future<void> _refreshData() async {
    await context.read<StatisticsController>().loadForRange(_selectedHours);
  }

  Future<void> _changeTimeRange(int hours) async {
    setState(() {
      _selectedHours = hours;
    });
    await context.read<StatisticsController>().loadForRange(hours);
  }

  void _showClearConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1F1F1F),
        title: const Text(
          'Clear All Logs',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to clear all logs? This action cannot be undone.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              context.read<StatisticsController>().clearAllLogs();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Logs cleared successfully')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingIndicator(message: 'Loading statistics...');
        }

        return StatisticsBody(
          selectedHours: _selectedHours,
          onRefresh: _refreshData,
          onChangeTimeRange: _changeTimeRange,
          onClearLogs: _showClearConfirmation,
        );
      },
    );
  }
}
