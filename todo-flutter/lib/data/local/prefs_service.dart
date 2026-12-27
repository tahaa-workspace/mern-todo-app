import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_flutter/core/constants/storage_keys.dart';

class PrefsService {
  final SharedPreferences _prefs;

  PrefsService(this._prefs);

  bool get isDarkMode => _prefs.getBool(StorageKeys.themeMode) ?? false;
  Future<void> setDarkMode(bool value)=>
      _prefs.setBool(StorageKeys.themeMode, value);
}
