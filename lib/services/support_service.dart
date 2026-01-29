import 'dart:convert';
import 'package:dio/dio.dart';
import '../models/chat_message.dart';
import '../models/family_group.dart';
import '../utils/api_config.dart';
import 'dio_client.dart';

class SupportService {
  final Dio _dio = DioClient().dio;

  Map<String, dynamic> _ensureMap(dynamic data) {
    if (data == null) return {};
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    if (data is String) {
      try {
        return Map<String, dynamic>.from(jsonDecode(data));
      } catch (e) {
        print('❌ Error decoding JSON string: $e');
        return {};
      }
    }
    return {};
  }

  // Fetch group members
  Future<Map<String, dynamic>> getGroupMembers() async {
    try {
      final response = await _dio.get(ApiConfig.myGroup);
      print("#########,${response.data}");
      final data = _ensureMap(response.data);
      if (response.statusCode == 200 && data['success'] == true) {
        final group = FamilyGroup.fromJson(_ensureMap(data['group']));
        return {
          'success': true,
          'members': group.members,
          'group': group,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get members',
        };
      }
    } on DioException catch (e) {
      final errorData = _ensureMap(e.response?.data);
      return {
        'success': false,
        'message': errorData['message'] ?? 'Network error: ${e.message}',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  // Get chat history (Group or Personal)
  Future<List<ChatMessage>> getChatHistory(
      {String? groupId, String? personalUserId}) async {
    try {
      String url;
      if (groupId != null) {
        url = '${ApiConfig.chat}/group/$groupId';
      } else if (personalUserId != null) {
        url = '${ApiConfig.chat}/personal/$personalUserId';
      } else {
        throw Exception('Must provide either groupId or personalUserId');
      }

      final response = await _dio.get(url);
      final data = _ensureMap(response.data);

      if (response.statusCode == 200 && data['success'] == true) {
        final messagesJson = data['messages'] ?? data['data'];
        if (messagesJson is List) {
          return messagesJson
              .map((json) => ChatMessage.fromJson(_ensureMap(json)))
              .toList();
        }
        return [];
      } else {
        throw Exception(data['message'] ?? 'Failed to load chat history');
      }
    } on DioException catch (e) {
      final errorData = _ensureMap(e.response?.data);
      throw Exception(errorData['message'] ?? 'Network error: ${e.message}');
    } catch (e) {
      throw Exception('Error: ${e.toString()}');
    }
  }

  // Send message (Group or Personal)
  Future<ChatMessage?> sendMessage(String content,
      {String? groupId, String? recipientId}) async {
    try {
      final Map<String, dynamic> body = {
        'message': content, // Backend expects 'message'
      };

      if (groupId != null) {
        body['groupId'] = groupId;
        body['chatType'] = 'group';
      } else if (recipientId != null) {
        body['recipientId'] = recipientId;
        body['chatType'] = 'personal';
      } else {
        return null;
      }

      final response = await _dio.post(
        ApiConfig.sendMessage,
        data: body,
      );

      final data = _ensureMap(response.data);

      if (response.statusCode == 201 && data['success'] == true) {
        final messageData = data['data'] ?? data['message'];
        if (messageData is Map ||
            messageData is String && messageData.startsWith('{')) {
          return ChatMessage.fromJson(_ensureMap(messageData));
        }
        return null;
      } else {
        return null;
      }
    } catch (e) {
      print('❌ Error sending message: $e');
      return null;
    }
  }
}
