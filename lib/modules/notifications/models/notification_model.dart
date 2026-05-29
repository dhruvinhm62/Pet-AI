import 'dart:convert';

enum NotificationType {
  trialReminder48h,
  trialReminder24h,
  pregnancyWeek,
  healthRecommendation,
  emergencyAlert,
  dailyReminder,
  aiNotification,
  unknown,
}

NotificationType notificationTypeFromString(String? value) {
  switch (value) {
    case 'trial_reminder_48h':
      return NotificationType.trialReminder48h;
    case 'trial_reminder_24h':
      return NotificationType.trialReminder24h;
    case 'pregnancy_week':
      return NotificationType.pregnancyWeek;
    case 'health_recommendation':
      return NotificationType.healthRecommendation;
    case 'daily_ai_recommendation': // <-- important: both map to healthRecommendation
      return NotificationType.aiNotification;
    case 'emergency_alert':
      return NotificationType.emergencyAlert;
    case 'daily_reminder':
      return NotificationType.dailyReminder;
    default:
      return NotificationType.unknown;
  }
}

String notificationTypeToString(NotificationType type) {
  switch (type) {
    case NotificationType.trialReminder48h:
      return 'trial_reminder_48h';
    case NotificationType.trialReminder24h:
      return 'trial_reminder_24h';
    case NotificationType.pregnancyWeek:
      return 'pregnancy_week';
    case NotificationType.healthRecommendation:
      return 'health_recommendation';
    case NotificationType.aiNotification:
      return 'daily_ai_recommendation';
    case NotificationType.emergencyAlert:
      return 'emergency_alert';
    case NotificationType.dailyReminder:
      return 'daily_reminder';
    case NotificationType.unknown:
      return 'unknown';
  }
}

class NotificationModel {
  final String? id;
  final String? userId;
  final String? petId;
  final NotificationType notificationType;
  final String? title;
  final String? body;
  final DateTime? scheduledFor;
  final String? status;
  final int? retryCount;
  final int? maxRetries;
  final String? errorMessage;
  final DateTime? sentAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  bool isImportant;

  // This is the key field used for scheduling
  final Map<String, dynamic>? payload;

  NotificationModel({
    this.id,
    this.userId,
    this.petId,
    this.notificationType = NotificationType.unknown,
    this.title,
    this.body,
    this.scheduledFor,
    this.status,
    this.retryCount,
    this.maxRetries,
    this.errorMessage,
    this.sentAt,
    this.createdAt,
    this.updatedAt,
    this.isImportant = false,
    this.payload,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? payloadMap;
    final payloadRaw = json['payload'];
    if (payloadRaw is Map<String, dynamic>) {
      payloadMap = payloadRaw;
    } else if (payloadRaw is String && payloadRaw.isNotEmpty) {
      try {
        payloadMap = Map<String, dynamic>.from(jsonDecode(payloadRaw));
      } catch (_) {}
    }

    DateTime? parseLocalTime(dynamic value) {
      if (value == null) return null;
      String str = value.toString();
      if (str.isEmpty) return null;

      // Remove 'Z' if present
      if (str.endsWith('Z')) {
        str = str.substring(0, str.length - 1);
      } else {
        // Remove offset like +05:30 or -07:00 if present
        int tIndex = str.indexOf('T');
        if (tIndex == -1) tIndex = str.indexOf(' ');
        if (tIndex != -1) {
          int plusIndex = str.indexOf('+', tIndex);
          if (plusIndex != -1) str = str.substring(0, plusIndex);
          int minusIndex = str.indexOf('-', tIndex + 1); // skip - in YYYY-MM-DD
          if (minusIndex != -1) str = str.substring(0, minusIndex);
        }
      }
      return DateTime.tryParse(str);
    }

    return NotificationModel(
      id: json['id'] as String?,
      userId: json['user_id'] as String?,
      petId: json['pet_id'] as String?,
      notificationType: notificationTypeFromString(
        json['notification_type'] as String?,
      ),
      title: json['title'] as String?,
      body: json['body'] as String?,
      scheduledFor: parseLocalTime(json['scheduled_for']),
      status: json['status'] as String?,
      retryCount: json['retry_count'] is int
          ? json['retry_count'] as int
          : int.tryParse(json['retry_count']?.toString() ?? ''),
      maxRetries: json['max_retries'] is int
          ? json['max_retries'] as int
          : int.tryParse(json['max_retries']?.toString() ?? ''),
      errorMessage: json['error_message'] as String?,
      sentAt: parseLocalTime(json['sent_at']),
      createdAt: parseLocalTime(json['created_at']),
      updatedAt: parseLocalTime(json['updated_at']),
      isImportant:
          json['is_important'] == true || json['is_important'] == 'true',
      payload: payloadMap,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'pet_id': petId,
    'notification_type': notificationTypeToString(notificationType),
    'title': title,
    'body': body,
    'scheduled_for': scheduledFor?.toIso8601String(),
    'status': status,
    'retry_count': retryCount,
    'max_retries': maxRetries,
    'error_message': errorMessage,
    'sent_at': sentAt?.toIso8601String(),
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
    'is_important': isImportant,
    'payload': payload,
  };
}
