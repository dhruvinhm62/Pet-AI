import 'package:dog_ai_app/modules/auth/models/onboarding_model.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OnboardingScreen7Controller extends GetxController
    with GetSingleTickerProviderStateMixin {
  final StorageService storageService = Get.find<StorageService>();
  final OnboardingData onboardingData = Get.find<OnboardingData>();

  late AnimationController animationController;
  late Animation<double> headerFade;
  late Animation<double> headlineFade;
  late Animation<double> listFade;
  late Animation<double> comparisonFade;

  @override
  void onInit() {
    super.onInit();
    _loadData();
    _setupAnimations();
  }

  void _loadData() async {
    final result = await storageService.readOnboardingData();
    result.fold(
      (failure) => debugPrint('Screen7 load failed: ${failure.message}'),
      (data) {
        onboardingData.fromJson(data.toJson());
        debugPrint('Screen7 data loaded');
      },
    );
  }

  void _setupAnimations() {
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );

    headerFade = _fade(0.0, 0.3);
    headlineFade = _fade(0.2, 0.5);
    listFade = _fade(0.4, 0.7);
    comparisonFade = _fade(0.6, 0.9);

    animationController.forward();
  }

  Animation<double> _fade(double start, double end) {
    return CurvedAnimation(
      parent: animationController,
      curve: Interval(start, end, curve: Curves.easeIn),
    );
  }

  void completeScreen7() async {
    onboardingData.isScreen7Completed = true;
    final result = await storageService.writeOnboardingData(onboardingData);
    result.fold(
      (failure) => debugPrint('Screen7 save failed: ${failure.message}'),
      (_) => debugPrint('Screen7 data saved'),
    );
  }

  @override
  void onClose() {
    animationController.dispose();
    super.onClose();
  }
}
