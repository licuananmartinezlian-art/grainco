import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import '../models/product_manager.dart';
import '../models/role_manager.dart';
import 'auth_home_page.dart';
import 'admin_customers_page.dart';
import 'admin_audit_page.dart';
import 'admin_settings_page.dart';
import 'sales_dashboard_page.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _costController = TextEditingController();
  final _categoryController = TextEditingController();
  final _imageController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _labelController = TextEditingController();

  bool _isPopular = false;
  
  int? _editingProductId;
  bool _showArchived = false;
  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _costController.dispose();
    _categoryController.dispose();
    _imageController.dispose();
    _descriptionController.dispose();
    _labelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
      final products = _showArchived ? ProductManager.archivedProducts() : ProductManager.products;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F8),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back, color: Colors.black),
          onPressed: () async {
            final confirm = await showDialog<bool?>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Switch to Customer mode?'),
                content: const Text('This will switch the app to Customer mode and return to shopping.'),
                actions: [
                  TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
                  TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Switch')),
                ],
              ),
            );

            if (confirm == true) {
              await RoleManager.setRole(AppRole.customer);
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const AuthHomePage()),
                );
              }
            }
          },
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                _showArchived = !_showArchived;
              });
            },
            icon: Icon(_showArchived ? CupertinoIcons.archivebox_fill : CupertinoIcons.archivebox),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const SalesDashboardPage()));
            },
            icon: const Icon(CupertinoIcons.chart_bar),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminCustomersPage()));
            },
            icon: const Icon(CupertinoIcons.person_2),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminAuditPage()));
            },
            icon: const Icon(CupertinoIcons.doc_text),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminSettingsPage()));
            },
            icon: const Icon(CupertinoIcons.settings),
          ),
          IconButton(
            onPressed: _resetForm,
            icon: const Icon(CupertinoIcons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFormCard(),
              const SizedBox(height: 24),
              Text(
                'Products (${products.length})',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 12),
              if (products.isEmpty)
                const Text('No products available yet. Add your first product to start selling.')
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: products.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    return _buildProductCard(products[index]);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _editingProductId == null ? 'Add New Product' : 'Edit Product',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildTextField('Product Name', _titleController),
          const SizedBox(height: 12),
          _buildTextField('Price', _priceController, keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          _buildTextField('Cost (per unit, optional)', _costController, keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          _buildTextField('Category', _categoryController),
          const SizedBox(height: 12),
          _buildImageField(),
          const SizedBox(height: 12),
          _buildTextField('Label', _labelController),
          const SizedBox(height: 12),
          Row(
            children: [
              Checkbox(
                value: _isPopular,
                onChanged: (value) {
                  setState(() {
                    _isPopular = value ?? false;
                  });
                },
              ),
              const Expanded(
                child: Text(
                  'Mark as Popular Product',
                  style: TextStyle(fontSize: 14, color: Colors.black87),
                ),
              ),
            ],
          ),
          _buildTextField('Description', _descriptionController, maxLines: 3),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _saveProduct,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              child: Text(_editingProductId == null ? 'Save Product' : 'Update Product'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageField() {
    return TextField(
      controller: _imageController,
      decoration: InputDecoration(
        hintText: 'Enter image URL',
        filled: true,
        fillColor: const Color(0xFFF2F2F4),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      keyboardType: TextInputType.url,
      textInputAction: TextInputAction.done,
    );
  }
 
  Widget _buildTextField(
    String hint,
    TextEditingController controller, {
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF2F2F4),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    final imageUrl = product['image']?.toString() ?? '';
    final color = product['color'] as Color? ?? const Color(0xFFEFEBE4);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(14),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: imageUrl.startsWith('http')
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Center(child: Icon(CupertinoIcons.photo)),
                    )
                  : imageUrl.isNotEmpty
                      ? Image.asset(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Center(child: Icon(CupertinoIcons.photo)),
                        )
                      : const Center(child: Icon(CupertinoIcons.photo)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product['title']?.toString() ?? 'Product',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 4),
                Text(
                  product['price']?.toString() ?? '',
                  style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black54),
                ),
                const SizedBox(height: 4),
                Text(
                  product['category']?.toString() ?? '',
                  style: TextStyle(fontSize: 12, color: Colors.black.withValues(alpha: 0.6)),
                ),
                const SizedBox(height: 6),
                // Sales summary (sold, revenue, profit)
                Row(
                  children: [
                    Text(
                      'Sold: ${product['sold'] ?? 0}',
                      style: TextStyle(fontSize: 12, color: Colors.black.withValues(alpha: 0.6)),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Revenue: ${product['revenueDisplay'] ?? '₱0.00'}',
                      style: TextStyle(fontSize: 12, color: Colors.black.withValues(alpha: 0.6)),
                    ),
                  ],
                ),
                if (product['profitDisplay'] != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Profit: ${product['profitDisplay']}',
                    style: TextStyle(fontSize: 12, color: Colors.green[700], fontWeight: FontWeight.w600),
                  ),
                ],
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                onPressed: () => _startEditing(product),
                icon: const Icon(CupertinoIcons.pencil),
              ),
              IconButton(
                onPressed: () async {
                  final id = product['id'] as int;
                  if (product['archived'] == true) {
                    await ProductManager.restoreProduct(id);
                  } else {
                    await ProductManager.deleteProduct(id);
                  }
                  setState(() {});
                },
                icon: Icon(product['archived'] == true ? CupertinoIcons.arrow_2_squarepath : CupertinoIcons.archivebox),
              ),
              IconButton(
                onPressed: () async {
                  final id = product['id'] as int;
                  if (product['archived'] == true) {
                    final confirmed = await showDialog<bool?>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Delete permanently?'),
                        content: const Text('This will permanently remove the archived product from the catalog.'),
                        actions: [
                          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
                          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Delete')),
                        ],
                      ),
                    );
                    if (confirmed == true) {
                      await ProductManager.permanentlyDeleteProduct(id);
                      setState(() {});
                    }
                  } else {
                    final confirmed = await showDialog<bool?>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Archive product?'),
                        content: const Text('This will archive the product and remove it from the active catalog.'),
                        actions: [
                          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
                          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Archive')),
                        ],
                      ),
                    );
                    if (confirmed == true) {
                      await ProductManager.deleteProduct(id);
                      setState(() {});
                    }
                  }
                },
                icon: const Icon(CupertinoIcons.trash),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _saveProduct() async {
    final title = _titleController.text.trim();
    final price = _priceController.text.trim();
    final category = _categoryController.text.trim();
    final image = _imageController.text.trim();
    final description = _descriptionController.text.trim();
    final label = _labelController.text.trim();

    if (title.isEmpty || price.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter at least a product name and price.')),
      );
      return;
    }

    final product = {
      'title': title,
      'price': price,
      'cost': _costController.text.trim().isNotEmpty ? _costController.text.trim() : null,
      'category': category.isEmpty ? 'General' : category,
      'image': image,
      'description': description.isEmpty ? 'Freshly stocked and ready for delivery.' : description,
      'label': label.isEmpty ? title.toUpperCase() : label,
      'colorHex': '#EFEBE4',
      'isPopular': _isPopular,
      'badge': _isPopular ? 'TOP PICK' : 'NEW',
    };

    if (_editingProductId != null) {
      await ProductManager.updateProduct(_editingProductId!, product);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product updated.')));
    } else {
      await ProductManager.addProduct(product);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product added.')));
    }

    _resetForm();
    setState(() {});
  }

  void _startEditing(Map<String, dynamic> product) {
    _editingProductId = product['id'] as int;
    _titleController.text = product['title']?.toString() ?? '';
    _priceController.text = product['price']?.toString().replaceAll(RegExp(r'[^0-9.]'), '') ?? '';
    _costController.text = product['cost']?.toString().replaceAll(RegExp(r'[^0-9.]'), '') ?? '';
    _categoryController.text = product['category']?.toString() ?? '';
    _imageController.text = product['image']?.toString() ?? '';
    _descriptionController.text = product['description']?.toString() ?? '';
    _labelController.text = product['label']?.toString() ?? '';
    _isPopular = product['isPopular'] == true ||
        product['badge']?.toString().toLowerCase() == 'top pick';
    setState(() {});
  }

  void _resetForm() {
    _editingProductId = null;
    _titleController.clear();
    _priceController.clear();
    _categoryController.clear();
    _imageController.clear();
    _descriptionController.clear();
    _labelController.clear();
    _isPopular = false;
    setState(() {});
  }

}
