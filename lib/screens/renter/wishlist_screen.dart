import 'package:flutter/material.dart';
import 'homepage_screen.dart';
import 'map_screen.dart';
import 'messages_screen.dart';
import 'profile_renter_screen.dart';
import '../../services/local_listing_service.dart';

const Color kWishlistBgColor = Color(0xFFF5F6F8);
const Color kWishlistTextDark = Color(0xFF1F2430);
const Color kWishlistTextGray = Color(0xFF7A8191);
const Color kWishlistPrimaryBlue = Color(0xFF7EC8E8);

// =============================================
// MODEL CLASS
// =============================================
class WishlistItem {
  final String id;
  final String propertyId;
  final String imageUrl;
  final String title;
  final String location;
  final double price;
  final String priceLabel;
  final double rating;

  WishlistItem({
    required this.id,
    required this.propertyId,
    required this.imageUrl,
    required this.title,
    required this.location,
    required this.price,
    required this.priceLabel,
    required this.rating,
  });

  factory WishlistItem.fromJson(Map<String, dynamic> json) {
    return WishlistItem(
      id: json['id'].toString(),
      propertyId: json['property_id'].toString(),
      imageUrl: json['image_url'] ?? '',
      title: json['title'] ?? '',
      location: json['location'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      priceLabel: json['price_label'] ?? '/night',
      rating: (json['rating'] ?? 0).toDouble(),
    );
  }

  String get formattedPrice {
    final formatted = price.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
    return '₱$formatted$priceLabel';
  }
}

// =============================================
// WISHLIST SERVICE — DITO MO IKAKABIT ANG API
// =============================================
class WishlistService {
  static Future<List<WishlistItem>> fetchWishlist() async {
    final favorites = await LocalListingService.getFavoriteIds();
    if (favorites.isEmpty) return [];

    final listings = await LocalListingService.searchListings();
    final favoriteListings = listings
        .where((item) => favorites.contains(item.id))
        .map(
          (item) => WishlistItem(
            id: item.id,
            propertyId: item.id,
            imageUrl: item.imageUrl,
            title: item.title,
            location: item.location,
            price: item.pricePerNight,
            priceLabel: '/night',
            rating: item.rating,
          ),
        )
        .toList();

    return favoriteListings;
  }

  static Future<bool> removeFromWishlist(String wishlistId) async {
    return LocalListingService.toggleFavorite(wishlistId, true);
  }
}

// =============================================
// MAIN WISHLIST SCREEN
// =============================================
class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  int _selectedBottomNav = 2;
  List<WishlistItem> _wishlistItems = [];
  bool _isLoading = true;
  String? _errorMessage;
  String? _removingItemId;

  @override
  void initState() {
    super.initState();
    _loadWishlist();
  }

  Future<void> _loadWishlist() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final items = await WishlistService.fetchWishlist();

      if (mounted) {
        setState(() {
          _wishlistItems = items;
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

  Future<void> _handleRemoveItem(WishlistItem item) async {
    setState(() => _removingItemId = item.id);

    try {
      final success = await WishlistService.removeFromWishlist(item.id);

      if (!mounted) return;

      if (success) {
        setState(() {
          _wishlistItems.removeWhere((w) => w.id == item.id);
          _removingItemId = null;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Removed "${item.title}" from wishlist'),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: 'Undo',
              textColor: Colors.white,
              onPressed: () {
                setState(() {
                  _wishlistItems.insert(0, item);
                });
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _removingItemId = null);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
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
    return Scaffold(
      backgroundColor: kWishlistBgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              height: 70,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: const BoxDecoration(
                color: kWishlistBgColor,
                border: Border(
                  bottom: BorderSide(
                    color: Color(0xFFE6E8EE),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: kWishlistTextDark,
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Wishlist',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: kWishlistTextDark,
                            ),
                          ),
                          if (_wishlistItems.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color:
                                    kWishlistPrimaryBlue.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${_wishlistItems.length}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: kWishlistPrimaryBlue,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // Content
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage != null
                      ? _buildErrorView()
                      : _wishlistItems.isEmpty
                          ? _buildEmptyView()
                          : _buildWishlistContent(),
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
                    icon: Icons.favorite,
                    onTap: () {
                      setState(() {
                        _selectedBottomNav = 2;
                      });
                    },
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
            onPressed: _loadWishlist,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyView() {
    return RefreshIndicator(
      onRefresh: _loadWishlist,
      child: ListView(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.5,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: kWishlistPrimaryBlue.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.favorite_border,
                      color: kWishlistPrimaryBlue,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Your wishlist is empty',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: kWishlistTextDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Save your favorite places to find them easily later',
                    style: TextStyle(
                      fontSize: 14,
                      color: kWishlistTextGray,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _navigateToHome,
                    icon: const Icon(Icons.explore, size: 20),
                    label: const Text('Explore Places'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kWishlistPrimaryBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWishlistContent() {
    return RefreshIndicator(
      onRefresh: _loadWishlist,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _wishlistItems.length,
        itemBuilder: (context, index) {
          final item = _wishlistItems[index];
          final isRemoving = _removingItemId == item.id;

          return Padding(
            padding: EdgeInsets.only(
              bottom: index < _wishlistItems.length - 1 ? 14 : 0,
            ),
            child: _WishlistCard(
              item: item,
              isRemoving: isRemoving,
              onRemove: () => _handleRemoveItem(item),
            ),
          );
        },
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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected
              ? kWishlistPrimaryBlue.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          size: 28,
          color: isSelected ? kWishlistPrimaryBlue : Colors.black87,
        ),
      ),
    );
  }
}

// =============================================
// WISHLIST CARD
// =============================================
class _WishlistCard extends StatelessWidget {
  final WishlistItem item;
  final bool isRemoving;
  final VoidCallback onRemove;

  const _WishlistCard({
    required this.item,
    required this.isRemoving,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: isRemoving ? 0.5 : 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE9ECF1)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x08000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(18),
                  ),
                  child: item.imageUrl.isNotEmpty
                      ? Image.network(
                          item.imageUrl,
                          height: 170,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _buildImagePlaceholder();
                          },
                        )
                      : _buildImagePlaceholder(),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: GestureDetector(
                    onTap: isRemoving ? null : onRemove,
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x20000000),
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: isRemoving
                          ? const Padding(
                              padding: EdgeInsets.all(8.0),
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.red,
                              ),
                            )
                          : const Icon(
                              Icons.favorite,
                              color: Colors.red,
                              size: 22,
                            ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: kWishlistTextDark,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.star,
                        color: Colors.amber,
                        size: 18,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        item.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: kWishlistTextDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: kWishlistTextGray,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item.location,
                          style: const TextStyle(
                            fontSize: 14,
                            color: kWishlistTextGray,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.formattedPrice,
                    style: const TextStyle(
                      fontSize: 15,
                      color: kWishlistPrimaryBlue,
                      fontWeight: FontWeight.w700,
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

  Widget _buildImagePlaceholder() {
    return Container(
      height: 170,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(18),
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.image_not_supported,
          size: 48,
          color: Colors.grey,
        ),
      ),
    );
  }
}
