import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import 'admin_dashboard_page.dart';
import 'auth_home_page.dart';
import '../models/role_manager.dart';
import '../widgets/admin_pin_dialog.dart';

class RoleSelectionPage extends StatelessWidget {
  const RoleSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F8),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              const Text(
                'Choose your role',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Manage products as an admin or shop as a customer.',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.black.withValues(alpha: 0.6),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 32),
              _RoleOptionCard(
                title: 'Admin',
                subtitle: 'Add, edit, and update product prices and pictures.',
                icon: CupertinoIcons.person_badge_plus,
                onTap: () async {
                  // PIN entry as 4 square fields
                  final entered = await showAdminPinDialog(context);

                  if (entered == true) {
                    await RoleManager.setRole(AppRole.admin);
                    if (!context.mounted) return;
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const AdminDashboardPage()),
                    );
                  } else {
                    if (entered == false) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Invalid PIN')),
                        );
                      }
                    }
                  }
                },
              ),
              const SizedBox(height: 16),
              _RoleOptionCard(
                title: 'Customer',
                subtitle: 'Browse products, add to cart, and place your order.',
                icon: CupertinoIcons.bag,
                onTap: () async {
                  await RoleManager.setRole(AppRole.customer);
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const AuthHomePage()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _RoleOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                color: Color(0xFFF2F2F4),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.black, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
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
                      color: Colors.black.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(CupertinoIcons.chevron_right, color: Colors.black54),
          ],
        ),
      ),
    );
  }
}
