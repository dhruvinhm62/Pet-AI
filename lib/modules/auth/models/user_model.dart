class UserModel {
  String? userId;
  String fullName;
  String email;
  String? createdAt;
  String? updatedAt;
  bool isAiNotificationEnabled;
  bool isPregnancyNotificationEnabled;

  UserModel({
    this.userId,
    required this.fullName,
    required this.email,
    this.createdAt,
    this.updatedAt,
    this.isAiNotificationEnabled = true,
    this.isPregnancyNotificationEnabled = true,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['user_id'] as String?,
      fullName: json['full_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
      isAiNotificationEnabled: json['is_ai_notification_enabled'] as bool? ?? true,
      isPregnancyNotificationEnabled: json['is_pregnancy_notification_enabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'full_name': fullName,
      'email': email,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'is_ai_notification_enabled': isAiNotificationEnabled,
      'is_pregnancy_notification_enabled': isPregnancyNotificationEnabled,
    };
  }
}

class AuthResponse {
  final String token;
  final UserModel user;

  AuthResponse({
    required this.token,
    required this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'] ?? '',
      user: UserModel.fromJson(json['user'] ?? {}),
    );
  }
}
