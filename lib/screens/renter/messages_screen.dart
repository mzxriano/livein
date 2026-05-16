import 'package:flutter/material.dart';
import 'conversation_screen.dart';
import 'homepage_screen.dart';
import 'map_screen.dart';
import 'wishlist_screen.dart';
import 'profile_renter_screen.dart';
import '../../services/local_chat_service.dart';

// =============================================
// MODEL CLASS
// =============================================
class MessageThread {
  final String threadId;
  final String tenantName;
  final String propertyName;
  final String lastMessage;
  final String timeAgo;
  final String avatarUrl;
  final String status; // 'Inquiry', 'Booking Request', 'Approved', 'Move-In'
  final int unreadCount;

  MessageThread({
    required this.threadId,
    required this.tenantName,
    required this.propertyName,
    required this.lastMessage,
    required this.timeAgo,
    required this.avatarUrl,
    required this.status,
    required this.unreadCount,
  });

  factory MessageThread.fromJson(Map<String, dynamic> json) {
    return MessageThread(
      threadId: json['thread_id'].toString(),
      tenantName: json['tenant_name'] ?? '',
      propertyName: json['property_name'] ?? '',
      lastMessage: json['last_message'] ?? '',
      timeAgo: json['time_ago'] ?? '',
      avatarUrl: json['avatar_url'] ?? '',
      status: json['status'] ?? 'Inquiry',
      unreadCount: json['unread_count'] ?? 0,
    );
  }

  Color get statusColor {
    switch (status) {
      case 'Booking Request':
        return const Color(0xFF7C9CBF);
      case 'Approved':
        return const Color(0xFF6BAF7B);
      case 'Move-In':
        return const Color(0xFFE8913A);
      case 'Inquiry':
        return const Color(0xFF9B8EC4);
      default:
        return const Color(0xFF9B8EC4);
    }
  }
}

// =============================================
// MESSAGE SERVICE — DITO MO IKAKABIT SA FIREBASE
// =============================================
class MessageService {
  static Future<List<MessageThread>> fetchThreads() async {
    final threads = await LocalChatService.fetchThreads();
    return threads
        .map(
          (thread) => MessageThread(
            threadId: thread.threadId,
            tenantName: thread.landlordName,
            propertyName: thread.propertyName,
            lastMessage: thread.lastMessage,
            timeAgo: _timeAgo(thread.lastUpdated),
            avatarUrl: thread.avatarUrl,
            status: thread.status,
            unreadCount: thread.unreadCount,
          ),
        )
        .toList();
  }

  static String _timeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min';
    if (diff.inHours < 24) return '${diff.inHours} hr';
    if (diff.inDays < 7) return '${diff.inDays} d';
    final weeks = (diff.inDays / 7).floor();
    return '${weeks} wk';
  }
}

// =============================================
// MAIN MESSAGES SCREEN
// =============================================
class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedFilter = 'All';
  String _searchQuery = '';
  final List<String> _filters = [
    'All',
    'Inquiry',
    'Booking Request',
    'Approved'
  ];

  List<MessageThread> _allThreads = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadThreads();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadThreads() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final threads = await MessageService.fetchThreads();

      if (mounted) {
        setState(() {
          _allThreads = threads;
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

  List<MessageThread> get _filteredThreads {
    List<MessageThread> result = _allThreads;

    // Apply status filter
    if (_selectedFilter != 'All') {
      result = result.where((t) => t.status == _selectedFilter).toList();
    }

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      result = result.where((t) {
        return t.tenantName.toLowerCase().contains(query) ||
            t.propertyName.toLowerCase().contains(query) ||
            t.lastMessage.toLowerCase().contains(query) ||
            t.status.toLowerCase().contains(query);
      }).toList();
    }

    return result;
  }

  void _navigateToConversation(MessageThread thread) {
    LocalChatService.markThreadRead(thread.threadId);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ConversationScreen(
          threadId: thread.threadId,
          name: thread.tenantName,
          property: thread.propertyName,
          avatarUrl: thread.avatarUrl,
        ),
      ),
    ).then((_) => _loadThreads());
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

  void _navigateToProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProfileRenterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFD7F1F7);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: const Text(
          'Messages',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: Colors.black87,
            letterSpacing: 1.0,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz, color: Colors.black87, size: 28),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: Colors.grey, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: 'Search tenants or properties...',
                        hintStyle: TextStyle(color: Colors.grey, fontSize: 15),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      style: const TextStyle(fontSize: 15),
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                    ),
                  ),
                  if (_searchQuery.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                        });
                      },
                      child:
                          const Icon(Icons.clear, color: Colors.grey, size: 20),
                    ),
                ],
              ),
            ),
          ),

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              children: _filters.map((filter) {
                final isActive = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedFilter = filter),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                        color:
                            isActive ? const Color(0xFF425E7A) : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isActive
                              ? const Color(0xFF425E7A)
                              : Colors.black12,
                        ),
                      ),
                      child: Text(
                        filter,
                        style: TextStyle(
                          color: isActive ? Colors.white : Colors.black54,
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),

          // Messages List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                    ? _buildErrorView()
                    : _filteredThreads.isEmpty
                        ? _buildEmptyView()
                        : RefreshIndicator(
                            onRefresh: _loadThreads,
                            child: ListView.builder(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20.0),
                              itemCount: _filteredThreads.length,
                              itemBuilder: (context, index) {
                                final thread = _filteredThreads[index];
                                return _buildMessageCard(context, thread);
                              },
                            ),
                          ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(context, 3),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 12),
          Text(_errorMessage ?? 'Something went wrong',
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _loadThreads, child: const Text('Retry')),
        ],
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline,
              size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isNotEmpty
                ? 'No results for "$_searchQuery"'
                : _selectedFilter == 'All'
                    ? 'No messages yet'
                    : 'No $_selectedFilter messages',
            style: const TextStyle(color: Colors.grey, fontSize: 16),
          ),
          if (_searchQuery.isNotEmpty) ...[
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _searchQuery = '';
                });
              },
              child: const Text('Clear search'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMessageCard(BuildContext context, MessageThread thread) {
    return GestureDetector(
      onTap: () => _navigateToConversation(thread),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Avatar
            Stack(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundImage: thread.avatarUrl.isNotEmpty
                      ? NetworkImage(thread.avatarUrl)
                      : null,
                  child: thread.avatarUrl.isEmpty
                      ? const Icon(Icons.person, color: Colors.grey)
                      : null,
                ),
                if (thread.unreadCount > 0)
                  Positioned(
                    top: 2,
                    right: 2,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4815F),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 14),

            // Message Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          thread.tenantName,
                          style: TextStyle(
                            fontWeight: thread.unreadCount > 0
                                ? FontWeight.w700
                                : FontWeight.w600,
                            fontSize: 16,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      Text(
                        thread.timeAgo,
                        style: TextStyle(
                          color: thread.unreadCount > 0
                              ? const Color(0xFF425E7A)
                              : Colors.grey,
                          fontSize: 12,
                          fontWeight: thread.unreadCount > 0
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    thread.propertyName,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          thread.lastMessage,
                          style: TextStyle(
                            color: thread.unreadCount > 0
                                ? Colors.black87
                                : Colors.black54,
                            fontSize: 14,
                            fontWeight: thread.unreadCount > 0
                                ? FontWeight.w500
                                : FontWeight.normal,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: thread.statusColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          thread.status,
                          style: TextStyle(
                            color: thread.statusColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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

  Widget _buildBottomNav(BuildContext context, int currentIndex) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.black12, width: 0.5)),
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        elevation: 0,
        currentIndex: currentIndex,
        selectedItemColor: const Color(0xFF75C2D6),
        unselectedItemColor: Colors.black87,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        iconSize: 28,
        onTap: (index) {
          switch (index) {
            case 0:
              _navigateToHome();
              break;
            case 1:
              _navigateToMap();
              break;
            case 2:
              _navigateToWishlist();
              break;
            case 3:
              break;
            case 4:
              _navigateToProfile();
              break;
          }
        },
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
    );
  }
}
