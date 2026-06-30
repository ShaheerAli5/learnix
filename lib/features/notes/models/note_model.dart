import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Note model with rich metadata.
class NoteModel extends Equatable {
  const NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.updatedAt,
    this.folderId,
    this.tags = const [],
    this.isPinned = false,
    this.isFavorite = false,
    this.colorValue,
  });

  final String id;
  final String title;
  final String content;
  final DateTime updatedAt;
  final String? folderId;
  final List<String> tags;
  final bool isPinned;
  final bool isFavorite;
  final int? colorValue;

  Color? get labelColor =>
      colorValue != null ? Color(colorValue!) : null;

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String? ?? '',
      updatedAt: DateTime.parse(json['updated_at'] as String? ?? json['updatedAt'] as String),
      folderId: json['folder_id'] as String?,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
      isPinned: json['is_pinned'] as bool? ?? false,
      isFavorite: json['is_favorite'] as bool? ?? false,
      colorValue: json['color_value'] as int?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'updated_at': updatedAt.toIso8601String(),
        'folder_id': folderId,
        'tags': tags,
        'is_pinned': isPinned,
        'is_favorite': isFavorite,
        'color_value': colorValue,
      };

  NoteModel copyWith({
    String? id,
    String? title,
    String? content,
    DateTime? updatedAt,
    String? folderId,
    List<String>? tags,
    bool? isPinned,
    bool? isFavorite,
    int? colorValue,
  }) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      updatedAt: updatedAt ?? this.updatedAt,
      folderId: folderId ?? this.folderId,
      tags: tags ?? this.tags,
      isPinned: isPinned ?? this.isPinned,
      isFavorite: isFavorite ?? this.isFavorite,
      colorValue: colorValue ?? this.colorValue,
    );
  }

  @override
  List<Object?> get props =>
      [id, title, content, updatedAt, folderId, tags, isPinned, isFavorite, colorValue];
}
