import 'package:dog_ai_app/modules/pet_profile/models/pet_model.dart';
import 'package:dog_ai_app/modules/pet_profile/repository/pet_repo.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:flutter/foundation.dart';

class PetCreationService {
  final PetRepository _petRepository = PetRepository();
  final SecureStorage _secureStorage = SecureStorage();

  /// Creates a pet for a user after successful authentication
  /// Returns true if successful, false otherwise
  /// If pet creation fails, it cleans up the stored user credentials
  Future<bool> createPetForUser({
    required String userId,
    required String token,
    required String userFullName,
    String? errorMessage,
  }) async {
    try {
      debugPrint('[PetCreationService] Creating pet for user: $userFullName (ID: $userId)');

      // Store user credentials first
      await _secureStorage.writeUserId(userId);
      await _secureStorage.writeToken(token);

      // Create the pet
      final petResult = await _petRepository.createPet();

      return await petResult.fold(
        (failure) async {
          debugPrint('[PetCreationService] Pet creation failed: ${failure.message}');

          // Clean up stored credentials on failure
          await _secureStorage.deleteUserId();
          await _secureStorage.deleteToken();
          await _secureStorage.deleteUser();

          debugPrint('[PetCreationService] Cleaned up stored credentials due to pet creation failure');
          return false;
        },
        (pet) async {
          debugPrint('[PetCreationService] Pet created successfully: ${pet.name} (ID: ${pet.petId})');
          return true;
        },
      );
    } catch (e, s) {
      debugPrint('[PetCreationService] Exception during pet creation: $e\nStack: $s');

      // Clean up on exception
      await _secureStorage.deleteUserId();
      await _secureStorage.deleteToken();
      await _secureStorage.deleteUser();

      return false;
    }
  }

  /// Creates a pet for a guest user
  /// Returns true if successful, false otherwise
  Future<bool> createPetForGuestUser({required String guestUserId, String? errorMessage}) async {
    try {
      debugPrint('[PetCreationService] Creating pet for guest user: $guestUserId');

      // Store guest user ID
      await _secureStorage.writeUserId(guestUserId);
      await _secureStorage.writeToken(guestUserId);

      // Create the pet
      final petResult = await _petRepository.createPet();

      return await petResult.fold(
        (failure) async {
          debugPrint('[PetCreationService] Pet creation failed for guest: ${failure.message}');

          // Clean up stored guest user ID on failure
          await _secureStorage.deleteUserId();

          debugPrint('[PetCreationService] Cleaned up guest user ID due to pet creation failure');
          return false;
        },
        (pet) async {
          debugPrint('[PetCreationService] Pet created successfully for guest: ${pet.name} (ID: ${pet.petId})');
          return true;
        },
      );
    } catch (e, s) {
      debugPrint('[PetCreationService] Exception during guest pet creation: $e\nStack: $s');

      // Clean up on exception
      await _secureStorage.deleteUserId();

      return false;
    }
  }

  /// Creates a pet with custom data (for when user provides specific pet information)
  Future<bool> createPetWithData({
    required String userId,
    required String token,
    required PetModel petData,
    String? errorMessage,
  }) async {
    try {
      debugPrint('[PetCreationService] Creating pet with custom data for user: $userId');

      // Store user credentials first
      await _secureStorage.writeUserId(userId);
      await _secureStorage.writeToken(token);

      // Create the pet with custom data
      final petResult = await _petRepository.createPet(pet: petData);

      return await petResult.fold(
        (failure) async {
          debugPrint('[PetCreationService] Pet creation with custom data failed: ${failure.message}');

          // Clean up stored credentials on failure
          await _secureStorage.deleteUserId();
          await _secureStorage.deleteToken();
          await _secureStorage.deleteUser();

          debugPrint('[PetCreationService] Cleaned up stored credentials due to pet creation failure');
          return false;
        },
        (pet) async {
          debugPrint('[PetCreationService] Pet with custom data created successfully: ${pet.name} (ID: ${pet.petId})');
          return true;
        },
      );
    } catch (e, s) {
      debugPrint('[PetCreationService] Exception during custom pet creation: $e\nStack: $s');

      // Clean up on exception
      await _secureStorage.deleteUserId();
      await _secureStorage.deleteToken();
      await _secureStorage.deleteUser();

      return false;
    }
  }
}
