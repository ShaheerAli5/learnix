import 'package:equatable/equatable.dart';

/// Study planner task model.
class PlannerTaskModel extends Equatable {
  const PlannerTaskModel({
    required this.id,
    required this.title,
    required this.dueDate,
    this.isCompleted = false,
    this.subject,
    this.durationMinutes = 30,
  });

  final String id;
  final String title;
  final DateTime dueDate;
  final bool isCompleted;
  final String? subject;
  final int durationMinutes;

  factory PlannerTaskModel.fromJson(Map<String, dynamic> json) {
    return PlannerTaskModel(
      id: json['id'] as String,
      title: json['title'] as String,
      dueDate: DateTime.parse(json['due_date'] as String? ?? json['dueDate'] as String),
      isCompleted: json['is_completed'] as bool? ?? false,
      subject: json['subject'] as String?,
      durationMinutes: json['duration_minutes'] as int? ?? 30,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'due_date': dueDate.toIso8601String(),
        'is_completed': isCompleted,
        'subject': subject,
        'duration_minutes': durationMinutes,
      };

  PlannerTaskModel copyWith({
    String? id,
    String? title,
    DateTime? dueDate,
    bool? isCompleted,
    String? subject,
    int? durationMinutes,
  }) {
    return PlannerTaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
      subject: subject ?? this.subject,
      durationMinutes: durationMinutes ?? this.durationMinutes,
    );
  }

  @override
  List<Object?> get props =>
      [id, title, dueDate, isCompleted, subject, durationMinutes];
}
