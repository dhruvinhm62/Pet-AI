// Project: 	   pet_ai_mobile
// File:    	   store_manager
// Path:    	   lib/store/store_manager.dart
// Author:       Ali Akbar
// Date:        19-10-25 12:49:33 -- Sunday
// Description:

import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:dog_ai_app/services/storage_service.dart';
import 'package:dog_ai_app/store/store_secret.dart';
import 'package:dog_ai_app/store/store_state.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'store_manager.g.dart';

@riverpod
class StoreManager extends _$StoreManager {
  late final String _apiKey = Platform.isIOS ? StoreSecret.appleApiKey : StoreSecret.googleApiKey;
  final SecureStorage _secureStorage = SecureStorage();

  @override
  FutureOr<StoreState> build() async {
    // Initial empty state
    final initial = const StoreState(isLoading: true);
    state = AsyncData(initial);

    try {
      await _initializePurchases();
      final offerings = await _fetchOffers();
      final entitlement = await _checkActiveSubscription();

      return initial.copyWith(
        offerings: offerings,
        availablePackages: offerings?.current?.availablePackages ?? [],
        isInitialized: true,
        isActive: entitlement?.isActive ?? false,
        activeEntitlement: entitlement,
        isLoading: false,
        isPurchasing: false,
      );
    } catch (e) {
      return initial.copyWith(isLoading: false, isPurchasing: false, errorMessage: e.toString());
    }
  }

  /// 🔹 Initialize RevenueCat SDK
  Future<void> _initializePurchases() async {
    log("Initializing RevenueCat...", name: "Store SDK");

    // Get user ID from secure storage
    final userId = await _secureStorage.readUserId();
    log("User ID for RevenueCat: ${userId ?? 'No user ID found'}", name: "Store SDK");

    final configuration = PurchasesConfiguration(_apiKey)
      ..appUserID = userId ?? ''
      ..purchasesAreCompletedBy = const PurchasesAreCompletedByRevenueCat();

    await Purchases.configure(configuration);
    log("RevenueCat Initialized ✅ with User ID: ${userId ?? 'Anonymous'}", name: "Store SDK");
  }

  /// 🔹 Fetch All Offers
  Future<Offerings?> _fetchOffers() async {
    try {
      final offerings = await Purchases.getOfferings();
      log("Offers Fetched", name: "StoreSDK-Offerings");
      return offerings;
    } catch (e) {
      log("Offer fetch failed: $e", name: "StoreSDK-Offerings");
      rethrow;
    }
  }

  /// 🔹 Check if subscription is active
  Future<EntitlementInfo?> _checkActiveSubscription() async {
    try {
      final info = await Purchases.getCustomerInfo();
      final sub = info.entitlements.all[StoreSecret.entitlementID];
      state = AsyncData(state.value!.copyWith(activeEntitlement: sub, isLoading: false, isPurchasing: false));
      final isActive = sub?.isActive ?? false;
      log("Has Subscription = $isActive", name: "Revenue Subscription");
      return sub;
    } catch (e) {
      log("Check sub error: $e", name: "StoreSDK-SubCheck");
      return null;
    }
  }

  /// 🔹 Purchase Subscription
  Future<void> purchase(Package package) async {
    state = AsyncData(state.value!.copyWith(isPurchasing: true, errorMessage: null));
    try {
      final purchaseResult = await Purchases.purchasePackage(package);
      final entitlement = await _checkActiveSubscription();
      final offerings = await _fetchOffers();

      state = AsyncData(
        state.value!.copyWith(
          isActive: entitlement?.isActive ?? false,
          activeEntitlement: purchaseResult.customerInfo.entitlements.active[StoreSecret.entitlementID],
          availablePackages: offerings?.current?.availablePackages ?? [],
          isLoading: false,
          isPurchasing: false,
          errorMessage: null,
        ),
      );
    } on PlatformException catch (e) {
      // Handle RevenueCat specific errors using error helper
      final errorCode = PurchasesErrorHelper.getErrorCode(e);
      String? errorMessage;
      
      switch (errorCode) {
        case PurchasesErrorCode.purchaseCancelledError:
          // User cancelled - don't show as error, just reset state
          errorMessage = null;
          log("Purchase cancelled by user", name: "Store SDK");
          break;
        case PurchasesErrorCode.storeProblemError:
          errorMessage = "Store problem. Please try again later.";
          break;
        case PurchasesErrorCode.purchaseNotAllowedError:
          errorMessage = "Purchase not allowed. Please check your device settings.";
          break;
        case PurchasesErrorCode.purchaseInvalidError:
          errorMessage = "Invalid purchase. Please try again.";
          break;
        case PurchasesErrorCode.networkError:
          errorMessage = "Network error. Please check your connection.";
          break;
        case PurchasesErrorCode.receiptAlreadyInUseError:
          errorMessage = "This purchase is already in use on another device.";
          break;
        default:
          errorMessage = e.message?.isNotEmpty == true ? e.message : "Purchase failed. Please try again.";
      }
      
      state = AsyncData(
        state.value!.copyWith(
          isLoading: false,
          isPurchasing: false,
          errorMessage: errorMessage,
        ),
      );
    } catch (e) {
      log("Unexpected purchase error: $e", name: "Store SDK");
      state = AsyncData(
        state.value!.copyWith(
          isLoading: false,
          isPurchasing: false,
          errorMessage: "An unexpected error occurred. Please try again.",
        ),
      );
    }
  }

  /// 🔹 Restore Previous Subscription
  Future<void> restoreSubscription() async {
    state = AsyncData(state.value!.copyWith(isLoading: true));
    try {
      final info = await Purchases.restorePurchases();
      final sub = info.entitlements.active['pro'];
      final isActive = sub?.isActive ?? false;

      state = AsyncData(state.value!.copyWith(activeEntitlement: sub, isActive: isActive, isLoading: false));
    } catch (e) {
      state = AsyncData(state.value!.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  /// 🔹 Clear active subscription
  void clearActive() {
    state = AsyncData(state.value!.copyWith(isActive: false, activeEntitlement: null));
  }

  /// 🔹 Update user ID in RevenueCat (useful when user logs in)
  Future<void> updateUserId() async {
    try {
      final userId = await _secureStorage.readUserId();
      if (userId != null && userId.isNotEmpty) {
        await Purchases.logIn(userId);
        log("RevenueCat User ID updated: $userId", name: "Store SDK");
      }
    } catch (e) {
      log("Failed to update RevenueCat User ID: $e", name: "Store SDK");
    }
  }

  /// 🔹 Log out user from RevenueCat (useful when user logs out)
  Future<void> logOutUser() async {
    try {
      // Check if store is initialized before attempting logout
      final currentState = state.value;
      if (currentState == null || !currentState.isInitialized) {
        log("RevenueCat not initialized, skipping logout", name: "Store SDK");
        return;
      }

      // Try to get customer info to verify Purchases is configured
      // This will throw if Purchases is not configured
      try {
        await Purchases.getCustomerInfo();
        // If we get here, Purchases is configured, so we can safely log out
        await Purchases.logOut();
        log("RevenueCat User logged out", name: "Store SDK");
      } catch (e) {
        // Purchases is not configured, skip logout
        log("RevenueCat not configured, skipping logout: $e", name: "Store SDK");
      }
    } catch (e) {
      log("Failed to log out RevenueCat User: $e", name: "Store SDK");
    }
  }
}
