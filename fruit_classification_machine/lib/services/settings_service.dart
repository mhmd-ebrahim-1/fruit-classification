import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:fruit_classification_machine/services/api_service.dart';

/// Service for managing application settings
class SettingsService {
  static const String _baseUrlKey = 'api_base_url';
  static const String _refreshIntervalKey = 'refresh_interval';
  static const String _scoreThresholdKey = 'score_threshold';
  static const String _machineSpeedKey = 'machine_speed';
  static const String _themeModeKey = 'theme_mode';
  static const String _serialPortKey = 'serial_port';

  late SharedPreferences _prefs;

  // Singleton pattern
  static final SettingsService _instance = SettingsService._internal();

  factory SettingsService() {
    return _instance;
  }

  SettingsService._internal();

  /// Initialize the settings service
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Get API Base URL
  String getBaseUrl() {
    return _prefs.getString(_baseUrlKey) ?? ApiService.defaultBaseUrl();
  }

  /// Set API Base URL
  Future<bool> setBaseUrl(String url) async {
    return await _prefs.setString(_baseUrlKey, url);
  }

  /// Get refresh interval in seconds
  int getRefreshInterval() {
    return _prefs.getInt(_refreshIntervalKey) ?? 2; // Default 2 seconds
  }

  /// Set refresh interval in seconds
  Future<bool> setRefreshInterval(int seconds) async {
    return await _prefs.setInt(_refreshIntervalKey, seconds);
  }

  /// Get score threshold
  double getScoreThreshold() {
    return _prefs.getDouble(_scoreThresholdKey) ?? 0.2;
  }

  /// Set score threshold
  Future<bool> setScoreThreshold(double threshold) async {
    return await _prefs.setDouble(_scoreThresholdKey, threshold);
  }

  /// Get machine speed
  double getMachineSpeed() {
    return _prefs.getDouble(_machineSpeedKey) ?? 6.0;
  }

  /// Set machine speed
  Future<bool> setMachineSpeed(double speed) async {
    return await _prefs.setDouble(_machineSpeedKey, speed);
  }

  /// Get serial port
  String getSerialPort() {
    return _prefs.getString(_serialPortKey) ?? '/dev/ttyACM0';
  }

  /// Set serial port
  Future<bool> setSerialPort(String port) async {
    return await _prefs.setString(_serialPortKey, port);
  }

  /// Reset all settings to defaults
  Future<bool> resetToDefaults() async {
    await _prefs.clear();
    return true;
  }

  /// Get current theme mode
  ThemeMode getThemeMode() {
    final value = _prefs.getString(_themeModeKey) ?? 'system';
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  /// Persist theme mode
  Future<bool> setThemeMode(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    return await _prefs.setString(_themeModeKey, value);
  }
}
