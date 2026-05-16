import 'package:flutter/material.dart';
import '../../services/local_listing_service.dart';

// =============================================
// MODEL CLASS
// =============================================
class SearchResult {
  final String id;
  final String imageUrl;
  final String title;
  final String location;
  final double price;
  final String distance;
  final double rating;
  final List<String> features;
  final bool isFavorite;

  SearchResult({
    required this.id,
    required this.imageUrl,
    required this.title,
    required this.location,
    required this.price,
    required this.distance,
    required this.rating,
    required this.features,
    required this.isFavorite,
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    return SearchResult(
      id: json['id'].toString(),
      imageUrl: json['image_url'] ?? '',
      title: json['title'] ?? '',
      location: json['location'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      distance: json['distance'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      features: List<String>.from(json['features'] ?? []),
      isFavorite: json['is_favorite'] ?? false,
    );
  }

  String get formattedPrice {
    final formatted = price.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
    return '₱$formatted/month';
  }

  String get featuresText => features.join(' • ');
}

// =============================================
// SEARCH SERVICE — DITO MO IKAKABIT SA FIREBASE
// =============================================
class SearchService {
  static Future<List<SearchResult>> searchProperties(String query) async {
    final listings = await LocalListingService.searchListings(query: query);
    final favorites = await LocalListingService.getFavoriteIds();
    await LocalListingService.addRecentSearch(query);

    return listings
        .map((item) => SearchResult(
              id: item.id,
              imageUrl: item.imageUrl,
              title: item.title,
              location: item.location,
              price: item.pricePerNight,
              distance: item.distanceLabel,
              rating: item.rating,
              features: item.features,
              isFavorite: favorites.contains(item.id),
            ))
        .toList();
  }

  static Future<bool> toggleFavorite(
      String propertyId, bool currentState) async {
    return LocalListingService.toggleFavorite(propertyId, currentState);
  }
}

// =============================================
// MAIN SEARCH RESULTS SCREEN
// =============================================
class SearchResultsScreen extends StatefulWidget {
  final String searchQuery;

  const SearchResultsScreen({
    super.key,
    this.searchQuery = '',
  });

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  List<SearchResult> _results = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadResults();
  }

  Future<void> _loadResults() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final results = await SearchService.searchProperties(widget.searchQuery);

      if (mounted) {
        setState(() {
          _results = results;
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

  Future<void> _handleToggleFavorite(SearchResult result, int index) async {
    setState(() {
      _results[index] = SearchResult(
        id: result.id,
        imageUrl: result.imageUrl,
        title: result.title,
        location: result.location,
        price: result.price,
        distance: result.distance,
        rating: result.rating,
        features: result.features,
        isFavorite: !result.isFavorite,
      );
    });

    try {
      final success = await SearchService.toggleFavorite(
        result.id,
        result.isFavorite,
      );

      if (!mounted) return;

      if (!success) {
        setState(() {
          _results[index] = SearchResult(
            id: result.id,
            imageUrl: result.imageUrl,
            title: result.title,
            location: result.location,
            price: result.price,
            distance: result.distance,
            rating: result.rating,
            features: result.features,
            isFavorite: result.isFavorite,
          );
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result.isFavorite ? 'Removed from wishlist' : 'Added to wishlist',
            ),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _results[index] = SearchResult(
            id: result.id,
            imageUrl: result.imageUrl,
            title: result.title,
            location: result.location,
            price: result.price,
            distance: result.distance,
            rating: result.rating,
            features: result.features,
            isFavorite: result.isFavorite,
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFF3F4F6);
    const textDark = Color(0xFF1F2937);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        surfaceTintColor: bgColor,
        elevation: 0,
        title: Text(
          widget.searchQuery.isEmpty
              ? 'Search Results'
              : 'Results for "${widget.searchQuery}"',
          style: const TextStyle(
            color: textDark,
            fontWeight: FontWeight.w700,
          ),
        ),
        iconTheme: const IconThemeData(color: textDark),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? _buildErrorView()
                : _results.isEmpty
                    ? _buildEmptyView()
                    : RefreshIndicator(
                        onRefresh: _loadResults,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(14, 6, 14, 16),
                          itemCount: _results.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final result = _results[index];
                            return _ResultCard(
                              imageUrl: result.imageUrl,
                              title: result.title,
                              location: result.location,
                              price: result.formattedPrice,
                              distance: result.distance,
                              rating: result.rating.toStringAsFixed(1),
                              features: result.featuresText,
                              isFavorite: result.isFavorite,
                              onToggleFavorite: () =>
                                  _handleToggleFavorite(result, index),
                              onBook: () => _openBookingSheet(result),
                            );
                          },
                        ),
                      ),
      ),
    );
  }

  Future<void> _openBookingSheet(SearchResult result) async {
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
            final total = result.price * nights;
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
                  Text(result.title,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                  if (result.location.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(result.location,
                          style: const TextStyle(color: Color(0xFF6B7280))),
                    ),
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
                          propertyId: result.id,
                          title: result.title,
                          location: result.location,
                          pricePerNight: result.price,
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

  Widget _buildErrorView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 70, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            _errorMessage ?? 'Something went wrong',
            style: const TextStyle(color: Colors.red),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _loadResults,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.search_off_rounded,
              size: 70,
              color: Color(0xFF94A3B8),
            ),
            const SizedBox(height: 16),
            const Text(
              'No results found',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.searchQuery.isEmpty
                  ? 'Try searching for a place.'
                  : 'No matches for "${widget.searchQuery}".',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF6B7280),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================
// RESULT CARD
// =============================================
class _ResultCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String location;
  final String price;
  final String distance;
  final String rating;
  final String features;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onBook;

  const _ResultCard({
    required this.imageUrl,
    required this.title,
    required this.location,
    required this.price,
    required this.distance,
    required this.rating,
    required this.features,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 108,
              height: 108,
              child: imageUrl.isNotEmpty
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: const Color(0xFFEAECEF),
                          child: const Icon(
                            Icons.home_work_rounded,
                            size: 34,
                            color: Color(0xFF94A3B8),
                          ),
                        );
                      },
                    )
                  : Container(
                      color: const Color(0xFFEAECEF),
                      child: const Icon(
                        Icons.home_work_rounded,
                        size: 34,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: onToggleFavorite,
                      child: Icon(
                        isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border_rounded,
                        color:
                            isFavorite ? Colors.red : const Color(0xFF9CA3AF),
                        size: 22,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  price,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  distance,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF6B7280),
                  ),
                ),
                if (location.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      location,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF6B7280),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: Color(0xFFFACC15),
                      size: 17,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      rating,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: Color(0xFF1F2937),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        features,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton(
                    onPressed: onBook,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Book'),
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
