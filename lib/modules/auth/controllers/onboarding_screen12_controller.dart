import 'package:dog_ai_app/modules/auth/models/onboarding_model.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:dog_ai_app/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OnboardingScreen12Controller extends GetxController
    with GetSingleTickerProviderStateMixin {
  final StorageService storageService = Get.find<StorageService>();
  final ApiService apiService = Get.find<ApiService>();
  final OnboardingData onboardingData = Get.find<OnboardingData>();

  late AnimationController animationController;
  late Animation<double> textFade;
  late Animation<double> timelineFade;
  late Animation<double> plansFade;

  @override
  void onInit() {
    super.onInit();
    _loadData();

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    textFade = CurvedAnimation(
      parent: animationController,
      curve: const Interval(0.0, 0.25, curve: Curves.easeOut),
    );

    timelineFade = CurvedAnimation(
      parent: animationController,
      curve: const Interval(0.25, 0.5, curve: Curves.easeOut),
    );

    plansFade = CurvedAnimation(
      parent: animationController,
      curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
    );

    animationController.forward();
  }

  void _loadData() async {
    final result = await storageService.readOnboardingData();
    result.fold(
      (failure) => debugPrint('Screen12 load failed: ${failure.message}'),
      (data) {
        onboardingData.fromJson(data.toJson());
        debugPrint('Screen12 data loaded');
      },
    );
  }

  void setSelectedPlan(String plan) {
    onboardingData.selectedPlan = plan;
    debugPrint('Screen12 selected plan: $plan');
  }

  void completeScreen12() async {
    onboardingData.isScreen12Completed = true;
    final storageResult = await storageService.writeOnboardingData(onboardingData);
    storageResult.fold(
      (failure) => debugPrint('Screen12 save failed: ${failure.message}'),
      (_) => debugPrint('Screen12 data saved'),
    );
    // final apiResult = await apiService.createSubscription(onboardingData.selectedPlan);
    // apiResult.fold(
    //   (failure) => debugPrint('Screen12 subscription sync failed: ${failure.message}'),
    //   (response) => debugPrint('Screen12 subscription synced: $response'),
    // );
  }

  @override
  void onClose() {
    animationController.dispose();
    super.onClose();
  }
}
