import 'package:flutter/material.dart';

class ViewingScreen extends StatefulWidget {
  const ViewingScreen({super.key});

  @override
  State<ViewingScreen> createState() => _ViewingScreenState();
}

class _ViewingScreenState extends State<ViewingScreen> {
  bool _isFavorite = false;
  bool _showFullDescription = false;

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFF8FAFC);
    const textDark = Color(0xFF1F2937);
    const textMuted = Color(0xFF6B7280);
    const blue = Color(0xFF2563EB);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  /// TOP IMAGE
                  Stack(
                    children: [
                      SizedBox(
                        height: 275,
                        width: double.infinity,
                        child: Image.asset(
                          'assets/images/property_1.png',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: const Color(0xFFE5E7EB),
                              child: const Center(
                                child: Icon(
                                  Icons.home_work_rounded,
                                  size: 70,
                                  color: Color(0xFF94A3B8),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      Positioned(
                        top: 14,
                        left: 14,
                        child: _topCircleButton(
                          icon: Icons.arrow_back,
                          onTap: () => Navigator.pop(context),
                        ),
                      ),
                      Positioned(
                        top: 14,
                        right: 66,
                        child: _topCircleButton(
                          icon: Icons.share,
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Share property next'),
                              ),
                            );
                          },
                        ),
                      ),
                      Positioned(
                        top: 14,
                        right: 14,
                        child: _topCircleButton(
                          icon: _isFavorite
                              ? Icons.favorite
                              : Icons.favorite_border_rounded,
                          iconColor: _isFavorite ? Colors.red : Colors.black87,
                          onTap: () {
                            setState(() {
                              _isFavorite = !_isFavorite;
                            });
                          },
                        ),
                      ),
                      Positioned(
                        right: 16,
                        bottom: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.65),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Text(
                            '1 / 4',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  /// OFFLINE INFO BAR
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    color: const Color(0xFFF3F4F6),
                    child: Row(
                      children: const [
                        Icon(
                          Icons.wifi_off_rounded,
                          size: 16,
                          color: Color(0xFF9CA3AF),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Cached for offline viewing • Last updated 2 hours ago',
                            style: TextStyle(
                              color: Color(0xFF9CA3AF),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// TITLE
                        const Text(
                          'University Heights Dorm',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            color: textDark,
                          ),
                        ),

                        const SizedBox(height: 14),

                        Row(
                          children: [
                            const Expanded(
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.location_on_outlined,
                                    size: 18,
                                    color: textMuted,
                                  ),
                                  SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      'Downtown District, San Francisco, CA',
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        color: textMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.verified_user_rounded,
                                    size: 15,
                                    color: blue,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Verified',
                                    style: TextStyle(
                                      color: blue,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        Row(
                          children: const [
                            Icon(
                              Icons.star_rounded,
                              color: Color(0xFFFACC15),
                              size: 20,
                            ),
                            SizedBox(width: 6),
                            Text(
                              '4.9',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: textDark,
                              ),
                            ),
                            SizedBox(width: 4),
                            Text(
                              '(127 reviews)',
                              style: TextStyle(
                                fontSize: 14.5,
                                color: textMuted,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        Row(
                          children: const [
                            Expanded(
                              child: _InfoBadge(
                                icon: Icons.bed_rounded,
                                label: '2 Bedrooms',
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: _InfoBadge(
                                icon: Icons.bathtub_rounded,
                                label: '2 Bathrooms',
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),
                        const Divider(),
                        const SizedBox(height: 18),

                        /// ABOUT
                        const Text(
                          'About this property',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: textDark,
                          ),
                        ),
                        const SizedBox(height: 14),

                        Text(
                          _showFullDescription
                              ? 'Experience luxury living in this stunning downtown property designed for comfort and convenience. This rental offers spacious interiors, modern finishes, excellent natural lighting, and easy access to nearby transport stations, restaurants, schools, and shopping areas. Perfect for students, professionals, or small families looking for a secure and stylish home in the city.'
                              : 'Experience luxury living in this stunning downtown property...',
                          style: const TextStyle(
                            fontSize: 15,
                            color: textDark,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 14),

                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _showFullDescription = !_showFullDescription;
                            });
                          },
                          child: Row(
                            children: [
                              Text(
                                _showFullDescription
                                    ? 'Show less'
                                    : 'Read more',
                                style: const TextStyle(
                                  color: blue,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                _showFullDescription
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                color: blue,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),
                        const Divider(),
                        const SizedBox(height: 18),

                        /// AMENITIES
                        const Text(
                          'Amenities',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: textDark,
                          ),
                        ),
                        const SizedBox(height: 16),

                        const Row(
                          children: [
                            Expanded(
                              child: _AmenityItem(
                                icon: Icons.wifi_rounded,
                                label: 'High-speed WiFi',
                              ),
                            ),
                            Expanded(
                              child: _AmenityItem(
                                icon: Icons.tv_rounded,
                                label: 'Smart TV',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Row(
                          children: [
                            Expanded(
                              child: _AmenityItem(
                                icon: Icons.kitchen_rounded,
                                label: 'Full Kitchen',
                              ),
                            ),
                            Expanded(
                              child: _AmenityItem(
                                icon: Icons.ac_unit_rounded,
                                label: 'Air Conditioning',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Row(
                          children: [
                            Expanded(
                              child: _AmenityItem(
                                icon: Icons.local_parking_rounded,
                                label: 'Free Parking',
                              ),
                            ),
                            Expanded(
                              child: _AmenityItem(
                                icon: Icons.fitness_center_rounded,
                                label: 'Gym Access',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Row(
                          children: [
                            Expanded(
                              child: _AmenityItem(
                                icon: Icons.shield_outlined,
                                label: '24/7 Security',
                              ),
                            ),
                            Expanded(
                              child: _AmenityItem(
                                icon: Icons.elevator_rounded,
                                label: 'Elevator',
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),
                        const Divider(),
                        const SizedBox(height: 18),

                        /// LOCATION
                        const Text(
                          'Location',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: textDark,
                          ),
                        ),
                        const SizedBox(height: 14),

                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: SizedBox(
                            height: 180,
                            width: double.infinity,
                            child: Image.asset(
                              'assets/images/map_placeholder.png',
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: const Color(0xFFE5E7EB),
                                  child: const Center(
                                    child: Icon(
                                      Icons.map_rounded,
                                      size: 50,
                                      color: Color(0xFF94A3B8),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.location_on_rounded,
                              color: blue,
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '123 Market Street',
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                      color: textDark,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Downtown District, San Francisco, CA 94102',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),
                        const Row(
                          children: [
                            Icon(
                              Icons.train_rounded,
                              color: textMuted,
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Powell Station - 5 min walk',
                              style: TextStyle(
                                fontSize: 14.5,
                                color: textDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Row(
                          children: [
                            Icon(
                              Icons.restaurant_rounded,
                              color: textMuted,
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Text(
                              '15+ restaurants within 0.5 miles',
                              style: TextStyle(
                                fontSize: 14.5,
                                color: textDark,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),
                        const Divider(),
                        const SizedBox(height: 18),

                        /// HOST
                        const Text(
                          'Meet your host',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: textDark,
                          ),
                        ),
                        const SizedBox(height: 14),

                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFE5E7EB),
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color.fromRGBO(0, 0, 0, 0.05),
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 28,
                                    backgroundColor: Colors.grey.shade300,
                                    child: const Icon(
                                      Icons.person,
                                      size: 28,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              'Sarah Mitchell',
                                              style: TextStyle(
                                                fontSize: 16.5,
                                                fontWeight: FontWeight.w800,
                                                color: textDark,
                                              ),
                                            ),
                                            SizedBox(width: 6),
                                            Icon(
                                              Icons.verified_rounded,
                                              size: 16,
                                              color: blue,
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 3),
                                        Text(
                                          'Superhost • Joined 2019',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: textMuted,
                                          ),
                                        ),
                                        SizedBox(height: 6),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.star_rounded,
                                              color: Color(0xFFFACC15),
                                              size: 16,
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              '4.9 (203 reviews)',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: textDark,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              const Divider(),
                              const SizedBox(height: 14),
                              const Text(
                                'Professional property manager specializing in luxury downtown rentals with excellent guest support and fast response times.',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  color: textDark,
                                  height: 1.55,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 22),
                        const Divider(),
                        const SizedBox(height: 18),

                        Row(
                          children: const [
                            Expanded(
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.lock_rounded,
                                    color: Color(0xFF10B981),
                                    size: 18,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Secure connection',
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      color: textMuted,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                Icon(
                                  Icons.flag_rounded,
                                  color: Color(0xFFEF4444),
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Report listing',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    color: Color(0xFFEF4444),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            /// BOTTOM ACTION BAR
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(18),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color.fromRGBO(0, 0, 0, 0.08),
                    blurRadius: 12,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Contact host screen next'),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: blue,
                          side: const BorderSide(color: blue, width: 1.6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Contact Host',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        '₱4,500',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: textDark,
                        ),
                      ),
                      Text(
                        'per month',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Book now flow next'),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: blue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Book Now',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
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

  Widget _topCircleButton({
    required IconData icon,
    required VoidCallback onTap,
    Color iconColor = Colors.black87,
  }) {
    return Material(
      color: Colors.white.withOpacity(0.95),
      shape: const CircleBorder(),
      elevation: 6,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(
            icon,
            color: iconColor,
            size: 22,
          ),
        ),
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoBadge({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF2563EB);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: blue),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF374151),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmenityItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _AmenityItem({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    const textDark = Color(0xFF374151);
    const textMuted = Color(0xFF6B7280);

    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: textMuted,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              color: textDark,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
