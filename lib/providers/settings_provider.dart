import 'package:flutter/material.dart';

enum TemperatureUnit { celsius, fahrenheit }

class SettingsProvider with ChangeNotifier {
  TemperatureUnit _unit = TemperatureUnit.celsius;
  ThemeMode _themeMode = ThemeMode.light;
  bool _notificationsEnabled = true;

  TemperatureUnit get unit => _unit;
  ThemeMode get themeMode => _themeMode;
  bool get notificationsEnabled => _notificationsEnabled;

  void setUnit(TemperatureUnit unit) {
    _unit = unit;
    notifyListeners();
  }

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void setNotifications(bool enabled) {
    _notificationsEnabled = enabled;
    notifyListeners();
  }
}
