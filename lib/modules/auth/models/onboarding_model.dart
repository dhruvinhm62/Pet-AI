// ignore_for_file: public_member_api_docs, sort_constructors_first
class OnboardingData {
  bool isScreen1Completed = false;
  String dogName = '';

  bool isScreen2Completed = false;
  String dogBreed = '';

  bool isScreen3Completed = false;
  String matingDate = '';

  bool isScreen4Completed = false;
  String dogAge = '';
  DateTime? dogAgeDate;

  bool isScreen5Completed = false;
  String dogWeight = '';

  bool isScreen6Completed = false;
  bool isScreen7Completed = false;
  bool isScreen8Completed = false;
  bool isScreen9Completed = false;
  bool isLoadingScreenCompleted = false;
  bool isPregnancyCompleteScreenCompleted = false;
  bool isScreen10Completed = false;
  bool isScreen11Completed = false;
  bool isScreen12Completed = false;

  String? selectedPlan;

  Map<String, dynamic> toJson() {
    return {
      'isScreen1Completed': isScreen1Completed,
      'dogName': dogName,
      'isScreen2Completed': isScreen2Completed,
      'dogBreed': dogBreed,
      'isScreen3Completed': isScreen3Completed,
      'matingDate': matingDate,
      'isScreen4Completed': isScreen4Completed,
      'dogAge': dogAge,
      'isScreen5Completed': isScreen5Completed,
      'dogWeight': dogWeight,
      'isScreen6Completed': isScreen6Completed,
      'isScreen7Completed': isScreen7Completed,
      'isScreen8Completed': isScreen8Completed,
      'isScreen9Completed': isScreen9Completed,
      'isLoadingScreenCompleted': isLoadingScreenCompleted,
      'isPregnancyCompleteScreenCompleted': isPregnancyCompleteScreenCompleted,
      'isScreen10Completed': isScreen10Completed,
      'isScreen11Completed': isScreen11Completed,
      'isScreen12Completed': isScreen12Completed,
      'selectedPlan': selectedPlan,
    };
  }

  void fromJson(Map<String, dynamic> json) {
    isScreen1Completed = json['isScreen1Completed'] ?? false;
    dogName = json['dogName'] ?? '';

    isScreen2Completed = json['isScreen2Completed'] ?? false;
    dogBreed = json['dogBreed'] ?? '';

    isScreen3Completed = json['isScreen3Completed'] ?? false;
    matingDate = json['matingDate'] ?? '';

    isScreen4Completed = json['isScreen4Completed'] ?? false;
    dogAge = json['dogAge'] ?? '';
    if (dogAge.isNotEmpty) {
      try {
        dogAgeDate = DateTime.tryParse(dogAge);
      } catch (_) {
        dogAgeDate = null;
      }
    }

    isScreen5Completed = json['isScreen5Completed'] ?? false;
    dogWeight = json['dogWeight'] ?? '';

    isScreen6Completed = json['isScreen6Completed'] ?? false;
    isScreen7Completed = json['isScreen7Completed'] ?? false;
    isScreen8Completed = json['isScreen8Completed'] ?? false;
    isScreen9Completed = json['isScreen9Completed'] ?? false;
    isLoadingScreenCompleted = json['isLoadingScreenCompleted'] ?? false;
    isPregnancyCompleteScreenCompleted = json['isPregnancyCompleteScreenCompleted'] ?? false;
    isScreen10Completed = json['isScreen10Completed'] ?? false;
    isScreen11Completed = json['isScreen11Completed'] ?? false;
    isScreen12Completed = json['isScreen12Completed'] ?? false;

    selectedPlan = json['selectedPlan'] ?? 'Yearly';
  }

  @override
  String toString() {
    return 'OnboardingData(isScreen1Completed: $isScreen1Completed, dogName: $dogName, isScreen2Completed: $isScreen2Completed, dogBreed: $dogBreed, isScreen3Completed: $isScreen3Completed, matingDate: $matingDate, isScreen4Completed: $isScreen4Completed, dogAge: $dogAge, dogAgeDate: $dogAgeDate, isScreen5Completed: $isScreen5Completed, dogWeight: $dogWeight, isScreen6Completed: $isScreen6Completed, isScreen7Completed: $isScreen7Completed, isScreen8Completed: $isScreen8Completed, isScreen9Completed: $isScreen9Completed, isLoadingScreenCompleted: $isLoadingScreenCompleted, isPregnancyCompleteScreenCompleted: $isPregnancyCompleteScreenCompleted, isScreen10Completed: $isScreen10Completed, isScreen11Completed: $isScreen11Completed, isScreen12Completed: $isScreen12Completed, selectedPlan: $selectedPlan)';
  }
}
