import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import 'auth_home_page.dart';
import '../models/customer_manager.dart';
import '../models/role_manager.dart';
import 'customer_profile_page.dart';
import 'customer_orders_page.dart';
import 'admin_dashboard_page.dart';
import 'settings_page.dart';
import 'payment_methods_page.dart';
import 'favorites_page.dart';
import '../widgets/admin_pin_dialog.dart';

class ProfilePage extends StatefulWidget {
  final Function(int)? onTabSelected;

  const ProfilePage({super.key, this.onTabSelected});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool get _isLoggedIn => CustomerManager.currentCustomer.isNotEmpty;

  Route _smoothRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final slide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
            .chain(CurveTween(curve: Curves.easeOut));
        return SlideTransition(position: animation.drive(slide), child: FadeTransition(opacity: animation, child: child));
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom + 80;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F8),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(20, 20, 20, bottomPadding),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const Text(
              'Profile',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 20),

            _buildUserCard(),
            const SizedBox(height: 16),

            if (_isLoggedIn) ...[
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const CustomerProfilePage()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Edit My Profile',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const CustomerOrdersPage()),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black,
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                    side: const BorderSide(color: Colors.black12),
                  ),
                  child: const Text('My Orders', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 16),
            ],

            _buildMenuOptionsGroup(context),
            const SizedBox(height: 16),

            if (_isLoggedIn) ...[
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                          onPressed: () async {
                            await CustomerManager.logout();
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Logged out successfully.')),
                            );
                            Navigator.of(context).pushReplacement(_smoothRoute(const AuthHomePage()));
                          },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                    elevation: 0,
                  ),
                  child: const Text('Logout', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ] else ...[
              const SizedBox(height: 12),
              _buildLoginButton(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildUserCard() {
    final customer = CustomerManager.currentCustomer;
    final isGuest = customer.isEmpty;
    final name = isGuest ? 'Guest User' : customer['name']?.toString() ?? 'Customer';
    final subtitle = isGuest
        ? 'Sign in to manage your profile'
        : customer['email']?.toString() ?? 'Customer account';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F4),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              CupertinoIcons.person,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.black.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: () {
          Navigator.of(context).push(_smoothRoute(const AuthHomePage()));
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF141414),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          elevation: 0,
        ),
        child: const Text(
          'Login / Sign Up',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildMenuOptionsGroup(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F4),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          _buildOptionRow(
            icon: CupertinoIcons.heart,
            title: 'Favorites',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoritesPage())),
          ),
          _buildOptionRow(
            icon: CupertinoIcons.creditcard,
            title: 'Payment Methods',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PaymentMethodsPage())),
          ),
          _buildOptionRow(
            icon: CupertinoIcons.bell,
            title: 'Notifications',
            onTap: () => _handleOptionTap(context, 'Notifications'),
          ),
          _buildOptionRow(
            icon: CupertinoIcons.person_2_square_stack,
            title: 'Switch Role',
            onTap: () async {
              final current = RoleManager.role == AppRole.admin ? 'Admin' : 'Customer';
              final choice = await showDialog<String?>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Switch Role'),
                  content: Text('Current role: $current\nChoose role to switch to'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop('customer'),
                      child: const Text('Customer'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop('admin'),
                      child: const Text('Admin'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(null),
                      child: const Text('Cancel'),
                    ),
                  ],
                ),
              );

              if (choice == 'admin') {
                final ok = await showAdminPinDialog(context);
                if (ok == true) {
                  await RoleManager.setRole(AppRole.admin);
                  if (!mounted) return;
                  setState(() {});
                  // Navigate to Admin dashboard after successful role switch
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const AdminDashboardPage()),
                  );
                } else {
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid PIN')));
                }
              } else if (choice == 'customer') {
                await RoleManager.setRole(AppRole.customer);
                              if (mounted) setState(() {});
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Switched to Customer')));
                            }
            },
          ),
          _buildOptionRow(
            icon: CupertinoIcons.settings,
            title: 'Settings',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsPage())),
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildOptionRow({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isLast = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: Colors.black),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
            Icon(
              CupertinoIcons.chevron_right,
              size: 16,
              color: Colors.black.withValues(alpha: 0.4),
            ),
          ],
        ),
      ),
    );
  }

  void _handleOptionTap(BuildContext context, String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Navigating to $title...'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

}
