import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/product_manager.dart';
import '../models/cart_manager.dart';

class SalesDashboardPage extends StatefulWidget {
  const SalesDashboardPage({super.key});

  @override
  State<SalesDashboardPage> createState() => _SalesDashboardPageState();
}

enum _SalesFilter { all, today, thisWeek, thisMonth }

class _SalesDashboardPageState extends State<SalesDashboardPage> {
  _SalesFilter _filter = _SalesFilter.all;

  List<Map<String, dynamic>> get _products => ProductManager.products;

  List<Map<String, dynamic>> get _orders => CartManager.orderHistory;

  List<Map<String, dynamic>> _filteredOrders() {
    final now = DateTime.now();
    return _orders.where((order) {
      final ts = order['timestamp'] is int ? order['timestamp'] as int : 0;
      if (_filter == _SalesFilter.all) return true;
      if (ts == 0) return false; // can't determine date
      final dt = DateTime.fromMillisecondsSinceEpoch(ts);
      if (_filter == _SalesFilter.today) {
        return dt.year == now.year && dt.month == now.month && dt.day == now.day;
      }
      if (_filter == _SalesFilter.thisWeek) {
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        return !dt.isBefore(DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day));
      }
      if (_filter == _SalesFilter.thisMonth) {
        return dt.year == now.year && dt.month == now.month;
      }
      return true;
    }).toList();
  }

  double _sumRevenue(List<Map<String, dynamic>> orders) {
    double total = 0.0;
    for (final order in orders) {
      final raw = order['total']?.toString() ?? '';
      final amount = double.tryParse(raw.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
      total += amount;
    }
    return total;
  }

  void _exportCSV() async {
    final rows = <String>[];
    rows.add('id,title,sold,revenue,profit');
    for (final p in _products) {
      final id = p['id']?.toString() ?? '';
      final title = '"${p['title']?.toString().replaceAll('"', '""')}"';
      final sold = p['sold']?.toString() ?? '0';
      final revenue = p['revenue']?.toString() ?? '0.0';
      final profitVal = p['profit']?.toString() ?? '';
      rows.add('$id,$title,$sold,$revenue,$profitVal');
    }
    final csv = rows.join('\n');

    await Clipboard.setData(ClipboardData(text: csv));
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('CSV Exported'),
        content: const Text('Product sales CSV copied to clipboard.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('OK')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orders = _filteredOrders();
    final totalRevenue = _sumRevenue(orders);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales Dashboard', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(
            onPressed: _exportCSV,
            icon: const Icon(Icons.download_rounded, color: Colors.black),
          ),
        ],
      ),
      backgroundColor: const Color(0xFFFAF9F8),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Total Revenue', style: TextStyle(color: Colors.black54)),
                          const SizedBox(height: 6),
                          Text('₱${totalRevenue.toStringAsFixed(2)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('Orders', style: TextStyle(color: Colors.black54)),
                          const SizedBox(height: 6),
                          Text('${orders.length}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _filter == _SalesFilter.all,
                    onSelected: (_) => setState(() => _filter = _SalesFilter.all),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Today'),
                    selected: _filter == _SalesFilter.today,
                    onSelected: (_) => setState(() => _filter = _SalesFilter.today),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('This Week'),
                    selected: _filter == _SalesFilter.thisWeek,
                    onSelected: (_) => setState(() => _filter = _SalesFilter.thisWeek),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('This Month'),
                    selected: _filter == _SalesFilter.thisMonth,
                    onSelected: (_) => setState(() => _filter = _SalesFilter.thisMonth),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text('Products', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.separated(
                  itemCount: _products.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final p = _products[index];
                    final sold = p['sold'] ?? 0;
                    final revenue = p['revenue'] is num ? (p['revenue'] as num).toDouble() : double.tryParse(p['revenue']?.toString() ?? '') ?? 0.0;
                    final costNumeric = double.tryParse(p['cost']?.toString().replaceAll(RegExp(r'[^0-9.]'), '') ?? '') ?? 0.0;
                    final profit = revenue - (sold * costNumeric);
                    return ListTile(
                      tileColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      leading: SizedBox(
                        width: 52,
                        child: p['image'] != null && p['image'].toString().startsWith('http')
                            ? Image.network(p['image'], fit: BoxFit.cover)
                            : const Icon(Icons.photo),
                      ),
                      title: Text(p['title']?.toString() ?? ''),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Sold: $sold'),
                          Text('Revenue: ₱${revenue.toStringAsFixed(2)}'),
                          if (p['cost'] != null && p['cost'].toString().isNotEmpty)
                            Text('Profit: ₱${profit.toStringAsFixed(2)}', style: const TextStyle(color: Colors.green)),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => SalesProductDetailPage(productId: p['id'] as int)));
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SalesProductDetailPage extends StatelessWidget {
  final int productId;
  const SalesProductDetailPage({super.key, required this.productId});

  List<Map<String, dynamic>> _ordersForProduct() {
    return CartManager.orderHistory.where((order) {
      final items = order['items'] as List?;
      if (items == null) return false;
      return items.any((it) {
        final prod = it['product'];
        final id = prod['id'] is int ? prod['id'] as int : int.tryParse(prod['id']?.toString() ?? '') ?? 0;
        return id == productId;
      });
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final product = ProductManager.getProductById(productId);
    if (product == null) return Scaffold(body: Center(child: Text('Product not found')));

    final orders = _ordersForProduct();
    final sold = product['sold'] ?? 0;
    final revenue = product['revenue'] is num ? (product['revenue'] as num).toDouble() : double.tryParse(product['revenue']?.toString() ?? '') ?? 0.0;
    final costNumeric = double.tryParse(product['cost']?.toString().replaceAll(RegExp(r'[^0-9.]'), '') ?? '') ?? 0.0;
    final profit = revenue - (sold * costNumeric);

    return Scaffold(
      appBar: AppBar(
        title: Text(product['title']?.toString() ?? 'Product Sales', style: const TextStyle(color: Colors.black)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      backgroundColor: const Color(0xFFFAF9F8),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product['title']?.toString() ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('Sold: $sold'),
                      Text('Revenue: ₱${revenue.toStringAsFixed(2)}'),
                      if (product['cost'] != null && product['cost'].toString().isNotEmpty)
                        Text('Profit: ₱${profit.toStringAsFixed(2)}', style: const TextStyle(color: Colors.green)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text('Orders containing this product', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Expanded(
                child: orders.isEmpty
                    ? const Center(child: Text('No orders found for this product'))
                    : ListView.separated(
                        itemCount: orders.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final o = orders[index];
                          final ts = o['timestamp'] is int ? o['timestamp'] as int : 0;
                          final dt = ts == 0 ? o['date']?.toString() ?? '' : DateTime.fromMillisecondsSinceEpoch(ts).toString();
                          final items = (o['items'] as List).where((it) {
                            final prod = it['product'];
                            final id = prod['id'] is int ? prod['id'] as int : int.tryParse(prod['id']?.toString() ?? '') ?? 0;
                            return id == productId;
                          }).toList();
                          final qty = items.fold<int>(0, (prev, it) => prev + (it['quantity'] is int ? it['quantity'] as int : int.tryParse(it['quantity']?.toString() ?? '') ?? 0));
                          return ListTile(
                            tileColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            title: Text(o['id']?.toString() ?? ''),
                            subtitle: Text('Date: $dt\nQuantity: $qty'),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
