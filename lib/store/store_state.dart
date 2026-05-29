// Project: 	   pet_ai_mobile
// File:    	   store_manager_state
// Path:    	   lib/store/store_manager_state.dart
// Author:       Ali Akbar
// Date:        19-10-25 12:47:41 -- Sunday
// Description:

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:purchases_flutter/models/entitlement_info_wrapper.dart';
import 'package:purchases_flutter/models/offerings_wrapper.dart';
import 'package:purchases_flutter/models/package_wrapper.dart';

part 'store_state.freezed.dart';

@freezed
abstract class StoreState with _$StoreState {
  const factory StoreState({
    @Default(false) bool isInitialized,
    @Default(false) bool isLoading,
    @Default(false) bool isActive,
    @Default(false) bool isPurchasing,
    EntitlementInfo? activeEntitlement,
    Offerings? offerings,
    @Default([]) List<Package> availablePackages,
    String? errorMessage,
  }) = _StoreState;
}
