import 'package:flutter/material.dart';
import 'dart:io';

import 'edit_profile_screen.dart';
import '../../services/auth_services.dart';
import '../../services/local_profile_service.dart';
import '../shared/login_screen.dart';

// =============================================
// MODEL CLASSES (PARA SA DATA NG RENTER)
// =============================================
class RenterProfile {
  final String id;
  final String fullName;
  final String email;
  final String avatarUrl;
  final bool isVerified;
  final bool notificationsEnabled;
  final bool darkModeEnabled;
  final List<SavedPlace> savedPlaces;
  final List<BookingHistory> bookingHistory;
  final List<PaymentMethod> paymentMethods;

  RenterProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.avatarUrl,
    required this.isVerified,
    required this.notificationsEnabled,
    required this.darkModeEnabled,
    required this.savedPlaces,
    required this.bookingHistory,
    required this.paymentMethods,
  });

  // Factory para i-convert ang Firestore document sa RenterProfile object
  factory RenterProfile.fromMap(Map<String, dynamic> json) {
    return RenterProfile(
      id: json['id']?.toString() ?? '',
      fullName: json['name'] ?? json['full_name'] ?? 'User',
      email: json['email'] ?? '',
      avatarUrl: json['avatar_url'] ?? '',
      isVerified: json['is_verified'] ?? false,
      notificationsEnabled: json['notifications_enabled'] ?? true,
      darkModeEnabled: json['dark_mode_enabled'] ?? false,
      savedPlaces: (json['saved_places'] as List? ?? [])
          .map((p) => SavedPlace.fromJson(p))
          .toList(),
      bookingHistory: (json['booking_history'] as List? ?? [])
          .map((b) => BookingHistory.fromJson(b))
          .toList(),
      paymentMethods: (json['payment_methods'] as List? ?? [])
          .map((pm) => PaymentMethod.fromJson(pm))
          .toList(),
    );
  }
}

class SavedPlace {
  final String id;
  final String imageUrl;
  final String title;
  final String location;
  final double price;
  final String priceLabel;

  SavedPlace({
    required this.id,
    required this.imageUrl,
    required this.title,
    required this.location,
    required this.price,
    required this.priceLabel,
  });

  factory SavedPlace.fromJson(Map<String, dynamic> json) {
    return SavedPlace(
      id: json['id']?.toString() ?? '',
      imageUrl: json['image_url'] ?? '',
      title: json['title'] ?? '',
      location: json['location'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      priceLabel: json['price_label'] ?? '/buwan',
    );
  }
}

class BookingHistory {
  final String id;
  final String title;
  final String date;
  final String status;

  BookingHistory({
    required this.id,
    required this.title,
    required this.date,
    required this.status,
  });

  factory BookingHistory.fromJson(Map<String, dynamic> json) {
    return BookingHistory(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      date: json['date'] ?? '',
      status: json['status'] ?? 'Tapos na',
    );
  }

  Color get statusColor {
    switch (status) {
      case 'Active':
        return Colors.green;
      case 'Tapos na':
        return const Color(0xFF3B82F6);
      case 'Cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

class PaymentMethod {
  final String id;
  final String cardType;
  final String cardNumber;
  final String iconType;

  PaymentMethod({
    required this.id,
    required this.cardType,
    required this.cardNumber,
    required this.iconType,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      id: json['id']?.toString() ?? '',
      cardType: json['card_type'] ?? '',
      cardNumber: json['card_number'] ?? '',
      iconType: json['icon_type'] ?? 'credit_card',
    );
  }

  Color get cardColor {
    switch (cardType.toLowerCase()) {
      case 'visa':
        return const Color(0xFF1A1F71);
      case 'mastercard':
        return const Color(0xFFEB001B);
      case 'gcash':
        return const Color(0xFF007AFF);
      case 'maya':
        return const Color(0xFF00C853);
      default:
        return const Color(0xFF6B7280);
    }
  }
}

// =============================================
// PROFILE SERVICE (FIREBASE OPERATIONS)
// =============================================
class ProfileService {
  static Future<RenterProfile> fetchProfile() async {
    final data = await LocalProfileService.fetchProfile();
    return RenterProfile.fromMap(data);
  }

  static Future<void> logout() async {
    await AuthService.signOut();
  }
}

// =============================================
// MAIN PROFILE RENTER SCREEN
// =============================================
class ProfileRenterScreen extends StatefulWidget {
  const ProfileRenterScreen({super.key});

  @override
  State<ProfileRenterScreen> createState() => _ProfileRenterScreenState();
}

class _ProfileRenterScreenState extends State<ProfileRenterScreen> {
  RenterProfile? _profile;
  bool _isLoading = true;
  String? _errorMessage;
  bool _isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  // Load profile data mula sa Firebase
  Future<void> _loadProfile() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final profile = await ProfileService.fetchProfile();

      if (mounted) {
        setState(() {
          _profile = profile;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = "Bigo sa pag-load: ${e.toString()}";
          _isLoading = false;
        });
      }
    }
  }

  // Logout Confirmation Logic
  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log Out'),
        content:
            const Text('Sigurado ka bang gusto mong lumabas sa iyong account?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child:
                const Text('Kanselahin', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Log Out', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _isLoggingOut = true);
    await ProfileService.logout();

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _profile?.darkModeEnabled ?? false;
    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFF3F4F6);
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: cardColor,
        elevation: 0,
        title: Text('Aking Profile',
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: textColor, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _buildErrorView()
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      // User Info Header
                      _buildHeader(cardColor, textColor),
                      const SizedBox(height: 20),

                      // Account Settings
                      _buildSectionTitle('Settings ng Account', textColor),
                      _buildMenuTile(Icons.person_outline, 'I-edit ang Profile',
                          textColor, cardColor, () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const EditProfileScreen()),
                        ).then((value) {
                          if (value == true)
                            _loadProfile(); // Refresh pag bumalik
                        });
                      }),
                      _buildMenuTile(Icons.notifications_none, 'Notifications',
                          textColor, cardColor, () {}),
                      _buildMenuTile(Icons.lock_outline, 'Privacy at Security',
                          textColor, cardColor, () {}),

                      const SizedBox(height: 30),

                      // Logout Button
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isLoggingOut ? null : _handleLogout,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF4815F),
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                            child: _isLoggingOut
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        color: Colors.white, strokeWidth: 2))
                                : const Text('LOG OUT',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
    );
  }

  Widget _buildHeader(Color cardColor, Color textColor) {
    return Container(
      color: cardColor,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 30),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.grey.shade200,
            backgroundImage: _profile!.avatarUrl.isNotEmpty
                ? _resolveAvatar(_profile!.avatarUrl)
                : null,
            child: _profile!.avatarUrl.isEmpty
                ? const Icon(Icons.person, size: 50, color: Colors.grey)
                : null,
          ),
          const SizedBox(height: 15),
          Text(_profile!.fullName,
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold, color: textColor)),
          const SizedBox(height: 5),
          Text(_profile!.email,
              style: const TextStyle(color: Colors.grey, fontSize: 14)),
          if (_profile!.isVerified)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.verified, color: Colors.blue, size: 16),
                  const SizedBox(width: 4),
                  const Text('Verified Account',
                      style: TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.w600,
                          fontSize: 12)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  ImageProvider _resolveAvatar(String value) {
    if (value.startsWith('http')) {
      return NetworkImage(value);
    }
    return FileImage(File(value));
  }

  Widget _buildSectionTitle(String title, Color textColor) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(title,
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: textColor.withOpacity(0.7))),
      ),
    );
  }

  Widget _buildMenuTile(IconData icon, String title, Color textColor,
      Color cardColor, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      decoration: BoxDecoration(
          color: cardColor, borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: textColor),
        title: Text(title,
            style: TextStyle(color: textColor, fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 60, color: Colors.red),
            const SizedBox(height: 16),
            Text(_errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 20),
            ElevatedButton(
                onPressed: _loadProfile, child: const Text('Subukan Muli')),
          ],
        ),
      ),
    );
  }
}
