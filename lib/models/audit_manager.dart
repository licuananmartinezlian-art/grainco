import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AuditManager {
  AuditManager._();

  static const _storageKey = 'grainco_audit_log';
  static final List<Map<String, dynamic>> _entries = [];
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_storageKey);
    if (stored != null && stored.isNotEmpty) {
      final decoded = jsonDecode(stored) as List<dynamic>;
      for (final e in decoded) {
        _entries.add(Map<String, dynamic>.from(e as Map));
      }
    }
    _initialized = true;
  }

  static Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(_entries));
  }

  static Future<void> recordEntry({
    required String action,
    required String targetType,
    required dynamic targetId,
    required String performedBy,
    String? details,
  }) async {
    await initialize();
    final now = DateTime.now();
    final entry = {
      'id': 'AUD-${now.millisecondsSinceEpoch}',
      'timestamp': now.toIso8601String(),
      'action': action,
      'targetType': targetType,
      'targetId': targetId?.toString(),
      'performedBy': performedBy,
      'details': details ?? '',
    };
    _entries.insert(0, entry);
    await _persist();
  }

  static List<Map<String, dynamic>> get entries =>
      _entries.map((e) => Map<String, dynamic>.from(e)).toList();

  static Future<void> clear() async {
    _entries.clear();
    await _persist();
  }
}
