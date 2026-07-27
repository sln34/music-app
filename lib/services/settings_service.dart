import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const _darkModeKey = 'darkMode';
  static const _resultLimitKey = 'resultLimit';

  Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkModeKey) ?? false;
  }

  Future<void> setDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, value);
  }

  Future<int> getResultLimit() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_resultLimitKey) ?? 30;
  }

  Future<void> setResultLimit(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_resultLimitKey, value);
  }
}
