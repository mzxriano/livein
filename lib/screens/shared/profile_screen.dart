import 'package:flutter/material.dart';
import '../../services/auth_services.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const String profileImage = 'assets/images/choose_1.png';
  static const String savedPlaceImage1 = 'assets/images/choose_1.png';
  static const String savedPlaceImage2 = 'assets/images/choose_2.png';
  static const String bookingImage1 = 'assets/images/choose_1.png';
  static const String bookingImage2 = 'assets/images/choose_2.png';
  static const String bookingImage3 = 'assets/images/choose_1.png';

  @override
  Widget build(BuildContext context) {
    const Color primaryBlue = Color(0xFF2F66F3);
    const Color bgColor = Color(0xFFF3F4F8);
    const Color textDark = Color(0xFF202531);
    const Color textGray = Color(0xFF7B8190);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 42,
                      backgroundImage: AssetImage(profileImage),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Juan Dela Cruz',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'juan.delacruz@email.com',
                      style: TextStyle(
                        fontSize: 13,
                        color: textGray,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: primaryBlue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Edit Profile',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const _SectionLabel(title: 'Account'),
              const SizedBox(height: 10),
              const _RoundedMenuCard(
                items: [
                  _MenuItemData(
                    icon: Icons.person,
                    iconBg: Color(0xFFEEF3FF),
                    iconColor: Color(0xFF4A78F5),
                    title: 'Personal Information',
                  ),
                  _MenuItemData(
                    icon: Icons.shield_outlined,
                    iconBg: Color(0xFFEAF8F0),
                    iconColor: Color(0xFF1FA95B),
                    title: 'Verification Status',
                  ),
                  _MenuItemData(
                    icon: Icons.lock,
                    iconBg: Color(0xFFF5ECFF),
                    iconColor: Color(0xFF9B59E8),
                    title: 'Security Settings',
                  ),
                  _MenuItemData(
                    icon: Icons.notifications,
                    iconBg: Color(0xFFFFF1E7),
                    iconColor: Color(0xFFF28A22),
                    title: 'Notifications',
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  _SectionLabel(title: 'Saved Places'),
                  Text(
                    'View All',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: primaryBlue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 205,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: const [
                    _SavedPlaceCard(
                      image: savedPlaceImage1,
                      title: 'Luxury Apartment',
                      location: 'Manila, Philippines',
                      price: '₱15,000',
                    ),
                    SizedBox(width: 12),
                    _SavedPlaceCard(
                      image: savedPlaceImage2,
                      title: 'Beachfront Villa',
                      location: 'Boracay, Philippines',
                      price: '₱25,000',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const _SectionLabel(title: 'Booking History'),
              const SizedBox(height: 10),
              const _BookingHistoryCard(
                image: bookingImage1,
                title: 'Sky Tower Condo',
                date: 'Dec 20-25, 2024',
                status: 'Active',
                statusColor: Color(0xFF18A957),
              ),
              const SizedBox(height: 12),
              const _BookingHistoryCard(
                image: bookingImage2,
                title: 'Mountain Resort',
                date: 'Nov 15-18, 2024',
                status: 'Completed',
                statusColor: Color(0xFF637085),
              ),
              const SizedBox(height: 12),
              const _BookingHistoryCard(
                image: bookingImage3,
                title: 'Beach Resort Hotel',
                date: 'Oct 10-12, 2024',
                status: 'Cancelled',
                statusColor: Color(0xFFE64949),
              ),
              const SizedBox(height: 24),
              const _SectionLabel(title: 'Payment Methods'),
              const SizedBox(height: 10),
              const _PaymentMethodTile(
                brand: 'Visa',
                number: '•••• 4832',
                bgColor: Color(0xFF2F66F3),
                iconText: 'VISA',
              ),
              const SizedBox(height: 12),
              const _PaymentMethodTile(
                brand: 'Mastercard',
                number: '•••• 9921',
                bgColor: Color(0xFFFF7A00),
                iconText: '◉◉',
              ),
              const SizedBox(height: 12),
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {},
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFD0D4DE),
                    ),
                    color: Colors.transparent,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add, size: 20, color: textGray),
                      SizedBox(width: 8),
                      Text(
                        'Add Payment Method',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF5D6474),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const _SectionLabel(title: 'Security'),
              const SizedBox(height: 10),
              const _RoundedMenuCard(
                items: [
                  _MenuItemData(
                    icon: Icons.key,
                    iconBg: Color(0xFFF0EEFF),
                    iconColor: Color(0xFF6E61F6),
                    title: 'Change Password',
                  ),
                  _MenuItemData(
                    icon: Icons.phone_android,
                    iconBg: Color(0xFFE8F7F4),
                    iconColor: Color(0xFF1DAA96),
                    title: 'Two-Factor Authentication',
                  ),
                  _MenuItemData(
                    icon: Icons.devices,
                    iconBg: Color(0xFFFFEEF6),
                    iconColor: Color(0xFFD34A8C),
                    title: 'Login Devices',
                  ),
                  _MenuItemData(
                    icon: Icons.logout,
                    iconBg: Color(0xFFFFEEEE),
                    iconColor: Color(0xFFE04D4D),
                    title: 'Logout All Devices',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: OutlinedButton(
                  onPressed: () async {
                    await AuthService.signOut();
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const LoginScreen()),
                      (route) => false,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFE14C4C),
                    side: const BorderSide(
                      color: Color(0xFFE14C4C),
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Log Out',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String title;

  const _SectionLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: Color(0xFF222733),
      ),
    );
  }
}

class _RoundedMenuCard extends StatelessWidget {
  final List<_MenuItemData> items;

  const _RoundedMenuCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8EAF0)),
      ),
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];
          final bool isLast = index == items.length - 1;

          return Column(
            children: [
              _MenuTile(data: item),
              if (!isLast)
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFF0F1F5),
                ),
            ],
          );
        }),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final _MenuItemData data;

  const _MenuTile({required this.data});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: data.iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(data.icon, color: data.iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                data.title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2A2F3B),
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: Color(0xFFA2A8B5),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItemData {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;

  const _MenuItemData({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
  });
}

class _SavedPlaceCard extends StatelessWidget {
  final String image;
  final String title;
  final String location;
  final String price;

  const _SavedPlaceCard({
    required this.image,
    required this.title,
    required this.location,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            child: Image.asset(
              image,
              height: 112,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF232833),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  location,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF7E8594),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      price,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF2F66F3),
                      ),
                    ),
                    const Text(
                      ' /night',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF7E8594),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.favorite,
                      color: Color(0xFFFF4D57),
                      size: 20,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingHistoryCard extends StatelessWidget {
  final String image;
  final String title;
  final String date;
  final String status;
  final Color statusColor;

  const _BookingHistoryCard({
    required this.image,
    required this.title,
    required this.date,
    required this.status,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              image,
              width: 66,
              height: 66,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF232833),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  date,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF808797),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  status,
                  style: TextStyle(
                    fontSize: 13,
                    color: statusColor,
                    fontWeight: FontWeight.w700,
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

class _PaymentMethodTile extends StatelessWidget {
  final String brand;
  final String number;
  final Color bgColor;
  final String iconText;

  const _PaymentMethodTile({
    required this.brand,
    required this.number,
    required this.bgColor,
    required this.iconText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              iconText,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  brand,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF232833),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  number,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF7B8291),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right,
            color: Color(0xFFA3A9B6),
          ),
        ],
      ),
    );
  }
}
