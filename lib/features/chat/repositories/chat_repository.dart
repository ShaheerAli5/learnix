import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/chat_model.dart';

/// Chat repository with mock data for frontend development.
class ChatRepository {
  ChatRepository([Uuid? uuid]) : _uuid = uuid ?? const Uuid();

  final Uuid _uuid;
  final List<ChatModel> _chats = [
    ChatModel(
      id: '1',
      title: 'Calculus Help',
      updatedAt: DateTime.now().subtract(const Duration(hours: 1)),
      isPinned: true,
      preview: 'Explain derivatives...',
    ),
    ChatModel(
      id: '2',
      title: 'History Essay',
      updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      preview: 'World War II causes...',
    ),
  ];

  final Map<String, List<ChatMessageModel>> _messages = {
    '1': [
      ChatMessageModel(
        id: 'm1',
        content: 'Can you explain derivatives?',
        isUser: true,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      ChatMessageModel(
        id: 'm2',
        content:
            'A **derivative** measures how a function changes as its input changes.\n\nFor `f(x) = x²`, the derivative is `f\'(x) = 2x`.',
        isUser: false,
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
    ],
  };

  Future<List<ChatModel>> getChats() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return List.from(_chats)..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<List<ChatMessageModel>> getMessages(String chatId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return List.from(_messages[chatId] ?? []);
  }

  Future<ChatModel> createChat(String title) async {
    final chat = ChatModel(
      id: _uuid.v4(),
      title: title,
      updatedAt: DateTime.now(),
    );
    _chats.insert(0, chat);
    _messages[chat.id] = [];
    return chat;
  }

  Future<ChatMessageModel> sendMessage(String chatId, String content) async {
    final userMsg = ChatMessageModel(
      id: _uuid.v4(),
      content: content,
      isUser: true,
      createdAt: DateTime.now(),
    );
    _messages.putIfAbsent(chatId, () => []).add(userMsg);

    final aiMsg = ChatMessageModel(
      id: _uuid.v4(),
      content:
          'Here is a helpful response about **$content**. Connect to the backend API for real AI responses.',
      isUser: false,
      createdAt: DateTime.now(),
    );
    _messages[chatId]!.add(aiMsg);
    return aiMsg;
  }
}

final chatRepositoryProvider = Provider<ChatRepository>((ref) => ChatRepository());

final chatsProvider = FutureProvider<List<ChatModel>>((ref) async {
  return ref.watch(chatRepositoryProvider).getChats();
});

final chatMessagesProvider =
    FutureProvider.family<List<ChatMessageModel>, String>((ref, chatId) async {
  return ref.watch(chatRepositoryProvider).getMessages(chatId);
});
