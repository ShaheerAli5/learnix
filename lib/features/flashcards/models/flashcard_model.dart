import 'package:equatable/equatable.dart';

/// Flashcard model.
class FlashcardModel extends Equatable {
  const FlashcardModel({
    required this.id,
    required this.front,
    required this.back,
    this.isFavorite = false,
    this.deckId,
  });

  final String id;
  final String front;
  final String back;
  final bool isFavorite;
  final String? deckId;

  factory FlashcardModel.fromJson(Map<String, dynamic> json) {
    return FlashcardModel(
      id: json['id'] as String,
      front: json['front'] as String,
      back: json['back'] as String,
      isFavorite: json['is_favorite'] as bool? ?? false,
      deckId: json['deck_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'front': front,
        'back': back,
        'is_favorite': isFavorite,
        'deck_id': deckId,
      };

  FlashcardModel copyWith({
    String? id,
    String? front,
    String? back,
    bool? isFavorite,
    String? deckId,
  }) {
    return FlashcardModel(
      id: id ?? this.id,
      front: front ?? this.front,
      back: back ?? this.back,
      isFavorite: isFavorite ?? this.isFavorite,
      deckId: deckId ?? this.deckId,
    );
  }

  @override
  List<Object?> get props => [id, front, back, isFavorite, deckId];
}
