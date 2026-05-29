import 'dart:async';
import 'package:dog_ai_app/modules/auth/models/onboarding_model.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OnboardingScreen3Controller extends GetxController
    with GetSingleTickerProviderStateMixin {
  final StorageService storageService = Get.find<StorageService>();
  final OnboardingData onboardingData = Get.find<OnboardingData>();
  final TextEditingController breedController = TextEditingController();

  late AnimationController animationController;
  late Animation<double> textFieldFadeAnimation;

  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
    _loadData();
    breedController.addListener(_updateDogBreed);

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );

    textFieldFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: animationController,
        curve: const Interval(0.4, 0.8, curve: Curves.decelerate),
      ),
    );

    animationController.forward();
  }

  void _loadData() async {
    final result = await storageService.readOnboardingData();
    result.fold(
      (failure) => debugPrint('Screen3 load failed: ${failure.message}'),
      (data) {
        onboardingData.fromJson(data.toJson());
        breedController.text = onboardingData.dogBreed;
        debugPrint('Screen3 data loaded');
      },
    );
  }

  void _updateDogBreed() {
    onboardingData.dogBreed = breedController.text.trim();
    debugPrint('Screen3 dog breed updated: ${onboardingData.dogBreed}');
    _debouncedSave();
  }

  void setDogBreed(String breed) {
    breedController.text = breed;
    onboardingData.dogBreed = breed;
    debugPrint('Screen3 dog breed set via selection: $breed');
    _saveData();
  }

  void completeScreen3({bool skip = false}) async {
    if (skip || onboardingData.dogBreed.isNotEmpty) {
      onboardingData.isScreen3Completed = true;
      await _saveData();
    }
  }

  void _debouncedSave() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _saveData();
    });
  }

  Future<void> _saveData() async {
    final result = await storageService.writeOnboardingData(onboardingData);
    result.fold(
      (failure) => debugPrint('Screen3 save failed: ${failure.message}'),
      (_) => debugPrint('Screen3 data saved'),
    );
  }

  @override
  void onClose() {
    breedController.removeListener(_updateDogBreed);
    breedController.dispose();
    animationController.dispose();
    _debounce?.cancel();
    super.onClose();
  }
}
