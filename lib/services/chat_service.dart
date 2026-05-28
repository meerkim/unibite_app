import 'package:unibite3/config/api_config.dart';
import 'package:unibite3/models/chat_model.dart';
import 'package:unibite3/models/message_model.dart';
import 'package:unibite3/services/api_service.dart';

class ChatService {
  // Get chat by order ID
  static Future<Chat?> getChatByOrderId(int orderId) async {
    try {
      final endpoint =
          ApiConfig.chatByOrder.replaceAll('{orderId}', orderId.toString());
      final response = await ApiService.get(endpoint);

      if (response['success'] && response['data'] != null) {
        return Chat.fromJson(response['data']);
      }

      return null;
    } catch (e) {
      print('Error fetching chat: $e');
      rethrow;
    }
  }

  // Send message
  static Future<Message> sendMessage({
    required int orderId,
    required String message,
  }) async {
    try {
      final response = await ApiService.post(ApiConfig.sendMessage, {
        'order_id': orderId,
        'message': message,
      });

      if (response['success']) {
        return Message.fromJson(response['data']['message']);
      }

      throw Exception(response['message'] ?? 'Failed to send message');
    } catch (e) {
      print('Error sending message: $e');
      rethrow;
    }
  }

  // Mark messages as read
  static Future<void> markAsRead(int chatId) async {
    try {
      final endpoint =
          ApiConfig.markAsRead.replaceAll('{chatId}', chatId.toString());
      await ApiService.post(endpoint, {});
    } catch (e) {
      print('Error marking as read: $e');
      // Don't throw error for this operation
    }
  }

  // Get user's chats (all conversations)
  static Future<List<Chat>> getUserChats({bool activeOnly = false}) async {
    try {
      String endpoint = '/chat/user-chats';
      if (activeOnly) {
        endpoint += '?active_only=true';
      }

      final response = await ApiService.get(endpoint);

      if (response['success']) {
        return (response['data'] as List)
            .map((chatJson) => Chat.fromJson(chatJson))
            .toList();
      }

      return [];
    } catch (e) {
      print('Error fetching user chats: $e');
      return [];
    }
  }

  // Get messages for a chat (with pagination)
  static Future<List<Message>> getChatMessages(
    int chatId, {
    int page = 1,
    int perPage = 50,
  }) async {
    try {
      final endpoint = '/chat/$chatId/messages?page=$page&per_page=$perPage';
      final response = await ApiService.get(endpoint);

      if (response['success']) {
        return (response['data'] as List)
            .map((messageJson) => Message.fromJson(messageJson))
            .toList();
      }

      return [];
    } catch (e) {
      print('Error fetching messages: $e');
      return [];
    }
  }

  // Get unread message count
  static Future<int> getUnreadCount() async {
    try {
      final response = await ApiService.get('/chat/unread-count');

      if (response['success']) {
        return response['data']['unread_count'] ?? 0;
      }

      return 0;
    } catch (e) {
      print('Error getting unread count: $e');
      return 0;
    }
  }

  // Delete chat
  static Future<bool> deleteChat(int chatId) async {
    try {
      final response = await ApiService.delete('/chat/$chatId');
      return response['success'] ?? false;
    } catch (e) {
      print('Error deleting chat: $e');
      return false;
    }
  }

  // Mute/Unmute chat notifications
  static Future<bool> toggleMute(int chatId, bool mute) async {
    try {
      final response = await ApiService.post('/chat/$chatId/toggle-mute', {
        'mute': mute,
      });
      return response['success'] ?? false;
    } catch (e) {
      print('Error toggling mute: $e');
      return false;
    }
  }
}
