import 'package:dog_ai_app/modules/auth/models/onboarding_model.dart';
import 'package:dog_ai_app/modules/auth/views/onboarding_screen6.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OnboardingScreen5Controller extends GetxController with GetSingleTickerProviderStateMixin {
  final StorageService storageService = Get.find<StorageService>();
  final OnboardingData onboardingData = Get.find<OnboardingData>();

  late AnimationController animationController;
  late Animation<double> dropdownFadeAnimation;

  final TextEditingController ageTextController = TextEditingController();
  final FocusNode ageFocusNode = FocusNode();

  final RxBool isOptionSelected = false.obs;
  final RxBool showDropdown = false.obs;

  static const List<String> dogAgeOptions = [
    '0–6 Monate',
    '7–12 Monate',
    '1–2 Jahre',
    '3–5 Jahre',
    '6–8 Jahre',
    '9–11 Jahre',
    '12 Jahre und älter',
    'Ich kenne das Alter nicht',
  ];

  List<String> get options => dogAgeOptions;

  @override
  void onInit() {
    super.onInit();
    _loadData();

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

    ageTextController.addListener(() {
      final text = ageTextController.text.trim();
      if (text.isNotEmpty) {
        isOptionSelected.value = false;
        onboardingData.dogAge = text;
        showDropdown.value = true;
      } else {
        if (!isOptionSelected.value) {
          onboardingData.dogAge = "";
        }
        showDropdown.value = false;
      }
      update();
    });

    ageFocusNode.addListener(() {
      if (ageFocusNode.hasFocus && isOptionSelected.value) {
        clearSelection();
      }
    });

    animationController.forward();
  }

  void selectOption(String option) {
    isOptionSelected.value = true;
    onboardingData.dogAge = option;
    ageTextController.clear();
    showDropdown.value = false;
    update();
  }

  void clearSelection() {
    isOptionSelected.value = false;
    onboardingData.dogAge = ageTextController.text.trim();
    update();
  }

  void selectUnknownAge(BuildContext context) {
    isOptionSelected.value = true;
    onboardingData.dogAge = "Ich kenne das Alter nicht";
    ageTextController.clear();
    showDropdown.value = false;
    completeScreen5();
    Get.to(() => OnboardingScreen6());
  }

  void _loadData() async {
    final result = await storageService.readOnboardingData();
    result.fold(
      (failure) => debugPrint('Screen5 load failed: ${failure.message}'),
      (data) {
        onboardingData.fromJson(data.toJson());
        final savedValue = onboardingData.dogAge;

        if (savedValue.isNotEmpty) {
          if (dogAgeOptions.contains(savedValue)) {
            isOptionSelected.value = true;
            ageTextController.clear();
          } else {
            isOptionSelected.value = false;
            ageTextController.text = savedValue;
          }
        }
      },
    );
    update();
  }

  void completeScreen5() async {
    final age = onboardingData.dogAge.trim();
    if (age.isNotEmpty) {
      onboardingData.isScreen5Completed = true;
      final result = await storageService.writeOnboardingData(onboardingData);
      result.fold(
        (failure) => debugPrint('Screen5 save failed: ${failure.message}'),
        (_) => debugPrint('Screen5 data saved'),
      );
    }
  }

  @override
  void onClose() {
    ageTextController.dispose();
    ageFocusNode.removeListener(() {}); 
    ageFocusNode.dispose();
    animationController.dispose();
    super.onClose();
  }
}