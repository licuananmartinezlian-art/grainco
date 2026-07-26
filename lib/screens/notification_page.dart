import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  int _selectedBottomNavIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F8),
      body: SafeArea(
        // DAGDAG MO ITO: SizedBox.expand para pilitin mag-full screen
        child: SizedBox.expand(
          child: Stack(
            children: [
              // Main Scrollable List
              SingleChildScrollView(
                padding: const EdgeInsets.only(
                  left: 20.0,
                  right: 20.0,
                  top: 20.0,
                  bottom: 100.0, // Space for floating bottom nav
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context),
                    const SizedBox(height: 24),
                    _buildNotificationList(),
                  ],
                ),
              ),

              // Floating Bottom Navigation Bar
              Positioned(
                left: 20,
                right: 20,
                bottom: 20, // Naka-fix na ito ngayon sa pinaka-ilalim ng screen
                child: _buildFloatingBottomNav(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Header with Back Button and Title
  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: Color(0xFFEEEEF0),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              CupertinoIcons.chevron_left,
              color: Colors.black,
              size: 20,
            ),
          ),
        ),
        const SizedBox(width: 16),
        const Text(
          'Notifications',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ],
    );
  }

  // Notification Cards List
  Widget _buildNotificationList() {
    return Column(
      children: [
        _buildNotificationCard(
          title: 'Order on the way!',
          description:
              'Your order #ORD-0001 has been dispatched and is on its way.',
          time: '2 min ago',
          isUnread: true,
          icon: CupertinoIcons.person,
          iconBgColor: const Color(0xFFE3F2FD),
          iconColor: const Color(0xFF2196F3),
        ),
        const SizedBox(height: 16),
        _buildNotificationCard(
          title: 'New promo available',
          description:
              'Use code GRAIN10 for 10% off your next order. Limited time only!',
          time: '1 hr ago',
          isUnread: true,
          icon: CupertinoIcons.tag,
          iconBgColor: const Color(0xFFFFEBEE),
          iconColor: const Color(0xFFFF5C5C),
        ),
        const SizedBox(height: 16),
        _buildNotificationCard(
          title: 'Order delivered',
          description:
              'Your order #ORD-0002 has been delivered. Enjoy your grains!',
          time: 'Yesterday',
          isUnread: false,
          icon: CupertinoIcons.cube_box,
          iconBgColor: const Color(0xFFE8F5E9),
          iconColor: const Color(0xFF4CAF50),
        ),
        const SizedBox(height: 16),
        _buildNotificationCard(
          title: 'Rate your last order',
          description: 'How was Premium Jasmine Rice? Tap to leave a review.',
          time: '2 days ago',
          isUnread: false,
          icon: CupertinoIcons.star,
          iconBgColor: const Color(0xFFFFF8E1),
          iconColor: const Color(0xFFFFC107),
        ),
      ],
    );
  }

  // Single Notification Card Item
  Widget _buildNotificationCard({
    required String title,
    required String description,
    required String time,
    required bool isUnread,
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
  }) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tapped: $title'),
            duration: const Duration(seconds: 1),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F1F3),
          borderRadius: BorderRadius.circular(20),
          border: isUnread
              ? Border.all(
                  color: const Color(0xFFFF5C5C).withValues(alpha: 0.6),
                  width: 1.5,
                )
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon Circle
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            time,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.black.withValues(alpha: 0.5),
                            ),
                          ),
                          if (isUnread) ...[
                            const SizedBox(width: 6),
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFF5C5C),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.3,
                      color: Colors.black.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Floating Bottom Navigation Bar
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
          _buildNavItem(0, CupertinoIcons.house, isHome: false),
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
        if (index == 0) {
          Navigator.pop(context); // Go back home if home tapped
        } else {
          setState(() {
            _selectedBottomNavIndex = index;
          });
        }
      },
      child: Icon(
        icon,
        color: isSelected ? Colors.black : Colors.black.withValues(alpha: 0.4),
        size: 22,
      ),
    );
  }
}
