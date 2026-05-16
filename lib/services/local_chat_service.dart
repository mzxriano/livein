import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'local_landlord_profile_service.dart';
import 'local_profile_service.dart';

class LocalChatThread {
  final String threadId;
  final String tenantId;
  final String tenantName;
  final String landlordName;
  final String propertyName;
  final String lastMessage;
  final DateTime lastUpdated;
  final String avatarUrl;
  final String status;
  final int unreadCount;

  LocalChatThread({
    required this.threadId,
    required this.tenantId,
    required this.tenantName,
    required this.landlordName,
    required this.propertyName,
    required this.lastMessage,
    required this.lastUpdated,
    required this.avatarUrl,
    required this.status,
    required this.unreadCount,
  });
}

class LocalChatMessage {
  final String id;
  final String senderId;
  final String message;
  final DateTime createdAt;
  final bool isRead;

  LocalChatMessage({
    required this.id,
    required this.senderId,
    required this.message,
    required this.createdAt,
    required this.isRead,
  });
}

class LocalChatService {
  static const _threadsKey = 'chat_threads';
  static const _threadPrefix = 'chat_messages_';

  static Future<void> ensureSeedData() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_threadsKey) != null) return;

    final now = DateTime.now();
    final threads = [
      {
        'thread_id': 'thread-1',
        'tenant_id': 'tenant-1',
        'tenant_name': 'Renter Alex',
        'landlord_name': 'Landlord Mia',
        'property_name': 'Taft Avenue Dorm',
        'last_message': 'Let me know your move-in date.',
        'last_updated': now.toIso8601String(),
        'avatar_url': '',
        'status': 'Inquiry',
        'unread_count': 1,
      }
    ];

    final messages = [
      {
        'id': 'msg-1',
        'sender_id': 'landlord',
        'message': 'Hi! Are you still interested in the room?',
        'created_at': now.subtract(const Duration(minutes: 12)).toIso8601String(),
        'is_read': true,
      },
      {
        'id': 'msg-2',
        'sender_id': 'me',
        'message': 'Yes, I would like to visit this week.',
        'created_at': now.subtract(const Duration(minutes: 8)).toIso8601String(),
        'is_read': true,
      },
      {
        'id': 'msg-3',
        'sender_id': 'landlord',
        'message': 'Let me know your move-in date.',
        'created_at': now.subtract(const Duration(minutes: 2)).toIso8601String(),
        'is_read': false,
      },
    ];

    await prefs.setString(_threadsKey, jsonEncode(threads));
    await prefs.setString('${_threadPrefix}thread-1', jsonEncode(messages));
  }

  static Future<List<LocalChatThread>> fetchThreads() async {
    await ensureSeedData();
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_threadsKey);
    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];

    final updatedThreads = await _syncThreadNames(decoded);
    if (updatedThreads != null) {
      await prefs.setString(_threadsKey, jsonEncode(updatedThreads));
    }

    final source = updatedThreads ?? decoded;

    return source
        .whereType<Map<String, dynamic>>()
        .map((item) {
          final updated = DateTime.tryParse(
                item['last_updated']?.toString() ?? '',
              ) ??
              DateTime.now();
          return LocalChatThread(
            threadId: item['thread_id']?.toString() ?? '',
            tenantId: item['tenant_id']?.toString() ?? '',
            tenantName: item['tenant_name']?.toString() ?? '',
            landlordName: item['landlord_name']?.toString() ?? '',
            propertyName: item['property_name']?.toString() ?? '',
            lastMessage: item['last_message']?.toString() ?? '',
            lastUpdated: updated,
            avatarUrl: item['avatar_url']?.toString() ?? '',
            status: item['status']?.toString() ?? 'Inquiry',
            unreadCount: (item['unread_count'] as num?)?.toInt() ?? 0,
          );
        })
        .toList()
      ..sort((a, b) => b.lastUpdated.compareTo(a.lastUpdated));
  }

  static Future<List<dynamic>?> _syncThreadNames(List<dynamic> decoded) async {
    final renterProfile = await LocalProfileService.fetchProfile();
    final landlordProfile = await LocalLandlordProfileService.fetchProfile();
    final renterName = renterProfile['name']?.toString().trim();
    final landlordName = landlordProfile['name']?.toString().trim();

    if ((renterName == null || renterName.isEmpty) &&
        (landlordName == null || landlordName.isEmpty)) {
      return null;
    }

    bool changed = false;
    final updated = decoded.map((item) {
      if (item is! Map) return item;
      final currentTenant = item['tenant_name']?.toString() ?? '';
      final currentLandlord = item['landlord_name']?.toString() ?? '';

      final nextTenant = (renterName != null && renterName.isNotEmpty)
          ? renterName
          : currentTenant;
      final nextLandlord = (landlordName != null && landlordName.isNotEmpty)
          ? landlordName
          : currentLandlord;

      if (nextTenant != currentTenant || nextLandlord != currentLandlord) {
        changed = true;
        return {
          ...item,
          'tenant_name': nextTenant,
          'landlord_name': nextLandlord,
        };
      }

      return item;
    }).toList();

    return changed ? updated : null;
  }

  static Future<List<LocalChatMessage>> fetchMessages(String threadId) async {
    await ensureSeedData();
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_threadPrefix$threadId');
    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];

    return decoded
        .whereType<Map<String, dynamic>>()
        .map((item) {
          final created = DateTime.tryParse(
                item['created_at']?.toString() ?? '',
              ) ??
              DateTime.now();
          return LocalChatMessage(
            id: item['id']?.toString() ?? '',
            senderId: item['sender_id']?.toString() ?? '',
            message: item['message']?.toString() ?? '',
            createdAt: created,
            isRead: item['is_read'] == true,
          );
        })
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  static Future<void> markThreadRead(String threadId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_threadsKey);
    if (raw == null || raw.isEmpty) return;

    final decoded = jsonDecode(raw);
    if (decoded is! List) return;

    final updated = decoded.map((item) {
      if (item is Map && item['thread_id']?.toString() == threadId) {
        return {
          ...item,
          'unread_count': 0,
        };
      }
      return item;
    }).toList();

    await prefs.setString(_threadsKey, jsonEncode(updated));
  }

  static Future<bool> sendMessage(
    String threadId,
    String message, {
    String senderId = 'me',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final rawMessages = prefs.getString('$_threadPrefix$threadId');
    final decodedMessages = rawMessages != null && rawMessages.isNotEmpty
        ? jsonDecode(rawMessages)
        : [];

    if (decodedMessages is! List) return false;

    final now = DateTime.now();
    final newMessage = {
      'id': 'msg-${now.microsecondsSinceEpoch}',
      'sender_id': senderId,
      'message': message,
      'created_at': now.toIso8601String(),
      'is_read': true,
    };

    decodedMessages.add(newMessage);
    await prefs.setString(
      '$_threadPrefix$threadId',
      jsonEncode(decodedMessages),
    );

    await _updateThreadLastMessage(threadId, message, now);
    return true;
  }

  static Future<void> _updateThreadLastMessage(
    String threadId,
    String message,
    DateTime updatedAt,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_threadsKey);
    if (raw == null || raw.isEmpty) return;

    final decoded = jsonDecode(raw);
    if (decoded is! List) return;

    final updated = decoded.map((item) {
      if (item is Map && item['thread_id']?.toString() == threadId) {
        return {
          ...item,
          'last_message': message,
          'last_updated': updatedAt.toIso8601String(),
          'unread_count': 0,
        };
      }
      return item;
    }).toList();

    await prefs.setString(_threadsKey, jsonEncode(updated));
  }
}
