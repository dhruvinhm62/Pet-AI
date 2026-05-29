import 'dart:async';
import 'dart:developer';

import 'package:dog_ai_app/modules/auth/models/user_model.dart';
import 'package:dog_ai_app/modules/auth/repository/auth_repo.dart';
import 'package:dog_ai_app/modules/notifications/controllers/notification_controller.dart';
import 'package:dog_ai_app/modules/notifications/repository/notifcation_repository.dart';
import 'package:dog_ai_app/modules/pet_profile/controllers/pet_pregnancy_controller.dart';
import 'package:dog_ai_app/modules/pet_profile/repository/pet_repo.dart';
import 'package:dog_ai_app/services/notification_service.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:dog_ai_app/services/subscription_access_service.dart';
import 'package:dog_ai_app/utils/failures.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginController extends GetxController {
  final AuthRepository _authRepository;
  final SecureStorage _secureStorage = SecureStorage();
  final NotificationService _notificationService = NotificationService();
  final SubscriptionAccessService _subscriptionAccessService = SubscriptionAccessService();

  LoginController(this._authRepository);

  bool isLoading = false;
  String loginFailedMessage = '';
  UserModel? user;

  Future<void> loadUserFromStorage() async {
    if (user != null) return;
    final storedUser = await _secureStorage.readUser();
    if (storedUser != null) {
      user = storedUser;
      update();
      log('[LoginController] User loaded from storage: ${user!.userId}');
    } else {
      log('[LoginController] No user found in storage');
    }
  }

  Future<bool> login({required String email, required String password}) async {
    loginFailedMessage = '';
    isLoading = true;
    update();
    log('[LoginController] Starting login process');

    try {
      final result = await _authRepository.login(email: email.trim(), password: password.trim());

      bool success = false;

      await result.fold(
        (Failure failure) {
          loginFailedMessage = _translateError(failure.message);
          success = false;
          debugPrint('[LoginController] Login failed: ${failure.message}');
        },
        (AuthResponse authResponse) async {
          if (authResponse.token.isNotEmpty) {
            await _secureStorage.writeToken(authResponse.token);
            debugPrint('[LoginController] Token saved');
          }

          user = authResponse.user;
          if (user != null) {
            await _secureStorage.writeUser(user!);
            debugPrint('[LoginController] User saved: ${user!.userId}');
          }

          if (user?.userId != null && user!.userId!.isNotEmpty) {
            await _secureStorage.writeUserId(user!.userId!);
            debugPrint('[LoginController] User ID saved: ${user!.userId}');

            // Subscribe to userId topic for notifications
            try {
              await _notificationService.subscribeToTopic(user!.userId!, userId: user!.userId!);
              debugPrint('[LoginController] Subscribed to userId topic: ${user!.userId}');
            } catch (e) {
              debugPrint('[LoginController] Failed to subscribe to userId topic: $e');
            }
          }

          success = true;
          debugPrint('[LoginController] Login successful');
          triggerDailyAIGenerationOncePerDay();

          final permissionGranted = await _notificationService.requestPermissions();
          bool wasPregnancyNotificationEnabled = user?.isPregnancyNotificationEnabled ?? false;
          
          if (!permissionGranted) {
            log('[LoginController] Notification permission denied after login — ensuring switches are OFF');
            await _authRepository.updateAiNotificationEnabled(false);
            await _authRepository.updatePregnancyNotificationEnabled(false);
            if (user != null) {
              user!.isAiNotificationEnabled = false;
              user!.isPregnancyNotificationEnabled = false;
            }

            if (Get.isRegistered<NotificationController>()) {
              Get.find<NotificationController>().syncPermissionWithServer();
            }
          } else {
            log('[LoginController] Notification permission granted after login — ensuring switches are ON');
            await _authRepository.updateAiNotificationEnabled(true);
            await _authRepository.updatePregnancyNotificationEnabled(true);
            if (user != null) {
              user!.isAiNotificationEnabled = true;
              user!.isPregnancyNotificationEnabled = true;
            }

            if (Get.isRegistered<NotificationController>()) {
              Get.find<NotificationController>().forceEnableNotifications();
            }
            
            try {
              final petRepo = Get.find<PetRepository>();
              final petsResult = await petRepo.getUserPets();
              await petsResult.fold((l) async {}, (pets) async {
                final pregCtrl = Get.put(PetPregnancyController());
                for (var pet in pets) {
                  if (pet.pregnancyStartDate != null && pet.pregnancyStartDate!.isNotEmpty) {
                    if (!wasPregnancyNotificationEnabled) {
                      await pregCtrl.toggleUpdates(pet, true);
                    }
                  }
                }
              });
            } catch (e) {
              log('[LoginController] Failed to generate pregnancy notifications during login: $e');
            }
          }
        },
      );

      return success;
    } catch (e, s) {
      loginFailedMessage = 'Ein unerwarteter Fehler ist aufgetreten. Bitte versuchen Sie es später erneut.';
      debugPrint('[LoginController] Unexpected error: $e\n$s');
      return false;
    } finally {
      isLoading = false;
      update();
      log('[LoginController] Login process completed');
    }
  }

  String _translateError(String english) {
    const map = {
      'Invalid credentials': 'Ungültige Anmeldedaten',
      'Network error': 'Netzwerkfehler',
      'An unexpected error occurred. Please try again later.':
          'Ein unerwarteter Fehler ist aufgetreten. Bitte versuchen Sie es später erneut.',
    };
    return map[english] ?? english;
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
          ); // Increased to match Dio timeout (90s + 5s buffer);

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
