import 'package:flutter/material.dart';
import 'login_screen.dart';
import '../renter/homepage_screen.dart';
import '../landlord/landlord_dashboard_screen.dart';

class ChooseScreen extends StatefulWidget {
  const ChooseScreen({super.key});

  @override
  State<ChooseScreen> createState() => _ChooseScreenState();
}

class _ChooseScreenState extends State<ChooseScreen> {
  bool _hoverFind = false;
  bool _hoverList = false;
  bool _hoverLogin = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Image.asset(
                    'assets/images/LIVEIN_LOGO.png',
                    height: 78,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.home_work_rounded,
                        size: 72,
                        color: Color(0xFF00BCD4),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'LiveIn',
                    style: TextStyle(
                      fontSize: 29,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF182033),
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 34),
                  const Text(
                    'Welcome to LiveIn',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF182033),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Choose what you want to do in the app.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF6E7480),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 34),
                  _buildChoiceCard(
                    imagePath: 'assets/images/choose_1.png',
                    title: 'Find a place',
                    subtitle: 'Dorms • Apartments • Studios',
                    icon: Icons.bed_rounded,
                    bordered: true,
                    isHovered: _hoverFind,
                    imageAlignment: Alignment.center,
                    onEnter: () => setState(() => _hoverFind = true),
                    onExit: () => setState(() => _hoverFind = false),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HomepageScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 28),
                  _buildChoiceCard(
                    imagePath: 'assets/images/choose_2.png',
                    title: 'List my property',
                    subtitle: 'Post dorms, apartments, studios',
                    icon: Icons.apartment_rounded,
                    bordered: false,
                    isHovered: _hoverList,
                    imageAlignment: Alignment.center,
                    onEnter: () => setState(() => _hoverList = true),
                    onExit: () => setState(() => _hoverList = false),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LandlordDashboardScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 54),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Already have an account? ',
                        style: TextStyle(
                          color: Color(0xFF7A7F89),
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        onEnter: (_) => setState(() => _hoverLogin = true),
                        onExit: (_) => setState(() => _hoverLogin = false),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LoginScreen(),
                              ),
                            );
                          },
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 180),
                            style: TextStyle(
                              color: _hoverLogin
                                  ? const Color(0xFF0097A7)
                                  : const Color(0xFF00B8C8),
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                            child: const Text('Log in'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChoiceCard({
    required String imagePath,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool bordered,
    required bool isHovered,
    required Alignment imageAlignment,
    required VoidCallback onTap,
    required VoidCallback onEnter,
    required VoidCallback onExit,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => onEnter(),
      onExit: (_) => onExit(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeInOut,
        transform: Matrix4.identity()..scale(isHovered ? 1.015 : 1.0),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            height: 170,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: bordered
                  ? Border.all(
                      color: const Color(0xFF00D7E6),
                      width: 2,
                    )
                  : null,
              boxShadow: const [
                BoxShadow(
                  color: Color.fromRGBO(0, 0, 0, 0.18),
                  blurRadius: 16,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    imagePath,
                    fit: BoxFit.cover,
                    alignment: imageAlignment,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey.shade300,
                        child: const Center(
                          child: Icon(
                            Icons.image_not_supported_outlined,
                            size: 42,
                            color: Colors.grey,
                          ),
                        ),
                      );
                    },
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.black.withOpacity(0.72),
                          Colors.black.withOpacity(0.48),
                          Colors.black.withOpacity(0.22),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 18,
                    right: 18,
                    bottom: 18,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.28),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            icon,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 17,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white.withOpacity(0.9),
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
