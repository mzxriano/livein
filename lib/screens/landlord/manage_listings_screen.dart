import 'package:flutter/material.dart';
import 'edit_property_screen.dart';
import 'list_property_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/local_listing_service.dart';

// =============================================
// MODEL CLASS
// =============================================
class ListingData {
  final String id;
  final String title;
  final String type;
  final String address;
  final double price;
  final String status;
  final String statusText;
  final List<String> amenities;
  final String? imageUrl;

  ListingData({
    required this.id,
    required this.title,
    required this.type,
    required this.address,
    required this.price,
    required this.status,
    required this.statusText,
    required this.amenities,
    this.imageUrl,
  });

  factory ListingData.fromJson(Map<String, dynamic> json) {
    return ListingData(
      id: json['id'].toString(),
      title: json['title'] ?? '',
      type: json['type'] ?? '',
      address: json['address'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      status: json['status'] ?? 'Available',
      statusText: json['status_text'] ?? '',
      amenities: List<String>.from(json['amenities'] ?? []),
      imageUrl: json['image_url'],
    );
  }

  Color get statusColor {
    switch (status) {
      case 'Available':
        return const Color(0xFF16A34A);
      case 'Occupied':
        return const Color(0xFFEF4444);
      case 'Paused':
        return const Color(0xFF4B5563);
      default:
        return const Color(0xFF6B7280);
    }
  }

  IconData getAmenityIcon(String amenity) {
    switch (amenity.toLowerCase()) {
      case 'wifi':
        return Icons.wifi_rounded;
      case 'ac':
        return Icons.ac_unit_rounded;
      case 'parking':
        return Icons.local_parking_rounded;
      case 'bed':
        return Icons.bed_rounded;
      case 'kitchen':
        return Icons.kitchen_rounded;
      default:
        return Icons.check_circle_outline;
    }
  }

  IconData get action3Icon {
    switch (status) {
      case 'Available':
        return Icons.home_rounded;
      case 'Occupied':
        return Icons.key_rounded;
      case 'Paused':
        return Icons.home_rounded;
      default:
        return Icons.home_rounded;
    }
  }

  Color get action3Color {
    switch (status) {
      case 'Available':
        return const Color(0xFFF97316);
      case 'Occupied':
        return const Color(0xFF16A34A);
      case 'Paused':
        return const Color(0xFFF97316);
      default:
        return const Color(0xFF6B7280);
    }
  }

  Color get action3Bg {
    switch (status) {
      case 'Available':
        return const Color(0xFFFDEBD9);
      case 'Occupied':
        return const Color(0xFFDCFCE7);
      case 'Paused':
        return const Color(0xFFFDEBD9);
      default:
        return const Color(0xFFF3F4F6);
    }
  }
}

// =============================================
// LISTING SERVICE — DITO MO IKAKABIT ANG API
// =============================================
class ListingService {
  static Future<List<ListingData>> fetchListings() async {
    await Future.delayed(const Duration(milliseconds: 200));
    final currentUser = FirebaseAuth.instance.currentUser;
    final listings = await LocalListingService.getLandlordListings(
      landlordId: currentUser?.uid ?? '',
    );

    return listings.map((item) {
      return ListingData(
        id: item['id']?.toString() ?? '',
        title: item['title'] ?? '',
        type: item['property_type'] ?? '',
        address: item['location'] ?? '',
        price: (item['price_per_night'] ?? 0).toDouble(),
        status: item['status'] ?? 'Available',
        statusText: item['status_text'] ?? 'Available now',
        amenities: List<String>.from(item['amenities'] ?? []),
        imageUrl: item['image_url'],
      );
    }).toList();
  }

  static Future<bool> toggleListingStatus(
      String id, String currentStatus) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final nextStatus = currentStatus == 'Paused' ? 'Available' : 'Paused';
    return LocalListingService.updateListingStatus(id, nextStatus);
  }

  static Future<bool> deleteListing(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return LocalListingService.deleteListing(id);
  }
}

// =============================================
// MAIN MANAGE LISTINGS SCREEN
// =============================================
class ManageListingsScreen extends StatefulWidget {
  const ManageListingsScreen({super.key});

  @override
  State<ManageListingsScreen> createState() => _ManageListingsScreenState();
}

class _ManageListingsScreenState extends State<ManageListingsScreen> {
  String selectedFilter = 'All';
  final List<String> filters = ['All', 'Available', 'Paused', 'Occupied'];

  List<ListingData> _allListings = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadListings();
  }

  Future<void> _loadListings() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final listings = await ListingService.fetchListings();

      if (mounted) {
        setState(() {
          _allListings = listings;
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

  List<ListingData> get _filteredListings {
    if (selectedFilter == 'All') return _allListings;
    return _allListings.where((item) => item.status == selectedFilter).toList();
  }

  Future<void> _handleToggleStatus(ListingData listing) async {
    try {
      final success = await ListingService.toggleListingStatus(
        listing.id,
        listing.status,
      );

      if (!mounted) return;

      if (success) {
        final newStatus = listing.status == 'Paused' ? 'Available' : 'Paused';
        final newStatusText =
            newStatus == 'Paused' ? 'Listing paused' : 'Available now';

        setState(() {
          final index = _allListings.indexWhere((l) => l.id == listing.id);
          if (index != -1) {
            _allListings[index] = ListingData(
              id: listing.id,
              title: listing.title,
              type: listing.type,
              address: listing.address,
              price: listing.price,
              status: newStatus,
              statusText: newStatusText,
              amenities: listing.amenities,
              imageUrl: listing.imageUrl,
            );
          }
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(newStatus == 'Paused'
                  ? 'Listing paused'
                  : 'Listing activated'),
              backgroundColor: newStatus == 'Paused'
                  ? const Color(0xFF4B5563)
                  : const Color(0xFF16A34A),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _handleDelete(ListingData listing) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Listing'),
        content: Text('Are you sure you want to delete "${listing.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      final success = await ListingService.deleteListing(listing.id);

      if (!mounted) return;

      if (success) {
        setState(() {
          _allListings.removeWhere((l) => l.id == listing.id);
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Listing deleted')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  void _navigateToEdit(ListingData listing) {
    // Dito mo ia-adjust kung ano mang parameter gamit ng EditPropertyScreen mo
    // Pwedeng EditPropertyScreen(), EditPropertyScreen(id: listing.id), etc.
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditPropertyScreen(propertyData: {
          'id': listing.id,
          'title': listing.title,
          'type': listing.type,
          'address': listing.address,
          'price': listing.price,
          'status': listing.status,
          'amenities': listing.amenities,
        }),
      ),
    );
  }

  void _showMoreOptions(ListingData listing) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading:
                      const Icon(Icons.edit_rounded, color: Color(0xFF2563EB)),
                  title: const Text('Edit Listing'),
                  onTap: () {
                    Navigator.pop(context);
                    _navigateToEdit(listing);
                  },
                ),
                ListTile(
                  leading: Icon(
                    listing.status == 'Paused'
                        ? Icons.play_arrow_rounded
                        : Icons.pause_rounded,
                    color: const Color(0xFF6B7280),
                  ),
                  title: Text(listing.status == 'Paused'
                      ? 'Activate Listing'
                      : 'Pause Listing'),
                  onTap: () {
                    Navigator.pop(context);
                    _handleToggleStatus(listing);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.red),
                  title: const Text('Delete Listing',
                      style: TextStyle(color: Colors.red)),
                  onTap: () {
                    Navigator.pop(context);
                    _handleDelete(listing);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFF3F4F6);
    const textDark = Color(0xFF1F2937);
    const blue = Color(0xFF2563EB);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Manage Listings',
          style: TextStyle(
              color: textDark, fontSize: 20, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.filter_alt_outlined, color: textDark),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: blue,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ListPropertyScreen()),
          );
          if (mounted) {
            _loadListings();
          }
        },
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? _buildErrorView()
                : _buildContent(),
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
            onPressed: _loadListings,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    const blue = Color(0xFF2563EB);
    const textDark = Color(0xFF1F2937);

    return RefreshIndicator(
      onRefresh: _loadListings,
      child: Column(
        children: [
          const SizedBox(height: 10),
          SizedBox(
            height: 46,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final filter = filters[index];
                final isSelected = selectedFilter == filter;
                return GestureDetector(
                  onTap: () => setState(() => selectedFilter = filter),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFDCEAFE)
                          : const Color(0xFFEAECEF),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Text(
                      filter,
                      style: TextStyle(
                        color: isSelected ? blue : textDark,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: _filteredListings.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.home_outlined,
                            size: 64, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        Text(
                          selectedFilter == 'All'
                              ? 'No listings yet'
                              : 'No $selectedFilter listings',
                          style:
                              const TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 20),
                    itemCount: _filteredListings.length,
                    itemBuilder: (context, index) {
                      final data = _filteredListings[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _ListingCard(
                          data: data,
                          onToggleStatus: () => _handleToggleStatus(data),
                          onMoreOptions: () => _showMoreOptions(data),
                          onEdit: () => _navigateToEdit(data),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// =============================================
// LISTING CARD
// =============================================
class _ListingCard extends StatelessWidget {
  final ListingData data;
  final VoidCallback onToggleStatus;
  final VoidCallback onMoreOptions;
  final VoidCallback onEdit;

  const _ListingCard({
    required this.data,
    required this.onToggleStatus,
    required this.onMoreOptions,
    required this.onEdit,
  });

  String _formatCurrency(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }

  @override
  Widget build(BuildContext context) {
    const textDark = Color(0xFF1F2937);
    const textMuted = Color(0xFF6B7280);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          Container(
            height: 138,
            width: double.infinity,
            decoration: data.imageUrl != null
                ? BoxDecoration(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(18)),
                    image: DecorationImage(
                      image: NetworkImage(data.imageUrl!),
                      fit: BoxFit.cover,
                    ),
                  )
                : const BoxDecoration(
                    color: Color(0xFFF8FAFC),
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(18)),
                  ),
            alignment: Alignment.topRight,
            padding: const EdgeInsets.all(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: data.statusColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                data.status,
                style: TextStyle(
                  color: data.statusColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data.title,
                    style: const TextStyle(
                        color: textDark,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(data.type,
                    style: const TextStyle(color: textMuted, fontSize: 14)),
                Text(data.address,
                    style: const TextStyle(color: textMuted, fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 12),
                Text("₱${_formatCurrency(data.price)} /mo",
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800)),
                Text(data.statusText,
                    style: TextStyle(
                        color: data.statusColor, fontWeight: FontWeight.w500)),
                const SizedBox(height: 12),
                if (data.amenities.isNotEmpty)
                  Row(
                    children: data.amenities.map((amenity) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Icon(data.getAmenityIcon(amenity),
                            size: 18, color: const Color(0xFF9CA3AF)),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _ActionButton(
                      icon: Icons.edit_rounded,
                      bgColor: const Color(0xFFE0ECFF),
                      iconColor: const Color(0xFF2563EB),
                      onTap: onEdit,
                    ),
                    const SizedBox(width: 8),
                    _ActionButton(
                      icon: data.status == 'Paused'
                          ? Icons.play_arrow_rounded
                          : Icons.pause_rounded,
                      bgColor: data.status == 'Paused'
                          ? const Color(0xFFDCFCE7)
                          : const Color(0xFFF3F4F6),
                      iconColor: data.status == 'Paused'
                          ? const Color(0xFF16A34A)
                          : const Color(0xFF6B7280),
                      onTap: onToggleStatus,
                    ),
                    const SizedBox(width: 8),
                    _ActionButton(
                      icon: data.action3Icon,
                      bgColor: data.action3Bg,
                      iconColor: data.action3Color,
                      onTap: () {},
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: onMoreOptions,
                      borderRadius: BorderRadius.circular(8),
                      child: const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Icon(Icons.more_vert_rounded,
                            color: Color(0xFF9CA3AF)),
                      ),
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

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color bgColor;
  final Color iconColor;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.bgColor,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
            color: bgColor, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, size: 18, color: iconColor),
      ),
    );
  }
}
