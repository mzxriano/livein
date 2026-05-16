import 'package:flutter/material.dart';
import 'package:livein/screens/shared/login_screen.dart';
// Import login_screen.dart

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFD7F1F7);
    const cardColor = Color(0xFFB9DFE8);
    const chipColor = Color(0xFFC5E9F1);
    const viewButtonColor = Color(0xFFC1CAEB);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Stack(
          children: [
            // Main Scrollable Content
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),

                    // Header
                    const Text(
                      'LIVEIN',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Find dorms, apartments & studios near you',
                      style: TextStyle(
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Search Bar
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.search, color: Colors.grey),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              '"Where do you want to stay?"',
                              style:
                                  TextStyle(color: Colors.grey, fontSize: 16),
                            ),
                          ),
                          Icon(Icons.tune, color: Colors.black87),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Categories
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildCategoryChip('Dorm', chipColor),
                          const SizedBox(width: 12),
                          _buildCategoryChip('Apartment', chipColor),
                          const SizedBox(width: 12),
                          _buildCategoryChip('Studio', chipColor),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Mock Map Section
                    Container(
                        height: 130,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Stack(
                          children: [
                            // Mock Map Elements
                            Positioned(
                                top: 20,
                                left: 80,
                                child: Row(
                                  children: [
                                    Icon(Icons.location_on,
                                        color: Colors.pink[300], size: 18),
                                    Text('PALAD DORMITORY',
                                        style: TextStyle(
                                            color: Colors.pink[300],
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold)),
                                  ],
                                )),
                            const Positioned(
                                top: 60,
                                right: 40,
                                child: Row(
                                  children: [
                                    Icon(Icons.location_on,
                                        color: Colors.red, size: 22),
                                    SizedBox(width: 4),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text('MOMMY YOH',
                                            style: TextStyle(
                                                color: Colors.red,
                                                fontSize: 9,
                                                fontWeight: FontWeight.bold)),
                                        Text('Boarding House',
                                            style: TextStyle(
                                                color: Colors.red,
                                                fontSize: 9)),
                                      ],
                                    )
                                  ],
                                )),
                            const Positioned(
                                bottom: 12,
                                right: 16,
                                child: Text(
                                  'OPEN MAP',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 11),
                                ))
                          ],
                        )),
                    const SizedBox(height: 24),

                    // Nearby Places
                    const Text(
                      'Nearby Places',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 16),

                    // Property Cards
                    _buildPropertyCard(cardColor, viewButtonColor),
                    const SizedBox(height: 16),
                    _buildPropertyCard(cardColor, viewButtonColor),

                    // Extra padding to ensure content isn't hidden behind the floating button
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),

            // Floating "Log in Now" Overlay (WITH NAVIGATION)
            Positioned(
              bottom: 20,
              left: 40,
              right: 40,
              child: GestureDetector(
                // Ginawang clickable
                onTap: () {
                  // Nag-navigate sa LoginScreen
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                  );
                },
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFF425E7A)
                        .withOpacity(0.9), // Dark semi-transparent blue
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Text(
                      'Log in Now',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.black12, width: 0.5)),
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: const Color(0xFF75C2D6),
          unselectedItemColor: Colors.black87,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          iconSize: 28,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(
                icon: Icon(Icons.location_on_outlined), label: 'Map'),
            BottomNavigationBarItem(
                icon: Icon(Icons.favorite_border), label: 'Favorites'),
            BottomNavigationBarItem(
                icon: Icon(Icons.chat_bubble_outline), label: 'Chat'),
            BottomNavigationBarItem(
                icon: Icon(Icons.person_outline), label: 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 15,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildPropertyCard(Color bgColor, Color btnColor) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Carousel Placeholder
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=500&q=80', // Replace with your asset image
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              // Image slider dots
              Positioned(
                bottom: 12,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                      5,
                      (index) => Container(
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: index == 0 ? Colors.white : Colors.white54,
                            ),
                          )),
                ),
              )
            ],
          ),
          const SizedBox(height: 12),

          // Details Section
          const Text(
            'Location name',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),

          const Row(
            children: [
              Icon(Icons.star_border, size: 18, color: Colors.black54),
              SizedBox(width: 4),
              Text(
                '4.8 (500 reviews)',
                style: TextStyle(color: Colors.black54, fontSize: 14),
              ),
              SizedBox(width: 16),
              Icon(Icons.location_on_outlined, size: 18, color: Colors.black54),
              SizedBox(width: 4),
              Text(
                '1.2 miles',
                style: TextStyle(color: Colors.black54, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              const Text(
                '\$123',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                ' / per month',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                ),
              ),
              const Spacer(),
              const Icon(Icons.favorite_border,
                  size: 28, color: Colors.black87),
              const SizedBox(width: 16),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                decoration: BoxDecoration(
                  color: btnColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'View',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                ),
              )
            ],
          )
        ],
      ),
    );
  }
}
