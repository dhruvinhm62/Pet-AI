// ignore_for_file: public_member_api_docs, sort_constructors_first
class PetModel {
  final String petId;
  final String ownerId;
  final String name;
  String? profilePhoto;
  String? coverPhoto;
  final String? pregnancyStartDate;
  final String? age;
  final String? weight;
  final String? sex;
  final String? currentMedications;
  final String? medicationAllergies;
  final String? healthConditions;
  final String? createdAt;
  final String? updatedAt;
  final String? dogBreed;
  final String? training;
  final String? dietPreferences;
  final String? activityLevel;
  final String? worms;
  final String? fleasTicks;
  final String? vaccination;
  final bool pragnanacyNotificationGenerated;

  PetModel({
    required this.petId,
    required this.ownerId,
    required this.name,
    this.profilePhoto,
    this.coverPhoto,
    this.pregnancyStartDate,
    this.age,
    this.weight,
    this.sex,
    this.currentMedications,
    this.medicationAllergies,
    this.healthConditions,
    this.createdAt,
    this.updatedAt,
    this.dogBreed,
    this.training,
    this.dietPreferences,
    this.activityLevel,
    this.worms,
    this.fleasTicks,
    this.vaccination,
    this.pragnanacyNotificationGenerated = false,
  });

  // ----------------- copyWith -----------------
  PetModel copyWith({
    String? petId,
    String? ownerId,
    String? name,
    String? profilePhoto,
    String? coverPhoto,
    String? pregnancyStartDate,
    String? age,
    String? weight,
    String? sex,
    String? currentMedications,
    String? medicationAllergies,
    String? healthConditions,
    String? createdAt,
    String? updatedAt,
    String? dogBreed,
    String? training,
    String? dietPreferences,
    String? activityLevel,
    String? worms,
    String? fleasTicks,
    String? vaccination,
    bool? pragnanacyNotificationGenerated,
  }) {
    return PetModel(
      petId: petId ?? this.petId,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      coverPhoto: coverPhoto ?? this.coverPhoto,
      pregnancyStartDate: pregnancyStartDate ?? this.pregnancyStartDate,
      age: age ?? this.age,
      weight: weight ?? this.weight,
      sex: sex ?? this.sex,
      currentMedications: currentMedications ?? this.currentMedications,
      medicationAllergies: medicationAllergies ?? this.medicationAllergies,
      healthConditions: healthConditions ?? this.healthConditions,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      dogBreed: dogBreed ?? this.dogBreed,
      training: training ?? this.training,
      dietPreferences: dietPreferences ?? this.dietPreferences,
      activityLevel: activityLevel ?? this.activityLevel,
      worms: worms ?? this.worms,
      fleasTicks: fleasTicks ?? this.fleasTicks,
      vaccination: vaccination ?? this.vaccination,
      pragnanacyNotificationGenerated: pragnanacyNotificationGenerated ?? this.pragnanacyNotificationGenerated,
    );
  }

  // ----------------- fromJson -----------------
  factory PetModel.fromJson(Map<String, dynamic> json) {
    String parseDynamicString(dynamic value) {
      if (value == null) return '';
      if (value is String) return value;
      if (value is List) return value.join(', ');
      return value.toString();
    }

    String? parseNullableString(dynamic value) {
      if (value == null) return null;
      if (value is String) return value.isEmpty ? null : value;
      if (value is List) {
        final joined = value.join(', ');
        return joined.isEmpty ? null : joined;
      }
      final str = value.toString();
      return str.isEmpty ? null : str;
    }

    return PetModel(
      petId: parseDynamicString(json['pet_id']),
      ownerId: parseDynamicString(json['owner_id']),
      name: parseDynamicString(json['name']),
      profilePhoto: parseNullableString(json['profile_photo']),
      coverPhoto: parseNullableString(json['cover_photo']),
      pregnancyStartDate: parseNullableString(json['pregnancy_start_date']),
      age: parseNullableString(json['age']),
      weight: parseNullableString(json['weight']),
      sex: parseNullableString(json['sex']),
      currentMedications: parseNullableString(json['current_medications']),
      medicationAllergies: parseNullableString(json['medication_allergies']),
      healthConditions: parseNullableString(json['health_conditions']),
      createdAt: parseNullableString(json['created_at']),
      updatedAt: parseNullableString(json['updated_at']),
      dogBreed: parseNullableString(json['dog_breed']),
      training: parseNullableString(json['training']),
      dietPreferences: parseNullableString(json['diet_preferences']),
      activityLevel: parseNullableString(json['activity_level']),
      worms: parseNullableString(json['worms']),
      fleasTicks: parseNullableString(json['fleas_ticks']),
      vaccination: parseNullableString(json['vaccination']),
      pragnanacyNotificationGenerated: json['pragnanacy_notification_generated'] == true || json['pragnanacy_notification_generated'] == 'true',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pet_id': petId,
      'owner_id': ownerId,
      'name': name,
      'profile_photo': profilePhoto,
      'cover_photo': coverPhoto,
      'pregnancy_start_date': pregnancyStartDate,
      'age': age,
      'weight': weight,
      'sex': sex,
      'current_medications': currentMedications,
      'medication_allergies': medicationAllergies,
      'health_conditions': healthConditions,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'dog_breed': dogBreed,
      'training': training,
      'diet_preferences': dietPreferences,
      'activity_level': activityLevel,
      'worms': worms,
      'fleas_ticks': fleasTicks,
      'vaccination': vaccination,
      'pragnanacy_notification_generated': pragnanacyNotificationGenerated,
    };
  }

  @override
  String toString() {
    return 'PetModel(petId: $petId, ownerId: $ownerId, name: $name, profilePhoto: $profilePhoto, coverPhoto: $coverPhoto, pregnancyStartDate: $pregnancyStartDate, age: $age, weight: $weight, sex: $sex, currentMedications: $currentMedications, medicationAllergies: $medicationAllergies, healthConditions: $healthConditions, createdAt: $createdAt, updatedAt: $updatedAt, dogBreed: $dogBreed, training: $training, dietPreferences: $dietPreferences, activityLevel: $activityLevel, worms: $worms, fleasTicks: $fleasTicks, vaccination: $vaccination, pragnanacyNotificationGenerated: $pragnanacyNotificationGenerated)';
  }
}
