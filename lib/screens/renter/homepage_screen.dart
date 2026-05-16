import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../services/auth_services.dart';
import 'find_place_screen.dart';
import 'map_screen.dart';
import 'search_results_screen.dart';
import 'wishlist_screen.dart';
import 'messages_screen.dart';
import 'profile_renter_screen.dart';
import '../../services/local_listing_service.dart';

class NearbyPlace {
  final String name;
  final String type;
  final double latitude;
  final double longitude;
  final String? imageUrl;

  NearbyPlace({
    required this.name,
    required this.type,
    required this.latitude,
    required this.longitude,
    this.imageUrl,
  });

  factory NearbyPlace.fromJson(Map<String, dynamic> json) {
    return NearbyPlace(
      name: json['display_name']?.toString().split(',').first ?? 'Unknown',
      type: json['type'] ?? 'Place',
      latitude: double.tryParse(json['lat']?.toString() ?? '0') ?? 0,
      longitude: double.tryParse(json['lon']?.toString() ?? '0') ?? 0,
      imageUrl: json['image_url'],
    );
  }
}

class UserService {
  static Future<Map<String, String>> fetchUserInfo() async {
    await Future.delayed(const Duration(milliseconds: 300));
    final user = AuthService.currentUser;
    if (user != null) {
      return {
        'fullName': user.displayName ?? user.email?.split('@')[0] ?? 'User',
        'avatarUrl': user.photoURL ?? '',
        'email': user.email ?? ''
      };
    }
    return {'fullName': 'Guest', 'avatarUrl': '', 'email': ''};
  }
}

class OpenStreetMapService {
  static const String _baseUrl = 'https://nominatim.openstreetmap.org';

  static Future<List<NearbyPlace>> fetchNearbyPlaces({
    double latitude = 14.5995,
    double longitude = 120.9842,
    int radius = 5000,
  }) async {
    try {
      final response = await http.get(
        Uri.parse(
            '$_baseUrl/search?q=apartment|dormitory|condo&format=json&limit=10&lat=$latitude&lon=$longitude&radius=$radius'),
        headers: {'User-Agent': 'LiveInApp/1.0'},
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => NearbyPlace.fromJson(json)).toList();
      }
    } catch (e) {
      // Error fetching places
    }
    return [];
  }
}

class HomepageScreen extends StatefulWidget {
  const HomepageScreen({super.key});

  @override
  State<HomepageScreen> createState() => _HomepageScreenState();
}

class _HomepageScreenState extends State<HomepageScreen> {
  int _selectedBottomNav = 0;
  String _selectedCategory = 'Dorm';
  String _userName = 'Guest';
  String _avatarUrl = '';
  String _userEmail = '';

  final List<String> _categories = ['Dorm', 'Apartment', 'Studio'];
  final TextEditingController _searchController = TextEditingController();

  List<NearbyPlace> _nearbyPlaces = [];
  bool _isLoadingPlaces = true;
  String? _placesError;

  static const _manilaCenter = LatLng(14.5995, 120.9842);

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
    _loadNearbyPlaces();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUserInfo() async {
    try {
      final info = await UserService.fetchUserInfo();
      if (mounted) {
        setState(() {
          _userName = info['fullName'] ?? 'Guest';
          _avatarUrl = info['avatarUrl'] ?? '';
          _userEmail = info['email'] ?? '';
        });
      }
    } catch (e) {
      // Error loading user
    }
  }

  Future<void> _loadNearbyPlaces() async {
    try {
      setState(() {
        _isLoadingPlaces = true;
        _placesError = null;
      });
      var places = await OpenStreetMapService.fetchNearbyPlaces();
      if (places.isEmpty) {
        final listings = await LocalListingService.nearbyListings(limit: 6);
        places = listings
            .map(
              (item) => NearbyPlace(
                name: item.title,
                type: item.propertyType,
                latitude: item.latitude,
                longitude: item.longitude,
                imageUrl: item.imageUrl,
              ),
            )
            .toList();
      }
      if (mounted) {
        setState(() {
          _nearbyPlaces = places;
          _isLoadingPlaces = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _placesError = e.toString();
          _isLoadingPlaces = false;
        });
      }
    }
  }

  void _performSearch() {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;
    LocalListingService.addRecentSearch(query);
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => SearchResultsScreen(searchQuery: query)));
  }

  void _openFindPlace({String? category}) {
    final query = category ?? _searchController.text.trim();
    if (query.isNotEmpty) {
      LocalListingService.addRecentSearch(query);
    }
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => FindPlaceScreen(
                initialQuery: query)));
  }

  void _openMap() {
    setState(() => _selectedBottomNav = 1);
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => const MapScreen()));
  }

  void _openWishlist() {
    setState(() => _selectedBottomNav = 2);
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => const WishlistScreen()));
  }

  void _openMessages() {
    setState(() => _selectedBottomNav = 3);
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => const MessagesScreen()));
  }

  void _openProfile() {
    setState(() => _selectedBottomNav = 4);
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => const ProfileRenterScreen()));
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFD7F1F7);
    const chipSelected = Color(0xFFBCE4EF);
    const chipUnselected = Color(0xFFCDEBF3);
    const textDark = Color(0xFF1F2937);
    const primaryBlue = Color(0xFF7EC8E8);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadNearbyPlaces,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  children: [
                    Row(children: [
                      GestureDetector(
                          onTap: _openProfile,
                          child: CircleAvatar(
                              radius: 18,
                              backgroundColor: Colors.grey.shade300,
                              backgroundImage: _avatarUrl.isNotEmpty
                                  ? NetworkImage(_avatarUrl)
                                  : null,
                              child: _avatarUrl.isEmpty
                                  ? const Icon(Icons.person,
                                      color: Colors.black54, size: 20)
                                  : null)),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text(_userEmail.isNotEmpty ? _userEmail : 'Hi, $_userName!',
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: textDark))),
                      GestureDetector(
                          onTap: _openMessages,
                          child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12)),
                              child: const Icon(Icons.chat_bubble_outline,
                                  color: textDark, size: 24))),
                    ]),
                    const SizedBox(height: 14),
                    Container(
                        height: 56,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(18)),
                        child: Row(children: [
                          const Icon(Icons.search),
                          const SizedBox(width: 10),
                          Expanded(
                              child: TextField(
                                  controller: _searchController,
                                  textInputAction: TextInputAction.search,
                                  onSubmitted: (_) => _performSearch(),
                                  decoration: const InputDecoration(
                                      hintText: 'Where do you want to stay?',
                                      border: InputBorder.none))),
                        ])),
                    const SizedBox(height: 12),
                    Row(
                        children: _categories.map((category) {
                      final isSelected = _selectedCategory == category;
                      return Expanded(
                          child: Padding(
                              padding: EdgeInsets.only(
                                  right: category != _categories.last ? 10 : 0),
                              child: GestureDetector(
                                  onTap: () {
                                    setState(
                                        () => _selectedCategory = category);
                                    _openFindPlace(category: category);
                                  },
                                  child: Container(
                                      height: 38,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                          color: isSelected
                                              ? chipSelected
                                              : chipUnselected,
                                          borderRadius:
                                              BorderRadius.circular(20)),
                                      child: Text(category,
                                          style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500))))));
                    }).toList()),
                    const SizedBox(height: 18),

                    // LIVE MAP PREVIEW
                    GestureDetector(
                      onTap: _openMap,
                      child: Container(
                        height: 160,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                                color: primaryBlue.withValues(alpha: 0.3),
                                width: 2)),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(17),
                          child: Stack(
                            children: [
                              FlutterMap(
                                options: MapOptions(
                                    initialCenter: _manilaCenter,
                                    initialZoom: 13,
                                    interactionOptions:
                                        const InteractionOptions(
                                            flags: InteractiveFlag.none)),
                                children: [
                                  TileLayer(
                                      urlTemplate:
                                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                      userAgentPackageName: 'com.livein.app'),
                                ],
                              ),
                              Positioned.fill(
                                  child: Container(
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(17),
                                          gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                Colors.transparent,
                                                Colors.black
                                                    .withValues(alpha: 0.5)
                                              ])))),
                              Positioned(
                                  bottom: 12,
                                  left: 16,
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Row(children: [
                                          Icon(Icons.map_rounded,
                                              color: Colors.white, size: 20),
                                          SizedBox(width: 6),
                                          Text('Explore Map',
                                              style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.white))
                                        ]),
                                        const SizedBox(height: 4),
                                        Text(
                                            '${_nearbyPlaces.length} places nearby',
                                            style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.white70)),
                                      ])),
                              Positioned(
                                  top: 12,
                                  right: 12,
                                  child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                          color: primaryBlue,
                                          borderRadius:
                                              BorderRadius.circular(12)),
                                      child: const Text('LIVE',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800)))),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Nearby Places',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: textDark)),
                          TextButton(
                              onPressed: () => _openFindPlace(),
                              child: const Text('View All',
                                  style: TextStyle(
                                      color: primaryBlue,
                                      fontWeight: FontWeight.w600))),
                        ]),
                    const SizedBox(height: 10),

                    if (_isLoadingPlaces)
                      const Center(
                          child: Padding(
                              padding: EdgeInsets.all(20),
                              child: CircularProgressIndicator()))
                    else if (_placesError != null)
                      Center(
                          child: Column(children: [
                        const Icon(Icons.error_outline, color: Colors.red),
                        const SizedBox(height: 8),
                        Text(_placesError!,
                            style: const TextStyle(
                                color: Colors.red, fontSize: 12)),
                        const SizedBox(height: 8),
                        TextButton(
                            onPressed: _loadNearbyPlaces,
                            child: const Text('Retry')),
                      ]))
                    else if (_nearbyPlaces.isEmpty)
                      const Center(
                          child: Padding(
                              padding: EdgeInsets.all(20),
                              child: Text('No places found nearby',
                                  style: TextStyle(color: Colors.grey))))
                    else
                      ..._nearbyPlaces.take(5).map((place) => Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12)),
                            child: Row(children: [
                              Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                      color:
                                          primaryBlue.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(10)),
                                  child: const Icon(Icons.location_on,
                                      color: primaryBlue)),
                              const SizedBox(width: 12),
                              Expanded(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                    Text(place.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis),
                                    const SizedBox(height: 2),
                                    Text(place.type,
                                        style: const TextStyle(
                                            color: Colors.grey, fontSize: 12)),
                                  ])),
                              IconButton(
                                  icon: const Icon(Icons.arrow_forward_ios,
                                      size: 16, color: Colors.grey),
                                  onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) => SearchResultsScreen(
                                              searchQuery: place.name)))),
                            ]),
                          )),
                  ],
                ),
              ),
            ),
            Container(
                height: 70,
                color: Colors.white,
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _navItem(Icons.home, 0,
                          () => setState(() => _selectedBottomNav = 0)),
                      _navItem(Icons.location_on, 1, _openMap),
                      _navItem(Icons.favorite_border, 2, _openWishlist),
                      _navItem(Icons.chat_bubble_outline, 3, _openMessages),
                      _navItem(Icons.person_outline, 4, _openProfile),
                    ])),
          ],
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, int index, VoidCallback onTap) {
    final isSelected = _selectedBottomNav == index;
    return GestureDetector(
        onTap: onTap,
        child: Icon(icon,
            size: 28,
            color: isSelected ? const Color(0xFF7EC8E8) : Colors.black));
  }
}
