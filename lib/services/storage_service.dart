import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:dog_ai_app/modules/auth/models/onboarding_model.dart';
import 'package:dog_ai_app/modules/auth/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageFailure {
  final String message;
  StorageFailure(this.message);
}

class StorageService {
  final GetStorage _storage = GetStorage();

  Future<Either<StorageFailure, OnboardingData>> readOnboardingData() async {
    try {
      final data = _storage.read('onboarding_data');
      if (data == null) {
        return Right(OnboardingData());
      }
      final onboarding = OnboardingData()..fromJson(Map<String, dynamic>.from(data));
      return Right(onboarding);
    } catch (e) {
      return Left(StorageFailure('Failed to read onboarding data: $e'));
    }
  }

  Future<Either<StorageFailure, Unit>> writeOnboardingData(OnboardingData data) async {
    try {
      await _storage.write('onboarding_data', data.toJson());
      return const Right(unit);
    } catch (e) {
      return Left(StorageFailure('Failed to write onboarding data: $e'));
    }
  }

  Future<void> clearOnboardingData() async {
    try {
      await _storage.remove('onboarding_data');
      debugPrint('[StorageService] Onboarding data cleared successfully');
    } catch (e) {
      debugPrint('[StorageService] Failed to clear onboarding data: $e');
    }
  }

  void debugPrintStorage() {
    final data = _storage.read('onboarding_data');
    if (data is Map<String, dynamic> && data['isScreen1Completed'] == true) {
      debugPrint('Raw Storage Data (onboarding_data): $data');
    } else {
      debugPrint('Onboarding not completed — skipping print.');
    }
  }
}

class SecureStorage {
  final GetStorage _box = GetStorage();

  static const _tokenKey = 'auth_token';
  static const _userIdKey = 'user_id';
  static const _userKey = 'user_data';
  static const _guestDeviceIdKey = 'guest_device_id';

  Future<SharedPreferences> get _prefs async => SharedPreferences.getInstance();

  Future<void> writeToken(String token) async {
    try {
      final prefs = await _prefs;
      await prefs.setString(_tokenKey, token);
      debugPrint('[SecureStorage] Auth token saved successfully');
    } catch (e) {
      debugPrint('[SecureStorage] Error saving token: $e');
    }
  }

  Future<String?> readToken() async {
    try {
      final prefs = await _prefs;
      final token = prefs.getString(_tokenKey);
      debugPrint('[SecureStorage] Reading auth token: ${token != null ? 'Token found' : 'No token found'}');
      return token;
    } catch (e) {
      debugPrint('[SecureStorage] Error reading token: $e');
      return null;
    }
  }

  Future<void> deleteToken() async {
    try {
      final prefs = await _prefs;
      await prefs.remove(_tokenKey);
      debugPrint('[SecureStorage] Auth token deleted');
    } catch (e) {
      debugPrint('[SecureStorage] Error deleting token: $e');
    }
  }

  Future<void> writeUserId(String userId) async {
    try {
      final prefs = await _prefs;
      await prefs.setString(_userIdKey, userId);
      debugPrint('[SecureStorage] User ID saved: $userId');
    } catch (e) {
      debugPrint('[SecureStorage] Error saving user ID: $e');
    }
  }

  Future<String?> readUserId() async {
    try {
      final prefs = await _prefs;
      final userId = prefs.getString(_userIdKey);
      debugPrint('[SecureStorage] Reading user ID: ${userId ?? 'No user ID found'}');
      return userId;
    } catch (e) {
      debugPrint('[SecureStorage] Error reading user ID: $e');
      return null;
    }
  }

  Future<void> deleteUserId() async {
    try {
      final prefs = await _prefs;
      await prefs.remove(_userIdKey);
      debugPrint('[SecureStorage] User ID deleted');
    } catch (e) {
      debugPrint('[SecureStorage] Error deleting user ID: $e');
    }
  }

  Future<void> writeUser(UserModel user) async {
    try {
      final prefs = await _prefs;
      final userJson = jsonEncode(user.toJson());
      await prefs.setString(_userKey, userJson);
      debugPrint('[SecureStorage] User data saved: ${user.userId}');
    } catch (e) {
      debugPrint('[SecureStorage] Error saving user data: $e');
    }
  }

  Future<UserModel?> readUser() async {
    try {
      final prefs = await _prefs;
      final userJson = prefs.getString(_userKey);
      if (userJson == null) {
        debugPrint('[SecureStorage] No user data found');
        return null;
      }
      final userMap = jsonDecode(userJson) as Map<String, dynamic>;
      final user = UserModel.fromJson(userMap);
      debugPrint('[SecureStorage] User data read: ${user.userId}');
      return user;
    } catch (e) {
      debugPrint('[SecureStorage] Error reading user data: $e');
      return null;
    }
  }

  Future<void> deleteUser() async {
    try {
      final prefs = await _prefs;
      await prefs.remove(_userKey);
      debugPrint('[SecureStorage] User data deleted');
    } catch (e) {
      debugPrint('[SecureStorage] Error deleting user data: $e');
    }
  }

  Future<void> clearAllAuthData() async {
    try {
      final prefs = await _prefs;
      await prefs.remove(_tokenKey);
      await prefs.remove(_userIdKey);
      await prefs.remove(_userKey);
      debugPrint('[SecureStorage] All auth data cleared (token, userId, user data)');
    } catch (e) {
      debugPrint('[SecureStorage] Error clearing auth data: $e');
    }
  }

  Future<String?> readGuestDeviceId() async {
    final id = _box.read(_guestDeviceIdKey);
    debugPrint('[SecureStorage] Guest device-id read: ${id ?? 'null'}');
    return id;
  }

  Future<void> writeGuestDeviceId(String id) async {
    await _box.write(_guestDeviceIdKey, id);
    debugPrint('[SecureStorage] Guest device-id saved: $id');
  }
}
