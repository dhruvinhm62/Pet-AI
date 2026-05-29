import 'dart:async';
import 'package:dog_ai_app/modules/auth/models/onboarding_model.dart';
import 'package:dog_ai_app/modules/pet_profile/models/pet_model.dart';
import 'package:dog_ai_app/modules/pet_profile/repository/pet_repo.dart';
import 'package:dog_ai_app/modules/pet_profile/views/pet_pregnancy_info_screen.dart';
import 'package:dog_ai_app/services/notification_service.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:dog_ai_app/widgets/error_banner.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeController extends GetxController {
  final PetRepository _petRepository = Get.find<PetRepository>();
  final NotificationService _notificationService = NotificationService();
  final StorageService _storageService = Get.find<StorageService>();
  final SecureStorage _secureStorage = SecureStorage();
  final OnboardingData _onboardingData = Get.find<OnboardingData>();
  
  List<PetModel> pets = [];
  bool isLoading = false;
  String? errorMessage;

  final RxList<PetModel> rxPets = <PetModel>[].obs;
  final RxBool rxIsLoading = false.obs;
  final RxString rxErrorMessage = ''.obs;  

  @override
  void onInit() {
    super.onInit();
    fetchPets(showLoading: true);
  }

  Future<void> fetchPets({bool showLoading = true}) async {
    if (showLoading) {
      isLoading = true;
      rxIsLoading.value = true;
      errorMessage = null;
      rxErrorMessage.value = '';
      update();
    }
    final result = await _petRepository.getUserPets();
    result.fold(
      (failure) {
        isLoading = false;
        rxIsLoading.value = false;
        errorMessage = failure.message;
        rxErrorMessage.value = failure.message;
        pets = [];
        rxPets.clear();
        if (showLoading) {
          ErrorBanner.show(
            message: 'Haustiere konnten nicht geladen werden',
            showRetry: true,
            onRetry: () => fetchPets(showLoading: true),
          );
        }
        debugPrint('[HomeController] Failed to load pets: ${failure.message}');
        update();
      },
      (petList) async {
        pets = petList;
        rxPets.assignAll(petList);
        isLoading = false;
        rxIsLoading.value = false;
        errorMessage = null;
        rxErrorMessage.value = '';
        final userId = await _secureStorage.readUserId();
        for (var pet in pets) {
          // Subscribe to petId topic without userId prefix (backend sends to petId directly)
          await _notificationService.subscribeToTopic(pet.petId, userId: userId, addUserIdPrefix: false);
        }
        update();
        _checkAndNavigateToPregnancyScreen();
      },
    );
  }

  Future<void> _checkAndNavigateToPregnancyScreen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final hasShownPregnancyScreen = prefs.getBool('has_shown_pregnancy_screen_on_first_login') ?? false;

      if (hasShownPregnancyScreen) return;
      if (pets.isEmpty) return;

      final firstPet = pets.first;
      if (firstPet.pregnancyStartDate == null || firstPet.pregnancyStartDate!.isEmpty) return;

      final onboardingResult = await _storageService.readOnboardingData();
      onboardingResult.fold(
        (failure) => debugPrint('[HomeController] Could not read onboarding data: ${failure.message}'),
        (data) {
          _onboardingData.fromJson(data.toJson());
        },
      );

      await prefs.setBool('has_shown_pregnancy_screen_on_first_login', true);

      Future.delayed(const Duration(milliseconds: 800), () {
        if (Get.isRegistered<HomeController>()) {
          Get.to(() => PetPregnancyInfoScreen(pet: firstPet));
        }
      });
    } catch (e, stackTrace) {
      debugPrint('[HomeController] Error checking pregnancy screen navigation: $e');
      debugPrint('[HomeController] Stack trace: $stackTrace');
    }
  }
}