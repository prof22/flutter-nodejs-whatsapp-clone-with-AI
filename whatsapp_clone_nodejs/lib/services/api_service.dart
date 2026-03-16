import 'dart:convert';

import '../core/api_client.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';

class ApiService {
  ApiService(this._client);
  final ApiClient _client;

  Future<({String token, UserModel user})> login({
    required String email,
    required String password,
  }) async {
    final res = await _client.post(
      '/auth/login',
      body: {'email': email, 'password': password},
    );
    if (res.statusCode != 200) {
      String errorMessage = 'Login failed';
      try {
        final errorData = jsonDecode(res.body) as Map<String, dynamic>;
        errorMessage = errorData['message'] ?? errorMessage;
      } catch (_) {
        errorMessage = res.body;
      }
      throw Exception(errorMessage);
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final token = data['token']?.toString() ?? '';
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    _client.setToken(token);
    return (token: token, user: user);
  }

  Future<({String token, UserModel user})> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await _client.post(
      '/auth/register',
      body: {'name': name, 'email': email, 'password': password},
    );
    if (res.statusCode != 201 && res.statusCode != 200) {
      String errorMessage = 'Register failed';
      try {
        final errorData = jsonDecode(res.body) as Map<String, dynamic>;
        errorMessage = errorData['message'] ?? errorMessage;
      } catch (_) {
        errorMessage = res.body;
      }
      throw Exception(errorMessage);
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final token = data['token']?.toString() ?? '';
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    _client.setToken(token);
    return (token: token, user: user);
  }

  Future<List<ChatModel>> fetchChats({required String currentUserId}) async {
    final res = await _client.get('/chats');
    if (res.statusCode != 200) {
      throw Exception('Failed to fetch chats: ${res.body}');
    }
    final list = jsonDecode(res.body) as List<dynamic>;
    return list
        .map((e) => ChatModel.fromJson(e as Map<String, dynamic>,
            currentUserId: currentUserId))
        .toList();
  }

  Future<List<MessageModel>> fetchMessages({required String chatId}) async {
    final res = await _client.get('/chats/$chatId/messages');
    if (res.statusCode != 200) {
      throw Exception('Failed to fetch messages: ${res.body}');
    }
    final list = jsonDecode(res.body) as List<dynamic>;
    return list.map((e) => MessageModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<MessageModel> sendMessage({
    required String chatId,
    required String content,
    required MessageType type,
  }) async {
    final res = await _client.post(
      '/chats/$chatId/messages',
      body: {
        'content': content,
        'type': type == MessageType.image ? 'image' : 'text',
      },
    );
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Failed to send message: ${res.body}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return MessageModel.fromJson(data);
  }

  Future<List<UserModel>> fetchUsers() async {
    final res = await _client.get('/users');
    if (res.statusCode != 200) {
      throw Exception('Failed to fetch users: ${res.body}');
    }
    final list = jsonDecode(res.body) as List<dynamic>;
    return list.map((e) => UserModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<String> ensureChat({required String otherUserId}) async {
    final res = await _client.post('/chats/ensure', body: {'otherUserId': otherUserId});
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Failed to ensure chat: ${res.body}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return data['_id']?.toString() ?? data['id']?.toString() ?? '';
  }
}

