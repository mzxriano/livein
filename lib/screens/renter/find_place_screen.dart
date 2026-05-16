import 'package:flutter/material.dart';
import 'map_screen.dart';
import 'search_results_screen.dart';
import 'homepage_screen.dart';
import 'messages_screen.dart';
import 'wishlist_screen.dart';
import 'profile_renter_screen.dart';
import '../../services/local_listing_service.dart';

// =============================================
// MODEL CLASS
// =============================================
class PropertyListing {
  final String id;
  final String title;
  final String location;
  final double price;
  final String propertyType;
  final int bedrooms;
  final String imageUrl;
  final double rating;

  PropertyListing({
    required this.id,
    required this.title,
    required this.location,
    required this.price,
    required this.propertyType,
    required this.bedrooms,
    required this.imageUrl,
    required this.rating,
  });

  factory PropertyListing.fromJson(Map<String, dynamic> json) {
    return PropertyListing(
      id: json['id'].toString(),
      title: json['title'] ?? '',
      location: json['location'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      propertyType: json['property_type'] ?? 'Apartment',
      bedrooms: json['bedrooms'] ?? 1,
      imageUrl: json['image_url'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
    );
  }

  String get formattedPrice {
    final formatted = price.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
    return '₱$formatted';
  }
}

// =============================================
// PROPERTY SERVICE — DITO MO IKAKABIT SA FIREBASE
// =============================================
class PropertyService {
  static Future<List<PropertyListing>> fetchProperties({
    String? searchQuery,
    String? sortBy,
  }) async {
    final listings = await LocalListingService.searchListings(
      query: searchQuery,
      sortBy: sortBy,
    );

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      await LocalListingService.addRecentSearch(searchQuery);
    }

    return listings
        .map(
          (item) => PropertyListing(
            id: item.id,
            title: item.title,
            location: item.location,
            price: item.pricePerNight,
            propertyType: item.propertyType,
            bedrooms: item.bedrooms,
            imageUrl: item.imageUrl,
            rating: item.rating,
          ),
        )
        .toList();
  }
}

// =============================================
// MAIN FIND PLACE SCREEN
// =============================================
class FindPlaceScreen extends StatefulWidget {
  final String? initialQuery;

  const FindPlaceScreen({super.key, this.initialQuery});

  @override
  State<FindPlaceScreen> createState() => _FindPlaceScreenState();
}

class _FindPlaceScreenState extends State<FindPlaceScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedFilter = 'Price';
  int _selectedView = 0;
  final int _selectedBottomNav = 0;

  List<PropertyListing> _properties = [];
  bool _isLoading = true;
  String? _errorMessage;

  final List<String> _filterChips = [
    'Price',
    'Distance',
    'Rooms',
    'Lowest price',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _searchController.text = widget.initialQuery!;
    }
    _loadProperties();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProperties({String? searchQuery}) async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final query = searchQuery ?? _searchController.text.trim();
      final properties = await PropertyService.fetchProperties(
        searchQuery: query.isNotEmpty ? query : null,
        sortBy: _selectedFilter,
      );

      if (mounted) {
        setState(() {
          _properties = properties;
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

  void _performSearch() {
    _loadProperties();
  }

  void _navigateToHome() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const HomepageScreen()),
      (route) => false,
    );
  }

  void _navigateToMap() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MapScreen()),
    );
  }

  void _navigateToWishlist() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const WishlistScreen()),
    );
  }

  void _navigateToMessages() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MessagesScreen()),
    );
  }

  void _navigateToProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProfileRenterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFF3F4F6);
    const textDark = Color(0xFF1F2937);
    const blue = Color(0xFF2563EB);

    final searchHint = _searchController.text.isNotEmpty
        ? _searchController.text
        : 'Search properties';

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            // Search Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: textDark),
                  ),
                  Expanded(
                    child: Container(
                      height: 42,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAECEF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              decoration: InputDecoration(
                                hintText: searchHint,
                                hintStyle: const TextStyle(
                                  fontSize: 15,
                                  color: Color(0xFF9CA3AF),
                                  fontWeight: FontWeight.w500,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                              style: const TextStyle(
                                fontSize: 15,
                                color: textDark,
                                fontWeight: FontWeight.w500,
                              ),
                              onSubmitted: (_) => _performSearch(),
                            ),
                          ),
                          IconButton(
                            onPressed: _performSearch,
                            icon: const Icon(Icons.search,
                                color: Color(0xFF9CA3AF)),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                                minWidth: 32, minHeight: 32),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Advanced filters coming soon'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    icon: const Icon(Icons.tune_rounded, color: textDark),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 10),

            // Filter Chips
            SizedBox(
              height: 36,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                scrollDirection: Axis.horizontal,
                itemCount: _filterChips.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final chip = _filterChips[index];
                  final isSelected = chip == _selectedFilter;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedFilter = chip;
                      });
                      _loadProperties();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFDCEAFE)
                            : const Color(0xFFEAECEF),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        chip,
                        style: TextStyle(
                          color: isSelected ? blue : textDark,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // List View / Map View Toggle
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 70),
              child: Container(
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _selectedView = 0);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SearchResultsScreen(
                                searchQuery: _searchController.text.isNotEmpty
                                    ? _searchController.text
                                    : 'Manila',
                              ),
                            ),
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: _selectedView == 0
                                ? Colors.white
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'List View',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: textDark,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _selectedView = 1);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const MapScreen(),
                            ),
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: _selectedView == 1
                                ? Colors.white
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'Map View',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: textDark,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Quick Cards / Results Preview
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage != null
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.error_outline,
                                  size: 48, color: Colors.red),
                              const SizedBox(height: 12),
                              Text(_errorMessage!,
                                  style: const TextStyle(color: Colors.red)),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: () => _loadProperties(),
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: () => _loadProperties(),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: _properties.isEmpty
                                ? Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.search_off,
                                            size: 64,
                                            color: Colors.grey.shade400),
                                        const SizedBox(height: 16),
                                        const Text(
                                          'No properties found',
                                          style: TextStyle(
                                              color: Colors.grey, fontSize: 16),
                                        ),
                                        const SizedBox(height: 12),
                                        TextButton(
                                          onPressed: () => _loadProperties(),
                                          child: const Text('Refresh'),
                                        ),
                                      ],
                                    ),
                                  )
                                : ListView.builder(
                                    itemCount: _properties.length + 2,
                                    itemBuilder: (context, index) {
                                      if (index == 0) {
                                        return Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 14),
                                          child: _quickCard(
                                            context,
                                            title: 'Search Results',
                                            subtitle:
                                                '${_properties.length} properties found',
                                            icon: Icons.search_rounded,
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      SearchResultsScreen(
                                                    searchQuery:
                                                        _searchController
                                                                .text.isNotEmpty
                                                            ? _searchController
                                                                .text
                                                            : 'Manila',
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        );
                                      } else if (index == 1) {
                                        return Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 14),
                                          child: _quickCard(
                                            context,
                                            title: 'Open Map',
                                            subtitle:
                                                'See rental markers and prices on the map',
                                            icon: Icons.map_rounded,
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      const MapScreen(),
                                                ),
                                              );
                                            },
                                          ),
                                        );
                                      } else {
                                        final property = _properties[index - 2];
                                        return Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 10),
                                          child: _buildPropertyCard(property),
                                        );
                                      }
                                    },
                                  ),
                          ),
                        ),
            ),

            // Bottom Navigation Bar
            Container(
              height: 70,
              color: Colors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _bottomNavItem(
                    icon: Icons.home,
                    onTap: _navigateToHome,
                    isSelected: _selectedBottomNav == 0,
                  ),
                  _bottomNavItem(
                    icon: Icons.location_on,
                    onTap: _navigateToMap,
                    isSelected: _selectedBottomNav == 1,
                  ),
                  _bottomNavItem(
                    icon: Icons.favorite_border,
                    onTap: _navigateToWishlist,
                    isSelected: _selectedBottomNav == 2,
                  ),
                  _bottomNavItem(
                    icon: Icons.chat_bubble_outline,
                    onTap: _navigateToMessages,
                    isSelected: _selectedBottomNav == 3,
                  ),
                  _bottomNavItem(
                    icon: Icons.person_outline,
                    onTap: _navigateToProfile,
                    isSelected: _selectedBottomNav == 4,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyCard(PropertyListing property) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => SearchResultsScreen(
              searchQuery: property.title,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 70,
                height: 70,
                color: Colors.grey.shade200,
                child: property.imageUrl.isNotEmpty
                    ? Image.network(property.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.home, color: Colors.grey))
                    : const Icon(Icons.home, color: Colors.grey),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    property.title,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1F2937)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 14, color: Color(0xFF9CA3AF)),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          property.location,
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFF6B7280)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        property.formattedPrice,
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF2563EB)),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.star, color: Colors.amber, size: 14),
                      const SizedBox(width: 2),
                      Text(
                        property.rating.toStringAsFixed(1),
                        style: const TextStyle(
                            fontSize: 12, color: Color(0xFF6B7280)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xFFE0ECFF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFF2563EB)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: Color(0xFF9CA3AF),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomNavItem({
    required IconData icon,
    required VoidCallback onTap,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Icon(
        icon,
        size: 28,
        color: isSelected ? const Color(0xFF7EC8E8) : Colors.black87,
      ),
    );
  }
}
