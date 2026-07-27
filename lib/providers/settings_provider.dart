import 'package:flutter/material.dart';

import '../services/settings_service.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._service) {
    _load();
  }

  final SettingsService _service;

  bool darkMode = false;
  int resultLimit = 30;
  bool isLoaded = false;

  Future<void> _load() async {
    darkMode = await _service.getDarkMode();
    resultLimit = await _service.getResultLimit();
    isLoaded = true;
    notifyListeners();
  }

  ThemeMode get themeMode => darkMode ? ThemeMode.dark : ThemeMode.light;

  Future<void> setDarkMode(bool value) async {
    darkMode = value;
    notifyListeners();
    await _service.setDarkMode(value);
  }

  Future<void> setResultLimit(int value) async {
    resultLimit = value;
    notifyListeners();
    await _service.setResultLimit(value);
  }
}
