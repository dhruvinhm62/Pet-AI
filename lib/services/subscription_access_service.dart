import 'dart:developer';

import 'package:dog_ai_app/modules/subscription/model/subscription_model.dart';
import 'package:dog_ai_app/modules/subscription/repository/subscription_repo.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:get/get.dart';

class SubscriptionAccessService {
  final SecureStorage _secureStorage = SecureStorage();
  SubscriptionRepository? _subscriptionRepo;

  SubscriptionAccessService() {
    try {
      _subscriptionRepo = Get.find<SubscriptionRepository>();
    } catch (e) {
      log('[SubscriptionAccessService] SubscriptionRepository not found: $e');
    }
  }

  /// Check if AI access should be restricted for the current user
  /// Returns true if user is free/trial and 3 days have passed since account creation
  Future<bool> isAiAccessRestricted() async {
    try {
      // Get user from storage
      final user = await _secureStorage.readUser();
      if (user == null) {
        log('[SubscriptionAccessService] No user found - allowing access');
        return false; // Fail open - allow access if user data missing
      }
      // Check if user has createdAt date
      if (user.createdAt == null || user.createdAt!.isEmpty) {
        log('[SubscriptionAccessService] User has no createdAt date - allowing access');
        return false; // Fail open - allow access if date missing
      }

      // Parse user creation date
      final userCreatedDate = DateTime.tryParse(user.createdAt!);
      if (userCreatedDate == null) {
        log('[SubscriptionAccessService] Failed to parse user createdAt date - allowing access');
        return false; // Fail open - allow access if date parsing fails
      }

      // Check if 3 days have passed
      final daysSinceCreation = DateTime.now().difference(userCreatedDate).inDays;
      if (daysSinceCreation < 3) {
        log('[SubscriptionAccessService] User created $daysSinceCreation days ago - allowing access');
        return false; // Less than 3 days - allow access
      }

      // Get subscription status
      if (_subscriptionRepo == null) {
        log('[SubscriptionAccessService] SubscriptionRepository not available - allowing access');
        return false; // Fail open - allow access if repo not available
      }

      final subscriptionResult = await _subscriptionRepo!.getSubscriptionStatus();

      return subscriptionResult.fold(
        (failure) {
          // If subscription API fails, allow access (fail open)
          log('[SubscriptionAccessService] Failed to get subscription status: ${failure.message} - allowing access');
          return false;
        },
        (subscription) {
          // Check if user is free or trial
          final isFreeOrTrial =
              subscription.subscriptionType == SubscriptionType.free ||
              subscription.subscriptionType == SubscriptionType.trial ||
              subscription.subscriptionType == SubscriptionType.cancelled;


          if (!isFreeOrTrial) {
            log('[SubscriptionAccessService] User has premium subscription - allowing access');
            return false; // Premium users are not restricted
          }

          // User is free/trial and 3+ days have passed - restrict access
          log(
            '[SubscriptionAccessService] User is ${subscription.subscriptionType.value} and $daysSinceCreation days have passed - restricting access',
          );
          return true;
        },
      );
    } catch (e, stackTrace) {
      log('[SubscriptionAccessService] Error checking access restriction: $e\n$stackTrace');
      // Fail open - allow access on any error
      return false;
    }
  }
}
