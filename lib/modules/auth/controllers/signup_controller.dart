import 'dart:async';
import 'dart:developer';

import 'package:dog_ai_app/modules/auth/repository/auth_repo.dart';
import 'package:dog_ai_app/modules/auth/views/onboarding_screen10.dart';
import 'package:dog_ai_app/modules/notifications/controllers/notification_controller.dart';
import 'package:dog_ai_app/modules/notifications/repository/notifcation_repository.dart';
import 'package:dog_ai_app/modules/pet_profile/controllers/pet_pregnancy_controller.dart';
import 'package:dog_ai_app/services/notification_service.dart';
import 'package:dog_ai_app/services/pet_creation_service.dart';
import 'package:dog_ai_app/services/subscription_access_service.dart';
import 'package:dog_ai_app/widgets/error_banner.dart';
import 'package:dog_ai_app/widgets/loading_dialog.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dog_ai_app/modules/pet_profile/repository/pet_repo.dart';

class SignupController extends GetxController {
  final AuthRepository _authRepository;
  final PetCreationService _petCreationService = PetCreationService();
  final NotificationService _notificationService = NotificationService();
  final SubscriptionAccessService _subscriptionAccessService = SubscriptionAccessService();

  final isLoading = false.obs;
  final isGuestLoading = false.obs;
  String signupFailedMessage = '';

  SignupController(this._authRepository);

  String _translateError(String english) {
    const map = {
      'Failed to retrieve user ID.': 'Benutzer-ID konnte nicht abgerufen werden.',
      'Failed to retrieve authentication token.': 'Authentifizierungstoken konnte nicht abgerufen werden.',
      'Failed to create pet profile. Please try again.':
          'Haustierprofil konnte nicht erstellt werden. Bitte versuchen Sie es erneut.',
      'Network error': 'Netzwerkfehler',
      'An unexpected error occurred. Please try again later.':
          'Ein unerwarteter Fehler ist aufgetreten. Bitte versuchen Sie es später erneut.',
      'Guest user with this device id already exists': 'Du hast bereits ein kostenloses Haustier erstellt.',
      'Gastbenutzer können nur 1 Haustier erstellen. Bitte registrieren Sie sich für unbegrenzte Haustiere.':
          'Du hast bereits ein Haustier als Gast erstellt. Registriere dich, um weitere hinzuzufügen.',
      'Invalid Compact JWS': 'Sitzung abgelaufen. Bitte melde dich erneut an.',
      'Device ID unavailable. Please try again.': 'Geräte-ID nicht verfügbar. Bitte versuchen Sie es erneut.',
    };
    return map[english.trim()] ?? english;
  }

  Future<void> _syncPregnancyNotifications({bool enable = true}) async {
    try {
      final petRepo = Get.find<PetRepository>();
      final petsResult = await petRepo.getUserPets();
      await petsResult.fold((l) async {}, (pets) async {
        final pregCtrl = Get.put(PetPregnancyController());
        for (var pet in pets) {
          if (pet.pregnancyStartDate != null && pet.pregnancyStartDate!.isNotEmpty) {
            await pregCtrl.toggleUpdates(pet, enable);
          }
        }
      });
    } catch (e) {
      log('[SignupController] Failed to sync pregnancy notifications: $e');
    }
  }

  Future<bool> signup({
    required String fullName,
    required String email,
    required String password,
    bool isGuest = false,
  }) async {
    signupFailedMessage = '';
    isLoading.value = true;
    update();
    log('[SignupController] Starting signup process');

    try {
      final result = await _authRepository.signup(
        fullName: fullName.trim(),
        email: email.trim(),
        password: password.trim(),
      );

      return await result.fold(
        (failure) {
          signupFailedMessage = _translateError(failure.message);
          log('[SignupController] Signup failed: ${failure.message}');
          return false;
        },
        (authResponse) async {
          log('[SignupController] Signup successful, user ID: ${authResponse.user.userId}');
          
          // Subscribe to userId topic for notifications
          if (authResponse.user.userId != null && authResponse.user.userId!.isNotEmpty) {
            try {
              await _notificationService.subscribeToTopic(authResponse.user.userId!, userId: authResponse.user.userId!);
              debugPrint('[SignupController] Subscribed to userId topic: ${authResponse.user.userId}');
            } catch (e) {
              debugPrint('[SignupController] Failed to subscribe to userId topic: $e');
            }
          }

          final permissionGranted = await _notificationService.requestPermissions();
          if (!permissionGranted) {
            await _authRepository.updateAiNotificationEnabled(false);
            await _authRepository.updatePregnancyNotificationEnabled(false);
            authResponse.user.isAiNotificationEnabled = false;
            authResponse.user.isPregnancyNotificationEnabled = false;

            if (Get.isRegistered<NotificationController>()) {
              Get.find<NotificationController>().syncPermissionWithServer();
            }
          } else {
            await _authRepository.updateAiNotificationEnabled(true);
            await _authRepository.updatePregnancyNotificationEnabled(true);
            authResponse.user.isAiNotificationEnabled = true;
            authResponse.user.isPregnancyNotificationEnabled = true;

            if (Get.isRegistered<NotificationController>()) {
              Get.find<NotificationController>().forceEnableNotifications();
            }
          }
          
          if (isGuest) return true;

          final success = await _petCreationService.createPetForUser(
            userId: authResponse.user.userId!,
            token: authResponse.token,
            userFullName: authResponse.user.fullName,
          );

          if (!success) {
            signupFailedMessage = 'Haustier konnte nicht erstellt werden.';
            log('[SignupController] Pet creation failed after signup');
          } else {
            log('[SignupController] Pet created successfully after signup');
            triggerDailyAIGenerationOncePerDay();
            if (permissionGranted) {
              await _syncPregnancyNotifications();
            }
          }
          return success;
        },
      );
    } catch (e) {
      signupFailedMessage = 'Ein unerwarteter Fehler ist aufgetreten.';
      log('[SignupController] Unexpected error during signup: $e');
      return false;
    } finally {
      isLoading.value = false;
      update();
      log('[SignupController] Signup process completed');
    }
  }

  void createGuestUser() async {
    LoadingDialog.show();
    isGuestLoading.value = true;
    update();
    log('[SignupController] Starting guest user creation');

    final usageResult = await _authRepository.getGuestUsage();

    final bool canCreatePet = usageResult.fold((_) => true, (usage) => usage.petsCreated < usage.maxPets);

    if (!canCreatePet) {
      LoadingDialog.hide();
      isGuestLoading.value = false;
      update();
      log('[SignupController] Guest user cannot create more pets');

      ErrorBanner.show(
        message: 'Du hast bereits ein Haustier als Gast erstellt.\nRegistriere dich, um weitere hinzuzufügen.',
      );

      final guestResult = await _authRepository.createGuestUser();

      guestResult.fold(
        (failure) {
          LoadingDialog.hide();
          isGuestLoading.value = false;
          update();
          log('[SignupController] Guest creation failed: ${failure.message}');
        },
        (guestId) async {
          final petCreated = await _petCreationService.createPetForGuestUser(guestUserId: guestId);

          LoadingDialog.hide();
          isGuestLoading.value = false;
          update();

          if (petCreated) {
            log('[SignupController] Pet created for guest user');
            triggerDailyAIGenerationOncePerDay();
            
            final permissionGranted = await _notificationService.isPermissionGranted();
            if (permissionGranted) {
              await _syncPregnancyNotifications();
            }
            Get.offAll(() => OnboardingScreen10());
          } else {
            log('[SignupController] Pet creation failed for guest');
          }
        },
      );
      return;
    }

    final guestResult = await _authRepository.createGuestUser();

    guestResult.fold(
      (failure) {
        LoadingDialog.hide();
        isGuestLoading.value = false;
        update();
        ErrorBanner.show(message: _translateError(failure.message));
        log('[SignupController] Guest creation failed: ${failure.message}');
      },
      (guestId) async {
        final petCreated = await _petCreationService.createPetForGuestUser(guestUserId: guestId);

        LoadingDialog.hide();
        isGuestLoading.value = false;
        update();

        if (petCreated) {
          log('[SignupController] Pet created successfully for guest');
          triggerDailyAIGenerationOncePerDay();
          final permissionGranted = await _notificationService.isPermissionGranted();
          if (permissionGranted) {
            await _syncPregnancyNotifications();
          }
          Get.offAll(() => OnboardingScreen10());
        } else {
          ErrorBanner.show(message: 'Haustier konnte nicht erstellt werden.');
          log('[SignupController] Pet creation failed for guest');
        }
      },
    );
  }

  void triggerDailyAIGenerationOncePerDay() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().split('T')[0];
    final lastSuccessful = prefs.getString('last_daily_ai_generation_success');
    if (lastSuccessful == today) {
      log('[DailyAI] Successfully generated today ($today) → no request needed');
      return;
    }

    log('[DailyAI] No successful generation today → attempting now');

    // Set generating flag immediately using SharedPreferences (works even if controller not registered)
    await prefs.setBool('is_generating_daily_notifications', true);

    // Also set flag if NotificationController is available
    if (Get.isRegistered<NotificationController>()) {
      await Get.find<NotificationController>().setGeneratingDailyNotifications(true);
    }

    unawaited(
      Future.microtask(() async {
        try {
          // Check if AI access is restricted before generating notifications
          final isRestricted = await _subscriptionAccessService.isAiAccessRestricted();
          if (isRestricted) {
            log('[DailyAI] AI access is restricted - skipping daily notification generation');
            // Clear generating flag
            final prefs = await SharedPreferences.getInstance();
            await prefs.setBool('is_generating_daily_notifications', false);
            if (Get.isRegistered<NotificationController>()) {
              await Get.find<NotificationController>().setGeneratingDailyNotifications(false);
            }
            return;
          }

          await Future.delayed(const Duration(milliseconds: 1000));

          final result = await Get.find<NotificationRepository>().generateDailyNotifications().timeout(
            const Duration(seconds: 95),
          ); // Increased to match Dio timeout (90s + 5s buffer)

          result.fold(
            (failure) async {
              log('[DailyAI] Generation failed today → will retry tomorrow: ${failure.message}');
              // Clear generating flag on failure
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('is_generating_daily_notifications', false);
              if (Get.isRegistered<NotificationController>()) {
                await Get.find<NotificationController>().setGeneratingDailyNotifications(false);
              }
            },
            (_) async {
              await prefs.setString('last_daily_ai_generation_success', today);
              log('[DailyAI] SUCCESS! Daily tips generated for $today → blocked until tomorrow');

              // Wait a bit for backend to process, then refresh notifications
              await Future.delayed(const Duration(seconds: 2));

              // Try to refresh notifications - retry if controller not ready yet
              for (int i = 0; i < 5; i++) {
                if (Get.isRegistered<NotificationController>()) {
                  try {
                    await Get.find<NotificationController>().getNotifications();
                    log('[DailyAI] Notifications refreshed successfully');
                    // Clear generating flag after successful refresh
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setBool('is_generating_daily_notifications', false);
                    await Get.find<NotificationController>().setGeneratingDailyNotifications(false);
                    break;
                  } catch (e) {
                    log('[DailyAI] Error refreshing notifications: $e');
                  }
                } else {
                  log('[DailyAI] NotificationController not registered yet, waiting... (attempt ${i + 1}/5)');
                  await Future.delayed(const Duration(milliseconds: 500));
                }
              }
            },
          );
        } catch (e, s) {
          log('[DailyAI] Generation crashed → will retry tomorrow: $e', error: e, stackTrace: s);
          // Clear generating flag on exception
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('is_generating_daily_notifications', false);
          if (Get.isRegistered<NotificationController>()) {
            await Get.find<NotificationController>().setGeneratingDailyNotifications(false);
          }
        }
      }),
    );
  }
}
