import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'search_results_screen.dart';
import 'wishlist_screen.dart';
import 'messages_screen.dart';
import 'profile_renter_screen.dart';
import '../../services/local_listing_service.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  int _selectedBottomNav = 1;
  final TextEditingController _searchController = TextEditingController();
  final MapController _mapController = MapController();
  static const _manilaCenter = LatLng(14.5995, 120.9842);

    List<ListingItem> _listings = [];
    bool _isLoading = true;
    String? _errorMessage;
    ListingItem? _selectedListing;

    @override
    void initState() {
        super.initState();
        _loadListings();
    }

    @override
    void dispose() {
        _searchController.dispose();
        super.dispose();
    }

  void _performSearch(String query) {
        final trimmed = query.trim();
        if (trimmed.isEmpty) return;
        _loadListings(query: trimmed);
  }

    Future<void> _loadListings({String? query}) async {
        try {
            setState(() {
                _isLoading = true;
                _errorMessage = null;
                _selectedListing = null;
            });

            final listings = await LocalListingService.searchListings(query: query);
            if (query != null && query.trim().isNotEmpty) {
                await LocalListingService.addRecentSearch(query);
            }

            if (!mounted) return;
            setState(() {
                _listings = listings;
                _isLoading = false;
            });

            if (listings.isNotEmpty) {
                final first = listings.first;
                _mapController.move(LatLng(first.latitude, first.longitude), 14.2);
            }
        } catch (e) {
            if (!mounted) return;
            setState(() {
                _errorMessage = e.toString();
                _isLoading = false;
            });
        }
    }

  void _navigateToHome() => Navigator.pop(context);
  void _navigateToWishlist() => Navigator.push(
      context, MaterialPageRoute(builder: (_) => const WishlistScreen()));
  void _navigateToMessages() => Navigator.push(
      context, MaterialPageRoute(builder: (_) => const MessagesScreen()));
  void _navigateToProfile() => Navigator.push(
      context, MaterialPageRoute(builder: (_) => const ProfileRenterScreen()));

  @override
  Widget build(BuildContext context) {
        final showListButtonBottom = _selectedListing == null ? 80.0 : 160.0;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: FlutterMap(
                mapController: _mapController,
                options:
                    MapOptions(initialCenter: _manilaCenter, initialZoom: 14),
                children: [
                  TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.livein.app'),
                                    if (_listings.isNotEmpty)
                                        MarkerLayer(
                                            markers: _listings
                                                    .map(
                                                        (item) => Marker(
                                                            point: LatLng(item.latitude, item.longitude),
                                                            width: 42,
                                                            height: 42,
                                                            alignment: Alignment.center,
                                                            child: GestureDetector(
                                                                onTap: () {
                                                                    setState(() => _selectedListing = item);
                                                                },
                                                                child: Container(
                                                                    decoration: BoxDecoration(
                                                                        color: const Color(0xFF0F172A),
                                                                        borderRadius: BorderRadius.circular(20),
                                                                        boxShadow: const [
                                                                            BoxShadow(
                                                                                color: Color.fromRGBO(0, 0, 0, 0.2),
                                                                                blurRadius: 6,
                                                                            )
                                                                        ],
                                                                    ),
                                                                    padding: const EdgeInsets.symmetric(
                                                                            horizontal: 8, vertical: 6),
                                                                    child: Text(
                                                                        '₱${item.pricePerNight.toStringAsFixed(0)}',
                                                                        style: const TextStyle(
                                                                            color: Colors.white,
                                                                            fontSize: 11,
                                                                            fontWeight: FontWeight.w700,
                                                                        ),
                                                                    ),
                                                                ),
                                                            ),
                                                        ),
                                                    )
                                                    .toList(),
                                        ),
                ],
              ),
            ),
                        if (_isLoading)
                            const Positioned(
                                top: 80,
                                left: 0,
                                right: 0,
                                child: Center(child: CircularProgressIndicator()),
                            )
                        else if (_errorMessage != null)
                            Positioned(
                                top: 80,
                                left: 16,
                                right: 16,
                                child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                        children: [
                                            const Icon(Icons.error_outline, color: Colors.red),
                                            const SizedBox(width: 8),
                                            Expanded(
                                                child: Text(
                                                    _errorMessage ?? 'Failed to load listings',
                                                    style: const TextStyle(color: Colors.red),
                                                ),
                                            ),
                                        ],
                                    ),
                                ),
                            ),
            Positioned(
                top: 10,
                left: 10,
                child: Container(
                    decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: const [
                          BoxShadow(
                              color: Color.fromRGBO(0, 0, 0, 0.15),
                              blurRadius: 6)
                        ]),
                    child: IconButton(
                        icon: const Icon(Icons.arrow_back),
                        onPressed: () => Navigator.pop(context)))),
            Positioned(
                top: 10,
                left: 60,
                right: 10,
                child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: const [
                          BoxShadow(
                              color: Color.fromRGBO(0, 0, 0, 0.1),
                              blurRadius: 8)
                        ]),
                    child: Row(children: [
                      const Icon(Icons.search, color: Colors.grey, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                          child: TextField(
                              controller: _searchController,
                              decoration: const InputDecoration(
                                  hintText: 'Search city or area...',
                                  hintStyle: TextStyle(fontSize: 14),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.zero),
                              onSubmitted: _performSearch))
                    ]))),
            Positioned(
                bottom: showListButtonBottom,
                left: 20,
                right: 20,
                child: ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const SearchResultsScreen())),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F172A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24))),
                    icon: const Icon(Icons.list, size: 18),
                    label: const Text('Show list',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600)))),
                        if (_selectedListing != null)
                            Positioned(
                                bottom: 80,
                                left: 16,
                                right: 16,
                                child: _selectedCard(_selectedListing!),
                            ),
            Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                    height: 65,
                    color: Colors.white,
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _navItem(Icons.home, 0, _navigateToHome),
                          _navItem(Icons.location_on, 1, () {}),
                          _navItem(
                              Icons.favorite_border, 2, _navigateToWishlist),
                          _navItem(Icons.chat_bubble_outline, 3,
                              _navigateToMessages),
                          _navItem(Icons.person_outline, 4, _navigateToProfile),
                        ]))),
          ],
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, int index, VoidCallback onTap) =>
      GestureDetector(
          onTap: onTap,
          child: Icon(icon,
              size: 26,
              color: _selectedBottomNav == index
                  ? const Color(0xFF7EC8E8)
                  : Colors.black87));

    Widget _selectedCard(ListingItem item) {
        return Material(
            elevation: 6,
            borderRadius: BorderRadius.circular(16),
            child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                    children: [
                        Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                                color: const Color(0xFFEAECEF),
                                borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.home_work_rounded,
                                    color: Color(0xFF9CA3AF)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                    Text(item.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                    fontWeight: FontWeight.w700, fontSize: 14)),
                                    const SizedBox(height: 4),
                                    Text(item.location,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                    color: Color(0xFF6B7280), fontSize: 12)),
                                    const SizedBox(height: 4),
                                    Text('₱${item.pricePerNight.toStringAsFixed(0)} / night',
                                            style: const TextStyle(
                                                    fontWeight: FontWeight.w700, fontSize: 13)),
                                ],
                            ),
                        ),
                        OutlinedButton(
                            onPressed: () => _openBookingSheet(item),
                            child: const Text('Book'),
                        ),
                    ],
                ),
            ),
        );
    }

    Future<void> _openBookingSheet(ListingItem item) async {
        DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
        int nights = 1;

        await showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (context) {
                return StatefulBuilder(
                    builder: (context, setModalState) {
                        final total = item.pricePerNight * nights;
                        return Padding(
                            padding: EdgeInsets.only(
                                left: 16,
                                right: 16,
                                top: 16,
                                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                            ),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                    Text(
                                        'Request booking',
                                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(item.title,
                                            style: const TextStyle(
                                                    fontSize: 16, fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 4),
                                    Text(item.location,
                                            style: const TextStyle(color: Color(0xFF6B7280))),
                                    const SizedBox(height: 16),
                                    Row(
                                        children: [
                                            const Icon(Icons.calendar_today, size: 18),
                                            const SizedBox(width: 8),
                                            Text(_formatDate(selectedDate)),
                                            const Spacer(),
                                            TextButton(
                                                onPressed: () async {
                                                    final picked = await showDatePicker(
                                                        context: context,
                                                        initialDate: selectedDate,
                                                        firstDate: DateTime.now(),
                                                        lastDate: DateTime.now().add(
                                                            const Duration(days: 180),
                                                        ),
                                                    );
                                                    if (picked != null) {
                                                        setModalState(() => selectedDate = picked);
                                                    }
                                                },
                                                child: const Text('Change'),
                                            ),
                                        ],
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                        children: [
                                            const Icon(Icons.hotel, size: 18),
                                            const SizedBox(width: 8),
                                            const Text('Nights'),
                                            const Spacer(),
                                            IconButton(
                                                onPressed: nights > 1
                                                        ? () => setModalState(() => nights--)
                                                        : null,
                                                icon: const Icon(Icons.remove_circle_outline),
                                            ),
                                            Text(nights.toString(),
                                                    style: const TextStyle(fontWeight: FontWeight.w600)),
                                            IconButton(
                                                onPressed: nights < 14
                                                        ? () => setModalState(() => nights++)
                                                        : null,
                                                icon: const Icon(Icons.add_circle_outline),
                                            ),
                                        ],
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                        children: [
                                            const Text('Total'),
                                            const Spacer(),
                                            Text(
                                                '₱${total.toStringAsFixed(0)}',
                                                style: const TextStyle(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.w700,
                                                ),
                                            ),
                                        ],
                                    ),
                                    const SizedBox(height: 16),
                                    SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton(
                                            onPressed: () async {
                                                await LocalListingService.createBooking(
                                                    propertyId: item.id,
                                                    title: item.title,
                                                    location: item.location,
                                                    pricePerNight: item.pricePerNight,
                                                    startDate: selectedDate,
                                                    nights: nights,
                                                );
                                                if (!mounted) return;
                                                Navigator.pop(context);
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                    const SnackBar(
                                                        content: Text('Booking request sent'),
                                                        behavior: SnackBarBehavior.floating,
                                                    ),
                                                );
                                            },
                                            child: const Text('Book now'),
                                        ),
                                    ),
                                ],
                            ),
                        );
                    },
                );
            },
        );
    }

    String _formatDate(DateTime date) {
        final month = date.month.toString().padLeft(2, '0');
        final day = date.day.toString().padLeft(2, '0');
        return '${date.year}-$month-$day';
    }
}
