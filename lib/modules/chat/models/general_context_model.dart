class GeneralContext {
  final String id;
  final String petId;
  final String text;
  final DateTime createdAt;

  GeneralContext({
    required this.id,
    required this.petId,
    required this.text,
    required this.createdAt,
  });

  factory GeneralContext.fromJson(Map<String, dynamic> json) {
    return GeneralContext(
      id: json['context_id'] as String,
      petId: json['pet_id'] as String,
      text: json['context'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'context': text,
      };
}