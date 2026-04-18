import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:fruit_classification_machine/screens/control_panel/controller/control_panel_controller.dart';
import 'package:fruit_classification_machine/screens/statistics/controller/statistics_controller.dart';

class DashboardController extends ChangeNotifier {
  Timer? _refreshTimer;
  bool _isInitialized = false;

  Future<void> initialize({
    required ControlPanelController controlPanelController,
    required StatisticsController statisticsController,
  }) async {
    if (_isInitialized) {
      return;
    }

    await Future.wait([
      controlPanelController.fetchMachineState(),
      statisticsController.loadStatistics(),
    ]);

    _refreshTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      controlPanelController.fetchMachineState();
    });

    _isInitialized = true;
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }
}
