import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'audit_manager.dart';
import 'admin_manager.dart';

class ProductManager {
  ProductManager._();

  static const String _storageKey = 'grainco_products';
  static final ProductManager _instance = ProductManager._();
  static final List<Map<String, dynamic>> _products = [];
  static bool _initialized = false;

  factory ProductManager() => _instance;

  static Future<void> initialize() async {
    if (_initialized) return;

    final prefs = await SharedPreferences.getInstance();
    final storedValue = prefs.getString(_storageKey);

    if (storedValue != null && storedValue.isNotEmpty) {
      final decoded = jsonDecode(storedValue) as List<dynamic>;
      for (final entry in decoded) {
        final productMap = Map<String, dynamic>.from(entry as Map);
        _products.add(_hydrateProduct(productMap));
      }
    } else {
      _products.addAll(_defaultProducts());
      await _persist();
    }

    _initialized = true;
  }

  static List<Map<String, dynamic>> get products {
    // Return only non-archived products by default
    final visible = _products.where((p) => p['archived'] != true).toList();
    return visible.map((product) => _hydrateProduct(Map<String, dynamic>.from(product))).toList();
  }

  static List<Map<String, dynamic>> archivedProducts() {
    final archived = _products.where((p) => p['archived'] == true).toList();
    return archived.map((product) => _hydrateProduct(Map<String, dynamic>.from(product))).toList();
  }

  static Future<void> addProduct(Map<String, dynamic> product) async {
    await _ensureInitialized();
    final normalized = _normalizeProduct(product);
    normalized['id'] = normalized['id'] ?? DateTime.now().millisecondsSinceEpoch;
    _products.insert(0, _serializeProduct(normalized));
    await _persist();
    // audit
    await AuditManager.recordEntry(
      action: 'create',
      targetType: 'product',
      targetId: normalized['id'],
      performedBy: AdminManager.currentAdminName,
      details: normalized['title']?.toString(),
    );
  }

  static Future<void> updateProduct(int id, Map<String, dynamic> product) async {
    await _ensureInitialized();
    final index = _products.indexWhere((entry) => entry['id'] == id);
    if (index == -1) return;

    final normalized = _normalizeProduct(product);
    normalized['id'] = id;
    _products[index] = _serializeProduct(normalized);
    await _persist();
    // audit
    await AuditManager.recordEntry(
      action: 'update',
      targetType: 'product',
      targetId: id,
      performedBy: AdminManager.currentAdminName,
      details: normalized['title']?.toString(),
    );
  }

  static Future<void> deleteProduct(int id) async {
    await _ensureInitialized();
    final idx = _products.indexWhere((entry) => entry['id'] == id);
    if (idx == -1) return;
    // soft-delete by setting archived flag
    final entry = Map<String, dynamic>.from(_products[idx]);
    entry['archived'] = true;
    _products[idx] = entry;
    await _persist();
    // audit
    await AuditManager.recordEntry(
      action: 'archive',
      targetType: 'product',
      targetId: id,
      performedBy: AdminManager.currentAdminName,
      details: entry['title']?.toString() ?? '',
    );
  }

  static Future<void> restoreProduct(int id) async {
    await _ensureInitialized();
    final idx = _products.indexWhere((entry) => entry['id'] == id);
    if (idx == -1) return;
    final entry = Map<String, dynamic>.from(_products[idx]);
    entry.remove('archived');
    _products[idx] = entry;
    await _persist();
    await AuditManager.recordEntry(
      action: 'restore',
      targetType: 'product',
      targetId: id,
      performedBy: AdminManager.currentAdminName,
      details: entry['title']?.toString() ?? '',
    );
  }

  static Future<void> permanentlyDeleteProduct(int id) async {
    await _ensureInitialized();
    final removed = _products.firstWhere((entry) => entry['id'] == id, orElse: () => {});
    _products.removeWhere((entry) => entry['id'] == id);
    await _persist();
    await AuditManager.recordEntry(
      action: 'delete_permanent',
      targetType: 'product',
      targetId: id,
      performedBy: AdminManager.currentAdminName,
      details: removed['title']?.toString() ?? '',
    );
  }

  /// Returns the hydrated product map for the given id, or null if not found.
  static Map<String, dynamic>? getProductById(int id) {
    final index = _products.indexWhere((entry) => entry['id'] == id);
    if (index == -1) return null;
    return _hydrateProduct(Map<String, dynamic>.from(_products[index]));
  }

  static Future<void> _ensureInitialized() async {
    if (!_initialized) {
      await initialize();
    }
  }

  static Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode(_products.map((product) => _serializeProduct(product)).toList());
    await prefs.setString(_storageKey, payload);
  }

  static Map<String, dynamic> _normalizeProduct(Map<String, dynamic> product) {
    final normalized = Map<String, dynamic>.from(product);
    normalized['title'] = normalized['title']?.toString().trim().isNotEmpty == true
        ? normalized['title'].toString().trim()
        : 'New Product';
    normalized['category'] = normalized['category']?.toString().trim().isNotEmpty == true
        ? normalized['category'].toString().trim()
        : 'General';
    normalized['description'] = normalized['description']?.toString().trim().isNotEmpty == true
        ? normalized['description'].toString().trim()
        : 'Freshly stocked and ready for delivery.';
    normalized['price'] = _formatPrice(normalized['price']?.toString() ?? '0.00');
    normalized['image'] = normalized['image']?.toString().trim() ?? '';
    normalized['label'] = normalized['label']?.toString().trim().isNotEmpty == true
        ? normalized['label'].toString().trim()
        : _buildLabel(normalized['title'].toString());
    normalized['tags'] = normalized['tags'] is List
        ? List<String>.from(normalized['tags'])
        : <String>['Premium', 'Fresh'];
    normalized['badge'] = normalized['badge']?.toString().trim().isNotEmpty == true
        ? normalized['badge'].toString().trim()
        : 'TOP PICK';
    normalized['rating'] = normalized['rating']?.toString() ?? '4.8';
    normalized['reviews'] = normalized['reviews']?.toString() ?? '312';

    // Sales tracking defaults
    normalized['sold'] = normalized['sold'] is int
        ? normalized['sold']
        : int.tryParse(normalized['sold']?.toString() ?? '') ?? 0;
    // store revenue as numeric (double) for calculations
    normalized['revenue'] = normalized['revenue'] is num
        ? (normalized['revenue'] as num).toDouble()
        : double.tryParse(normalized['revenue']?.toString() ?? '') ?? 0.0;

    // optional cost (for profit calculation) - stored as formatted price string if provided
    if (normalized['cost'] != null && normalized['cost'].toString().trim().isNotEmpty) {
      normalized['cost'] = _formatPrice(normalized['cost'].toString());
    }

    if (normalized['color'] is Color) {
      normalized['colorHex'] = _colorToHex(normalized['color'] as Color);
      normalized.remove('color');
    } else if (normalized['colorHex'] == null) {
      normalized['colorHex'] = '#EFEBE4';
    }
    return normalized;
  }

  static Map<String, dynamic> _serializeProduct(Map<String, dynamic> product) {
    final serialized = _normalizeProduct(Map<String, dynamic>.from(product));
    if (serialized['color'] is Color) {
      serialized['colorHex'] = _colorToHex(serialized['color'] as Color);
      serialized.remove('color');
    }

    // Keep revenue as numeric and sold as int for persistence
    final out = Map<String, dynamic>.from(serialized);
    out['sold'] = out['sold'] ?? 0;
    out['revenue'] = out['revenue'] ?? 0.0;
    return out;
  }

  static Map<String, dynamic> _hydrateProduct(Map<String, dynamic> product) {
    final hydrated = Map<String, dynamic>.from(product);
    hydrated['title'] = hydrated['title']?.toString() ?? 'New Product';
    hydrated['price'] = hydrated['price']?.toString() ?? '₱0.00';
    hydrated['category'] = hydrated['category']?.toString() ?? 'General';
    hydrated['description'] = hydrated['description']?.toString() ?? 'Freshly stocked and ready for delivery.';
    hydrated['image'] = hydrated['image']?.toString() ?? '';
    hydrated['label'] = hydrated['label']?.toString() ?? _buildLabel(hydrated['title'].toString());
    hydrated['tags'] = hydrated['tags'] is List
        ? List<String>.from(hydrated['tags'])
        : <String>['Premium', 'Fresh'];
    hydrated['badge'] = hydrated['badge']?.toString() ?? 'TOP PICK';
    hydrated['rating'] = hydrated['rating']?.toString() ?? '4.8';
    hydrated['reviews'] = hydrated['reviews']?.toString() ?? '312';
    hydrated['color'] = hydrated['colorHex'] is String
        ? _colorFromHex(hydrated['colorHex'] as String)
        : const Color(0xFFEFEBE4);

    // ensure sold and revenue exist and are typed
    hydrated['sold'] = hydrated['sold'] is int ? hydrated['sold'] : int.tryParse(hydrated['sold']?.toString() ?? '') ?? 0;
    hydrated['revenue'] = hydrated['revenue'] is num ? (hydrated['revenue'] as num).toDouble() : double.tryParse(hydrated['revenue']?.toString() ?? '') ?? 0.0;

    // compute human-friendly displays for revenue and profit if possible
    hydrated['revenueDisplay'] = _formatPrice(hydrated['revenue'].toString());
    if (hydrated['cost'] != null && hydrated['cost'].toString().isNotEmpty) {
      final costNumeric = double.tryParse(hydrated['cost'].toString().replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
      final profit = hydrated['revenue'] - (hydrated['sold'] * costNumeric);
      hydrated['profit'] = profit;
      hydrated['profitDisplay'] = _formatPrice(profit.toString());
    }

    return hydrated;
  }

  static List<Map<String, dynamic>> _defaultProducts() {
    return [
      {
        'id': 1,
        'title': 'Sawadee Gold Jasmine Rice',
        'price': '₱19.99',
        'category': 'Jasmine',
        'description': 'Premium aromatic jasmine rice sourced from the finest farms and packed for daily comfort.',
        'image': 'https://images.unsplash.com/photo-1586201375761-83865001e31c?auto=format&fit=crop&w=900&q=80',
        'label': 'SAWADEE\nGOLD',
        'colorHex': '#EFEBE4',
        'badge': 'TOP PICK',
        'tags': <String>['10kg', 'Jasmine', 'Premium'],
        'rating': '4.8',
        'reviews': '312',
      },
      {
        'id': 2,
        'title': 'Special White Rice',
        'price': '₱12.50',
        'category': 'Sinandomeng',
        'description': 'Soft and fluffy everyday rice perfect for meals, soups, and family gatherings.',
        'image': 'https://images.unsplash.com/photo-1535585209827-a15fcdbc4c2d?auto=format&fit=crop&w=900&q=80',
        'label': 'SPECIAL\nWHITE',
        'colorHex': '#EBE6DD',
        'badge': 'BEST SELLER',
        'tags': <String>['5kg', 'Soft', 'Everyday'],
        'rating': '4.7',
        'reviews': '208',
      },
      {
        'id': 3,
        'title': 'Organic Brown Rice',
        'price': '₱16.00',
        'category': 'Brown Rice',
        'description': 'Nutritious brown rice with a hearty texture and wholesome flavor for healthy living.',
        'image': 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?auto=format&fit=crop&w=900&q=80',
        'label': 'ORGANIC\nBROWN',
        'colorHex': '#E5DDD0',
        'badge': 'NEW',
        'tags': <String>['Organic', 'Heart Healthy', 'Premium'],
        'rating': '4.9',
        'reviews': '154',
      },
    ].map((product) => _hydrateProduct(Map<String, dynamic>.from(product))).toList();
  }

  static String _formatPrice(String? rawPrice) {
    final sanitized = rawPrice?.replaceAll(RegExp(r'[^0-9.]'), '') ?? '0';
    final numericPrice = double.tryParse(sanitized) ?? 0.0;
    return '₱${numericPrice.toStringAsFixed(2)}';
  }

  static String _buildLabel(String title) {
    final words = title.split(RegExp(r'\s+')).where((word) => word.isNotEmpty).toList();
    if (words.isEmpty) return 'PRODUCT';
    if (words.length == 1) {
      return words.first.toUpperCase();
    }
    return '${words.first.toUpperCase()}\n${words.last.toUpperCase()}';
  }

  static String _colorToHex(Color color) {
    // Build a #RRGGBB hex string from Color component accessors to avoid deprecated APIs.
    final r = ((color.r * 255.0).round()).clamp(0, 255).toInt().toRadixString(16).padLeft(2, '0');
    final g = ((color.g * 255.0).round()).clamp(0, 255).toInt().toRadixString(16).padLeft(2, '0');
    final b = ((color.b * 255.0).round()).clamp(0, 255).toInt().toRadixString(16).padLeft(2, '0');
    return '#${(r + g + b).toUpperCase()}';
  }

  static Color _colorFromHex(String hex) {
    final normalizedHex = hex.replaceFirst('#', '');
    final parsed = int.tryParse(normalizedHex, radix: 16) ?? 0xFFEFEBE4;
    return Color(parsed | 0xFF000000);
  }

  /// Record a sale for a product: increments sold and adds to revenue.
  static Future<void> recordSale(int productId, int quantity, double unitPrice) async {
    await _ensureInitialized();
    final idx = _products.indexWhere((entry) => entry['id'] == productId);
    if (idx == -1) return;
    final entry = Map<String, dynamic>.from(_products[idx]);

    final currentSold = entry['sold'] is int ? entry['sold'] as int : int.tryParse(entry['sold']?.toString() ?? '') ?? 0;
    final currentRevenue = entry['revenue'] is num ? (entry['revenue'] as num).toDouble() : double.tryParse(entry['revenue']?.toString() ?? '') ?? 0.0;

    final addedRevenue = unitPrice * quantity;
    entry['sold'] = currentSold + quantity;
    entry['revenue'] = (currentRevenue + addedRevenue);

    _products[idx] = entry;
    await _persist();

    await AuditManager.recordEntry(
      action: 'sale',
      targetType: 'product',
      targetId: productId,
      performedBy: AdminManager.currentAdminName,
      details: 'Sold $quantity units. Revenue added: ₱${addedRevenue.toStringAsFixed(2)}',
    );
  }
}
