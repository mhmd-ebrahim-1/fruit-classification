import 'package:flutter/material.dart';
import 'package:fruit_classification_machine/services/settings_service.dart';

/// Handles app theme mode with persistence.
class ThemeController extends ChangeNotifier {
  final SettingsService _settingsService = SettingsService();

  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  Future<void> init() async {
    await _settingsService.init();
    _themeMode = _settingsService.getThemeMode();
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final success = await _settingsService.setThemeMode(mode);
    if (!success) {
      return;
    }
    _themeMode = mode;
    notifyListeners();
  }
}
