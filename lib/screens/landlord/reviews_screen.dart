import 'package:flutter/material.dart';

class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  // Variable para sa active filter
  String _selectedFilter = 'All';

  // 🔴 DATABASE READY: Walang nang naka-embed na dummy data!
  // Blankong listahan na lang ito. Dito mo ipapasok yung maku-kuha mong data galing Firebase.
  List<Map<String, dynamic>> _reviewsData = [];

  // Pwede mo itong gawing 'true' mamaya kapag nagfe-fetch ka na ng data
  bool _isLoading = false;

  // Logic para ma-filter yung listahan base sa pinindot na button
  List<Map<String, dynamic>> get _filteredReviews {
    if (_selectedFilter == '5 Stars') {
      return _reviewsData.where((review) => review['stars'] == 5).toList();
    } else if (_selectedFilter == 'With Comments') {
      return _reviewsData
          .where((review) =>
              (review['comment'] ?? '').toString().trim().isNotEmpty)
          .toList();
    }
    // Default: 'All'
    return _reviewsData;
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFF3F4F6);
    const primaryStar = Color(0xFFF59E0B);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: const Text(
          'Tenant Reviews',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back_ios, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Overview Header
          Container(
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    // Dynamic mo na rin ito papalitan mamaya kapag may compute logic ka na
                    const Text('0.0',
                        style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87)),
                    Row(
                      children: List.generate(
                          5,
                          (index) => const Icon(
                                Icons.star_border,
                                color: primaryStar,
                                size: 20,
                              )),
                    ),
                    const SizedBox(height: 4),
                    Text('Based on ${_reviewsData.length} reviews',
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
                Container(width: 1, height: 60, color: Colors.grey.shade300),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRatingBar('5', 0.0),
                    _buildRatingBar('4', 0.0),
                    _buildRatingBar('3', 0.0),
                    _buildRatingBar('2', 0.0),
                    _buildRatingBar('1', 0.0),
                  ],
                )
              ],
            ),
          ),

          // Filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildFilterChip('All'),
                const SizedBox(width: 8),
                _buildFilterChip('5 Stars'),
                const SizedBox(width: 8),
                _buildFilterChip('With Comments'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 🔴 DATABASE-READY LISTVIEW
          Expanded(
            child: _isLoading
                ? const Center(
                    child:
                        CircularProgressIndicator()) // Lalabas ito kung naglo-load pa yung data
                : _filteredReviews.isEmpty
                    ? const Center(
                        child: Text(
                          'No reviews yet.',
                          style: TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _filteredReviews.length,
                        itemBuilder: (context, index) {
                          final review = _filteredReviews[index];
                          return _buildReviewItem(
                            review['name'] ?? 'Unknown User',
                            review['property'] ?? 'Unknown Property',
                            review['date'] ?? '',
                            review['stars'] ?? 0,
                            review['comment'] ?? '',
                            review['avatarUrl'] ??
                                'https://via.placeholder.com/150', // Fallback image
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingBar(String star, double percentage) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(star,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          const Icon(Icons.star, color: Color(0xFFF59E0B), size: 12),
          const SizedBox(width: 8),
          Container(
            width: 100,
            height: 6,
            decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(3)),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: percentage,
              child: Container(
                  decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B),
                      borderRadius: BorderRadius.circular(3))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    bool isActive = _selectedFilter == label;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF425E7A) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: isActive ? const Color(0xFF425E7A) : Colors.grey.shade300),
        ),
        child: Text(
          label,
          style: TextStyle(
              color: isActive ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  Widget _buildReviewItem(String name, String property, String date, int stars,
      String comment, String avatarUrl) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(backgroundImage: NetworkImage(avatarUrl)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(property,
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ),
              Text(date,
                  style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(
                5,
                (index) => Icon(
                      index < stars ? Icons.star : Icons.star_border,
                      color: const Color(0xFFF59E0B),
                      size: 16,
                    )),
          ),
          if (comment.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(comment,
                style: const TextStyle(color: Colors.black87, height: 1.4)),
          ],
        ],
      ),
    );
  }
}
