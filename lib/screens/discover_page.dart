import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import '../models/product_manager.dart';
import 'product_detail_page.dart'; // 👈 I-import ang Product Detail Page

class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  int _selectedCategoryIndex = 0;
  int _selectedBottomNavIndex = 1; // 1 = Active Search Tab

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  final Set<int> _favoriteIndices = {};

  List<String> get _categories {
    final categories = <String>{'All'};
    for (final product in _products) {
      final category = product['category']?.toString();
      if (category != null && category.isNotEmpty) {
        categories.add(category);
      }
    }
    return categories.toList();
  }

  List<Map<String, dynamic>> get _products => ProductManager.products;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredProducts {
    return _products.where((product) {
      final selectedCategory = _categories[_selectedCategoryIndex];
      final matchesCategory =
          selectedCategory == 'All' || product['category'] == selectedCategory;
      final matchesSearch = product['title'].toString().toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F8),
      body: SafeArea(
        child: SizedBox.expand(
          child: Stack(
            children: [
              // Main Scrollable Area
              SingleChildScrollView(
                padding: const EdgeInsets.only(
                  left: 20.0,
                  right: 20.0,
                  top: 20.0,
                  bottom: 100.0, // Space for fixed bottom bar
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    const Text(
                      'Discover',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Functional Search Input
                    _buildSearchBar(),
                    const SizedBox(height: 20),

                    // Filter Chips
                    _buildCategories(),
                    const SizedBox(height: 24),

                    // Products Grid
                    _buildProductGrid(),
                  ],
                ),
              ),

              // Fixed Floating Bottom Navigation
              Positioned(
                left: 20,
                right: 20,
                bottom: 20,
                child: _buildFloatingBottomNav(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Search Bar
  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFEEEEF0),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: [
          Icon(
            CupertinoIcons.search,
            color: Colors.black.withValues(alpha: 0.4),
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              style: const TextStyle(fontSize: 15, color: Colors.black),
              decoration: InputDecoration(
                hintText: 'Search for rice, oil, grains...',
                hintStyle: TextStyle(
                  color: Colors.black.withValues(alpha: 0.4),
                  fontSize: 15,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          if (_searchQuery.isNotEmpty)
            GestureDetector(
              onTap: () {
                setState(() {
                  _searchController.clear();
                  _searchQuery = '';
                });
              },
              child: Icon(
                CupertinoIcons.xmark_circle_fill,
                color: Colors.black.withValues(alpha: 0.4),
                size: 18,
              ),
            ),
        ],
      ),
    );
  }

  // Category Filter Chips
  Widget _buildCategories() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(_categories.length, (index) {
          final isSelected = _selectedCategoryIndex == index;
          return Padding(
            padding: const EdgeInsets.only(right: 10.0),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedCategoryIndex = index;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.black : const Color(0xFFEEEEF0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _categories[index],
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // Product Grid
  Widget _buildProductGrid() {
    final products = _filteredProducts;

    if (products.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 40),
        alignment: Alignment.center,
        child: Column(
          children: [
            Icon(
              CupertinoIcons.search_circle,
              size: 48,
              color: Colors.black.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 12),
            Text(
              'No items found',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.68,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        return _buildProductCard(products[index]);
      },
    );
  }

  // Card Component
  Widget _buildProductCard(Map<String, dynamic> product) {
    final id = product['id'] as int;
    final isFavorite = _favoriteIndices.contains(id);
    final imageUrl = product['image'] ?? product['imageUrl'];
    final color = product['color'] as Color? ?? product['bgColor'] as Color? ?? const Color(0xFFEFEBE4);
 
    final productMap = Map<String, dynamic>.from(product);
    if (productMap['color'] == null) {
      productMap['color'] = color;
    }
 
    return GestureDetector(
      onTap: () {
        // 👈 Kapag pinindot ang card, didiretso sa Product Detail Page
        Navigator.push(
          context,
          CupertinoPageRoute(
            builder: (context) => ProductDetailPage(product: productMap),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F1F3),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Box & Wishlist Icon
            Stack(
              children: [
                Container(
                  height: 125,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: _buildProductMedia(imageUrl?.toString(), product['label']?.toString() ?? '', color),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        if (isFavorite) {
                          _favoriteIndices.remove(id);
                        } else {
                          _favoriteIndices.add(id);
                        }
                      });
                    },
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isFavorite
                            ? CupertinoIcons.heart_fill
                            : CupertinoIcons.heart,
                        size: 16,
                        color: isFavorite
                            ? const Color(0xFFFF5C5C)
                            : Colors.black87,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Product Name
            Text(
              product['title'],
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 6),

            // Rating Stars
            Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: Color(0xFFFF5C5C),
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  '${product['rating']}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.black.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
            const Spacer(),

            // Price & Add Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  product['price'],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    // 👈 Kapag pinindot ang plus button, didiretso rin sa Product Detail Page
                    Navigator.push(
                      context,
                      CupertinoPageRoute(
                        builder: (context) =>
                            ProductDetailPage(product: productMap),
                      ),
                    );
                  },
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      CupertinoIcons.add,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
 
  Widget _buildProductMedia(String? imageUrl, String label, Color backgroundColor) {
    if (imageUrl != null && imageUrl.startsWith('http')) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildLabelPlaceholder(label, backgroundColor),
      );
    }
    if (imageUrl != null && imageUrl.isNotEmpty) {
      return Image.asset(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildLabelPlaceholder(label, backgroundColor),
      );
    }
    return _buildLabelPlaceholder(label, backgroundColor);
  }
 
  Widget _buildLabelPlaceholder(String label, Color backgroundColor) {
    return Container(
      color: backgroundColor,
      child: Center(
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 11,
            color: Colors.black54,
          ),
        ),
      ),
    );
  }
 
  // Floating Bottom Navigation
  Widget _buildFloatingBottomNav(BuildContext context) {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildNavItem(0, CupertinoIcons.house),
          _buildNavItem(1, CupertinoIcons.search, isSearchActive: true),
          _buildNavItem(2, CupertinoIcons.bag),
          _buildNavItem(3, CupertinoIcons.doc_text),
          _buildNavItem(4, CupertinoIcons.person),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    IconData icon, {
    bool isSearchActive = false,
  }) {
    final isSelected = _selectedBottomNavIndex == index;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (index == 0) {
          Navigator.pop(context); // Return to Home Page
        } else {
          setState(() {
            _selectedBottomNavIndex = index;
          });
        }
      },
      child: isSearchActive && isSelected
          ? Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            )
          : Icon(
              icon,
              color: isSelected
                  ? Colors.black
                  : Colors.black.withValues(alpha: 0.4),
              size: 22,
            ),
    );
  }
}
