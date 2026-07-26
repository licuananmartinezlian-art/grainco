import 'package:flutter/material.dart';

import '../models/customer_manager.dart';

class CustomerProfilePage extends StatefulWidget {
  final int? customerId;
  final bool isAdminEdit;

  const CustomerProfilePage({super.key, this.customerId, this.isAdminEdit = false});

  @override
  State<CustomerProfilePage> createState() => _CustomerProfilePageState();
}

class _CustomerProfilePageState extends State<CustomerProfilePage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  int? _id;

  @override
  void initState() {
    super.initState();
    _loadCustomer();
  }

  void _loadCustomer() {
    final id = widget.customerId ?? CustomerManager.currentCustomerId;
    if (id != null) {
      final c = CustomerManager.getById(id);
      if (c != null) {
        _id = c['id'] as int?;
        _nameController.text = c['name']?.toString() ?? '';
        _emailController.text = c['email']?.toString() ?? '';
        _phoneController.text = c['phone']?.toString() ?? '';
        _addressController.text = c['address']?.toString() ?? '';
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final address = _addressController.text.trim();

    if (_id == null) {
      final newId = await CustomerManager.addCustomer({
        'name': name,
        'email': email,
        'phone': phone,
        'address': address,
      });
      setState(() => _id = newId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile created')));
    } else {
      await CustomerManager.updateCustomer(_id!, {
        'name': name,
        'email': email,
        'phone': phone,
        'address': address,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated')));
    }

    if (!widget.isAdminEdit) {
      if (mounted) Navigator.pop(context);
    } else {
      // stay for admin edits
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final spacing = 14.0;
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(widget.isAdminEdit ? 'Edit Customer' : 'My Profile', style: const TextStyle(color: Colors.black)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2))],
              ),
              child: Row(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(16)),
                    child: const Icon(Icons.person, color: Colors.white, size: 36),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_id == null ? 'New Profile' : (_nameController.text.isEmpty ? 'Customer' : _nameController.text), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Text(_emailController.text.isEmpty ? 'No email set' : _emailController.text, style: TextStyle(color: Colors.black.withValues(alpha: 0.6))),
                      ],
                    ),
                  ),
                  if (!widget.isAdminEdit)
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Close'),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Form card
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Text('Personal Information', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black)),
                  ),
                  const SizedBox(height: 8),
                  _buildField('Full name', _nameController, hint: 'John Doe'),
                  SizedBox(height: spacing),
                  _buildField('Email', _emailController, hint: 'you@example.com', keyboardType: TextInputType.emailAddress),
                  SizedBox(height: spacing),
                  _buildField('Phone', _phoneController, hint: '+63 912 345 6789', keyboardType: TextInputType.phone),
                  SizedBox(height: spacing),
                  _buildField('Address', _addressController, hint: 'Home address', maxLines: 3),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Save button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                child: Text(_id == null ? 'Create Profile' : 'Save Changes'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, {TextInputType? keyboardType, String? hint, int maxLines = 1}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF2F2F4),
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }
}
