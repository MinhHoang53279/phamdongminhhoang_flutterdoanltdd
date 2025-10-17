import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import 'network_service.dart';

/// Service for managing chat and messaging features
class ChatService {
  static final ChatService _instance = ChatService._internal();
  factory ChatService() => _instance;
  ChatService._internal();

  static ChatService get instance => _instance;

  final NetworkService _networkService = NetworkService.instance;

  /// Get chat history with a specific user
  Future<List<ChatMessage>> getChatHistory({
    required int friendId,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final response = await _networkService.dio.get(
        ApiConstants.chatHistory(friendId),
        queryParameters: {
          'limit': limit,
          'offset': offset,
        },
      );

      if (response.data is List) {
        return (response.data as List)
            .map((json) => ChatMessage.fromJson(json))
            .toList();
      } else if (response.data is Map && response.data.containsKey('messages')) {
        return (response.data['messages'] as List)
            .map((json) => ChatMessage.fromJson(json))
            .toList();
      }

      return [];
    } on DioException catch (e) {
      print('❌ Error loading chat history: ${e.message}');
      rethrow;
    }
  }

  /// Send a message to a friend
  Future<ChatMessage> sendMessage({
    required int friendId,
    required String message,
  }) async {
    try {
      final response = await _networkService.dio.post(
        ApiConstants.sendMessage,
        data: {
          'friendId': friendId,
          'message': message,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );

      return ChatMessage.fromJson(response.data);
    } on DioException catch (e) {
      print('❌ Error sending message: ${e.message}');
      rethrow;
    }
  }

  /// Mark messages as read
  Future<void> markAsRead({
    required int friendId,
  }) async {
    try {
      await _networkService.dio.post(
        ApiConstants.markMessagesRead,
        data: {
          'friendId': friendId,
        },
      );
    } on DioException catch (e) {
      print('❌ Error marking messages as read: ${e.message}');
      rethrow;
    }
  }

  /// Get unread message count
  Future<int> getUnreadCount() async {
    try {
      final response = await _networkService.dio.get(
        ApiConstants.unreadCount,
      );

      if (response.data is Map && response.data.containsKey('count')) {
        return response.data['count'] as int;
      }

      return response.data as int? ?? 0;
    } on DioException catch (e) {
      print('❌ Error getting unread count: ${e.message}');
      return 0;
    }
  }

  /// Get recent conversations
  Future<List<Conversation>> getConversations({
    int limit = 20,
  }) async {
    try {
      final response = await _networkService.dio.get(
        ApiConstants.conversations,
        queryParameters: {
          'limit': limit,
        },
      );

      if (response.data is List) {
        return (response.data as List)
            .map((json) => Conversation.fromJson(json))
            .toList();
      } else if (response.data is Map && response.data.containsKey('conversations')) {
        return (response.data['conversations'] as List)
            .map((json) => Conversation.fromJson(json))
            .toList();
      }

      return [];
    } on DioException catch (e) {
      print('❌ Error loading conversations: ${e.message}');
      return [];
    }
  }

  /// Delete a message
  Future<void> deleteMessage({
    required int messageId,
  }) async {
    try {
      await _networkService.dio.delete(
        ApiConstants.deleteMessage(messageId),
      );
    } on DioException catch (e) {
      print('❌ Error deleting message: ${e.message}');
      rethrow;
    }
  }
}

/// Chat message model
class ChatMessage {
  final int? id;
  final int senderId;
  final int receiverId;
  final String message;
  final DateTime timestamp;
  final bool isRead;
  final bool isMe;

  ChatMessage({
    this.id,
    required this.senderId,
    required this.receiverId,
    required this.message,
    required this.timestamp,
    this.isRead = false,
    required this.isMe,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as int?,
      senderId: json['senderId'] as int? ?? json['sender_id'] as int? ?? 0,
      receiverId: json['receiverId'] as int? ?? json['receiver_id'] as int? ?? 0,
      message: json['message'] as String? ?? json['text'] as String? ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : json['createdAt'] != null
              ? DateTime.parse(json['createdAt'] as String)
              : DateTime.now(),
      isRead: json['isRead'] as bool? ?? json['is_read'] as bool? ?? false,
      isMe: json['isMe'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
      'isMe': isMe,
    };
  }

  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${timestamp.day}/${timestamp.month}';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}

/// Conversation model
class Conversation {
  final int friendId;
  final String friendName;
  final String? friendAvatar;
  final bool isOnline;
  final ChatMessage? lastMessage;
  final int unreadCount;

  Conversation({
    required this.friendId,
    required this.friendName,
    this.friendAvatar,
    required this.isOnline,
    this.lastMessage,
    required this.unreadCount,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      friendId: json['friendId'] as int? ?? json['friend_id'] as int? ?? 0,
      friendName: json['friendName'] as String? ?? json['friend_name'] as String? ?? 'Unknown',
      friendAvatar: json['friendAvatar'] as String? ?? json['friend_avatar'] as String?,
      isOnline: json['isOnline'] as bool? ?? json['is_online'] as bool? ?? false,
      lastMessage: json['lastMessage'] != null
          ? ChatMessage.fromJson(json['lastMessage'] as Map<String, dynamic>)
          : null,
      unreadCount: json['unreadCount'] as int? ?? json['unread_count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'friendId': friendId,
      'friendName': friendName,
      'friendAvatar': friendAvatar,
      'isOnline': isOnline,
      'lastMessage': lastMessage?.toJson(),
      'unreadCount': unreadCount,
    };
  }
}


