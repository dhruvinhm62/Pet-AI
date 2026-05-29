class ChatMessage {
  final String id;
  final String message;
  final bool isUser;
  final DateTime timestamp;
  final bool isStreaming;
  final String? imagePath;
  final String? imageUrl;
  final String? userId;
  final String? petId;
  final String? role;

  ChatMessage({
    required this.id,
    required this.message,
    required this.isUser,
    required this.timestamp,
    this.isStreaming = false,
    this.imagePath,
    this.imageUrl,
    this.userId,
    this.petId,
    this.role,
  });

  ChatMessage copyWith({
    String? id,
    String? message,
    bool? isUser,
    DateTime? timestamp,
    bool? isStreaming,
    String? imagePath,
    String? imageUrl,
    String? userId,
    String? petId,
    String? role,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      message: message ?? this.message,
      isUser: isUser ?? this.isUser,
      timestamp: timestamp ?? this.timestamp,
      isStreaming: isStreaming ?? this.isStreaming,
      imagePath: imagePath ?? this.imagePath,
      imageUrl: imageUrl ?? this.imageUrl,
      userId: userId ?? this.userId,
      petId: petId ?? this.petId,
      role: role ?? this.role,
    );
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      message: json['message'] as String,
      isUser: json['role'] == 'user',
      timestamp: DateTime.parse(json['created_at'] as String),
      userId: json['user_id'] as String?,
      petId: json['pet_id'] as String?,
      role: json['role'] as String?,
    );
  }
}
