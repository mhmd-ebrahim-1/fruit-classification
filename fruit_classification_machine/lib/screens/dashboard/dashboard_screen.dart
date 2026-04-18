import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fruit_classification_machine/screens/control_panel/controller/control_panel_controller.dart';
import 'package:fruit_classification_machine/screens/statistics/controller/statistics_controller.dart';
import 'package:fruit_classification_machine/screens/dashboard/controller/dashboard_controller.dart';
import 'package:fruit_classification_machine/screens/dashboard/widgets/dashboard_body.dart';
import 'package:fruit_classification_machine/widgets/stat_cards.dart';

/// Dashboard screen showing machine overview and charts
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<void> _initFuture;

  @override
  void initState() {
    super.initState();
    _initFuture = Future.microtask(() async {
      if (!mounted) return;
      await context.read<DashboardController>().initialize(
        controlPanelController: context.read<ControlPanelController>(),
        statisticsController: context.read<StatisticsController>(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingIndicator(message: 'Loading dashboard...');
        }

        return DashboardBody(statusColorResolver: _getStatusColor);
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'healthy':
        return Colors.green;
      case 'rotten':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }
}
