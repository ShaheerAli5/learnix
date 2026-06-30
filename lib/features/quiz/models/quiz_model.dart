import 'package:equatable/equatable.dart';

/// Quiz question model.
class QuizQuestionModel extends Equatable {
  const QuizQuestionModel({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
    this.explanation,
  });

  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String? explanation;

  factory QuizQuestionModel.fromJson(Map<String, dynamic> json) {
    return QuizQuestionModel(
      id: json['id'] as String,
      question: json['question'] as String,
      options: (json['options'] as List<dynamic>).cast<String>(),
      correctIndex: json['correct_index'] as int,
      explanation: json['explanation'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'question': question,
        'options': options,
        'correct_index': correctIndex,
        'explanation': explanation,
      };

  QuizQuestionModel copyWith({
    String? id,
    String? question,
    List<String>? options,
    int? correctIndex,
    String? explanation,
  }) {
    return QuizQuestionModel(
      id: id ?? this.id,
      question: question ?? this.question,
      options: options ?? this.options,
      correctIndex: correctIndex ?? this.correctIndex,
      explanation: explanation ?? this.explanation,
    );
  }

  @override
  List<Object?> get props => [id, question, options, correctIndex, explanation];
}

/// Quiz category model.
class QuizCategoryModel extends Equatable {
  const QuizCategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.questionCount,
    this.difficulty = 'medium',
  });

  final String id;
  final String name;
  final String icon;
  final int questionCount;
  final String difficulty;

  factory QuizCategoryModel.fromJson(Map<String, dynamic> json) {
    return QuizCategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String? ?? 'quiz',
      questionCount: json['question_count'] as int? ?? 10,
      difficulty: json['difficulty'] as String? ?? 'medium',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon': icon,
        'question_count': questionCount,
        'difficulty': difficulty,
      };

  QuizCategoryModel copyWith({
    String? id,
    String? name,
    String? icon,
    int? questionCount,
    String? difficulty,
  }) {
    return QuizCategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      questionCount: questionCount ?? this.questionCount,
      difficulty: difficulty ?? this.difficulty,
    );
  }

  @override
  List<Object?> get props => [id, name, icon, questionCount, difficulty];
}
