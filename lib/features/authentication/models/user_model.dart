import 'package:equatable/equatable.dart';

/// Authenticated user model.
class UserModel extends Equatable {
  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    this.avatarUrl,
    this.education,
    this.language = 'en',
    this.isPremium = false,
  });

  final String id;
  final String email;
  final String fullName;
  final String? avatarUrl;
  final String? education;
  final String language;
  final bool isPremium;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String? ?? json['fullName'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String? ?? json['avatarUrl'] as String?,
      education: json['education'] as String?,
      language: json['language'] as String? ?? 'en',
      isPremium: json['is_premium'] as bool? ?? json['isPremium'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'full_name': fullName,
        'avatar_url': avatarUrl,
        'education': education,
        'language': language,
        'is_premium': isPremium,
      };

  UserModel copyWith({
    String? id,
    String? email,
    String? fullName,
    String? avatarUrl,
    String? education,
    String? language,
    bool? isPremium,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      education: education ?? this.education,
      language: language ?? this.language,
      isPremium: isPremium ?? this.isPremium,
    );
  }

  @override
  List<Object?> get props =>
      [id, email, fullName, avatarUrl, education, language, isPremium];
}
