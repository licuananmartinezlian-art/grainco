// lib/cart_manager.dart

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/product_manager.dart';

class CartManager {
  // Dito nakatago ang lahat ng cart items habang nakabukas ang app
  static List<Map<String, dynamic>> cartItems = [];
  static List<Map<String, dynamic>> orderHistory = [];

  // Function para magdagdag ng item sa Cart
  static void addToCart(Map<String, dynamic> product, int quantity) {
    // Tinitingnan kung nasa cart na ang item
    int index = cartItems.indexWhere(
      (item) => item['product']['title'] == product['title'],
    );

    if (index != -1) {
      // Kung nandun na, idadagdag lang ang quantity
      cartItems[index]['quantity'] += quantity;
    } else {
      // Kung wala pa, idadagdag bilang bagong item
      cartItems.add({'product': product, 'quantity': quantity});
    }
  }

  // Function para mag-bawas o mag-alis ng item
  static void removeFromCart(int index) {
    cartItems.removeAt(index);
  }

  static void clearCart() {
    cartItems.clear();
  }

  static Future<void> recordOrder(
    List<Map<String, dynamic>> orderedItems,
    double totalAmount,
    String paymentMethod, {
    int? customerId,
  }) async {
    final now = DateTime.now();
    final entry = {
      'id': 'Order #GCO-${now.millisecondsSinceEpoch}',
      'date': '${now.month}/${now.day}/${now.year}',
      'timestamp': now.millisecondsSinceEpoch,
      'status': 'CONFIRMED',
      'total': '₱${totalAmount.toStringAsFixed(2)}',
      'paymentMethod': paymentMethod,
      'items': orderedItems,
    };
    if (customerId != null) {
      entry['customerId'] = customerId;
    }

    orderHistory.insert(0, entry);

    // Update product sales data for each ordered item
    for (final item in orderedItems) {
      try {
        final prod = item['product'] ?? item['product'];
        final quantity = item['quantity'] is int ? item['quantity'] as int : int.tryParse(item['quantity']?.toString() ?? '') ?? 0;
        final productId = prod['id'] is int ? prod['id'] as int : int.tryParse(prod['id']?.toString() ?? '0') ?? 0;
        final unitPrice = double.tryParse(prod['price']?.toString().replaceAll(RegExp(r'[^0-9.]'), '') ?? '') ?? 0.0;
        if (productId != 0 && quantity > 0) {
          await ProductManager.recordSale(productId, quantity, unitPrice);
        }
      } catch (e) {
        // ignore and continue
        debugPrint('Error updating product sales: $e');
      }
    }
  }

  static List<Map<String, dynamic>> ordersForCustomer(int customerId) {
    return orderHistory.where((o) => o['customerId'] == customerId).toList();
  }
}
