import 'package:dog_ai_app/modules/auth/models/onboarding_model.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OnboardingScreen11Controller extends GetxController
    with GetSingleTickerProviderStateMixin {
  final StorageService storageService = Get.find<StorageService>();
  final OnboardingData onboardingData = Get.find<OnboardingData>();

  late AnimationController animationController;
  late Animation<double> titleFade;
  late Animation<double> imageFade;

  @override
  void onInit() {
    super.onInit();
    _loadData();

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    titleFade = CurvedAnimation(
      parent: animationController,
      curve: const Interval(0.2, 0.5, curve: Curves.easeOut),
    );

    imageFade = CurvedAnimation(
      parent: animationController,
      curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
    );

    animationController.forward();
  }

  void _loadData() async {
    final result = await storageService.readOnboardingData();
    result.fold(
      (failure) => debugPrint('Screen11 load failed: ${failure.message}'),
      (data) {
        onboardingData.fromJson(data.toJson());
        debugPrint('Screen11 data loaded');
      },
    );
  }

  void completeScreen11() async {
    onboardingData.isScreen11Completed = true;
    final result = await storageService.writeOnboardingData(onboardingData);
    result.fold(
      (failure) => debugPrint('Screen11 save failed: ${failure.message}'),
      (_) => debugPrint('Screen11 data saved'),
    );
  }

  @override
  void onClose() {
    animationController.dispose();
    super.onClose();
  }
}
