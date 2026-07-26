import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import '../models/customer_manager.dart';
import '../models/cart_manager.dart';
import 'customer_profile_page.dart';

class AdminCustomersPage extends StatefulWidget {
  const AdminCustomersPage({super.key});

  @override
  State<AdminCustomersPage> createState() => _AdminCustomersPageState();
}

class _AdminCustomersPageState extends State<AdminCustomersPage> {
  List<Map<String, dynamic>> _customers = [];
  String _search = '';
  bool _showArchived = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    setState(() {
      _customers = _showArchived ? CustomerManager.archivedCustomers() : CustomerManager.customers;
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _customers.where((c) {
      final q = _search.toLowerCase();
      if (q.isEmpty) return true;
      return (c['name']?.toString().toLowerCase() ?? '').contains(q) || (c['email']?.toString().toLowerCase() ?? '').contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Customers', style: TextStyle(color: Colors.black)),
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                _showArchived = !_showArchived;
                _reload();
              });
            },
            icon: Icon(_showArchived ? CupertinoIcons.archivebox_fill : CupertinoIcons.archivebox),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              TextField(
                onChanged: (v) => setState(() => _search = v),
                decoration: const InputDecoration(hintText: 'Search customers by name or email'),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const Divider(height: 12),
                  itemBuilder: (context, index) {
                    final c = filtered[index];
                    final custId = c['id'] as int?;
                    final orderCount = custId != null ? CartManager.ordersForCustomer(custId).length : 0;
                    return ListTile(
                      tileColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      title: Text(c['name'] ?? 'Customer'),
                      subtitle: Text('${c['email'] ?? ''}\nOrders: $orderCount'),
                      isThreeLine: true,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!_showArchived) IconButton(
                            onPressed: () async {
                              await Navigator.push(context, MaterialPageRoute(builder: (context) => CustomerProfilePage(customerId: c['id'] as int, isAdminEdit: true)));
                              _reload();
                            },
                            icon: const Icon(CupertinoIcons.pencil),
                          ),
                          if (!_showArchived) IconButton(
                            onPressed: () async {
                              await CustomerManager.deleteCustomer(c['id'] as int);
                              _reload();
                            },
                            icon: const Icon(CupertinoIcons.archivebox),
                          ),
                          if (_showArchived) IconButton(
                            onPressed: () async {
                              await CustomerManager.restoreCustomer(c['id'] as int);
                              _reload();
                            },
                            icon: const Icon(CupertinoIcons.arrow_2_squarepath),
                          ),
                          if (_showArchived) IconButton(
                            onPressed: () async {
                              await CustomerManager.permanentlyDeleteCustomer(c['id'] as int);
                              _reload();
                            },
                            icon: const Icon(CupertinoIcons.trash),
                          ),
                        ],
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
