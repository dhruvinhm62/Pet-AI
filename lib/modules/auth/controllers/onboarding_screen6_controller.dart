import 'package:dog_ai_app/modules/auth/models/onboarding_model.dart';
import 'package:dog_ai_app/modules/auth/views/onboarding_screen7.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OnboardingScreen6Controller extends GetxController with GetSingleTickerProviderStateMixin {
  final StorageService storageService = Get.find<StorageService>();
  final OnboardingData onboardingData = Get.find<OnboardingData>();

  late AnimationController animationController;
  late Animation<double> dropdownFadeAnimation;

  final TextEditingController weightController = TextEditingController();
  final FocusNode weightFocusNode = FocusNode();

  final RxBool isOptionSelected = false.obs;

  static const List<String> dogWeightOptions = [
    'Unter 5 kg',
    '5–10 kg',
    '11–20 kg',
    '21–30 kg',
    '31–40 kg',
    'Über 40 kg',
    'Ich kenne das Gewicht nicht',
  ];

  List<String> get options => dogWeightOptions;

  @override
  void onInit() {
    super.onInit();
    _loadData();
    _setupAnimation();
    _setupListeners();
  }

  void _setupAnimation() {
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );

    dropdownFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: animationController,
        curve: const Interval(0.4, 0.8, curve: Curves.decelerate),
      ),
    );

    animationController.forward();
  }

  void _setupListeners() {
    weightFocusNode.addListener(() {
      if (weightFocusNode.hasFocus && isOptionSelected.value) {
        clearSelection();
      }
    });

    weightController.addListener(() {
      final text = weightController.text.trim();

      if (text.isNotEmpty) {
        isOptionSelected.value = false;
        onboardingData.dogWeight = text;
      } else {
        if (!isOptionSelected.value) {
          onboardingData.dogWeight = "";
        }
      }
      update();
    });
  }

  void _loadData() async {
    final result = await storageService.readOnboardingData();
    result.fold(
      (failure) => debugPrint('Screen6 load failed: ${failure.message}'),
      (data) {
        onboardingData.fromJson(data.toJson());

        final savedValue = onboardingData.dogWeight;
        if (savedValue.isNotEmpty) {
          if (dogWeightOptions.contains(savedValue)) {
            isOptionSelected.value = true;
            weightController.clear();
          } else {
            isOptionSelected.value = false;
            weightController.text = savedValue;
          }
        }
      },
    );
    update();
  }

  void selectWeightOption(String option) {
    isOptionSelected.value = true;
    onboardingData.dogWeight = option;
    weightController.clear();
    update();
  }

  void clearSelection() {
    isOptionSelected.value = false;
    onboardingData.dogWeight = weightController.text.trim();
    update();
  }

  void selectUnknownWeight(BuildContext context) {
    isOptionSelected.value = true;
    onboardingData.dogWeight = "Ich kenne das Gewicht nicht";
    weightController.clear();
    completeScreen6();
    Get.to(() => OnboardingScreen7());
  }

  void completeScreen6() async {
    final weight = onboardingData.dogWeight.trim();
    if (weight.isNotEmpty) {
      onboardingData.isScreen6Completed = true;
      final result = await storageService.writeOnboardingData(onboardingData);
      result.fold(
        (failure) => debugPrint('Screen6 save failed: ${failure.message}'),
        (_) => debugPrint('Screen6 data saved'),
      );
    }
  }

  @override
  void onClose() {
    weightController.dispose();
    weightFocusNode.dispose();
    animationController.dispose();
    super.onClose();
  }
}