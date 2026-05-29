import 'package:dog_ai_app/modules/auth/models/onboarding_model.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OnboardingScreen2Controller extends GetxController
    with GetSingleTickerProviderStateMixin {
  final StorageService storageService = Get.find<StorageService>();
  final OnboardingData onboardingData = Get.find<OnboardingData>();
  final TextEditingController dogNameController = TextEditingController();

  late AnimationController animationController;
  late Animation<double> textFieldFadeAnimation;

  @override
  void onInit() {
    super.onInit();
    _loadData();
    dogNameController.addListener(_updateDogName);

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );

    textFieldFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: animationController,
        curve: const Interval(0.4, 0.9, curve: Curves.decelerate),
      ),
    );

    animationController.forward();
  }

  void _loadData() async {
    final result = await storageService.readOnboardingData();
    result.fold(
      (failure) => debugPrint('Screen2 load failed: ${failure.message}'),
      (data) {
        onboardingData.fromJson(data.toJson());
        dogNameController.text = onboardingData.dogName;
        debugPrint('Screen2 data loaded');
        update();
      },
    );
  }

  void _updateDogName() {
    onboardingData.dogName = dogNameController.text.trim();
    debugPrint('Screen2 dog name updated: ${onboardingData.dogName}');
  }

  void completeScreen2() async {
    if (onboardingData.dogName.isNotEmpty) {
      onboardingData.isScreen2Completed = true;
      final result = await storageService.writeOnboardingData(onboardingData);
      result.fold(
        (failure) => debugPrint('Screen2 save failed: ${failure.message}'),
        (_) => debugPrint('Screen2 data saved'),
      );
    }
  }

  @override
  void onClose() {
    dogNameController.removeListener(_updateDogName);
    dogNameController.dispose();
    animationController.dispose();
    super.onClose();
  }
}
