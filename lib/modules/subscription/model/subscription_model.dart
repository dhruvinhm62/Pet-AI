class UserSubscriptionModel {
  final String id;
  final String userId;
  final SubscriptionType subscriptionType;
  final DateTime? trialStartDate;
  final DateTime? trialEndDate;
  final DateTime? subscriptionStartDate;
  final DateTime? subscriptionEndDate;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isTrialActive;
  final bool isPremiumActive;
  final int daysRemaining;
  final SubscriptionPeriod? subscriptionPeriod;

  UserSubscriptionModel({
    required this.id,
    required this.userId,
    this.subscriptionType = SubscriptionType.trial,
    required this.trialStartDate,
    required this.trialEndDate,
    required this.subscriptionStartDate,
    required this.subscriptionEndDate,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    required this.isTrialActive,
    required this.isPremiumActive,
    required this.daysRemaining,
    this.subscriptionPeriod,
  });

  factory UserSubscriptionModel.fromJson(Map<String, dynamic> json) {
    return UserSubscriptionModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      subscriptionType: SubscriptionType.fromValue(json['subscription_type'] as String),
      trialStartDate: json['trial_start_date'] != null ? DateTime.tryParse(json['trial_start_date']) : null,
      trialEndDate: json['trial_end_date'] != null ? DateTime.tryParse(json['trial_end_date']) : null,
      subscriptionStartDate: json['subscription_start_date'] != null
          ? DateTime.tryParse(json['subscription_start_date'])
          : null,
      subscriptionEndDate: json['subscription_end_date'] != null
          ? DateTime.tryParse(json['subscription_end_date'])
          : null,
      isActive: json['is_active'] as bool,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at']) : null,
      isTrialActive: json['isTrialActive'] as bool,
      isPremiumActive: json['isPremiumActive'] as bool,
      daysRemaining: (json['daysRemaining'] as num?)?.toInt() ?? 0,
      subscriptionPeriod: json['subscription_period'] != null
          ? SubscriptionPeriod.fromValue(json['subscription_period'])
          : null,
    );
  }
}

enum SubscriptionType {
  trial('trial'),
  premium('premium'),
  free('free'),
  cancelled('cancelled');

  final String value;
  const SubscriptionType(this.value);
  factory SubscriptionType.fromValue(String value) => SubscriptionType.values.firstWhere((e) => e.value == value);

  String get name => switch (this) {
    trial => 'Testzeitraum',
    premium => 'Premium',
    free => 'Premium',
    cancelled => 'Gekündigt',
  };
}

enum SubscriptionPeriod {
  monthly('monthly'),
  yearly('yearly');

  final String value;
  const SubscriptionPeriod(this.value);
  factory SubscriptionPeriod.fromValue(String value) => SubscriptionPeriod.values.firstWhere((e) => e.value == value);

  String get name => switch (this) {
    monthly => 'Monatlich',
    yearly => 'Jährlich',
  };
}
