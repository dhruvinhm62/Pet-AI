import 'package:dog_ai_app/modules/auth/models/onboarding_model.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class PregnancyCompleteScreenController extends GetxController with GetSingleTickerProviderStateMixin {
  final StorageService storageService = Get.find<StorageService>();
  final OnboardingData onboardingData = Get.find<OnboardingData>();

  late AnimationController animationController;
  late Animation<double> headerFade;
  late Animation<double> tickFade;
  late Animation<double> textFade;
  late Animation<double> calendarFade;
  late Animation<double> cardFade;
  late Animation<double> sourceFade;

  @override
  void onInit() {
    super.onInit();
    _loadData();
    _setupAnimations();
  }

  void _loadData() async {
    final result = await storageService.readOnboardingData();
    result.fold(
      (failure) => debugPrint('PregnancyCompleteScreen load failed: ${failure.message}'),
      (data) {
        onboardingData.fromJson(data.toJson());
        debugPrint('PregnancyCompleteScreen data loaded');
      },
    );
  }

  void _setupAnimations() {
    animationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 850));

    headerFade = _fade(0.0, 0.2);
    tickFade = _fade(0.1, 0.3);
    textFade = _fade(0.2, 0.4);
    calendarFade = _fade(0.3, 0.5);
    cardFade = _fade(0.4, 0.6);
    sourceFade = _fade(0.5, 0.7);

    animationController.forward();
  }

  Animation<double> _fade(double start, double end) {
    return CurvedAnimation(
      parent: animationController,
      curve: Interval(start, end, curve: Curves.easeIn),
    );
  }

  void completePregnancyCompleteScreen() async {
    onboardingData.isPregnancyCompleteScreenCompleted = true;
    final result = await storageService.writeOnboardingData(onboardingData);
    result.fold(
      (failure) => debugPrint('PregnancyCompleteScreen save failed: ${failure.message}'),
      (_) => debugPrint('PregnancyCompleteScreen data saved'),
    );
  }

  @override
  void onClose() {
    animationController.dispose();
    super.onClose();
  }

  String calculateDueDateRange(String pregnancyStartDate) {
    if (pregnancyStartDate.isEmpty) {
      debugPrint('calculateDueDateRange: Empty date');
      return 'Der Geburtstermin kann nicht berechnet werden.';
    }

    DateTime? startDate;
    try {
      startDate = DateTime.parse(pregnancyStartDate);
    } on FormatException catch (e) {
      debugPrint('calculateDueDateRange: Invalid ISO date "$pregnancyStartDate" | $e');
      return 'Der Geburtstermin kann nicht berechnet werden.';
    }

    final now = DateTime.now();
    if (startDate.isAfter(now)) {
      debugPrint('calculateDueDateRange: Mating date in future: $startDate');
      return 'Das Deckdatum darf nicht in der Zukunft liegen.';
    }
    if (now.difference(startDate).inDays > 730) {
      debugPrint('calculateDueDateRange: Mating date too far in past: $startDate');
      return 'Das Deckdatum ist zu alt.';
    }

    final dueDateStart = startDate.add(const Duration(days: 57));
    final dueDateEnd = startDate.add(const Duration(days: 63));

    final startFormatted = DateFormat('d MMM', 'de').format(dueDateStart);
    final endFormatted = DateFormat('d MMM yyyy', 'de').format(dueDateEnd);

    return '$startFormatted–$endFormatted';
  }
}