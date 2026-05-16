import 'package:flutter/material.dart';
import 'conversation_landlord_screen.dart';
import '../../services/local_chat_service.dart';

// =============================================
// MODEL CLASS
// =============================================
class MessageThread {
  final String id;
  final String tenantId;
  final String tenantName;
  final String avatarUrl;
  final String propertyName;
  final String lastMessage;
  final String timeAgo;
  final String status; // 'Inquiry', 'Booking Request', 'Approved', 'Move-In'
  final int unreadCount;

  MessageThread({
    required this.id,
    required this.tenantId,
    required this.tenantName,
    required this.avatarUrl,
    required this.propertyName,
    required this.lastMessage,
    required this.timeAgo,
    required this.status,
    required this.unreadCount,
  });

  factory MessageThread.fromJson(Map<String, dynamic> json) {
    return MessageThread(
      id: json['id'].toString(),
      tenantId: json['tenant_id'].toString(),
      tenantName: json['tenant_name'] ?? '',
      avatarUrl: json['avatar_url'] ?? '',
      propertyName: json['property_name'] ?? '',
      lastMessage: json['last_message'] ?? '',
      timeAgo: json['time_ago'] ?? '',
      status: json['status'] ?? 'Inquiry',
      unreadCount: json['unread_count'] ?? 0,
    );
  }

  Color get statusColor {
    switch (status) {
      case 'Booking Request':
        return const Color(0xFFD9703A);
      case 'Approved':
        return const Color(0xFF2E8B57);
      case 'Move-In':
        return const Color(0xFF2B4CBF);
      case 'Inquiry':
        return const Color(0xFF6B7280);
      default:
        return const Color(0xFF6B7280);
    }
  }
}

// =============================================
// MESSAGE SERVICE — DITO MO IKAKABIT ANG API
// =============================================
class MessageService {
  static Future<List<MessageThread>> fetchMessageThreads() async {
    final threads = await LocalChatService.fetchThreads();
    return threads
        .map(
          (thread) => MessageThread(
            id: thread.threadId,
            tenantId: thread.tenantId,
            tenantName: thread.tenantName,
            avatarUrl: thread.avatarUrl,
            propertyName: thread.propertyName,
            lastMessage: thread.lastMessage,
            timeAgo: _timeAgo(thread.lastUpdated),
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
class MessagesLandlordScreen extends StatefulWidget {
  const MessagesLandlordScreen({super.key});

  @override
  State<MessagesLandlordScreen> createState() => _MessagesLandlordScreenState();
}

class _MessagesLandlordScreenState extends State<MessagesLandlordScreen> {
  String _selectedFilter = 'All';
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

  Future<void> _loadThreads() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final threads = await MessageService.fetchMessageThreads();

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
    if (_selectedFilter == 'All') return _allThreads;
    return _allThreads.where((t) => t.status == _selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Messages',
          style: TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _buildErrorView()
              : _buildContent(),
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
            onPressed: _loadThreads,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return RefreshIndicator(
      onRefresh: _loadThreads,
      child: Column(
        children: [
          // Search Bar
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(10.0),
                border: Border.all(color: Colors.grey[300]!, width: 1),
              ),
              child: const TextField(
                decoration: InputDecoration(
                  icon: Icon(Icons.search, color: Colors.grey),
                  hintText: 'Search tenants or properties...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: Colors.grey, fontSize: 15),
                ),
              ),
            ),
          ),

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _filters.map((filter) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: _buildChip(filter),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 8),

          // Message List
          Expanded(
            child: _filteredThreads.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_bubble_outline,
                            size: 64, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        Text(
                          _selectedFilter == 'All'
                              ? 'No messages yet'
                              : 'No $_selectedFilter messages',
                          style:
                              const TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    itemCount: _filteredThreads.length,
                    separatorBuilder: (context, index) => _buildDivider(),
                    itemBuilder: (context, index) {
                      final thread = _filteredThreads[index];
                      return _buildMessageItem(thread);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String label) {
    bool isActive = _selectedFilter == label;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF2B4CBF) : Colors.grey[100],
          borderRadius: BorderRadius.circular(20.0),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.black87,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageItem(MessageThread thread) {
    return InkWell(
      onTap: () {
        LocalChatService.markThreadRead(thread.id);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ConversationLandlordScreen(
              threadId: thread.id,
              tenantName: thread.tenantName,
              tenantId: thread.tenantId,
              propertyName: thread.propertyName,
              avatarUrl: thread.avatarUrl,
            ),
          ),
        ).then((_) => _loadThreads());
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundImage: thread.avatarUrl.isNotEmpty
                      ? NetworkImage(thread.avatarUrl)
                      : null,
                  child: thread.avatarUrl.isEmpty
                      ? const Icon(Icons.person, color: Colors.grey)
                      : null,
                ),
                if (thread.unreadCount > 0)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF4B4B),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Text(
                        thread.unreadCount.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        thread.tenantName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        thread.timeAgo,
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    thread.propertyName,
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          thread.lastMessage,
                          style: TextStyle(
                            color: thread.unreadCount > 0
                                ? Colors.black87
                                : Colors.grey[500],
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        thread.status,
                        style: TextStyle(
                          color: thread.statusColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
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

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.only(left: 84.0, right: 16.0),
      child: Divider(
        color: Colors.grey[100],
        height: 1,
        thickness: 1,
      ),
    );
  }
}
