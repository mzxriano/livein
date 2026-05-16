import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/local_landlord_profile_service.dart';
import '../../services/payment_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

// =============================================
// MODEL CLASS
// =============================================
class BookingRequest {
  final String id;
  final String propertyId;
  final String tenantName;
  final String renterId;
  final String renterName;
  final String landlordId;
  final String landlordName;
  final String propertyName;
  final String moveInDate;
  final String timeAgo;
  final double monthlyPrice;
  final int durationMonths;
  final double totalAmount;
  final String message;
  final String status; // 'New', 'Approved', 'Rejected', 'Upcoming'
  final bool isPaid;

  BookingRequest({
    required this.id,
    required this.propertyId,
    required this.tenantName,
    required this.renterId,
    required this.renterName,
    required this.landlordId,
    required this.landlordName,
    required this.propertyName,
    required this.moveInDate,
    required this.timeAgo,
    required this.monthlyPrice,
    required this.durationMonths,
    required this.totalAmount,
    required this.message,
    required this.status,
    required this.isPaid,
  });

  factory BookingRequest.fromJson(Map<String, dynamic> json) {
    return BookingRequest(
      id: json['id'].toString(),
      propertyId: json['property_id']?.toString() ?? '',
      tenantName: json['tenant_name'] ?? '',
      renterId: json['renter_id']?.toString() ?? '',
      renterName: json['renter_name'] ?? '',
      landlordId: json['landlord_id']?.toString() ?? '',
      landlordName: json['landlord_name'] ?? '',
      propertyName: json['property_name'] ?? '',
      moveInDate: json['move_in_date'] ?? '',
      timeAgo: json['time_ago'] ?? '',
      monthlyPrice: (json['monthly_price'] ?? 0).toDouble(),
      durationMonths: json['duration_months'] ?? 0,
      totalAmount: (json['total_amount'] ?? 0).toDouble(),
      message: json['message'] ?? '',
      status: json['status'] ?? 'New',
      isPaid: json['is_paid'] ?? false,
    );
  }

  String get priceInfo {
    return '₱${_formatCurrency(monthlyPrice)}/month • $durationMonths months';
  }

  String _formatCurrency(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }

  Color get statusColor {
    switch (status) {
      case 'New':
        return const Color(0xFF2563EB);
      case 'Approved':
        return const Color(0xFF16A34A);
      case 'Rejected':
        return const Color(0xFFEF4444);
      case 'Upcoming':
        return const Color(0xFFF97316);
      default:
        return const Color(0xFF6B7280);
    }
  }
}

// =============================================
// BOOKING SERVICE — DITO MO IKAKABIT ANG API
// =============================================
class BookingService {
  static const _bookingsKey = 'booking_requests';

  static Future<List<Map<String, dynamic>>> _readBookings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_bookingsKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is List) {
      return decoded.whereType<Map<String, dynamic>>().toList();
    }
    return [];
  }

  static Future<void> _writeBookings(List<Map<String, dynamic>> bookings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_bookingsKey, jsonEncode(bookings));
  }

  static String _mapStatus(String? status) {
    switch (status) {
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      case 'upcoming':
        return 'Upcoming';
      case 'requested':
      default:
        return 'New';
    }
  }

  static String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  static String _timeAgo(DateTime createdAt) {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hr ago';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    final weeks = (diff.inDays / 7).floor();
    return '$weeks wk ago';
  }

  static Future<List<BookingRequest>> fetchBookingRequests() async {
    await Future.delayed(const Duration(milliseconds: 250));
    final bookings = await _readBookings();

    return bookings.map((booking) {
      final startDate = DateTime.tryParse(
            booking['start_date']?.toString() ?? '',
          ) ??
          DateTime.now();
      final createdAt = DateTime.tryParse(
            booking['created_at']?.toString() ?? '',
          ) ??
          DateTime.now();
      final nights = (booking['nights'] as num?)?.toInt() ?? 1;
      final pricePerNight =
          (booking['price_per_night'] as num?)?.toDouble() ?? 0;
      final monthlyPrice = pricePerNight * 30;
      final durationMonths =
          (nights / 30).ceil().clamp(1, 12).toInt();
      final totalAmount =
          (booking['total'] as num?)?.toDouble() ?? monthlyPrice;

      return BookingRequest(
        id: booking['id']?.toString() ?? '',
        propertyId: booking['property_id']?.toString() ?? '',
        tenantName: booking['tenant_name']?.toString() ?? 'New Renter',
        renterId: booking['renter_id']?.toString() ?? '',
        renterName: booking['renter_name']?.toString() ??
            booking['tenant_name']?.toString() ??
            'New Renter',
        landlordId: booking['landlord_id']?.toString() ?? '',
        landlordName: booking['landlord_name']?.toString() ?? '',
        propertyName: booking['title']?.toString() ?? 'Property',
        moveInDate: _formatDate(startDate),
        timeAgo: _timeAgo(createdAt),
        monthlyPrice: monthlyPrice,
        durationMonths: durationMonths,
        totalAmount: totalAmount,
        message: booking['message']?.toString() ??
            'Booking request for ${booking['title'] ?? 'your property'}',
        status: _mapStatus(booking['status']?.toString()),
        isPaid: booking['paid'] == true,
      );
    }).toList();
  }

  static Future<Map<String, dynamic>?> getBookingById(String id) async {
    final bookings = await _readBookings();
    try {
      return bookings.firstWhere(
        (booking) => booking['id']?.toString() == id,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> markBookingPaid(String id) async {
    final bookings = await _readBookings();
    final index = bookings.indexWhere(
      (booking) => booking['id']?.toString() == id,
    );
    if (index == -1) return;

    bookings[index]['paid'] = true;
    await _writeBookings(bookings);
  }

  static Future<bool> acceptBooking(String id) async {
    return _updateBookingStatus(id, 'approved');
  }

  static Future<bool> rejectBooking(String id) async {
    return _updateBookingStatus(id, 'rejected');
  }

  static Future<bool> _updateBookingStatus(String id, String status) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final bookings = await _readBookings();
    final index = bookings.indexWhere(
      (booking) => booking['id']?.toString() == id,
    );
    if (index == -1) return false;

    bookings[index]['status'] = status;
    await _writeBookings(bookings);
    return true;
  }
}

// =============================================
// MAIN BOOKING REQUESTS SCREEN
// =============================================
class BookingRequestsScreen extends StatefulWidget {
  const BookingRequestsScreen({super.key});

  @override
  State<BookingRequestsScreen> createState() => _BookingRequestsScreenState();
}

class _BookingRequestsScreenState extends State<BookingRequestsScreen> {
  String selectedTab = 'New';
  final List<String> tabs = ['New', 'Approved', 'Rejected', 'Upcoming'];

  List<BookingRequest> _allRequests = [];
  bool _isLoading = true;
  String? _errorMessage;
  bool _isActionLoading = false;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final requests = await BookingService.fetchBookingRequests();

      if (mounted) {
        setState(() {
          _allRequests = requests;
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

  List<BookingRequest> get _filteredRequests {
    if (selectedTab == 'New')
      return _allRequests; // Show all by default for 'New'
    return _allRequests.where((r) => r.status == selectedTab).toList();
  }

  Future<void> _handleAccept(BookingRequest request) async {
    setState(() => _isActionLoading = true);

    try {
      final success = await BookingService.acceptBooking(request.id);

      if (!mounted) return;

      if (success) {
        final booking = await BookingService.getBookingById(request.id);
        bool paidStatus = request.isPaid;
        if (booking != null && booking['paid'] != true) {
          final profile = await LocalLandlordProfileService.fetchProfile();
          final landlordId = request.landlordId.isNotEmpty
              ? request.landlordId
              : (FirebaseAuth.instance.currentUser?.uid ?? '');
          final landlordName = request.landlordName.isNotEmpty
              ? request.landlordName
              : (profile['name']?.toString() ?? 'Landlord');
          final renterId = request.renterId;
          final renterName = request.renterName.isNotEmpty
              ? request.renterName
              : request.tenantName;
          final amount = (booking['total'] as num?)?.toDouble() ??
              request.totalAmount;

          final paymentResult = await PaymentService.recordBookingPayment(
            senderId: renterId,
            senderName: renterName,
            receiverId: landlordId,
            receiverName: landlordName,
            propertyId: request.propertyId,
            propertyTitle: request.propertyName,
            amount: amount,
            type: 'rent',
            description: 'Booking payment',
          );

          if (paymentResult['success'] == true) {
            await BookingService.markBookingPaid(request.id);
            paidStatus = true;
          }
        }

        setState(() {
          final index = _allRequests.indexWhere((r) => r.id == request.id);
          if (index != -1) {
            _allRequests[index] = BookingRequest(
              id: request.id,
              propertyId: request.propertyId,
              tenantName: request.tenantName,
              renterId: request.renterId,
              renterName: request.renterName,
              landlordId: request.landlordId,
              landlordName: request.landlordName,
              propertyName: request.propertyName,
              moveInDate: request.moveInDate,
              timeAgo: request.timeAgo,
              monthlyPrice: request.monthlyPrice,
              durationMonths: request.durationMonths,
              totalAmount: request.totalAmount,
              message: request.message,
              status: 'Approved',
              isPaid: paidStatus,
            );
          }
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Booking accepted!'),
            backgroundColor: Color(0xFF16A34A),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isActionLoading = false);
    }
  }

  Future<void> _handleReject(BookingRequest request) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Booking'),
        content: Text(
            'Are you sure you want to reject the booking from ${request.tenantName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Reject'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _isActionLoading = true);

    try {
      final success = await BookingService.rejectBooking(request.id);

      if (!mounted) return;

      if (success) {
        setState(() {
          final index = _allRequests.indexWhere((r) => r.id == request.id);
          if (index != -1) {
            _allRequests[index] = BookingRequest(
              id: request.id,
              propertyId: request.propertyId,
              tenantName: request.tenantName,
              renterId: request.renterId,
              renterName: request.renterName,
              landlordId: request.landlordId,
              landlordName: request.landlordName,
              propertyName: request.propertyName,
              moveInDate: request.moveInDate,
              timeAgo: request.timeAgo,
              monthlyPrice: request.monthlyPrice,
              durationMonths: request.durationMonths,
              totalAmount: request.totalAmount,
              message: request.message,
              status: 'Rejected',
              isPaid: request.isPaid,
            );
          }
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ Booking rejected'),
            backgroundColor: Color(0xFFEF4444),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isActionLoading = false);
    }
  }

  void _handleChat(BookingRequest request) {
    // TODO: Navigate to chat screen
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening chat with ${request.tenantName}...'),
      ),
    );
  }

  void _handleReadMore(BookingRequest request) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Message from ${request.tenantName}'),
        content: Text(request.message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFF3F4F6);
    const textDark = Color(0xFF1F2937);
    const textMuted = Color(0xFF6B7280);
    const blue = Color(0xFF2563EB);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        surfaceTintColor: bgColor,
        elevation: 0,
        titleSpacing: 16,
        title: const Text(
          'Booking Requests',
          style: TextStyle(
            color: textDark,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.tune_rounded,
              color: textDark,
            ),
          ),
          const SizedBox(width: 6),
        ],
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
            onPressed: _loadBookings,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    const textMuted = Color(0xFF6B7280);
    const blue = Color(0xFF2563EB);

    return RefreshIndicator(
      onRefresh: _loadBookings,
      child: Column(
        children: [
          const SizedBox(height: 4),

          /// TABS
          SizedBox(
            height: 48,
            child: Row(
              children: tabs.map((tab) {
                final isSelected = selectedTab == tab;

                // Count for each tab
                int count = 0;
                if (tab == 'New') {
                  count = _allRequests.length;
                } else {
                  count = _allRequests.where((r) => r.status == tab).length;
                }

                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedTab = tab;
                      });
                    },
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: isSelected ? blue : Colors.transparent,
                            width: 2.2,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            tab,
                            style: TextStyle(
                              color: isSelected ? blue : textMuted,
                              fontSize: 14.5,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                          if (count > 0) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? blue.withValues(alpha: 0.15)
                                    : const Color(0xFFE5E7EB),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '$count',
                                style: TextStyle(
                                  color: isSelected ? blue : textMuted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            color: const Color(0xFFEFF4FF),
            child: const Row(
              children: [
                Icon(
                  Icons.info_rounded,
                  size: 18,
                  color: Color(0xFF1D4ED8),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Review and respond to new booking requests',
                    style: TextStyle(
                      color: Color(0xFF1D4ED8),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: _filteredRequests.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.event_busy_outlined,
                            size: 64, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        Text(
                          'No $selectedTab requests',
                          style:
                              const TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.only(top: 8),
                    children: _filteredRequests.map((request) {
                      final index = _filteredRequests.indexOf(request);
                      final isLast = index == _filteredRequests.length - 1;

                      return Column(
                        children: [
                          _BookingRequestCard(
                            request: request,
                            onAccept: () => _handleAccept(request),
                            onReject: () => _handleReject(request),
                            onChat: () => _handleChat(request),
                            onReadMore: () => _handleReadMore(request),
                            isActionLoading: _isActionLoading,
                          ),
                          if (!isLast) const _DividerSpace(),
                        ],
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

// =============================================
// BOOKING REQUEST CARD
// =============================================
class _BookingRequestCard extends StatelessWidget {
  final BookingRequest request;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback onChat;
  final VoidCallback onReadMore;
  final bool isActionLoading;

  const _BookingRequestCard({
    required this.request,
    required this.onAccept,
    required this.onReject,
    required this.onChat,
    required this.onReadMore,
    required this.isActionLoading,
  });

  @override
  Widget build(BuildContext context) {
    const textDark = Color(0xFF1F2937);
    const textMuted = Color(0xFF6B7280);
    const blue = Color(0xFF2563EB);

    final bool showActions = request.status == 'New';

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// HEADER
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  request.tenantName,
                  style: const TextStyle(
                    color: textDark,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: request.statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  request.status,
                  style: TextStyle(
                    color: request.statusColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            request.propertyName,
            style: const TextStyle(
              color: textMuted,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 14),

          /// DETAILS
          _DetailRow(
            icon: Icons.calendar_today_rounded,
            text: 'Move-in: ${request.moveInDate}',
            boldPart: request.moveInDate,
          ),
          const SizedBox(height: 8),
          _DetailRow(
            icon: Icons.access_time_filled_rounded,
            text: request.timeAgo,
          ),
          const SizedBox(height: 8),
          _DetailRow(
            icon: Icons.attach_money_rounded,
            text: request.priceInfo,
          ),

          const SizedBox(height: 14),

          /// MESSAGE BOX
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  request.message,
                  style: const TextStyle(
                    color: Color(0xFF4B5563),
                    fontSize: 14,
                    height: 1.45,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: onReadMore,
                  child: const Text(
                    'Read more',
                    style: TextStyle(
                      color: Color(0xFF2563EB),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          /// ACTION BUTTONS (only for New requests)
          if (showActions) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: ElevatedButton(
                      onPressed: isActionLoading ? null : onAccept,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: blue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: isActionLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Accept',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: ElevatedButton(
                      onPressed: isActionLoading ? null : onReject,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE5E7EB),
                        foregroundColor: const Color(0xFF374151),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Reject',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 56,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: isActionLoading ? null : onChat,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE5E7EB),
                      foregroundColor: const Color(0xFF374151),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    child: const Icon(
                      Icons.chat_bubble_rounded,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// =============================================
// DETAIL ROW
// =============================================
class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final String? boldPart;

  const _DetailRow({
    required this.icon,
    required this.text,
    this.boldPart,
  });

  @override
  Widget build(BuildContext context) {
    const textMuted = Color(0xFF6B7280);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(width: 1),
        Icon(
          icon,
          size: 16,
          color: const Color(0xFF9CA3AF),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: boldPart == null
              ? Text(
                  text,
                  style: const TextStyle(
                    color: textMuted,
                    fontSize: 14,
                  ),
                )
              : RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      color: textMuted,
                      fontSize: 14,
                    ),
                    children: [
                      const TextSpan(text: 'Move-in: '),
                      TextSpan(
                        text: boldPart,
                        style: const TextStyle(
                          color: Color(0xFF374151),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

// =============================================
// DIVIDER
// =============================================
class _DividerSpace extends StatelessWidget {
  const _DividerSpace();

  @override
  Widget build(BuildContext context) {
    return const Divider(
      height: 1,
      thickness: 8,
      color: Color(0xFFE5E7EB),
    );
  }
}
