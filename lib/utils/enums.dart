enum NotificationEnum {
  trial_reminder_48h,
  trial_reminder_24h,
  pregnancy_week,
  health_recommendation,
  emergency_alert,
  daily_reminder,
}

class NotificationModel {
  final String? id;
  final String? userId;
  final String? petId;
  final String? notificationType;
  final String? title;
  final String? body;
  final String? scheduledFor;
  final String? status;
  final String? payload;
  final int? retryCount;
  final int? maxRetries;
  final String? errorMessage;
  final String? sentAt;
  final String? createdAt;
  final String? updatedAt;

  NotificationModel({
    this.id,
    this.userId,
    this.petId,
    this.notificationType,
    this.title,
    this.body,
    this.scheduledFor,
    this.status,
    this.payload,
    this.retryCount,
    this.maxRetries,
    this.errorMessage,
    this.sentAt,
    this.createdAt,
    this.updatedAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as String?,
      userId: json['user_id'] as String?,
      petId: json['pet_id'] as String?,
      notificationType: json['notification_type'] as String?,
      title: json['title'] as String?,
      body: json['body'] as String?,
      scheduledFor: json['scheduled_for'] as String?,
      status: json['status'] as String?,
      payload: json['payload'] as String?,
      retryCount: json['retry_count'] as int?,
      maxRetries: json['max_retries'] as int?,
      errorMessage: json['error_message'] as String?,
      sentAt: json['sent_at'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  @override
  String toString() {
    return 'NotificationModel(id: $id, userId: $userId, petId: $petId, notificationType: $notificationType, title: $title, body: $body, scheduledFor: $scheduledFor, status: $status, payload: $payload, retryCount: $retryCount, maxRetries: $maxRetries, errorMessage: $errorMessage, sentAt: $sentAt, createdAt: $createdAt, updatedAt: $updatedAt)';
  }
}
