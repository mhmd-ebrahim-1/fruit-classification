import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import 'package:fruit_classification_machine/screens/live_camera/controller/live_camera_controller.dart';
import 'package:fruit_classification_machine/screens/control_panel/controller/control_panel_controller.dart';
import 'package:fruit_classification_machine/screens/settings/controller/settings_controller.dart';
import 'package:fruit_classification_machine/screens/live_camera/widgets/live_camera_body.dart';
import 'package:fruit_classification_machine/widgets/stat_cards.dart';

/// Live camera stream screen
class LiveCameraScreen extends StatefulWidget {
  const LiveCameraScreen({super.key});

  @override
  State<LiveCameraScreen> createState() => _LiveCameraScreenState();
}

class _LiveCameraScreenState extends State<LiveCameraScreen> {
  late Future<void> _initFuture;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _initFuture = Future.microtask(() async {
      if (!mounted) return;
      final liveCameraController = context.read<LiveCameraController>();
      final controlPanelController = context.read<ControlPanelController>();
      final settingsController = context.read<SettingsController>();
      await liveCameraController.initializeCameraAndMachine(
        controlPanelController,
        settingsController,
      );

      _refreshTimer?.cancel();
      _refreshTimer = Timer.periodic(const Duration(seconds: 2), (_) {
        if (!mounted) return;
        context.read<ControlPanelController>().fetchMachineState();
      });
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _refreshCamera() async {
    if (!mounted) return;
    final liveCameraController = context.read<LiveCameraController>();
    final controlPanelController = context.read<ControlPanelController>();
    final settingsController = context.read<SettingsController>();
    await liveCameraController.initializeCameraAndMachine(
      controlPanelController,
      settingsController,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingIndicator(message: 'Initializing camera...');
        }

        return LiveCameraBody(
          onRefresh: _refreshCamera,
          statusColorResolver: _getStatusColor,
        );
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
