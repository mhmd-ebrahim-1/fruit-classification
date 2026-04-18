import 'package:flutter/material.dart';
import 'package:fruit_classification_machine/services/api_service.dart';
import 'package:fruit_classification_machine/services/settings_service.dart';
import 'package:fruit_classification_machine/screens/live_camera/controller/live_camera_controller.dart';

class ConnectionTestResult {
  final bool isConnected;
  final String normalizedUrl;
  final String? errorMessage;

  const ConnectionTestResult({
    required this.isConnected,
    required this.normalizedUrl,
    this.errorMessage,
  });
}

/// Provider for managing application settings
class SettingsController extends ChangeNotifier {
  SettingsService? _settingsService;
  Future<void>? _initFuture;
  bool _isInitialized = false;

  // Settings state
  String _baseUrl = 'http://localhost:5000';
  int _refreshInterval = 2;
  double _scoreThreshold = 0.5;
  double _machineSpeed = 6.0;
  String _serialPort = '/dev/ttyACM0';

  SettingsController() {
    _initializeSync();
  }

  /// Initialize synchronously from saved values
  void _initializeSync() {
    _settingsService = SettingsService();
    _loadSettings();
    _isInitialized = true;
  }

  // Getters
  String get baseUrl {
    if (!_isInitialized) {
      _initializeSync();
    }
    return _baseUrl;
  }

  int get refreshInterval {
    if (!_isInitialized) {
      _initializeSync();
    }
    return _refreshInterval;
  }

  double get scoreThreshold {
    if (!_isInitialized) {
      _initializeSync();
    }
    return _scoreThreshold;
  }

  double get machineSpeed {
    if (!_isInitialized) {
      _initializeSync();
    }
    return _machineSpeed;
  }

  String get serialPort {
    if (!_isInitialized) {
      _initializeSync();
    }
    return _serialPort;
  }

  bool get isInitialized => _isInitialized;

  /// Initialize provider
  Future<void> init() async {
    if (_initFuture != null) {
      return _initFuture!;
    }

    _initFuture = _doInit();
    return _initFuture!;
  }

  Future<void> _doInit() async {
    _settingsService = SettingsService();
    await _settingsService!.init();
    _loadSettings();
    _isInitialized = true;
  }

  Future<void> _ensureInitialized() async {
    if (_isInitialized) {
      return;
    }
    await init();
  }

  /// Load all settings from storage
  void _loadSettings() {
    if (_settingsService == null) {
      return;
    }

    _baseUrl = _settingsService!.getBaseUrl();
    if (_baseUrl == ApiService.legacyDefaultBaseUrl) {
      _baseUrl = ApiService.defaultBaseUrl();
      _settingsService!.setBaseUrl(_baseUrl);
    }
    _refreshInterval = _settingsService!.getRefreshInterval();
    _scoreThreshold = _settingsService!.getScoreThreshold();
    _machineSpeed = _settingsService!.getMachineSpeed();
    _serialPort = _settingsService!.getSerialPort();

    // Keep ApiService in sync with persisted settings at app startup.
    ApiService().setBaseUrl(_baseUrl);

    notifyListeners();
  }

  /// Update base URL
  Future<void> updateBaseUrl(String newUrl) async {
    await _ensureInitialized();
    final normalizedUrl = ApiService.normalizeBaseUrl(newUrl);
    final success = await _settingsService!.setBaseUrl(normalizedUrl);
    if (success) {
      _baseUrl = normalizedUrl;
      // Update API service with new base URL
      ApiService().setBaseUrl(normalizedUrl);
      notifyListeners();
    }
  }

  /// Normalize base URL entered by the user.
  String normalizeBaseUrlInput(String input) {
    return ApiService.normalizeBaseUrl(input);
  }

  /// Update refresh interval
  Future<void> updateRefreshInterval(int newInterval) async {
    await _ensureInitialized();
    final success = await _settingsService!.setRefreshInterval(newInterval);
    if (success) {
      _refreshInterval = newInterval;
      notifyListeners();
    }
  }

  /// Test API connection against a temporary base URL.
  Future<ConnectionTestResult> testConnection(String testBaseUrl) async {
    final apiService = ApiService();
    final previousBaseUrl = apiService.getBaseUrl();
    final normalizedTestUrl = ApiService.normalizeBaseUrl(testBaseUrl);

    apiService.setBaseUrl(normalizedTestUrl);
    final errorMessage = await apiService.testConnectionError();
    apiService.setBaseUrl(previousBaseUrl);

    return ConnectionTestResult(
      isConnected: errorMessage == null,
      normalizedUrl: normalizedTestUrl,
      errorMessage: errorMessage,
    );
  }

  /// Save base URL and notify dependent controllers.
  Future<void> saveBaseUrlAndRefreshCamera({
    required String newUrl,
    required LiveCameraController liveCameraController,
  }) async {
    await updateBaseUrl(newUrl);
    liveCameraController.updateStreamUrl(_baseUrl);
  }

  /// Update score threshold
  Future<void> updateScoreThreshold(double newThreshold) async {
    await _ensureInitialized();
    final success = await _settingsService!.setScoreThreshold(newThreshold);
    if (success) {
      _scoreThreshold = newThreshold;
      notifyListeners();
    }
  }

  /// Update machine speed
  Future<void> updateMachineSpeed(double newSpeed) async {
    await _ensureInitialized();
    final success = await _settingsService!.setMachineSpeed(newSpeed);
    if (success) {
      _machineSpeed = newSpeed;
      notifyListeners();
    }
  }

  /// Reset all settings to defaults
  Future<void> resetToDefaults() async {
    await _ensureInitialized();
    await _settingsService!.resetToDefaults();
    _loadSettings();
  }

  /// Update serial port
  Future<bool> updateSerialPort(String newPort) async {
    await _ensureInitialized();
    final success = await _settingsService!.setSerialPort(newPort);
    if (success) {
      _serialPort = newPort;
      notifyListeners();
      // Send update to backend
      await ApiService().updateSerialPort(newPort);
    }
    return success;
  }
}
