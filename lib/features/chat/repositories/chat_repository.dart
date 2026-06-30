import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../models/chat_model.dart';

/// Chat repository using Learnix API.
class ChatRepository {
  ChatRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<ChatModel>> getChats() async {
    final response = await _apiClient.get<Map<String, dynamic>>('/chat');
    final data = response.data!['data'] as List;
    return data.map((e) => ChatModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<ChatMessageModel>> getMessages(String chatId) async {
    final response = await _apiClient.get<Map<String, dynamic>>('/chat/$chatId');
    final data = response.data!['data']['messages'] as List;
    return data.map((e) => ChatMessageModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ChatModel> createChat(String title) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/chat',
      data: {'title': title},
    );
    return ChatModel.fromJson(response.data!['data'] as Map<String, dynamic>);
  }

  Future<ChatMessageModel> sendMessage(String chatId, String content) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/chat/$chatId/message',
      data: {'content': content},
    );
    // Backend returns both user and assistant message, we return the assistant one
    return ChatMessageModel.fromJson(response.data!['data']['assistantMessage'] as Map<String, dynamic>);
  }

  Future<void> deleteChat(String id) async {
    await _apiClient.delete<void>('/chat/$id');
  }

  Future<void> pinChat(String id) async {
    await _apiClient.put<void>('/chat/$id/pin');
  }

  Future<void> unpinChat(String id) async {
    await _apiClient.put<void>('/chat/$id/unpin');
  }
}

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(ref.watch(apiClientProvider));
});

final chatsProvider = FutureProvider<List<ChatModel>>((ref) async {
  return ref.watch(chatRepositoryProvider).getChats();
});

final chatMessagesProvider =
    FutureProvider.family<List<ChatMessageModel>, String>((ref, chatId) async {
  return ref.watch(chatRepositoryProvider).getMessages(chatId);
});
