import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../models/product_manager.dart';
import '../models/customer_manager.dart';
import 'notification_page.dart';
import 'discover_page.dart';
import 'cart_page.dart';
import 'product_detail_page.dart';
import 'orders_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedCategoryIndex = 0;
  int _selectedBottomNavIndex = 0;

  // 1. DITO NATIN IDINAGDAG YUNG SEARCH QUERY VARIABLE
  String _searchQuery = '';

  // Track favorited status for products
  final Set<int> _favoriteProductIndices = {};

  late List<Map<String, dynamic>> _allProducts;

  @override
  void initState() {
    super.initState();
    _allProducts = ProductManager.products;
  }

  List<String> get _categories {
    final categories = <String>{'All'};
    for (final product in _allProducts) {
      final category = product['category']?.toString();
      if (category != null && category.isNotEmpty) {
        categories.add(category);
      }
    }
    return categories.toList();
  }

  // 2. DITO YUNG NA-UPDATE NA FILTER LOGIC PARA GUMANA ANG SEARCH
  List<Map<String, dynamic>> get _filteredProducts {
    final categories = _categories;
    final safeIndex = _selectedCategoryIndex.clamp(0, categories.length - 1);
 
    return _allProducts.where((product) {
      final selectedCategory = categories[safeIndex];
      final matchesCategory =
          selectedCategory == 'All' || product['category'] == selectedCategory;
 
      final matchesSearch = product['title'].toString().toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
 
      return matchesCategory && matchesSearch;
    }).toList();
  }
 
  List<Map<String, dynamic>> get _popularProducts {
    return _filteredProducts.where((product) {
      return product['isPopular'] == true ||
          product['badge']?.toString().toLowerCase() == 'top pick';
    }).toList();
  }
 
  List<Map<String, dynamic>> get _normalProducts {
    return _filteredProducts.where((product) {
      return !(product['isPopular'] == true ||
          product['badge']?.toString().toLowerCase() == 'top pick');
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F8),
      body: SafeArea(
        child: Stack(
          children: [
            // 1. ANG NAGPAPALIT NA PAGES (Nasa likod/ilalim ng Nav Bar)
            IndexedStack(
              index: _selectedBottomNavIndex,
              children: [
                _buildHomeContent(), // Index 0: Home Page
                const DiscoverPage(), // Index 1: Discover Page
                CartPage(
                  onStartShopping: () {
                    setState(() {
                      _selectedBottomNavIndex = 0;
                    });
                  },
                  onTabSelected: (index) {
                    setState(() {
                      _selectedBottomNavIndex = index;
                    });
                  },
                ),

                OrdersPage(
                  onTabSelected: (index) {
                    setState(() {
                      _selectedBottomNavIndex = index;
                    });
                  },
                ),
                ProfilePage(
                  onTabSelected: (index) {
                    setState(() {
                      _selectedBottomNavIndex = index;
                    });
                  },
                ),
              ],
            ),

            // 2. ANG NAKA-FIX NA BOTTOM NAV BAR
            if (_selectedBottomNavIndex != 2)
              Positioned(
                left: 20,
                right: 20,
                bottom: 20,
                child: _buildFloatingBottomNav(),
              ),
          ],
        ),
      ),
    );
  }

  // Binuo ko sa iisang widget ang buong Home Content para malinis
  Widget _buildHomeContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(
        left: 20.0,
        right: 20.0,
        top: 20.0,
        bottom:
            100.0, // Space para hindi matakpan ng nav bar ang content sa ilalim
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 20),
          _buildSearchBar(),
          const SizedBox(height: 24),
          _buildBanner(),
          const SizedBox(height: 24),
          _buildCategories(),
          const SizedBox(height: 24),
          _buildPopularPicksHeader(),
          const SizedBox(height: 16),
          if (_popularProducts.isNotEmpty) ...[
            _buildPopularSection(),
            if (_normalProducts.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text(
                'More Products',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 16),
              _buildProductGrid(_normalProducts),
            ],
          ] else ...[
            _buildProductGrid(_filteredProducts),
          ],
        ],
      ),
    );
  }

  // Top Header with Clickable Notification Icon
  Widget _buildHeader() {
    final currentCustomer = CustomerManager.currentCustomer;
    final name = currentCustomer['name']?.toString() ?? 'Guest';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, $name',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'What are you looking for today?',
              style: TextStyle(
                fontSize: 14,
                color: Colors.black.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
        GestureDetector(
          onTap: () {
            // Ang Notifications ay pwedeng mag-pop up (dahil hindi siya tab)
            Navigator.push(
              context,
              CupertinoPageRoute(
                builder: (context) => const NotificationsPage(),
              ),
            );
          },
          child: Stack(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: Color(0xFFEEEEF0),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  CupertinoIcons.bell,
                  color: Colors.black,
                  size: 20,
                ),
              ),
              Positioned(
                right: 12,
                top: 10,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF5C5C),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // 3. NA-UPDATE NA SEARCH BAR (May onChanged logic na!)
  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFEEEEF0),
        borderRadius: BorderRadius.circular(25),
      ),
      child: TextField(
        onChanged: (value) {
          // Ito ang nag-uupdate ng listahan natin sa tuwing nagta-type ka!
          setState(() {
            _searchQuery = value;
          });
        },
        decoration: InputDecoration(
          hintText: 'Discover your rice or goods...',
          hintStyle: TextStyle(
            color: Colors.black.withValues(alpha: 0.4),
            fontSize: 15,
          ),
          prefixIcon: Icon(
            CupertinoIcons.search,
            color: Colors.black.withValues(alpha: 0.4),
            size: 20,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
        onSubmitted: (query) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Showing results for "$query"'),
              duration: const Duration(seconds: 1),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
      ),
    );
  }

  // Hero Promo Banner
  Widget _buildBanner() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Farm-to-table grains at your\ndoorstep. Free delivery on orders\nover ₱50.',
          style: TextStyle(
            color: Color(0xFFFF5C5C),
            fontSize: 15,
            height: 1.3,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Premium Rice,\nDelivered Fresh',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: Colors.black,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () {
            setState(() {
              _selectedBottomNavIndex = 1; // Lilipat sa Discover Tab
            });
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          child: const Text(
            'Shop Now',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
        ),
      ],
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
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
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

  // Popular Picks Header
  Widget _buildPopularPicksHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Popular Products',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        GestureDetector(
          onTap: () {
            setState(() {
              _selectedBottomNavIndex = 1; // Lilipat sa Discover Tab
            });
          },
          child: const Text(
            'See All',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFFFF5C5C),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
 
  Widget _buildPopularSection() {
    if (_popularProducts.isEmpty) {
      return const SizedBox.shrink();
    }
 
    return SizedBox(
      height: 270,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _popularProducts.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final product = _popularProducts[index];
          return SizedBox(
            width: 220,
            child: _buildProductCard(product),
          );
        },
      ),
    );
  }
 
  // Dynamic Products Grid
  Widget _buildProductGrid(List<Map<String, dynamic>> products) {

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
              'No products found',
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
        childAspectRatio: 0.75,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return _buildProductCard(product);
      },
    );
  }

  // Product Card Widget
  Widget _buildProductCard(Map<String, dynamic> product) {
    final id = product['id'] as int;
    final title = product['title']?.toString() ?? '';
    final price = product['price'] is double
        ? product['price'] as double
        : double.tryParse(product['price']?.toString() ?? '0') ?? 0.0;
    final label = product['label']?.toString() ?? '';
    final imagePlaceholderColor = product['color'] as Color;
    final imageUrl = product['image'] ?? product['imageUrl'];
    final isFavorite = _favoriteProductIndices.contains(id);
 
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          CupertinoPageRoute(
            builder: (context) => ProductDetailPage(product: product),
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
            Stack(
              children: [
                Container(
                  height: 120,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: imagePlaceholderColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: _buildProductMedia(imageUrl?.toString(), label, imagePlaceholderColor),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        if (isFavorite) {
                          _favoriteProductIndices.remove(id);
                        } else {
                          _favoriteProductIndices.add(id);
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
            const Spacer(),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '₱${price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      CupertinoPageRoute(
                        builder: (context) =>
                            ProductDetailPage(product: product),
                      ),
                    );
                  },
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      CupertinoIcons.add,
                      color: Colors.white,
                      size: 16,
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
            fontSize: 12,
            color: Colors.black54,
          ),
        ),
      ),
    );
  }
 
  // Floating Bottom Navigation Bar
  Widget _buildFloatingBottomNav() {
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
          _buildNavItem(0, CupertinoIcons.house_fill, isHome: true),
          _buildNavItem(1, CupertinoIcons.search),
          _buildNavItem(2, CupertinoIcons.bag),
          _buildNavItem(3, CupertinoIcons.doc_text),
          _buildNavItem(4, CupertinoIcons.person),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, {bool isHome = false}) {
    final isSelected = _selectedBottomNavIndex == index;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        setState(() {
          _selectedBottomNavIndex = index;
        });
      },
      child: isSelected && isHome
          ? Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            )
          : isSelected && !isHome
          ? Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            )
          : Icon(icon, color: Colors.black.withValues(alpha: 0.4), size: 22),
    );
  }
}
