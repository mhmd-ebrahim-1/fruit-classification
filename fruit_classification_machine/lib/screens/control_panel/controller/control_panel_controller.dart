import 'package:flutter/material.dart';
import 'package:fruit_classification_machine/models/machine_state.dart';
import 'package:fruit_classification_machine/services/api_service.dart';
import 'package:fruit_classification_machine/screens/settings/controller/settings_controller.dart';

/// Provider for managing machine state
class ControlPanelController extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  // State variables
  MachineState? _machineState;
  bool _isLoading = false;
  String _errorMessage = '';
  bool _isConnected = false;

  // Getters
  MachineState? get machineState => _machineState;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  bool get isConnected => _isConnected;
  bool get isMachineRunning => _machineState?.isRunning ?? false;

  /// Fetch latest machine state
  Future<void> fetchMachineState() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final state = await _apiService.getMachineState();
      _machineState = state;
      _isConnected = true;
      _errorMessage = '';
    } catch (e) {
      _errorMessage = e.toString();
      _isConnected = false;
      _machineState = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Start the machine
  Future<void> startMachine({
    required double speed,
    required double threshold,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      await _apiService.startMachine(speed: speed, threshold: threshold);
      // Fetch updated state immediately
      await fetchMachineState();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Stop the machine
  Future<void> stopMachine() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      await _apiService.stopMachine();
      // Fetch updated state immediately
      await fetchMachineState();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Update machine parameters
  Future<void> updateParameters({
    required double speed,
    required double threshold,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      await _apiService.updateParameters(speed: speed, threshold: threshold);
      // Fetch updated state immediately
      await fetchMachineState();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Test connection to API
  Future<void> testConnection() async {
    try {
      final isReachable = await _apiService.testConnection();
      _isConnected = isReachable;
      if (!isReachable) {
        _errorMessage = 'Cannot connect to machine';
      } else {
        _errorMessage = '';
      }
      notifyListeners();
    } catch (e) {
      _isConnected = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }

  /// Apply settings then start machine.
  Future<String?> startWithSettings({
    required SettingsController settingsController,
    required double speed,
    required double threshold,
  }) async {
    await settingsController.updateMachineSpeed(speed);
    await settingsController.updateScoreThreshold(threshold);
    await startMachine(speed: speed, threshold: threshold);
    return _errorMessage.isEmpty ? null : _errorMessage;
  }

  /// Apply settings then update machine parameters.
  Future<String?> updateWithSettings({
    required SettingsController settingsController,
    required double speed,
    required double threshold,
  }) async {
    await settingsController.updateMachineSpeed(speed);
    await settingsController.updateScoreThreshold(threshold);
    await updateParameters(speed: speed, threshold: threshold);
    return _errorMessage.isEmpty ? null : _errorMessage;
  }

  /// Stop machine and return optional error message.
  Future<String?> stopWithResult() async {
    await stopMachine();
    return _errorMessage.isEmpty ? null : _errorMessage;
  }

  /// Set motor speed immediately without waiting for full parameter update
  /// This sends the speed command directly to Arduino
  Future<void> setMotorSpeedImmediate(double speed) async {
    try {
      await _apiService.setMotorSpeed(speed);
      // Optionally fetch updated state
      await fetchMachineState();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
