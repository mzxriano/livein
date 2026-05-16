import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ListingItem {
  final String id;
  final String title;
  final String location;
  final String propertyType;
  final double pricePerNight;
  final int bedrooms;
  final double rating;
  final double latitude;
  final double longitude;
  final List<String> features;
  final String imageUrl;
  final String distanceLabel;
  final String landlordId;
  final String landlordName;

  const ListingItem({
    required this.id,
    required this.title,
    required this.location,
    required this.propertyType,
    required this.pricePerNight,
    required this.bedrooms,
    required this.rating,
    required this.latitude,
    required this.longitude,
    required this.features,
    required this.imageUrl,
    required this.distanceLabel,
    this.landlordId = '',
    this.landlordName = '',
  });

  factory ListingItem.fromMap(Map<String, dynamic> data) {
    return ListingItem(
      id: data['id']?.toString() ?? '',
      title: data['title'] ?? '',
      location: data['location'] ?? '',
      propertyType: data['property_type'] ?? 'Apartment',
      pricePerNight: (data['price_per_night'] ?? 0).toDouble(),
      bedrooms: (data['bedrooms'] ?? 1).toInt(),
      rating: (data['rating'] ?? 0).toDouble(),
      latitude: (data['latitude'] ?? 0).toDouble(),
      longitude: (data['longitude'] ?? 0).toDouble(),
      features: List<String>.from(data['features'] ?? data['amenities'] ?? []),
      imageUrl: data['image_url'] ?? '',
      distanceLabel: data['distance_label'] ?? 'Nearby',
      landlordId: data['landlord_id'] ?? '',
      landlordName: data['landlord_name'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'location': location,
      'property_type': propertyType,
      'price_per_night': pricePerNight,
      'bedrooms': bedrooms,
      'rating': rating,
      'latitude': latitude,
      'longitude': longitude,
      'features': features,
      'amenities': features,
      'image_url': imageUrl,
      'distance_label': distanceLabel,
      'landlord_id': landlordId,
      'landlord_name': landlordName,
    };
  }
}

class LocalListingService {
  static const _favoritesKey = 'favorite_listing_ids';
  static const _recentSearchesKey = 'recent_searches';
  static const _bookingsKey = 'booking_requests';
  static const _listingsKey = 'landlord_listings';

  static const List<ListingItem> _seedListings = [
    ListingItem(
      id: 'lv-001',
      title: 'San Andres Studio Loft',
      location: 'Malate, Manila',
      propertyType: 'Studio',
      pricePerNight: 950,
      bedrooms: 1,
      rating: 4.6,
      latitude: 14.5653,
      longitude: 120.9903,
      features: ['Wi-Fi', 'AC', 'Near LRT'],
      imageUrl: '',
      distanceLabel: '1.2 km away',
      landlordName: 'LiveIn Host',
    ),
    ListingItem(
      id: 'lv-002',
      title: 'Taft Avenue Dorm',
      location: 'Ermita, Manila',
      propertyType: 'Dorm',
      pricePerNight: 520,
      bedrooms: 1,
      rating: 4.3,
      latitude: 14.5826,
      longitude: 120.9840,
      features: ['Shared Kitchen', 'Laundry', 'Security'],
      imageUrl: '',
      distanceLabel: '2.0 km away',
      landlordName: 'LiveIn Host',
    ),
    ListingItem(
      id: 'lv-003',
      title: 'Roxas Blvd Bay View',
      location: 'Roxas Blvd, Manila',
      propertyType: 'Apartment',
      pricePerNight: 1400,
      bedrooms: 2,
      rating: 4.8,
      latitude: 14.5748,
      longitude: 120.9847,
      features: ['Bay View', 'Gym', 'Parking'],
      imageUrl: '',
      distanceLabel: '2.8 km away',
      landlordName: 'LiveIn Host',
    ),
    ListingItem(
      id: 'lv-004',
      title: 'España Budget Room',
      location: 'Sampaloc, Manila',
      propertyType: 'Dorm',
      pricePerNight: 450,
      bedrooms: 1,
      rating: 4.1,
      latitude: 14.6042,
      longitude: 120.9890,
      features: ['Study Area', 'Wi-Fi', 'CCTV'],
      imageUrl: '',
      distanceLabel: '3.4 km away',
      landlordName: 'LiveIn Host',
    ),
    ListingItem(
      id: 'lv-005',
      title: 'Legarda City Studio',
      location: 'Legarda, Manila',
      propertyType: 'Studio',
      pricePerNight: 880,
      bedrooms: 1,
      rating: 4.5,
      latitude: 14.6033,
      longitude: 120.9925,
      features: ['Near LRT', 'AC', 'Pet Friendly'],
      imageUrl: '',
      distanceLabel: '3.9 km away',
      landlordName: 'LiveIn Host',
    ),
    ListingItem(
      id: 'lv-006',
      title: 'UN Avenue Apartment',
      location: 'Paco, Manila',
      propertyType: 'Apartment',
      pricePerNight: 1250,
      bedrooms: 2,
      rating: 4.4,
      latitude: 14.5814,
      longitude: 120.9942,
      features: ['Balcony', 'Laundry', 'Parking'],
      imageUrl: '',
      distanceLabel: '1.9 km away',
      landlordName: 'LiveIn Host',
    ),
    ListingItem(
      id: 'lv-007',
      title: 'Quiapo Heritage Room',
      location: 'Quiapo, Manila',
      propertyType: 'Dorm',
      pricePerNight: 480,
      bedrooms: 1,
      rating: 4.0,
      latitude: 14.6005,
      longitude: 120.9822,
      features: ['Shared Lounge', 'Wi-Fi', 'Cafe Nearby'],
      imageUrl: '',
      distanceLabel: '2.6 km away',
      landlordName: 'LiveIn Host',
    ),
    ListingItem(
      id: 'lv-008',
      title: 'Intramuros Garden Flat',
      location: 'Intramuros, Manila',
      propertyType: 'Apartment',
      pricePerNight: 1350,
      bedrooms: 2,
      rating: 4.7,
      latitude: 14.5896,
      longitude: 120.9737,
      features: ['Historic View', 'Quiet Area', 'Security'],
      imageUrl: '',
      distanceLabel: '2.3 km away',
      landlordName: 'LiveIn Host',
    ),
  ];

  static Future<List<Map<String, dynamic>>> _readListings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_listingsKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is List) {
      return decoded.whereType<Map<String, dynamic>>().toList();
    }
    return [];
  }

  static Future<void> _writeListings(List<Map<String, dynamic>> listings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_listingsKey, jsonEncode(listings));
  }

  static Future<void> addListing({
    required String title,
    required String location,
    required String propertyType,
    required double pricePerNight,
    required int bedrooms,
    required double latitude,
    required double longitude,
    required List<String> features,
    String imageUrl = '',
    String landlordId = '',
    String landlordName = '',
    String status = 'Available',
    String statusText = 'Available now',
  }) async {
    final listingId = 'll-${DateTime.now().millisecondsSinceEpoch}';
    final listing = ListingItem(
      id: listingId,
      title: title,
      location: location,
      propertyType: propertyType,
      pricePerNight: pricePerNight,
      bedrooms: bedrooms,
      rating: 0,
      latitude: latitude,
      longitude: longitude,
      features: features,
      imageUrl: imageUrl,
      distanceLabel: 'New listing',
      landlordId: landlordId,
      landlordName: landlordName,
    );

    final listings = await _readListings();
    final listingMap = listing.toMap();
    listingMap['status'] = status;
    listingMap['status_text'] = statusText;
    listings.insert(0, listingMap);
    await _writeListings(listings);
  }

  static Future<List<Map<String, dynamic>>> getLandlordListings({
    String? landlordId,
  }) async {
    final listings = await _readListings();
    if (landlordId == null || landlordId.isEmpty) return listings;
    return listings
        .where((listing) => listing['landlord_id'] == landlordId)
        .toList();
  }

  static Future<bool> updateListingStatus(
    String id,
    String status,
  ) async {
    final listings = await _readListings();
    final index = listings.indexWhere(
      (listing) => listing['id']?.toString() == id,
    );
    if (index == -1) return false;

    listings[index]['status'] = status;
    listings[index]['status_text'] =
        status == 'Paused' ? 'Listing paused' : 'Available now';
    await _writeListings(listings);
    return true;
  }

  static Future<bool> deleteListing(String id) async {
    final listings = await _readListings();
    final updated = listings
        .where((listing) => listing['id']?.toString() != id)
        .toList();
    if (updated.length == listings.length) return false;
    await _writeListings(updated);
    return true;
  }

  static Future<List<ListingItem>> _getAllListings() async {
    final stored = await _readListings();
    final storedListings = stored.map(ListingItem.fromMap).toList();
    return [...storedListings, ..._seedListings];
  }

  static Future<ListingItem?> getListingById(String id) async {
    final listings = await _getAllListings();
    try {
      return listings.firstWhere((item) => item.id == id);
    } catch (_) {
      return null;
    }
  }

  static Future<List<ListingItem>> searchListings({
    String? query,
    String? sortBy,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final normalized = query?.trim().toLowerCase();
    final allListings = await _getAllListings();
    Iterable<ListingItem> results = allListings;

    if (normalized != null && normalized.isNotEmpty) {
      results = results.where((item) {
        return item.title.toLowerCase().contains(normalized) ||
            item.location.toLowerCase().contains(normalized) ||
            item.propertyType.toLowerCase().contains(normalized);
      });
    }

    final sorted = results.toList();
    switch (sortBy) {
      case 'Price':
      case 'Lowest price':
        sorted.sort((a, b) => a.pricePerNight.compareTo(b.pricePerNight));
        break;
      case 'Rooms':
        sorted.sort((a, b) => b.bedrooms.compareTo(a.bedrooms));
        break;
      case 'Distance':
        sorted.sort((a, b) => a.distanceLabel.compareTo(b.distanceLabel));
        break;
      default:
        break;
    }

    return sorted;
  }

  static Future<List<ListingItem>> nearbyListings({int limit = 5}) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final allListings = await _getAllListings();
    return allListings.take(limit).toList();
  }

  static Future<Set<String>> getFavoriteIds() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_favoritesKey) ?? <String>[];
    return ids.toSet();
  }

  static Future<bool> toggleFavorite(String id, bool currentState) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_favoritesKey) ?? <String>[];
    final updated = ids.toSet();

    if (currentState) {
      updated.remove(id);
    } else {
      updated.add(id);
    }

    return prefs.setStringList(_favoritesKey, updated.toList());
  }

  static Future<List<String>> getRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_recentSearchesKey) ?? <String>[];
  }

  static Future<void> addRecentSearch(String query) async {
    final normalized = query.trim();
    if (normalized.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList(_recentSearchesKey) ?? <String>[];
    final updated = [normalized, ...existing.where((q) => q != normalized)];

    if (updated.length > 8) {
      updated.removeRange(8, updated.length);
    }

    await prefs.setStringList(_recentSearchesKey, updated);
  }

  static Future<String> createBooking({
    required String propertyId,
    required String title,
    required String location,
    required double pricePerNight,
    required DateTime startDate,
    required int nights,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final bookingId = 'bk-${DateTime.now().millisecondsSinceEpoch}';
    final total = pricePerNight * nights;
    final listing = await getListingById(propertyId);
    final currentUser = FirebaseAuth.instance.currentUser;
    final renterName = currentUser?.displayName ?? 'New Renter';

    final booking = {
      'id': bookingId,
      'property_id': propertyId,
      'title': title,
      'location': location,
      'price_per_night': pricePerNight,
      'nights': nights,
      'total': total,
      'start_date': startDate.toIso8601String(),
      'status': 'requested',
      'tenant_name': renterName,
      'renter_id': currentUser?.uid ?? '',
      'renter_name': renterName,
      'landlord_id': listing?.landlordId ?? '',
      'landlord_name': listing?.landlordName ?? '',
      'message': 'Hi! I would like to book this place.',
      'paid': false,
      'created_at': DateTime.now().toIso8601String(),
    };

    final raw = prefs.getString(_bookingsKey);
    final List<dynamic> decoded = raw != null ? jsonDecode(raw) : [];
    decoded.insert(0, booking);

    await prefs.setString(_bookingsKey, jsonEncode(decoded));
    return bookingId;
  }
}
