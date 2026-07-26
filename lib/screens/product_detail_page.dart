import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'cart_page.dart';
import '../models/cart_manager.dart';
import '../models/role_manager.dart';
import '../models/product_manager.dart';

class ProductDetailPage extends StatefulWidget {
  final Map<String, dynamic> product;

  const ProductDetailPage({super.key, required this.product});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int _quantity = 1;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    // Initialize favorite state if passed in product map
    _isFavorite = widget.product['isFavorite'] ?? false;
  }

  // Function to compute total price based on quantity
  String _calculateTotalPrice() {
    final rawPrice = widget.product['price']?.toString() ?? '₱15.99';
    final numericPrice =
        double.tryParse(rawPrice.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
    final total = numericPrice * _quantity;
    return '₱${total.toStringAsFixed(2)}';
  }

  // Show an edit dialog for admins to edit basic product fields
  Future<void> _showEditDialog() async {
    final id = widget.product['id'] as int?;
    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product cannot be edited (missing id).')));
      return;
    }

    final existing = ProductManager.getProductById(id) ?? widget.product;

    final titleCtrl = TextEditingController(text: existing['title']?.toString() ?? '');
    final priceCtrl = TextEditingController(text: existing['price']?.toString().replaceAll(RegExp(r'[^0-9.]'), '') ?? '');
    final categoryCtrl = TextEditingController(text: existing['category']?.toString() ?? '');
    final imageCtrl = TextEditingController(text: existing['image']?.toString() ?? '');
    final descCtrl = TextEditingController(text: existing['description']?.toString() ?? '');
    final labelCtrl = TextEditingController(text: existing['label']?.toString() ?? '');

    final saved = await showDialog<bool?>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit product'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
              TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: 'Price'), keyboardType: TextInputType.number),
              TextField(controller: categoryCtrl, decoration: const InputDecoration(labelText: 'Category')),
              TextField(controller: imageCtrl, decoration: const InputDecoration(labelText: 'Image URL')),
              TextField(controller: labelCtrl, decoration: const InputDecoration(labelText: 'Label')),
              TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description'), maxLines: 3),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () async {
            final updated = {
              'title': titleCtrl.text.trim(),
              'price': priceCtrl.text.trim(),
              'category': categoryCtrl.text.trim(),
              'image': imageCtrl.text.trim(),
              'description': descCtrl.text.trim(),
              'label': labelCtrl.text.trim(),
            };
            await ProductManager.updateProduct(id, updated);
            Navigator.of(context).pop(true);
          }, child: const Text('Save')),
        ],
      ),
    );

    if (saved == true) {
      final updatedProduct = ProductManager.getProductById(id) ?? existing;
      if (!mounted) return;
      // Replace this page with updated product detail
      Navigator.pushReplacement(
        context,
        CupertinoPageRoute(builder: (context) => ProductDetailPage(product: updatedProduct)),
      );
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product updated')));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Dynamic Product Properties with Fallbacks
    final title = widget.product['title'] ?? 'Premium Jasmine Rice';
    final color = widget.product['color'] as Color? ?? const Color(0xFFEFEBE4);
    final label = widget.product['label'] ?? 'SAWADEE\nGOLD';
    final rating = widget.product['rating']?.toString() ?? '4.8';
    final reviews = widget.product['reviews']?.toString() ?? '312';
    final badge = widget.product['badge'] ?? 'TOP PICK';
    final description =
        widget.product['description'] ??
        'Fragrant long-grain jasmine rice sourced from the northern highlands. '
            'Each grain cooks up perfectly fluffy with a delicate floral aroma that elevates any meal.';
    final imageUrl = widget.product['image'] ?? widget.product['imageUrl'];

    // Dynamic Tags
    final List<String> tags = widget.product['tags'] != null
        ? List<String>.from(widget.product['tags'])
        : ['10kg', 'Jasmine', 'Premium', 'Fresh Harvest', 'Long Grain'];

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F8),
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Image Container with Back & Favorite
                  Container(
                    margin: const EdgeInsets.all(20),
                    padding: const EdgeInsets.all(20),
                    height: 340,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F1F3),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Stack(
                      children: [
                        // Back Button
                        Align(
                          alignment: Alignment.topLeft,
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                CupertinoIcons.back,
                                color: Colors.black,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        // Favorite + (optional) Edit Button for Admins
                        Align(
                          alignment: Alignment.topRight,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _isFavorite = !_isFavorite;
                                  });
                                },
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  margin: const EdgeInsets.only(right: 8),
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    _isFavorite ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
                                    color: _isFavorite ? const Color(0xFFFF5C5C) : Colors.black,
                                    size: 20,
                                  ),
                                ),
                              ),
                              if (RoleManager.isAdmin)
                                GestureDetector(
                                  onTap: _showEditDialog,
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      CupertinoIcons.pencil,
                                      color: Colors.black,
                                      size: 18,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        // Product Image / Illustration Display
                        Center(
                          child: Container(
                            width: 180,
                            height: 240,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: _buildProductMedia(imageUrl, label),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Content Details Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Ratings & Badge Row
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.star,
                                    color: Color(0xFFFF5C5C),
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '$rating ($reviews)',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            if (badge.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFEAEA),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  badge.toUpperCase(),
                                  style: const TextStyle(
                                    color: Color(0xFFFF5C5C),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Product Title
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Dynamic Tags Wrap
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: tags
                              .map((tag) => _ProductTag(text: tag))
                              .toList(),
                        ),
                        const SizedBox(height: 24),
                        // Product Description
                        const Text(
                          'Description',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          description,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black.withValues(alpha: 0.6),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Bottom Sticky Action Bar
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Quantity Selector
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F1F3),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              if (_quantity > 1) {
                                setState(() => _quantity--);
                              }
                            },
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                CupertinoIcons.minus,
                                size: 16,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              '$_quantity',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              setState(() => _quantity++);
                            },
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: const BoxDecoration(
                                color: Colors.black,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                CupertinoIcons.add,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Add to Cart Button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          // 1. Add item to CartManager
                          CartManager.addToCart(widget.product, _quantity);

                          // 2. Show confirmation snackbar
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Added to cart successfully!'),
                              duration: Duration(seconds: 2),
                            ),
                          );

                          // 3. Navigate to CartPage
                          Navigator.push(
                            context,
                            CupertinoPageRoute(
                              builder: (context) => CartPage(
                                onStartShopping: () {
                                  Navigator.pop(context);
                                },
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _calculateTotalPrice(),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Add to Cart →',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper function to render image or placeholder label
  Widget _buildProductMedia(String? imageUrl, String label) {
    if (imageUrl != null && imageUrl.toString().startsWith('http')) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildLabelPlaceholder(label),
      );
    }

    if (imageUrl != null && imageUrl.toString().isNotEmpty) {
      return Image.asset(
        imageUrl.toString(),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildLabelPlaceholder(label),
      );
    }
    return _buildLabelPlaceholder(label);
  }

  Widget _buildLabelPlaceholder(String label) {
    return Center(
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 14,
          color: Colors.black54,
        ),
      ),
    );
  }
}

class _ProductTag extends StatelessWidget {
  final String text;
  const _ProductTag({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F1F3),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.black87,
          fontWeight: FontWeight.w500,
          fontSize: 13,
        ),
      ),
    );
  }
}
