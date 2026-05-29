import 'package:dog_ai_app/modules/auth/models/onboarding_model.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OnboardingScreen9Controller extends GetxController
    with GetSingleTickerProviderStateMixin {
  final StorageService storageService = Get.find<StorageService>();
  final OnboardingData onboardingData = Get.find<OnboardingData>();

  late AnimationController animationController;
  late Animation<double> headerFadeAnimation;
  late Animation<double> imageFadeAnimation;
  late Animation<double> imageScaleAnimation;
  late Animation<double> textFadeAnimation;
  late Animation<Offset> textSlideAnimation;

  @override
  void onInit() {
    super.onInit();
    _loadData();
    _setupAnimations();
  }

  void _loadData() async {
    final result = await storageService.readOnboardingData();
    result.fold(
      (failure) => debugPrint('Screen9 load failed: ${failure.message}'),
      (data) {
        onboardingData.fromJson(data.toJson());
        debugPrint('Screen9 data loaded');
      },
    );
  }

  void _setupAnimations() {
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );

    headerFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: animationController,
        curve: const Interval(0.0, 0.3, curve: Curves.easeIn),
      ),
    );

    imageFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: animationController,
        curve: const Interval(0.2, 0.7, curve: Curves.easeIn),
      ),
    );

    imageScaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: animationController,
        curve: const Interval(0.2, 0.7, curve: Curves.easeIn),
      ),
    );

    textFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: animationController,
        curve: const Interval(0.6, 1.0, curve: Curves.easeIn),
      ),
    );

    textSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: animationController,
        curve: const Interval(0.6, 1.0, curve: Curves.decelerate),
      ),
    );

    animationController.forward();
  }

  void completeScreen9() async {
    onboardingData.isScreen9Completed = true;
    final result = await storageService.writeOnboardingData(onboardingData);
    result.fold(
      (failure) => debugPrint('Screen9 save failed: ${failure.message}'),
      (_) => debugPrint('Screen9 data saved'),
    );
  }

  @override
  void onClose() {
    animationController.dispose();
    super.onClose();
  }
}
