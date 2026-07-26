import 'package:shared_preferences/shared_preferences.dart';

enum AppRole { customer, admin }

class RoleManager {
  RoleManager._();

  static const _key = 'grainco_app_role';
  static AppRole _role = AppRole.customer;

  static AppRole get role => _role;

  static bool get isAdmin => _role == AppRole.admin;

  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_key);
    if (stored == 'admin') {
      _role = AppRole.admin;
    } else {
      _role = AppRole.customer;
    }
  }

  static Future<void> setRole(AppRole newRole) async {
    _role = newRole;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, newRole == AppRole.admin ? 'admin' : 'customer');
  }

  static Future<void> clearRole() async {
    _role = AppRole.customer;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
