import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'audit_manager.dart';
import 'admin_manager.dart';

class CustomerManager {
  CustomerManager._();

  static const _storageKey = 'grainco_customers';
  static const _currentCustomerKey = 'grainco_current_customer';
  static final List<Map<String, dynamic>> _customers = [];
  static int? _currentCustomerId;
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_storageKey);
    final currentId = prefs.getInt(_currentCustomerKey);
    if (stored != null && stored.isNotEmpty) {
      final decoded = jsonDecode(stored) as List<dynamic>;
      for (final item in decoded) {
        _customers.add(Map<String, dynamic>.from(item as Map));
      }
    }

    if (_customers.isEmpty) {
      final now = DateTime.now().millisecondsSinceEpoch;
      _customers.add({
        'id': now,
        'name': 'Demo Customer',
        'email': 'demo@customer.local',
        'password': 'demo123',
        'phone': '',
        'address': '',
        'createdAt': DateTime.now().toIso8601String(),
      });
      await _persist();
    }

    if (currentId != null && _customers.any((c) => c['id'] == currentId)) {
      _currentCustomerId = currentId;
    } else {
      _currentCustomerId = _customers.first['id'] as int?;
      await _persistCurrentCustomer();
    }

    _initialized = true;
  }

  static Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(_customers));
  }

  static List<Map<String, dynamic>> get customers =>
      _customers.where((c) => c['archived'] != true).map((c) => Map<String, dynamic>.from(c)).toList();

  static List<Map<String, dynamic>> archivedCustomers() =>
      _customers.where((c) => c['archived'] == true).map((c) => Map<String, dynamic>.from(c)).toList();

  static Map<String, dynamic> get currentCustomer {
    final id = currentCustomerId;
    if (id == null) return {};
    return getById(id) ?? {};
  }

  static int? get currentCustomerId {
    if (_currentCustomerId != null) return _currentCustomerId;
    if (_customers.isEmpty) return null;
    return _customers.first['id'] as int?;
  }

  static Future<void> setCurrentCustomer(int id) async {
    _currentCustomerId = id;
    await _persistCurrentCustomer();
  }

  static Future<void> logout() async {
    _currentCustomerId = null;
    await _persistCurrentCustomer();
  }

  static Future<void> _persistCurrentCustomer() async {
    final prefs = await SharedPreferences.getInstance();
    if (_currentCustomerId != null) {
      await prefs.setInt(_currentCustomerKey, _currentCustomerId!);
    } else {
      await prefs.remove(_currentCustomerKey);
    }
  }

  static Future<bool> login(String email, String password) async {
    await initialize();
    final user = _customers.firstWhere(
      (c) => c['email']?.toString().toLowerCase() == email.toLowerCase() &&
          c['password']?.toString() == password,
      orElse: () => {},
    );
    if (user.isEmpty) return false;
    _currentCustomerId = user['id'] as int?;
    await _persistCurrentCustomer();
    return true;
  }

  static bool emailExists(String email) {
    return _customers.any(
      (c) => c['email']?.toString().toLowerCase() == email.toLowerCase(),
    );
  }

  static Future<int> addCustomer(Map<String, dynamic> customer) async {
    final id = DateTime.now().millisecondsSinceEpoch;
    final record = Map<String, dynamic>.from(customer);
    record['id'] = id;
    record['createdAt'] = DateTime.now().toIso8601String();
    record['password'] = record['password']?.toString() ?? '';
    _customers.insert(0, record);
    await _persist();
    _currentCustomerId = id;
    await _persistCurrentCustomer();
    await AuditManager.recordEntry(
      action: 'create',
      targetType: 'customer',
      targetId: id,
      performedBy: AdminManager.currentAdminName,
      details: record['email']?.toString(),
    );
    return id;
  }

  static Future<void> updateCustomer(int id, Map<String, dynamic> updates) async {
    final idx = _customers.indexWhere((c) => c['id'] == id);
    if (idx == -1) return;
    final merged = Map<String, dynamic>.from(_customers[idx])..addAll(updates);
    _customers[idx] = merged;
    await _persist();
    await AuditManager.recordEntry(
      action: 'update',
      targetType: 'customer',
      targetId: id,
      performedBy: AdminManager.currentAdminName,
      details: updates['email']?.toString() ?? updates['name']?.toString() ?? '',
    );
  }

  static Future<void> deleteCustomer(int id) async {
    final idx = _customers.indexWhere((c) => c['id'] == id);
    if (idx == -1) return;
    final entry = Map<String, dynamic>.from(_customers[idx]);
    entry['archived'] = true;
    _customers[idx] = entry;
    await _persist();
    await AuditManager.recordEntry(
      action: 'archive',
      targetType: 'customer',
      targetId: id,
      performedBy: AdminManager.currentAdminName,
      details: entry['email']?.toString() ?? entry['name']?.toString() ?? '',
    );
  }

  static Future<void> restoreCustomer(int id) async {
    final idx = _customers.indexWhere((c) => c['id'] == id);
    if (idx == -1) return;
    final entry = Map<String, dynamic>.from(_customers[idx]);
    entry.remove('archived');
    _customers[idx] = entry;
    await _persist();
    await AuditManager.recordEntry(
      action: 'restore',
      targetType: 'customer',
      targetId: id,
      performedBy: AdminManager.currentAdminName,
      details: entry['email']?.toString() ?? entry['name']?.toString() ?? '',
    );
  }

  static Future<void> permanentlyDeleteCustomer(int id) async {
    final removed = _customers.firstWhere((c) => c['id'] == id, orElse: () => {});
    _customers.removeWhere((c) => c['id'] == id);
    await _persist();
    await AuditManager.recordEntry(
      action: 'delete_permanent',
      targetType: 'customer',
      targetId: id,
      performedBy: AdminManager.currentAdminName,
      details: removed['email']?.toString() ?? '',
    );
  }

  static Map<String, dynamic>? getById(int id) {
    final idx = _customers.indexWhere((c) => c['id'] == id);
    if (idx == -1) return null;
    return Map<String, dynamic>.from(_customers[idx]);
  }
}
