import 'dart:developer';
import 'dart:async'; 
import 'package:dog_ai_app/modules/auth/models/onboarding_model.dart';
import 'package:dog_ai_app/modules/notifications/controllers/notification_controller.dart';
import 'package:dog_ai_app/modules/notifications/repository/notifcation_repository.dart';
import 'package:dog_ai_app/services/notification_service.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:dog_ai_app/services/subscription_access_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';


class SplashScreenController extends GetxController with GetSingleTickerProviderStateMixin {
  final StorageService storageService = Get.find<StorageService>();
  final OnboardingData onboardingData = Get.find<OnboardingData>();
  final SubscriptionAccessService _subscriptionAccessService = SubscriptionAccessService();
  final box = GetStorage();

  @override
  void onInit() {
    super.onInit();
    initializeNotificationService();
  }

  Future<void> initializeNotificationService() async {
    final notificationService = Get.find<NotificationService>();
    await notificationService.initialize();
    log('[SplashScreenController] Notification service initialized');
  }

  Future<bool> isOnboardingComplete() async {
    final userToken = await SecureStorage().readToken();
    await SecureStorage().readUserId(); 
    debugPrint('SplashScreen userToken: $userToken');

    if (userToken == null) {
      log('[SplashScreenController] No user token → going to onboarding');
      return false;
    }
   triggerDailyAIGenerationOncePerDay();
    final result = await storageService.readOnboardingData();
    return result.fold(
      (failure) {
        debugPrint('SplashScreen load failed: ${failure.message}');
        return false;
      },
      (data) {
        onboardingData.fromJson(data.toJson());
        debugPrint('SplashScreen onboarding data loaded');
        return true;
      },
    );
  }

 void triggerDailyAIGenerationOncePerDay() async {
  final prefs = await SharedPreferences.getInstance();
  final today = DateTime.now().toIso8601String().split('T')[0];
  final lastSuccessful = prefs.getString('last_daily_ai_generation_success');

  // Already successfully generated today → skip completely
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

        final result = await Get.find<NotificationRepository>()
            .generateDailyNotifications()
            .timeout(const Duration(seconds: 95)); // Increased to match Dio timeout (90s + 5s buffer)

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