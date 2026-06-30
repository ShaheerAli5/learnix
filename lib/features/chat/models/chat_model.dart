import 'package:equatable/equatable.dart';

/// Chat message model.
class ChatMessageModel extends Equatable {
  const ChatMessageModel({
    required this.id,
    required this.content,
    required this.isUser,
    required this.createdAt,
    this.isStreaming = false,
  });

  final String id;
  final String content;
  final bool isUser;
  final DateTime createdAt;
  final bool isStreaming;

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] as String,
      content: json['content'] as String,
      isUser: json['is_user'] as bool? ?? json['isUser'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String? ?? json['createdAt'] as String),
      isStreaming: json['is_streaming'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'is_user': isUser,
        'created_at': createdAt.toIso8601String(),
        'is_streaming': isStreaming,
      };

  ChatMessageModel copyWith({
    String? id,
    String? content,
    bool? isUser,
    DateTime? createdAt,
    bool? isStreaming,
  }) {
    return ChatMessageModel(
      id: id ?? this.id,
      content: content ?? this.content,
      isUser: isUser ?? this.isUser,
      createdAt: createdAt ?? this.createdAt,
      isStreaming: isStreaming ?? this.isStreaming,
    );
  }

  @override
  List<Object?> get props => [id, content, isUser, createdAt, isStreaming];
}

/// Chat conversation model.
class ChatModel extends Equatable {
  const ChatModel({
    required this.id,
    required this.title,
    required this.updatedAt,
    this.isPinned = false,
    this.preview,
  });

  final String id;
  final String title;
  final DateTime updatedAt;
  final bool isPinned;
  final String? preview;

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      id: json['id'] as String,
      title: json['title'] as String,
      updatedAt: DateTime.parse(json['updated_at'] as String? ?? json['updatedAt'] as String),
      isPinned: json['is_pinned'] as bool? ?? false,
      preview: json['preview'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'updated_at': updatedAt.toIso8601String(),
        'is_pinned': isPinned,
        'preview': preview,
      };

  ChatModel copyWith({
    String? id,
    String? title,
    DateTime? updatedAt,
    bool? isPinned,
    String? preview,
  }) {
    return ChatModel(
      id: id ?? this.id,
      title: title ?? this.title,
      updatedAt: updatedAt ?? this.updatedAt,
      isPinned: isPinned ?? this.isPinned,
      preview: preview ?? this.preview,
    );
  }

  @override
  List<Object?> get props => [id, title, updatedAt, isPinned, preview];
}
