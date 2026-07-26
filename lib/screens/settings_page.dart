import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'payment_methods_page.dart';
import 'favorites_page.dart';
import 'customer_profile_page.dart';
import 'auth_home_page.dart';

import '../models/customer_manager.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notifications = true;
  bool _darkMode = false;

  static const _notifKey = 'settings_notifications';
  static const _darkKey = 'settings_dark_mode';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notifications = prefs.getBool(_notifKey) ?? true;
      _darkMode = prefs.getBool(_darkKey) ?? false;
    });
  }

  Future<void> _setBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F8),
      appBar: AppBar(
        title: const Text('Settings', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          children: [
            // Account header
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
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.person, color: Colors.white, size: 32),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Account Settings', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Text(
                          CustomerManager.currentCustomer.isEmpty ? 'Guest User' : CustomerManager.currentCustomer['email']?.toString() ?? '',
                          style: TextStyle(color: Colors.black.withValues(alpha: 0.6)),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomerProfilePage())),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Edit'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Preferences card
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2))],
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: const Color(0xFFF2F2F4), borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.notifications, color: Colors.black),
                    ),
                    title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text('Receive order updates and offers'),
                    trailing: Switch(
                      value: _notifications,
                      activeColor: Colors.black,
                      onChanged: (v) {
                        setState(() => _notifications = v);
                        _setBool(_notifKey, v);
                      },
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: const Color(0xFFF2F2F4), borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.dark_mode, color: Colors.black),
                    ),
                    title: const Text('Dark Mode', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text('Use dark theme for the app'),
                    trailing: Switch(
                      value: _darkMode,
                      activeColor: Colors.black,
                      onChanged: (v) {
                        setState(() => _darkMode = v);
                        _setBool(_darkKey, v);
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Quick links card
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2))],
              ),
              child: Column(
                children: [
                  _buildLinkRow(Icons.payment, 'Payment Methods', 'Manage saved cards', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PaymentMethodsPage()))),
                  _buildDivider(),
                  _buildLinkRow(Icons.favorite, 'Favorites', 'View favorite products', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoritesPage()))),
                  _buildDivider(),
                  _buildLinkRow(Icons.info_outline, 'About', 'App information', () => showAboutDialog(
                        context: context,
                        applicationName: 'GrainCo',
                        applicationVersion: '1.0',
                        children: const [Text('Simple shopping app demo')],
                      )),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Sign out / other actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black,
                      side: const BorderSide(color: Colors.black12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Close'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      await CustomerManager.logout();
                      if (!mounted) return;
                                          Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const AuthHomePage()));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Logout'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8),
        child: Divider(height: 1),
      );

  Widget _buildLinkRow(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: const Color(0xFFF2F2F4), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: Colors.black),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: TextStyle(color: Colors.black.withValues(alpha: 0.6), fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.black26),
          ],
        ),
      ),
    );
  }
}
