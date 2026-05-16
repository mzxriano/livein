import 'package:flutter/material.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFF3F4F6);
    const primaryBlue = Color(0xFF425E7A);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back_ios, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Logic para ma-mark all as read
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('All notifications marked as read')),
              );
            },
            child: const Text(
              'Mark all read',
              style: TextStyle(color: primaryBlue, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Text(
            'Today',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black54),
          ),
          const SizedBox(height: 12),
          _buildNotificationItem(
            icon: Icons.inventory_2_rounded,
            iconColor: Colors.orange,
            title: 'New Booking Request',
            message: 'Sarah Johnson requested to book Studio A - Downtown.',
            time: '10 mins ago',
            isUnread: true,
          ),
          _buildNotificationItem(
            icon: Icons.attach_money,
            iconColor: Colors.green,
            title: 'Payment Received',
            message: '₱15,000 rent payment confirmed for Unit 4B.',
            time: '2 hours ago',
            isUnread: true,
          ),
          const SizedBox(height: 20),
          const Text(
            'Yesterday',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black54),
          ),
          const SizedBox(height: 12),
          _buildNotificationItem(
            icon: Icons.chat_bubble_rounded,
            iconColor: Colors.blue,
            title: 'New Message',
            message: 'Michael Chen sent you a message regarding the contract.',
            time: 'Yesterday, 3:45 PM',
            isUnread: false,
          ),
          _buildNotificationItem(
            icon: Icons.star_rounded,
            iconColor: Colors.pink,
            title: 'New Review',
            message: 'Emma Williams left a 5-star review for Penthouse Suite.',
            time: 'Yesterday, 9:00 AM',
            isUnread: false,
          ),
          _buildNotificationItem(
            icon: Icons.build_circle,
            iconColor: Colors.redAccent,
            title: 'Maintenance Alert',
            message: 'Water leak reported in Apartment 2B.',
            time: 'Yesterday, 7:30 AM',
            isUnread: false,
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String message,
    required String time,
    required bool isUnread,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUnread ? Colors.blue.shade50.withOpacity(0.5) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isUnread ? Border.all(color: Colors.blue.shade100) : null,
        boxShadow: isUnread
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: iconColor.withOpacity(0.15),
            radius: 24,
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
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
                        style: TextStyle(
                          fontWeight:
                              isUnread ? FontWeight.bold : FontWeight.w600,
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    if (isUnread)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: isUnread ? FontWeight.w500 : FontWeight.normal,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  time,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
