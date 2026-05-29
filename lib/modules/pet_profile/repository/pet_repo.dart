import 'package:dartz/dartz.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:dog_ai_app/modules/auth/models/onboarding_model.dart';
import 'package:dog_ai_app/modules/pet_profile/models/pet_model.dart';
import 'package:dog_ai_app/services/api_service.dart';
import 'package:dog_ai_app/services/notification_service.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:dog_ai_app/utils/api_endpoints.dart';
import 'package:dog_ai_app/utils/failures.dart';
import 'package:dog_ai_app/utils/methods.dart';
import 'package:flutter/material.dart';

class ApiFailure {
  final String message;
  ApiFailure(this.message);
}

class PetRepository {
  final StorageService _storageService = StorageService();
  final SecureStorage _secureStorage = SecureStorage();
  final ApiService _apiService = ApiService();
  final NotificationService _notificationService = NotificationService();

  Future<Either<ApiFailure, PetModel>> createPet({PetModel? pet}) async {
    debugPrint('[PetRepository] createPet: Starting pet creation');
    try {
      final userId = await _secureStorage.readUserId();

      if (userId == null) {
        debugPrint('[PetRepository] createPet: User ID is null');
        return Left(ApiFailure('Missing auth token or user ID'));
      }
      debugPrint('[PetRepository] createPet: User ID: $userId');

      Map<String, dynamic> payload = {};

      if (pet != null) {
        debugPrint('[PetRepository] createPet: Pet provided. Name: ${pet.name}');
        if (pet.name.trim().isEmpty) {
          debugPrint('[PetRepository] createPet: Pet name is empty');
          return Left(ApiFailure('Pet name is required'));
        }

        payload = {
          'owner_id': userId,
          'name': pet.name,
          'profile_photo': pet.profilePhoto,
          'cover_photo': pet.coverPhoto,
          'age': pet.age,
          'weight': pet.weight,
          'sex': pet.sex,
          'current_medications': pet.currentMedications,
          'medication_allergies': pet.medicationAllergies,
          'health_conditions': pet.healthConditions,
          'dog_breed': pet.dogBreed,
          'training': pet.training,
          'diet_preferences': pet.dietPreferences,
          'activity_level': pet.activityLevel,
          'worms': pet.worms,
          'fleas_ticks': pet.fleasTicks,
          'vaccination': pet.vaccination,
          'pregnancy_start_date': pet.pregnancyStartDate,
          'user_id': userId,
        };
        debugPrint('[PetRepository] createPet: Payload created with ${payload.length} fields');
      } else {
        debugPrint('[PetRepository] createPet: No pet provided, using onboarding data');
        final onboardingResult = await _storageService.readOnboardingData();

        if (onboardingResult.isLeft()) {
          final error = onboardingResult.fold((l) => l.message, (r) => 'Unknown error');
          debugPrint('[PetRepository] createPet: Onboarding data read failed: $error');
          return Left(ApiFailure(error));
        }

        final onboarding = onboardingResult.getOrElse(() => OnboardingData());

        if (onboarding.dogName.trim().isEmpty) {
          debugPrint('[PetRepository] createPet: Dog name is empty in onboarding data');
          return Left(ApiFailure('Dog name is missing or empty in onboarding data'));
        }

        payload = {
          'owner_id': userId,
          'name': onboarding.dogName,
          'age': onboarding.dogAge.isNotEmpty ? onboarding.dogAge : null,
          'weight': onboarding.dogWeight.isNotEmpty ? onboarding.dogWeight : null,
          'pregnancy_start_date': _formatDate(onboarding.matingDate),
          'dog_breed': onboarding.dogBreed.isNotEmpty ? onboarding.dogBreed : null,
          'user_id': userId,
          'health_conditions': '',
          'training': '',
          'diet_preferences': '',
          'activity_level': '',
          'worms': '',
          'fleas_ticks': '',
          'vaccination': '',
        };
      }

      debugPrint('[PetRepository] createPet: Removing null/empty values from payload');
      payload.removeWhere((key, value) => value == null || (value is String && value.isEmpty));
      debugPrint('[PetRepository] createPet: Payload after cleanup: $payload');

      debugPrint('[PetRepository] createPet: Getting device info');
      BaseDeviceInfo device = await Methods.getDeviceInfo();

      debugPrint('[PetRepository] createPet: Sending POST request to ${ApiEndpoints.createPet}');
      final response = await _apiService.dio.post(
        ApiEndpoints.createPet,
        data: payload,
        options: Options(headers: {'X-Device-ID': device.data['identifierForVendor']}),
      );
      debugPrint('[PetRepository] createPet: Response received. Status: ${response.statusCode}');
      
      if (response.statusCode == 201 && response.data['data'] != null) {
        debugPrint('[PetRepository] createPet: Parsing response data');
        try {
          final petResponse = PetModel.fromJson(response.data['data']);
          debugPrint('[PetRepository] createPet: PetModel parsed successfully. Pet ID: ${petResponse.petId}');

          if (pet == null) {
            debugPrint('[PetRepository] createPet: Clearing onboarding data');
            await _storageService.clearOnboardingData();
          }

          debugPrint('[PetRepository] createPet: Returning success');
          return Right(petResponse);
        } catch (e, stackTrace) {
          debugPrint('[PetRepository] createPet: Error parsing PetModel: $e');
          debugPrint('[PetRepository] createPet: Stack trace: $stackTrace');
          debugPrint('[PetRepository] createPet: Response data: ${response.data['data']}');
          return Left(ApiFailure('Error parsing pet response: $e'));
        }
      }

      debugPrint('[PetRepository] createPet: Request failed or no data in response');
      final errorMsg = _apiService.extractErrorMessage(response.data);
      debugPrint('[PetRepository] createPet: Error message: $errorMsg');
      return Left(ApiFailure(errorMsg));
    } on DioException catch (e) {
      debugPrint('[PetRepository] createPet: DioException: ${e.message}');
      debugPrint('[PetRepository] createPet: Response: ${e.response?.data}');
      final msg = e.response != null ? _apiService.extractErrorMessage(e.response!.data) : e.message ?? 'Network error';
      return Left(ApiFailure(msg));
    } catch (e, stackTrace) {
      debugPrint('[PetRepository] createPet: Unexpected error: $e');
      debugPrint('[PetRepository] createPet: Stack trace: $stackTrace');
      return Left(ApiFailure('Unexpected error: $e'));
    }
  }

  Future<Either<ApiFailure, List<PetModel>>> getUserPets() async {
    try {
      final userId = await _secureStorage.readUserId();
      debugPrint('user id: $userId');
      BaseDeviceInfo device = await Methods.getDeviceInfo();
      final response = await _apiService.dio.get(
        ApiEndpoints.userPets(userId ?? ''),
        options: Options(headers: {'X-Device-ID': device.data['identifierForVendor']}),
      );
      if (response.statusCode == 200 && response.data['data'] != null) {
        final List<dynamic> jsonList = response.data['data'];
        final pets = jsonList.map((e) => PetModel.fromJson(e)).toList();
        return Right(pets);
      }

      final errorMsg = _apiService.extractErrorMessage(response.data);
      return Left(ApiFailure(errorMsg));
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return Right([]);
      }
      final msg = e.response != null ? _apiService.extractErrorMessage(e.response!.data) : e.message ?? 'Network error';
      return Left(ApiFailure(msg));
    } catch (e) {
      return Left(ApiFailure('Unexpected error: $e'));
    }
  }

  Future<Either<ApiFailure, PetModel>> getPet(String petId) async {
    try {
      final response = await _apiService.dio.get(ApiEndpoints.pet(petId));
      if (response.statusCode == 200 && response.data['data'] != null) {
        return Right(PetModel.fromJson(response.data['data']));
      }
      final errorMsg = _apiService.extractErrorMessage(response.data);
      return Left(ApiFailure(errorMsg));
    } on DioException catch (e) {
      final msg = e.response != null ? _apiService.extractErrorMessage(e.response!.data) : e.message ?? 'Network error';
      return Left(ApiFailure(msg));
    } catch (e) {
      return Left(ApiFailure('Unexpected error: $e'));
    }
  }

  Future<Either<ApiFailure, PetModel>> updatePet(PetModel updatedPet) async {
    try {
      final payload = {
        'name': updatedPet.name,
        'profile_photo': updatedPet.profilePhoto,
        'cover_photo': updatedPet.coverPhoto,
        'pregnancy_start_date': updatedPet.pregnancyStartDate,
        'age': updatedPet.age,
        'weight': updatedPet.weight,
        'sex': updatedPet.sex,
        'current_medications': updatedPet.currentMedications,
        'medication_allergies': updatedPet.medicationAllergies,
        'health_conditions': updatedPet.healthConditions,
        'dog_breed': updatedPet.dogBreed,
        'training': updatedPet.training,
        'diet_preferences': updatedPet.dietPreferences,
        'activity_level': updatedPet.activityLevel,
        'worms': updatedPet.worms,
        'fleas_ticks': updatedPet.fleasTicks,
        'vaccination': updatedPet.vaccination,
      }..removeWhere((key, value) => value == null);
      BaseDeviceInfo device = await Methods.getDeviceInfo();
      final response = await _apiService.dio.put(
        ApiEndpoints.pet(updatedPet.petId),
        data: payload,
        options: Options(headers: {'X-Device-ID': device.data['identifierForVendor']}),
      );

      if (response.statusCode == 200 && response.data['data'] != null) {
        return Right(PetModel.fromJson(response.data['data']));
      }

      final errorMsg = _apiService.extractErrorMessage(response.data);
      return Left(ApiFailure(errorMsg));
    } on DioException catch (e) {
      final msg = e.response != null ? _apiService.extractErrorMessage(e.response!.data) : e.message ?? 'Network error';
      return Left(ApiFailure(msg));
    } catch (e) {
      return Left(ApiFailure('Unexpected error: $e'));
    }
  }

  Future<Either<ApiFailure, PetModel>> updatePetPartial(String petId, Map<String, dynamic> changedFields) async {
    try {
      BaseDeviceInfo device = await Methods.getDeviceInfo();
      final response = await _apiService.dio.put(
        ApiEndpoints.pet(petId),
        data: changedFields,
        options: Options(headers: {'X-Device-ID': device.data['identifierForVendor']}),
      );
      if (response.statusCode == 200 && response.data['data'] != null) {
        return Right(PetModel.fromJson(response.data['data']));
      }
      final errorMsg = _apiService.extractErrorMessage(response.data);
      return Left(ApiFailure(errorMsg));
    } on DioException catch (e) {
      final msg = e.response != null ? _apiService.extractErrorMessage(e.response!.data) : e.message ?? 'Network error';
      return Left(ApiFailure(msg));
    } catch (e) {
      return Left(ApiFailure('Unexpected error: $e'));
    }
  }

  Future<Either<ApiFailure, String>> uploadImage(String filePath) async {
    try {
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(filePath, filename: filePath.split('/').last),
      });

      final response = await _apiService.dio.post('/upload/image', data: formData);

      if (response.statusCode == 201 && response.data['data'] != null) {
        return Right(response.data['data']['url']);
      }

      final errorMsg = _apiService.extractErrorMessage(response.data);
      return Left(ApiFailure(errorMsg));
    } on DioException catch (e) {
      final msg = e.response != null ? _apiService.extractErrorMessage(e.response!.data) : e.message ?? 'Network error';
      return Left(ApiFailure(msg));
    } catch (e) {
      return Left(ApiFailure('Unexpected error: $e'));
    }
  }

  Future<Either<ApiFailure, List<String>>> uploadImages(List<String> filePaths) async {
    try {
      final formData = FormData();
      for (var path in filePaths) {
        formData.files.add(MapEntry('images', await MultipartFile.fromFile(path, filename: path.split('/').last)));
      }

      final response = await _apiService.dio.post('/upload/images', data: formData);

      if (response.statusCode == 201 && response.data['data'] != null) {
        final urls = (response.data['data'] as List).map((e) => e['url'] as String).toList();
        return Right(urls);
      }

      final errorMsg = _apiService.extractErrorMessage(response.data);
      return Left(ApiFailure(errorMsg));
    } on DioException catch (e) {
      final msg = e.response != null ? _apiService.extractErrorMessage(e.response!.data) : e.message ?? 'Network error';
      return Left(ApiFailure(msg));
    } catch (e) {
      return Left(ApiFailure('Unexpected error: $e'));
    }
  }

  String? _formatDate(String? rawDate) {
    if (rawDate == null || rawDate.isEmpty) return null;
    final parsed = DateTime.tryParse(rawDate);
    if (parsed == null) return null;
    return '${parsed.year}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}';
  }

  Future<Either<NetworkFailure, bool>> deletePet(String petId) async {
    try {
      BaseDeviceInfo device = await Methods.getDeviceInfo();
      final response = await _apiService.dio.delete(
        ApiEndpoints.pet(petId),
        options: Options(headers: {'X-Device-ID': device.data['identifierForVendor']}),
      );
      if (response.statusCode == 200) {
        return const Right(true);
      }
      final errorMsg = _apiService.extractErrorMessage(response.data);
      return Left(NetworkFailure(errorMsg));
    } on DioException catch (e) {
      final msg = e.response != null ? _apiService.extractErrorMessage(e.response!.data) : e.message ?? 'Network error';
      return Left(NetworkFailure(msg));
    } catch (e) {
      return Left(NetworkFailure('Unexpected error: $e'));
    }
  }
}
