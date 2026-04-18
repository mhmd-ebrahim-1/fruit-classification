import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fruit_classification_machine/screens/settings/controller/settings_controller.dart';
import 'package:fruit_classification_machine/screens/settings/controller/theme_controller.dart';
import 'package:fruit_classification_machine/screens/live_camera/controller/live_camera_controller.dart';
import 'package:fruit_classification_machine/screens/statistics/controller/statistics_controller.dart';
import 'widgets/settings_body.dart';

/// Settings screen for app configuration
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _baseUrlController;
  late TextEditingController _serialPortController;
  late int _selectedRefreshInterval;
  bool _isTestingConnection = false;
  bool _isSavingSerialPort = false;

  String? _validatedNormalizedUrl() {
    final input = _baseUrlController.text.trim();
    if (input.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter machine IP address first'),
          backgroundColor: Colors.orange,
        ),
      );
      return null;
    }

    final settingsController = context.read<SettingsController>();
    return settingsController.normalizeBaseUrlInput(input);
  }

  @override
  void initState() {
    super.initState();
    final settingsController = context.read<SettingsController>();
    _baseUrlController = TextEditingController(text: settingsController.baseUrl);
    _serialPortController = TextEditingController(
      text: settingsController.serialPort,
    );
    _selectedRefreshInterval = settingsController.refreshInterval;
  }

  @override
  void dispose() {
    _baseUrlController.dispose();
    _serialPortController.dispose();
    super.dispose();
  }

  Future<void> _testConnection() async {
    final settingsController = context.read<SettingsController>();
    final normalizedUrl = _validatedNormalizedUrl();
    if (normalizedUrl == null) {
      return;
    }
    _baseUrlController.text = normalizedUrl;

    setState(() => _isTestingConnection = true);

    final result = await settingsController.testConnection(normalizedUrl);

    if (!mounted) return;
    setState(() => _isTestingConnection = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.isConnected
              ? 'Successfully connected to machine'
              : 'Failed to connect: ${result.errorMessage ?? 'Unknown error'}',
        ),
        backgroundColor: result.isConnected ? Colors.green : Colors.red,
      ),
    );
  }

  Future<void> _saveBaseUrl() async {
    final settingsController = context.read<SettingsController>();
    final liveCameraController = context.read<LiveCameraController>();
    final normalizedUrl = _validatedNormalizedUrl();
    if (normalizedUrl == null) {
      return;
    }
    _baseUrlController.text = normalizedUrl;

    await settingsController.saveBaseUrlAndRefreshCamera(
      newUrl: normalizedUrl,
      liveCameraController: liveCameraController,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Base URL updated successfully'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _saveRefreshInterval(int value) async {
    setState(() => _selectedRefreshInterval = value);
    await context.read<SettingsController>().updateRefreshInterval(value);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Refresh interval updated successfully'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _saveSerialPort() async {
    final settingsController = context.read<SettingsController>();
    final port = _serialPortController.text.trim();

    if (port.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Serial port cannot be empty'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSavingSerialPort = true);

    try {
      final success = await settingsController.updateSerialPort(port);

      if (!mounted) return;

      setState(() => _isSavingSerialPort = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Serial port updated to $port'
                : 'Failed to update serial port',
          ),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isSavingSerialPort = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showClearDataConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1F1F1F),
        title: const Text('Clear All Data', style: TextStyle(color: Colors.white)),
        content: const Text(
          'This will delete all stored logs and data. This action cannot be undone.',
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
                const SnackBar(
                  content: Text('All data cleared successfully'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _changeThemeMode(ThemeMode mode) async {
    await context.read<ThemeController>().setThemeMode(mode);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Theme updated to ${mode.name} mode'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeController>().themeMode;

    return SettingsBody(
      baseUrlController: _baseUrlController,
      serialPortController: _serialPortController,
      selectedRefreshInterval: _selectedRefreshInterval,
      selectedThemeMode: themeMode,
      isTestingConnection: _isTestingConnection,
      isSavingSerialPort: _isSavingSerialPort,
      onBaseUrlChanged: () => setState(() {}),
      onTestConnection: _testConnection,
      onSaveBaseUrl: _saveBaseUrl,
      onRefreshIntervalChanged: _saveRefreshInterval,
      onThemeModeChanged: _changeThemeMode,
      onClearData: _showClearDataConfirmation,
      onSaveSerialPort: _saveSerialPort,
    );
  }
}
