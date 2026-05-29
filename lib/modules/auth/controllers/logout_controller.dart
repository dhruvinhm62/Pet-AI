import 'package:dog_ai_app/modules/auth/repository/auth_repo.dart';
import 'package:dog_ai_app/modules/auth/views/onboarding_screen1.dart';
import 'package:dog_ai_app/modules/pet_profile/controllers/home_controller.dart';
import 'package:dog_ai_app/modules/notifications/controllers/notification_controller.dart';
import 'package:dog_ai_app/modules/chat/controller/ai_chat_controller.dart';
import 'package:dog_ai_app/modules/profile/controllers/profile_controller.dart';
import 'package:dog_ai_app/services/notification_service.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:dog_ai_app/store/store_manager.dart';
import 'package:dog_ai_app/widgets/error_banner.dart';
import 'package:dog_ai_app/widgets/loading_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LogoutController extends GetxController {
  final AuthRepository _authRepository;
  final SecureStorage _secureStorage = SecureStorage();

  LogoutController(this._authRepository);

  bool isLoggingOut = false;

  Future<void> logout({required BuildContext context, WidgetRef? ref}) async {
    if (isLoggingOut) return;

    isLoggingOut = true;
    update();

    LoadingDialog.show();

    try {
      // Get userId BEFORE deleting it, so we can unsubscribe
      final userId = await _secureStorage.readUserId();

      final token = await _secureStorage.readToken();

      if (token != null && token.isNotEmpty) {
        final result = await _authRepository.logout();
        result.fold(
          (failure) => debugPrint('[LogoutController] Server logout failed: ${failure.message}'),
          (_) => debugPrint('[LogoutController] Server logout successful'),
        );
      }

      // Unsubscribe from userId topic before deleting credentials
      if (userId != null && userId.isNotEmpty) {
        try {
          final notificationService = NotificationService();
          await notificationService.unsubscribeFromTopic(userId, userId: userId);
          debugPrint('[LogoutController] Unsubscribed from userId topic: $userId');
        } catch (e) {
          debugPrint('[LogoutController] Failed to unsubscribe from userId topic: $e');
        }
      }

      // Safely unsubscribe from pet notification topics
      try {
        if (Get.isRegistered<HomeController>() && Get.isRegistered<NotificationService>()) {
          final homeController = Get.find<HomeController>();
          final notificationService = Get.find<NotificationService>();
          for (var pet in homeController.pets) {
            // Unsubscribe from petId topic without userId prefix (backend sends to petId directly)
            await notificationService.unsubscribeFromTopic(pet.petId, userId: userId, addUserIdPrefix: false);
          }
          debugPrint('[LogoutController] Unsubscribed from all pet topics');
        }
      } catch (e) {
        debugPrint('[LogoutController] Failed to unsubscribe from pet topics: $e');
      }

      await _secureStorage.deleteToken();
      await _secureStorage.deleteUser();
      await _secureStorage.deleteUserId();

      // Clear daily AI notification SharedPreferences
      await _clearDailyAIPreferences();

      // Delete permanent user-specific controllers
      _deleteUserControllers();

      debugPrint('[LogoutController] Local credentials cleared');

      if (ref != null) {
        try {
          // Check if store manager provider is available and initialized
          final storeState = ref.read(storeManagerProvider);
          if (storeState.hasValue && storeState.value != null) {
            final storeManager = ref.read(storeManagerProvider.notifier);
            await storeManager.logOutUser();
            debugPrint('[LogoutController] Store manager cleared');
          } else {
            debugPrint('[LogoutController] Store manager not initialized, skipping logout');
          }
        } catch (e) {
          debugPrint('[LogoutController] Failed to clear store manager: $e');
        }
      }

      if (context.mounted) {
        LoadingDialog.dismiss(context);
        Get.offAll(() => OnboardingScreen1());
      }
    } catch (e, stackTrace) {
      debugPrint('[LogoutController] Exception during logout: $e');
      debugPrint('[LogoutController] Stack: $stackTrace');

      if (context.mounted) {
        LoadingDialog.dismiss(context);
        ErrorBanner.show(message: 'Abmeldung fehlgeschlagen. Bitte versuchen Sie es erneut.');
      }
    } finally {
      isLoggingOut = false;
      update();
    }
  }

  Future<void> deleteAccount({required BuildContext context, WidgetRef? ref}) async {
    final token = await _secureStorage.readToken();
    final userId = await _secureStorage.readUserId();

    if (token == userId) {
      ErrorBanner.show(message: 'Gastkonten können nicht gelöscht werden. Bitte registrieren Sie sich zuerst.');
      return;
    }

    LoadingDialog.show();

    try {
      final result = await _authRepository.deleteUser();
      await result.fold(
        (failure) async {
          debugPrint('[LogoutController] Account deletion failed: ${failure.message}');

          await _clearLocalData(context, ref);
          ErrorBanner.show(message: failure.message);
        },
        (_) async {
          debugPrint('[LogoutController] Account deleted successfully');
          await _clearLocalData(context, ref);
        },
      );
    } catch (e, stackTrace) {
      debugPrint('[LogoutController] Exception during deleteAccount: $e');
      debugPrint('[LogoutController] Stack: $stackTrace');

      await _clearLocalData(context, ref);
      ErrorBanner.show(message: 'Ein unerwarteter Fehler ist aufgetreten.');
    }
  }

  Future<void> _clearLocalData(BuildContext context, WidgetRef? ref) async {
    // Get userId BEFORE deleting it, so we can unsubscribe
    final userId = await _secureStorage.readUserId();

    // Unsubscribe from userId topic before deleting credentials
    if (userId != null && userId.isNotEmpty) {
      try {
        final notificationService = NotificationService();
        await notificationService.unsubscribeFromTopic(userId, userId: userId);
        debugPrint('[LogoutController] Unsubscribed from userId topic: $userId');
      } catch (e) {
        debugPrint('[LogoutController] Failed to unsubscribe from userId topic: $e');
      }
    }

    // Safely unsubscribe from pet notification topics
    try {
      if (Get.isRegistered<HomeController>() && Get.isRegistered<NotificationService>()) {
        final homeController = Get.find<HomeController>();
        final notificationService = Get.find<NotificationService>();
        for (var pet in homeController.pets) {
          // Unsubscribe from petId topic without userId prefix (backend sends to petId directly)
          await notificationService.unsubscribeFromTopic(pet.petId, userId: userId, addUserIdPrefix: false);
        }
        debugPrint('[LogoutController] Unsubscribed from all pet topics');
      }
    } catch (e) {
      debugPrint('[LogoutController] Failed to unsubscribe from pet topics: $e');
    }

    await _secureStorage.deleteToken();
    await _secureStorage.deleteUser();
    await _secureStorage.deleteUserId();

    // Clear daily AI notification SharedPreferences
    await _clearDailyAIPreferences();

    // Delete permanent user-specific controllers
    _deleteUserControllers();

    if (ref != null) {
      try {
        // Check if store manager provider is available and initialized
        final storeState = ref.read(storeManagerProvider);
        if (storeState.hasValue && storeState.value != null) {
          final storeManager = ref.read(storeManagerProvider.notifier);
          await storeManager.logOutUser();
        } else {
          debugPrint('[LogoutController] Store manager not initialized, skipping logout');
        }
      } catch (e) {
        debugPrint('[LogoutController] Failed to clear store manager: $e');
      }
    }

    if (context.mounted) {
      final prefs = await SharedPreferences.getInstance();
      prefs.clear();
      LoadingDialog.dismiss(context);
      Get.offAll(() => OnboardingScreen1());
    }
  }

  Future<void> _clearDailyAIPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('last_daily_ai_generation_success');
      await prefs.remove('is_generating_daily_notifications');
      debugPrint('[LogoutController] Daily AI notification preferences cleared');
    } catch (e) {
      debugPrint('[LogoutController] Failed to clear daily AI preferences: $e');
    }
  }

  void _deleteUserControllers() {
    try {
      Get.delete<HomeController>(force: true);
      Get.delete<NotificationController>(force: true);
      Get.delete<AiChatController>(force: true);
      Get.delete<ProfileController>(force: true);
      debugPrint('[LogoutController] Deleted all user-specific permanent controllers');
    } catch (e) {
      debugPrint('[LogoutController] Error deleting user controllers: $e');
    }
  }
}
