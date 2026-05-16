import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'manage_listings_screen.dart';
import 'booking_requests_screen.dart';
import 'list_property_screen.dart';
import 'messages_landlord_screen.dart';
import 'earnings_screen.dart';
import 'reviews_screen.dart';
import 'notifications_screen.dart';
import 'settings_screen.dart';
import '../shared/login_screen.dart';
import '../../services/auth_services.dart';

// =============================================
// MODEL CLASSES
// =============================================
class DashboardData {
  final int activeListings;
  final int pendingBookings;
  final int unreadMessages;
  final double averageRating;
  final List<RecentActivity> recentActivities;
  final String landlordName;

  DashboardData({
    required this.activeListings,
    required this.pendingBookings,
    required this.unreadMessages,
    required this.averageRating,
    required this.recentActivities,
    required this.landlordName,
  });
}

class RecentActivity {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String time;

  RecentActivity({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.time,
  });
}

// =============================================
// DASHBOARD SERVICE — DITO MO IKAKABIT ANG API
// =============================================
class DashboardService {
  static const _bookingsKey = 'booking_requests';

  static Future<DashboardData> fetchDashboardData() async {
    await Future.delayed(const Duration(milliseconds: 300));

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_bookingsKey);
    final List<dynamic> decoded = raw != null ? jsonDecode(raw) : [];
    final pending = decoded.where((item) {
      if (item is! Map) return false;
      return item['status']?.toString() == 'requested';
    }).length;

    return DashboardData(
      activeListings: 0,
      pendingBookings: pending,
      unreadMessages: 0,
      averageRating: 0.0,
      landlordName: '',
      recentActivities: [],
    );
  }
}

// =============================================
// MAIN DASHBOARD
// =============================================
class LandlordDashboardScreen extends StatefulWidget {
  const LandlordDashboardScreen({super.key});

  @override
  State<LandlordDashboardScreen> createState() =>
      _LandlordDashboardScreenState();
}

class _LandlordDashboardScreenState extends State<LandlordDashboardScreen> {
  DashboardData? _dashboardData;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final data = await DashboardService.fetchDashboardData();

      if (mounted) {
        setState(() {
          _dashboardData = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFF3F4F6);
    const textDark = Color(0xFF1F2937);

    return Scaffold(
      backgroundColor: bgColor,
      drawer: _LandlordDrawer(
        landlordName: _dashboardData?.landlordName ?? '',
      ),
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        surfaceTintColor: bgColor,
        titleSpacing: 12,
        title: const Text(
          'Landlord Dashboard',
          style: TextStyle(
            color: textDark,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        iconTheme: const IconThemeData(color: textDark),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded, color: textDark),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationsScreen(),
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: CircleAvatar(
              backgroundColor: Colors.grey.shade300,
              child: const Icon(
                Icons.person,
                color: Colors.black54,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? _buildErrorView()
                : _buildDashboardContent(context),
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 12),
          Text(
            _errorMessage ?? 'Something went wrong',
            style: const TextStyle(color: Colors.red),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _loadDashboard,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardContent(BuildContext context) {
    final data = _dashboardData!;

    return Center(
      child: RefreshIndicator(
        onRefresh: _loadDashboard,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ========== ACTIVE LISTINGS HEADER ==========
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      // FIXED: withOpacity -> withValues
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        // FIXED: withOpacity -> withValues
                        color: Colors.blue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.inventory_2_rounded,
                        color: Colors.blue,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Active Listings',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${data.activeListings}',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ========== DASHBOARD GRID CARDS ==========
              GridView.extent(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                maxCrossAxisExtent: 280,
                mainAxisExtent: 130,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  _DashboardCard(
                    icon: Icons.add,
                    iconBg: const Color(0xFFE0ECFF),
                    iconColor: const Color(0xFF3B82F6),
                    title: 'Add Property',
                    subtitle: 'Post new listing',
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const ListPropertyScreen()));
                    },
                  ),
                  _DashboardCard(
                    icon: Icons.list_alt_rounded,
                    iconBg: const Color(0xFFF2E8FF),
                    iconColor: const Color(0xFFA855F7),
                    title: 'Manage Listings',
                    subtitle: 'Edit & update',
                    onTap: () {
                      // FIXED: Import manage_listings_screen.dart at the top
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const ManageListingsScreen()));
                    },
                  ),
                  _DashboardCard(
                    icon: Icons.inventory_2_rounded,
                    iconBg: const Color(0xFFFFEDD5),
                    iconColor: const Color(0xFFF97316),
                    title: 'Booking Requests',
                    subtitle: '${data.pendingBookings} pending',
                    badge: data.pendingBookings,
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const BookingRequestsScreen()));
                    },
                  ),
                  _DashboardCard(
                    icon: Icons.chat_bubble_rounded,
                    iconBg: const Color(0xFFDCFCE7),
                    iconColor: const Color(0xFF22C55E),
                    title: 'Messages',
                    subtitle: data.unreadMessages > 0
                        ? '${data.unreadMessages} unread'
                        : 'Chat with tenants',
                    badge: data.unreadMessages,
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const MessagesLandlordScreen()));
                    },
                  ),
                  _DashboardCard(
                    icon: Icons.bar_chart,
                    iconBg: const Color(0xFFFEF3C7),
                    iconColor: const Color(0xFFD97706),
                    title: 'Earnings',
                    subtitle: 'View reports',
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const EarningsScreen()));
                    },
                  ),
                  _DashboardCard(
                    icon: Icons.star,
                    iconBg: const Color(0xFFFCE7F3),
                    iconColor: const Color(0xFFEC4899),
                    title: 'Reviews',
                    subtitle: '${data.averageRating} rating',
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const ReviewsScreen()));
                    },
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // ========== RECENT ACTIVITY HEADER ==========
              const Text(
                'Recent Activity',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),

              // ========== RECENT ACTIVITIES ==========
              if (data.recentActivities.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Text(
                      'No recent activity',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                )
              else
                ...data.recentActivities.map(
                  (activity) => _ActivityItem(
                    icon: activity.icon,
                    iconColor: activity.iconColor,
                    title: activity.title,
                    subtitle: activity.subtitle,
                    time: activity.time,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================
// DRAWER
// =============================================
class _LandlordDrawer extends StatelessWidget {
  final String landlordName;

  const _LandlordDrawer({required this.landlordName});

  @override
  Widget build(BuildContext context) {
    const textDark = Color(0xFF1F2937);
    const textMuted = Color(0xFF6B7280);
    const blue = Color(0xFF2563EB);

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              decoration: const BoxDecoration(
                color: Color(0xFFEFF6FF),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.person,
                      color: blue,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          landlordName.isNotEmpty
                              ? "$landlordName's Panel"
                              : 'Landlord Panel',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: textDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Manage your rentals easily',
                          style: TextStyle(
                            fontSize: 13,
                            color: textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            _DrawerTile(
              icon: Icons.dashboard_rounded,
              title: 'Dashboard',
              onTap: () => Navigator.pop(context),
            ),
            _DrawerTile(
              icon: Icons.add_home_work_rounded,
              title: 'Add Property',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const ListPropertyScreen()));
              },
            ),
            _DrawerTile(
              icon: Icons.list_alt_rounded,
              title: 'Manage Listings',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const ManageListingsScreen()));
              },
            ),
            _DrawerTile(
              icon: Icons.inventory_2_rounded,
              title: 'Booking Requests',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const BookingRequestsScreen()));
              },
            ),
            _DrawerTile(
              icon: Icons.chat_bubble_rounded,
              title: 'Messages',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const MessagesLandlordScreen()));
              },
            ),
            _DrawerTile(
              icon: Icons.settings_rounded,
              title: 'Settings',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const SettingsScreen()));
              },
            ),
            const Spacer(),
            const Divider(height: 1),
            _DrawerTile(
              icon: Icons.logout_rounded,
              title: 'Logout',
              iconColor: Colors.red,
              textColor: Colors.red,
              onTap: () async {
                Navigator.pop(context);
                await AuthService.signOut();

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? textColor;

  const _DrawerTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.iconColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    const defaultColor = Color(0xFF1F2937);

    return ListTile(
      leading: Icon(icon, color: iconColor ?? defaultColor),
      title: Text(
        title,
        style: TextStyle(
          color: textColor ?? defaultColor,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }
}

// =============================================
// DASHBOARD CARD
// =============================================
class _DashboardCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final int? badge;

  const _DashboardCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              // FIXED: withOpacity -> withValues
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor),
                ),
                if (badge != null && badge! > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$badge',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const Spacer(),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================
// ACTIVITY ITEM
// =============================================
class _ActivityItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String time;

  const _ActivityItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            // FIXED: withOpacity -> withValues
            backgroundColor: iconColor.withValues(alpha: 0.15),
            radius: 24,
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.black54, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            time,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
