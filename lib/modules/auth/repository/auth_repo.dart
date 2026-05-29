import 'package:dartz/dartz.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:dog_ai_app/modules/auth/models/user_model.dart';
import 'package:dog_ai_app/modules/pet_profile/repository/pet_repo.dart';
import 'package:dog_ai_app/services/api_service.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:dog_ai_app/utils/api_endpoints.dart';
import 'package:dog_ai_app/utils/failures.dart';
import 'package:dog_ai_app/utils/methods.dart';
import 'package:flutter/foundation.dart';

class GuestUsage {
  final int petsCreated;
  final int maxPets;

  GuestUsage({required this.petsCreated, required this.maxPets});

  factory GuestUsage.fromJson(Map<String, dynamic> json) {
    return GuestUsage(petsCreated: json['petsCreated'] ?? 0, maxPets: json['maxPets'] ?? 1);
  }
}

class AuthRepository {
  final ApiService _apiService;
  final SecureStorage _secureStorage = SecureStorage();

  AuthRepository(this._apiService);

  Future<String?> _getDeviceId() async {
    try {
      final BaseDeviceInfo deviceInfo = await Methods.getDeviceInfo();
      String? deviceId;
      if (deviceInfo is IosDeviceInfo) {
        deviceId = deviceInfo.identifierForVendor;
      } else if (deviceInfo is AndroidDeviceInfo) {
        deviceId = deviceInfo.id;
      }
      if (deviceId == null || deviceId.isEmpty) {
        debugPrint('[REPO] Device ID is null or empty');
        return null;
      }
      debugPrint('[REPO] Device ID: $deviceId');
      return deviceId;
    } catch (e) {
      debugPrint('[REPO] Failed to get device ID: $e');
      return null;
    }
  }

  Future<Either<Failure, AuthResponse>> signup({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      debugPrint('[REPO SIGNUP] Request to $email');
      final deviceId = await _getDeviceId();
      if (deviceId == null) {
        return Left(ServerFailure('Device ID unavailable. Please try again.'));
      }
      final response = await _apiService.dio.post(
        ApiEndpoints.signup,
        data: {'full_name': fullName, 'email': email, 'password': password, 'device_id': deviceId},
      );
      debugPrint('[REPO SIGNUP] Response to ${response.statusCode} ${response.data}');
      if (response.statusCode == 201 || response.statusCode == 200) {
        // Clear previous auth data before storing new credentials
        await _secureStorage.clearAllAuthData();
        final authResponse = AuthResponse.fromJson(response.data['data']);
        await _secureStorage.writeToken(authResponse.token);
        await _secureStorage.writeUserId(authResponse.user.userId!);
        await _secureStorage.writeUser(authResponse.user);
        debugPrint('[REPO SIGNUP] User stored successfully: ${authResponse.user.fullName}');
        return Right(authResponse);
      }
      return Left(ServerFailure(_apiService.extractErrorMessage(response.data)));
    } on DioException catch (e) {
      debugPrint('[REPO SIGNUP] DioException to ${e.response?.data ?? e.message}');
      if (e.response != null) {
        return Left(ServerFailure(_apiService.extractErrorMessage(e.response!.data)));
      }
      return Left(NetworkFailure(e.message ?? 'Network error'));
    } catch (e) {
      debugPrint('[REPO SIGNUP] Exception to $e');
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, AuthResponse>> login({required String email, required String password}) async {
    try {
      debugPrint('[REPO LOGIN] Request to $email');
      final response = await _apiService.dio.post(ApiEndpoints.login, data: {'email': email, 'password': password});
      debugPrint('[REPO LOGIN] Response to ${response.statusCode} ${response.data}');
      if (response.statusCode == 200) {
        // Clear previous auth data before storing new credentials
        await _secureStorage.clearAllAuthData();
        final authResponse = AuthResponse.fromJson(response.data['data']);
        await _secureStorage.writeToken(authResponse.token);
        await _secureStorage.writeUserId(authResponse.user.userId!);
        await _secureStorage.writeUser(authResponse.user);
        debugPrint('[REPO LOGIN] User stored successfully: ${authResponse.user.fullName}');
        return Right(authResponse);
      } else {
        return Left(ServerFailure(_apiService.extractErrorMessage(response.data)));
      }
    } on DioException catch (e) {
      debugPrint('[REPO LOGIN] DioException to ${e.response?.data ?? e.message}');
      if (e.response != null) {
        return Left(ServerFailure(_apiService.extractErrorMessage(e.response!.data)));
      } else {
        return Left(NetworkFailure(e.message ?? 'Network error'));
      }
    } catch (e) {
      debugPrint('[REPO LOGIN] Exception to $e');
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, bool>> logout() async {
    final token = await _secureStorage.readToken();
    if (token == null) {
      debugPrint('[REPO LOGOUT] No token found');
      return Left(ServerFailure('No token found'));
    }
    try {
      debugPrint('[REPO LOGOUT] Sending logout request (token will be added by interceptor)');
      // Rely on ApiService interceptor to add Authorization header automatically
      final response = await _apiService.dio.post(ApiEndpoints.logout);
      debugPrint('[REPO LOGOUT] Response to ${response.statusCode} ${response.data}');
      if (response.statusCode == 200) {
        // Clear all auth data (token, userId, user data)
        await _secureStorage.deleteToken();
        await _secureStorage.deleteUserId();
        await _secureStorage.deleteUser();
        debugPrint('[REPO LOGOUT] All auth data cleared');
        return const Right(true);
      } else {
        return Left(ServerFailure(_apiService.extractErrorMessage(response.data)));
      }
    } on DioException catch (e) {
      debugPrint('[REPO LOGOUT] DioException to ${e.response?.data ?? e.message}');
      if (e.response != null) {
        return Left(ServerFailure(_apiService.extractErrorMessage(e.response!.data)));
      } else {
        return Left(NetworkFailure(e.message ?? 'Network error'));
      }
    } catch (e) {
      debugPrint('[REPO LOGOUT] Exception to $e');
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<ApiFailure, UserModel>> getUser() async {
    try {
      final userId = await _secureStorage.readUserId();
      final response = await _apiService.dio.get(ApiEndpoints.getUser, queryParameters: {'userId': userId ?? ''});
      if (response.statusCode == 200) {
        return Right(UserModel.fromJson(response.data['data']));
      }
      return Left(ApiFailure('Failed to load notifications. Please try again later.'));
    } on DioException catch (e) {
      final msg = e.response != null ? _apiService.extractErrorMessage(e.response!.data) : e.message ?? 'Network error';
      return Left(ApiFailure(msg));
    } catch (e) {
      return Left(ApiFailure('Failed to load notifications. Please try again later.'));
    }
  }

  Future<Either<ApiFailure, bool>> updateUser(String fullName, String email) async {
    try {
      final response = await _apiService.dio.put(ApiEndpoints.user, data: {'full_name': fullName, 'email': email});
      if (response.statusCode == 200) {
        return Right(true);
      }
      return Left(ApiFailure('Unknown error while updating profile.'));
    } on DioException catch (_) {
      return Left(ApiFailure('Unknown error while updating profile.'));
    } catch (e) {
      return Left(ApiFailure('Unknown error while updating profile.'));
    }
  }


  Future<Either<ApiFailure, bool>> updateAiNotificationEnabled(bool enabled) async {
    try {
      final response = await _apiService.dio.put(
        ApiEndpoints.user,
        data: {'is_ai_notification_enabled': enabled},
      );
      if (response.statusCode == 200) {
        return Right(true);
      }
      return Left(ApiFailure('Failed to update notification preference.'));
    } on DioException catch (e) {
      final msg = e.response?.data != null
          ? _apiService.extractErrorMessage(e.response!.data)
          : e.message ?? 'Network error';
      return Left(ApiFailure(msg));
    } catch (e) {
      return Left(ApiFailure('Unexpected error while updating notification preference.'));
    }
  }

  Future<Either<ApiFailure, bool>> updatePregnancyNotificationEnabled(bool enabled) async {
    try {
      final response = await _apiService.dio.put(
        ApiEndpoints.user,
        data: {'is_pregnancy_notification_enabled': enabled},
      );
      if (response.statusCode == 200) {
        return Right(true);
      }
      return Left(ApiFailure('Failed to update pregnancy notification preference.'));
    } on DioException catch (e) {
      final msg = e.response?.data != null
          ? _apiService.extractErrorMessage(e.response!.data)
          : e.message ?? 'Network error';
      return Left(ApiFailure(msg));
    } catch (e) {
      return Left(ApiFailure('Unexpected error while updating pregnancy notification preference.'));
    }
  }

  Future<Either<ApiFailure, String>> createGuestUser() async {
    try {
      final deviceId = await _getDeviceId();
      if (deviceId == null) {
        return Left(ApiFailure('Device ID unavailable. Please try again.'));
      }
      final createResp = await _apiService.dio.post(ApiEndpoints.createGuestUser, data: {"device_id": deviceId});
      if (createResp.statusCode == 200) {
        // Clear previous auth data before storing new guest credentials
        await _secureStorage.clearAllAuthData();
        final guestId = createResp.data['data']['id'] as String;
        final savedDeviceId = createResp.data['data']['device_id'] as String;
        await _secureStorage.writeGuestDeviceId(savedDeviceId);
        await _secureStorage.writeToken(guestId);
        await _secureStorage.writeUserId(guestId);
        return Right(guestId);
      }
      if (createResp.statusCode == 400) {
        final msg = _apiService.extractErrorMessage(createResp.data);
        if (msg.contains('already exists')) {
          return await _fetchGuestByDeviceId(deviceId);
        }
      }
      return Left(ApiFailure('Failed to create guest user.'));
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        final msg = _apiService.extractErrorMessage(e.response!.data);
        if (msg.contains('already exists')) {
          final deviceId = await _getDeviceId();
          if (deviceId != null) {
            return await _fetchGuestByDeviceId(deviceId);
          }
        }
      }
      final errorMsg = e.response?.data != null
          ? _apiService.extractErrorMessage(e.response!.data)
          : e.message ?? 'Network error';
      return Left(ApiFailure(errorMsg));
    } catch (e) {
      return Left(ApiFailure('Unexpected error: $e'));
    }
  }

  Future<Either<ApiFailure, String>> _fetchGuestByDeviceId(String deviceId) async {
    try {
      final resp = await _apiService.dio.get(ApiEndpoints.guestUserDetail, queryParameters: {'device_id': deviceId});
      if (resp.statusCode == 200) {
        // Clear previous auth data before storing new guest credentials
        await _secureStorage.clearAllAuthData();
        final guestId = resp.data['data']['id'] as String;
        final savedDeviceId = resp.data['data']['device_id'] as String;
        await _secureStorage.writeGuestDeviceId(savedDeviceId);
        await _secureStorage.writeToken(guestId);
        await _secureStorage.writeUserId(guestId);
        return Right(guestId);
      }
      if (resp.statusCode == 404) {
        return Left(ApiFailure('Guest user not found.'));
      }
      return Left(ApiFailure('Failed to fetch guest details.'));
    } on DioException catch (e) {
      final msg = e.response?.data != null
          ? _apiService.extractErrorMessage(e.response!.data)
          : e.message ?? 'Network error';
      return Left(ApiFailure(msg));
    } catch (e) {
      return Left(ApiFailure('Unexpected error: $e'));
    }
  }

  Future<Either<ApiFailure, GuestUsage>> getGuestUsage() async {
    final deviceId = await _getDeviceId();
    if (deviceId == null) {
      return Left(ApiFailure('Device ID unavailable'));
    }
    try {
      final response = await _apiService.dio.get(
        ApiEndpoints.guestUserUsage,
        options: Options(headers: {'X-Device-ID': deviceId}),
      );
      if (response.statusCode == 200) {
        return Right(GuestUsage.fromJson(response.data['data']));
      }
      return Left(ApiFailure('Failed to fetch guest usage'));
    } on DioException catch (e) {
      return Left(
        ApiFailure(e.response?.data != null ? _apiService.extractErrorMessage(e.response!.data) : 'Network error'),
      );
    } catch (e) {
      return Left(ApiFailure('Unexpected error'));
    }
  }

  Future<Either<ApiFailure, bool>> deleteUser() async {
    try {
      final response = await _apiService.dio.delete(ApiEndpoints.user);
      if (response.statusCode == 200) {
        return Right(true);
      }
      return Left(ApiFailure('Unbekannter Fehler beim Löschen des Benutzers.'));
    } on DioException catch (_) {
      return Left(ApiFailure('Unbekannter Fehler beim Löschen des Benutzers.'));
    } catch (e) {
      return Left(ApiFailure('Unbekannter Fehler beim Löschen des Benutzers.'));
    }
  }

  Future<Either<Failure, Unit>> requestResetPassword(String email) async {
    try {
      final response = await _apiService.dio.post(ApiEndpoints.requestResetPassword, data: {"email": email});
      if (response.statusCode == 200) {
        return const Right(unit);
      }
      return Left(ServerFailure("Request reset failed: ${response.statusMessage}"));
    } on DioException catch (e) {
      final msg = e.response?.data != null
          ? _apiService.extractErrorMessage(e.response!.data)
          : e.message ?? "Network error";
      debugPrint("[REPO] requestResetPassword failed: $msg");
      return Left(ServerFailure("Ungültige oder nicht registrierte E-Mail-Adresse"));
    } catch (e) {
      debugPrint("[REPO] Unexpected error in requestResetPassword: $e");
      return Left(ServerFailure("Ein unerwarteter Fehler ist aufgetreten"));
    }
  }

  Future<Either<Failure, String>> verifyResetCode(String email, String code) async {
    try {
      final response = await _apiService.dio.post(
        ApiEndpoints.verifyResetCode,
        data: {"email": email, "reset_code": code},
      );
      if (response.statusCode == 200) {
        final token = response.data['data']['reset_token'] as String;
        return Right(token);
      }
      return Left(ServerFailure("Invalid response from verify code"));
    } on DioException catch (e) {
      final msg = e.response?.data != null
          ? _apiService.extractErrorMessage(e.response!.data)
          : e.message ?? "Unknown error";
      debugPrint("[REPO] verifyResetCode failed: $msg | Code: $code");
      if (e.response?.statusCode == 400) {
        return Left(ServerFailure("Ungültiger oder abgelaufener Code"));
      }
      if (e.response?.statusCode == 404) {
        return Left(ServerFailure("Benutzer nicht gefunden"));
      }
      return Left(ServerFailure("Code-Verifizierung fehlgeschlagen"));
    } catch (e) {
      debugPrint("[REPO] Unexpected error in verifyResetCode: $e");
      return Left(ServerFailure("Ein unerwarteter Fehler ist aufgetreten"));
    }
  }

  Future<Either<Failure, Unit>> resetPassword(String resetToken, String newPassword) async {
    try {
      final response = await _apiService.dio.post(
        ApiEndpoints.resetPassword,
        data: {"reset_token": resetToken, "new_password": newPassword},
      );
      if (response.statusCode == 200) {
        return const Right(unit);
      }
      return Left(ServerFailure("Reset password failed"));
    } on DioException catch (e) {
      final msg = e.response?.data != null
          ? _apiService.extractErrorMessage(e.response!.data)
          : e.message ?? "Network error";
      debugPrint("[REPO] resetPassword failed: $msg | Token valid? ${resetToken.isNotEmpty}");
      return Left(ServerFailure("Passwort konnte nicht zurückgesetzt werden"));
    } catch (e) {
      debugPrint("[REPO] Unexpected error in resetPassword: $e");
      return Left(ServerFailure("Ein unerwarteter Fehler ist aufgetreten"));
    }
  }

  Future<Either<Failure, Unit>> resendResetCode(String email) async {
    try {
      final response = await _apiService.dio.post(ApiEndpoints.resendResetCode, data: {"email": email});
      if (response.statusCode == 200) {
        return const Right(unit);
      }
      return Left(ServerFailure("Resend failed"));
    } on DioException catch (e) {
      final msg = e.response?.data != null ? _apiService.extractErrorMessage(e.response!.data) : "Network error";
      debugPrint("[REPO] resendResetCode failed: $msg");
      return Left(ServerFailure("Code konnte nicht erneut gesendet werden"));
    } catch (e) {
      debugPrint("[REPO] Unexpected error in resendResetCode: $e");
      return Left(ServerFailure("Ein unerwarteter Fehler ist aufgetreten"));
    }
  }
}
