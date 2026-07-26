import 'package:shared_preferences/shared_preferences.dart';

class AdminManager {
  AdminManager._();

  static const _pinKey = 'grainco_admin_pin';
  static const _nameKey = 'grainco_admin_name';

  static String _pin = '1234';
  static String _name = 'Admin';

  static String get currentAdminName => _name;

  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _pin = prefs.getString(_pinKey) ?? '1234';
    _name = prefs.getString(_nameKey) ?? 'Admin';
  }

  static Future<bool> verifyPin(String pin) async {
    await initialize();
    return pin == _pin;
  }

  static Future<void> setPin(String newPin) async {
    final prefs = await SharedPreferences.getInstance();
    _pin = newPin;
    await prefs.setString(_pinKey, newPin);
  }

  static Future<void> setName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    _name = name;
    await prefs.setString(_nameKey, name);
  }
}
