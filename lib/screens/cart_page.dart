import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../models/cart_manager.dart';
import 'payment_method_bottom_sheet.dart';

class CartPage extends StatefulWidget {
  final VoidCallback? onStartShopping;
  final Function(int)? onTabSelected;

  const CartPage({super.key, this.onStartShopping, this.onTabSelected});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final int _currentIndex = 2;
  final TextEditingController _promoController = TextEditingController();
  double _discount = 0.0;
  bool _isPromoApplied = false;

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  double _parsePrice(dynamic price) {
    if (price is double) return price;
    if (price is int) return price.toDouble();
    if (price is String) {
      return double.tryParse(price.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
    }
    return 0.0;
  }

  double get _subtotal {
    double sum = 0.0;
    for (final item in CartManager.cartItems) {
      final price = _parsePrice(item['product']?['price']);
      final quantity = (item['quantity'] as int?) ?? 1;
      sum += price * quantity;
    }
    return sum;
  }

  void _applyPromoCode() {
    final code = _promoController.text.trim();
    if (code.isNotEmpty && !_isPromoApplied) {
      setState(() {
        _discount = 2.00;
        _isPromoApplied = true;
      });
      _showSnackBar('Promo code applied successfully!');
    }
  }

  void _removePromoCode() {
    setState(() {
      _promoController.clear();
      _discount = 0.0;
      _isPromoApplied = false;
    });
    _showSnackBar('Promo code removed.');
  }

  void _updateQuantity(int index, int delta) {
    setState(() {
      final currentQuantity =
          (CartManager.cartItems[index]['quantity'] as int?) ?? 1;
      final newQuantity = currentQuantity + delta;

      if (newQuantity <= 0) {
        _removeItem(index);
      } else {
        CartManager.cartItems[index]['quantity'] = newQuantity;
      }
    });
  }

  void _removeItem(int index) {
    final removedItem = CartManager.cartItems[index];
    final title = removedItem['product']?['title']?.toString() ?? 'Item';

    setState(() {
      CartManager.removeFromCart(index);
    });

    _showSnackBar('$title removed from cart');
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = CartManager.cartItems;
    final subtotalValue = _subtotal;
    final totalValue = (subtotalValue - _discount).clamp(0.0, double.infinity);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F8),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(items.length),
            Expanded(
              child: items.isEmpty
                  ? _buildEmptyState()
                  : SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      child: Column(
                        children: [
                          _buildCartList(items),
                          const SizedBox(height: 12),
                          _buildPromoCodeSection(),
                          const SizedBox(height: 20),
                          _buildOrderSummary(subtotalValue, totalValue),
                          const SizedBox(height: 20),
                          _buildCheckoutButton(),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildHeader(int itemCount) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              }
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Color(0xFFEFEFEF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                CupertinoIcons.chevron_left,
                size: 18,
                color: Colors.black,
              ),
            ),
          ),
          const SizedBox(width: 16),
          RichText(
            text: TextSpan(
              style: const TextStyle(
                color: Colors.black,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
              children: [
                const TextSpan(text: 'Your Cart '),
                TextSpan(
                  text: '($itemCount ${itemCount == 1 ? 'item' : 'items'})',
                  style: TextStyle(
                    color: Colors.black.withValues(alpha: 0.5),
                    fontWeight: FontWeight.normal,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              color: Color(0xFFF1F1F3),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              CupertinoIcons.cube_box,
              size: 36,
              color: Colors.black45,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Your cart is empty',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Looks like you haven't added anything yet.",
            style: TextStyle(
              fontSize: 14,
              color: Colors.black.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              if (widget.onTabSelected != null) {
                widget.onTabSelected!(0);
              } else if (widget.onStartShopping != null) {
                widget.onStartShopping!();
              }
              if (Navigator.canPop(context)) {
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              elevation: 0,
            ),
            child: const Text(
              'Start Shopping',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartList(List items) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final cartItem = items[index];
        final product = cartItem['product'] ?? {};
        final quantity = (cartItem['quantity'] as int?) ?? 1;

        final title = product['title']?.toString() ?? 'Premium Item';
        final color = product['color'] is Color
            ? product['color'] as Color
            : const Color(0xFFEFEBE4);
        final label = product['label']?.toString() ?? '';
        final priceNum = _parsePrice(product['price']);
        final imageUrl = product['image'] ?? product['imageUrl'];

        return Dismissible(
          key: ValueKey('${product['id'] ?? index}_$index'),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => _removeItem(index),
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.redAccent.shade100,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(CupertinoIcons.trash, color: Colors.white),
          ),
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F2F4),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Container(
                  width: 75,
                  height: 75,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: _buildProductMedia(imageUrl, label),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Colors.black,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '₱${priceNum.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GestureDetector(
                              onTap: () => _updateQuantity(index, -1),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 4),
                                child: Text(
                                  '–',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              child: Text(
                                '$quantity',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _updateQuantity(index, 1),
                              child: Container(
                                width: 22,
                                height: 22,
                                decoration: const BoxDecoration(
                                  color: Colors.black,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.add,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(
                    CupertinoIcons.trash,
                    color: Colors.black.withValues(alpha: 0.4),
                    size: 20,
                  ),
                  onPressed: () => _removeItem(index),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPromoCodeSection() {
    return Container(
      padding: const EdgeInsets.only(left: 16, right: 6, top: 6, bottom: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F4),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _promoController,
              enabled: !_isPromoApplied,
              decoration: const InputDecoration(
                hintText: 'Do you have a promo code?',
                hintStyle: TextStyle(color: Colors.black38, fontSize: 14),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: _isPromoApplied ? _removePromoCode : _applyPromoCode,
            style: ElevatedButton.styleFrom(
              backgroundColor: _isPromoApplied
                  ? Colors.redAccent.shade100
                  : const Color(0xFF7A7A7A),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            ),
            child: Text(
              _isPromoApplied ? 'Remove' : 'Apply',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummary(double subtotalValue, double totalValue) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F4),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Subtotal',
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '₱${subtotalValue.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Discount',
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '-₱${_discount.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(color: Colors.black12, height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              Text(
                '₱${totalValue.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutButton() {
    final totalValue = _subtotal - _discount;

    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        onPressed: CartManager.cartItems.isEmpty
            ? null
            : () {
                showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) {
                    return PaymentMethodBottomSheet(
                      totalAmount: totalValue.clamp(0.0, double.infinity),
                    );
                  },
                );
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 0,
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Checkout',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(width: 8),
            Icon(Icons.arrow_forward, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
      child: Container(
        height: 70,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(40),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavIcon(Icons.home_outlined, 0),
            _buildNavIcon(CupertinoIcons.search, 1),
            _buildNavIcon(CupertinoIcons.bag_fill, 2, isCenterActive: true),
            _buildNavIcon(CupertinoIcons.doc_text, 3),
            _buildNavIcon(CupertinoIcons.person, 4),
          ],
        ),
      ),
    );
  }

  Widget _buildNavIcon(
    IconData icon,
    int index, {
    bool isCenterActive = false,
  }) {
    final bool isSelected = _currentIndex == index;

    void handleTap() {
      if (index == 2) return;

      if (widget.onTabSelected != null) {
        widget.onTabSelected!(index);
      } else if (index == 0 && widget.onStartShopping != null) {
        widget.onStartShopping!();
      }

      if (Navigator.canPop(context)) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    }

    if (isCenterActive) {
      return GestureDetector(
        onTap: handleTap,
        child: Container(
          width: 50,
          height: 50,
          decoration: const BoxDecoration(
            color: Colors.black,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      );
    }

    return GestureDetector(
      onTap: handleTap,
      child: Icon(
        icon,
        color: isSelected ? Colors.black : Colors.black45,
        size: 24,
      ),
    );
  }

  Widget _buildProductMedia(String? imageUrl, String label) {
    if (imageUrl != null && imageUrl.toString().startsWith('http')) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _buildLabelPlaceholder(label),
      );
    } else if (imageUrl != null && imageUrl.toString().isNotEmpty) {
      return Image.asset(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _buildLabelPlaceholder(label),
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
          fontSize: 10,
          color: Colors.black54,
        ),
      ),
    );
  }
}
