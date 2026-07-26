import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PaymentMethodsPage extends StatefulWidget {
  const PaymentMethodsPage({super.key});

  @override
  State<PaymentMethodsPage> createState() => _PaymentMethodsPageState();
}

class _PaymentMethodsPageState extends State<PaymentMethodsPage> {
  static const _key = 'payment_methods';
  List<Map<String, String>> _cards = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null && raw.isNotEmpty) {
      final decoded = json.decode(raw) as List<dynamic>;
      _cards = decoded.map((e) => Map<String, String>.from(e as Map)).toList();
      setState(() {});
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, json.encode(_cards));
  }

  Future<void> _addCard() async {
    final numberCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final form = GlobalKey<FormState>();

    final ok = await showDialog<bool?>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Card'),
        content: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: numberCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'Card number'),
                validator: (v) => (v == null || v.trim().length < 12) ? 'Enter a valid card number' : null,
              ),
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(hintText: 'Cardholder name'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              if (form.currentState?.validate() ?? false) Navigator.of(context).pop(true);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (ok == true) {
      final num = numberCtrl.text.trim();
      final name = nameCtrl.text.trim();
      final last4 = num.length >= 4 ? num.substring(num.length - 4) : num;
      _cards.add({'name': name, 'last4': last4});
      await _save();
      setState(() {});
    }
  }

  Future<void> _removeCard(int index) async {
    _cards.removeAt(index);
    await _save();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Methods', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(onPressed: _addCard, icon: const Icon(Icons.add, color: Colors.black)),
        ],
      ),
      body: SafeArea(
        child: _cards.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('No saved payment methods yet.'),
                      const SizedBox(height: 12),
                      ElevatedButton(onPressed: _addCard, child: const Text('Add Card')),
                    ],
                  ),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _cards.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final c = _cards[index];
                  return ListTile(
                    tileColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    leading: const Icon(Icons.credit_card),
                    title: Text(c['name'] ?? 'Card'),
                    subtitle: Text('•••• ${c['last4'] ?? ''}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        final confirmed = await showDialog<bool?>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Remove card?'),
                            actions: [
                              TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
                              TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Remove')),
                            ],
                          ),
                        );
                        if (confirmed == true) await _removeCard(index);
                      },
                    ),
                  );
                },
              ),
      ),
    );
  }
}
