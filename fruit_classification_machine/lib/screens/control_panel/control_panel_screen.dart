import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fruit_classification_machine/screens/control_panel/controller/control_panel_controller.dart';
import 'package:fruit_classification_machine/screens/settings/controller/settings_controller.dart';
import 'widgets/control_panel_body.dart';

/// Control panel for machine operation
class ControlPanelScreen extends StatefulWidget {
  const ControlPanelScreen({super.key});

  @override
  State<ControlPanelScreen> createState() => _ControlPanelScreenState();
}

class _ControlPanelScreenState extends State<ControlPanelScreen> {
  late double _speed;
  late double _threshold;

  @override
  void initState() {
    super.initState();
    _speed = 10.0;
    _threshold = 0.5;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final settingsController = context.read<SettingsController>();
      setState(() {
        _speed = settingsController.machineSpeed;
        _threshold = settingsController.scoreThreshold;
      });
    });
  }

  Future<void> _startMachine() async {
    final machineController = context.read<ControlPanelController>();
    final settingsController = context.read<SettingsController>();

    final error = await machineController.startWithSettings(
      settingsController: settingsController,
      speed: _speed,
      threshold: _threshold,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error == null ? 'Machine started successfully' : 'Error: $error',
        ),
        backgroundColor: error == null ? Colors.green : Colors.red,
      ),
    );
  }

  Future<void> _stopMachine() async {
    final machineController = context.read<ControlPanelController>();
    final error = await machineController.stopWithResult();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error == null ? 'Machine stopped successfully' : 'Error: $error',
        ),
        backgroundColor: error == null ? Colors.green : Colors.red,
      ),
    );
  }

  Future<void> _updateParameters() async {
    final machineController = context.read<ControlPanelController>();
    final settingsController = context.read<SettingsController>();

    final error = await machineController.updateWithSettings(
      settingsController: settingsController,
      speed: _speed,
      threshold: _threshold,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error == null ? 'Parameters updated successfully' : 'Error: $error',
        ),
        backgroundColor: error == null ? Colors.green : Colors.red,
      ),
    );
  }

  Future<void> _onSpeedChanged(double value) async {
    setState(() => _speed = value);

    // Send speed update immediately to motor when slider changes
    final machineController = context.read<ControlPanelController>();
    try {
      await machineController.setMotorSpeedImmediate(value);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Speed updated to ${value.toStringAsFixed(1)} cm/s'),
          duration: const Duration(milliseconds: 800),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ControlPanelBody(
      speed: _speed,
      threshold: _threshold,
      onSpeedChanged: _onSpeedChanged,
      onThresholdChanged: (value) => setState(() => _threshold = value),
      onStart: _startMachine,
      onUpdate: _updateParameters,
      onStop: _stopMachine,
    );
  }
}
