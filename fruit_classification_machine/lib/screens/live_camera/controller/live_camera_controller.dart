import 'package:flutter/material.dart';
import 'package:fruit_classification_machine/screens/settings/controller/settings_controller.dart';
import 'package:fruit_classification_machine/screens/control_panel/controller/control_panel_controller.dart';
import 'package:fruit_classification_machine/services/api_service.dart';

/// Provider for managing camera stream
class LiveCameraController extends ChangeNotifier {
  String? _cameraStreamUrl;
  final bool _isLoading = false;
  String _errorMessage = '';

  // Getters
  String? get cameraStreamUrl => _cameraStreamUrl;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  /// Initialize camera stream
  void initializeCamera(SettingsController settingsController) {
    try {
      final baseUrl = settingsController.baseUrl;
      final normalizedUrl = ApiService.normalizeBaseUrl(baseUrl);
      _cameraStreamUrl = '$normalizedUrl/video';
      _errorMessage = '';
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Update camera stream URL (when base URL changes)
  void updateStreamUrl(String baseUrl) {
    try {
      final normalizedUrl = ApiService.normalizeBaseUrl(baseUrl);
      _cameraStreamUrl = '$normalizedUrl/video';
      _errorMessage = '';
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Initialize camera and pull latest machine data.
  Future<void> initializeCameraAndMachine(
    ControlPanelController controlPanelController,
    SettingsController settingsController,
  ) async {
    initializeCamera(settingsController);
    await controlPanelController.fetchMachineState();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }
}
