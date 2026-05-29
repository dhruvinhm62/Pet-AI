import 'package:dog_ai_app/modules/auth/views/onboarding_screen12.dart';
import 'package:dog_ai_app/modules/pet_profile/models/pet_model.dart';
import 'package:dog_ai_app/modules/pet_profile/repository/pet_repo.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:dog_ai_app/utils/image_compression_util.dart';
import 'package:dog_ai_app/widgets/error_banner.dart';
import 'package:dog_ai_app/widgets/subscription_upgrade_dialog.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import 'home_controller.dart';

class AddNewPetController extends GetxController {
  final PetRepository _petRepository = PetRepository();
  final SecureStorage _secureStorage = SecureStorage();
  final ImagePicker _picker = ImagePicker();

  final petNameController = TextEditingController();
  final adoptionDateController = TextEditingController();
  final weightController = TextEditingController();
  final nutritionController = TextEditingController();
  final exerciseController = TextEditingController();
  final wormsController = TextEditingController();
  final fleasController = TextEditingController();
  final vaccinationController = TextEditingController();
  final symptomsController = TextEditingController();
  final pregnancyDateController = TextEditingController();
  final currentMedicationsController = TextEditingController();
  final medicationAllergiesController = TextEditingController();
  final healthConditionsController = TextEditingController();

  final localProfilePath = Rxn<String>();
  final localCoverPath = Rxn<String>();
  final selectedBreed = Rxn<String>();
  final isOtherBreed = false.obs;
  final showAdoptionDate = false.obs;
  final selectedAge = Rxn<String>();
  final selectedTraining = Rxn<String>();
  final showPregnancy = false.obs;
  final selectedSex = Rxn<String>();
  final noCurrentMed = false.obs;
  final noMedAllergies = false.obs;
  final noHealthCond = false.obs;
  final isSavingChanges = false.obs;
  final isUploadingImage = false.obs;
  final isRefreshingData = false.obs;

  @override
  void onClose() {
    petNameController.dispose();
    adoptionDateController.dispose();
    weightController.dispose();
    nutritionController.dispose();
    exerciseController.dispose();
    wormsController.dispose();
    fleasController.dispose();
    vaccinationController.dispose();
    symptomsController.dispose();
    pregnancyDateController.dispose();
    currentMedicationsController.dispose();
    medicationAllergiesController.dispose();
    healthConditionsController.dispose();
    super.onClose();
  }

  Future<void> pickProfileImage() async => await _pickImage(isCover: false);
  Future<void> pickCoverImage() async => await _pickImage(isCover: true);

  void clearProfileImage() => localProfilePath.value = null;
  void clearCoverImage() => localCoverPath.value = null;

  Future<void> _pickImage({required bool isCover}) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (image == null) {
        ErrorBanner.show(message: 'Kein Bild ausgewählt');
        return;
      }

      final compressedPath = await ImageCompressionUtil.compressImageSmart(
        imagePath: image.path,
        maxFileSizeKB: 500,
        minWidth: 720,
        minHeight: 720,
      );

      if (compressedPath == null) {
        ErrorBanner.show(message: 'Bildkomprimierung fehlgeschlagen');
        return;
      }

      if (isCover) {
        localCoverPath.value = compressedPath;
      } else {
        localProfilePath.value = compressedPath;
      }
    } catch (e) {
      ErrorBanner.show(message: 'Fehler beim Auswählen des Bildes');
    }
  }

  void onBreedChanged(String? value) => selectedBreed.value = value;
  void onOtherBreedChanged(bool? value) => isOtherBreed.value = value ?? false;
  void onAgeChanged(String? value) => selectedAge.value = value;

  void onTrainingChanged(String? value) => selectedTraining.value = value;

  void onPregnancyToggle() {
    showPregnancy.value = !showPregnancy.value;
    if (!showPregnancy.value) pregnancyDateController.clear();
  }

  void onWeightChanged(String value) => weightController.text = value;
  void onSexChanged(String? value) => selectedSex.value = value;

  void onCurrentMedicationsChanged(String value) {
    if (value.isNotEmpty) noCurrentMed.value = false;
  }

  void onMedicationAllergiesChanged(String value) {
    if (value.isNotEmpty) noMedAllergies.value = false;
  }

  void onHealthConditionsChanged(String value) {
    if (value.isNotEmpty) noHealthCond.value = false;
  }

  void onNoCurrentMedChanged(bool? value) {
    noCurrentMed.value = value ?? false;
    if (noCurrentMed.value) currentMedicationsController.clear();
  }

  void onNoMedAllergiesChanged(bool? value) {
    noMedAllergies.value = value ?? false;
    if (noMedAllergies.value) medicationAllergiesController.clear();
  }

  void onNoHealthCondChanged(bool? value) {
    noHealthCond.value = value ?? false;
    if (noHealthCond.value) healthConditionsController.clear();
  }

  void onPregnancyDateChanged(DateTime? date) {
    if (date != null) {
      pregnancyDateController.text =
          '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}';
    } else {
      pregnancyDateController.clear();
    }
  }

  bool _validateRequiredFields() {
    if (petNameController.text.trim().isEmpty) {
      ErrorBanner.show(message: 'Name des Haustiers ist erforderlich');
      return false;
    }
    if (selectedBreed.value == null || selectedBreed.value!.isEmpty) {
      ErrorBanner.show(message: 'Rasse des Haustiers ist erforderlich');
      return false;
    }
    if (selectedAge.value == null || selectedAge.value!.isEmpty) {
      ErrorBanner.show(message: 'Alter des Haustiers ist erforderlich');
      return false;
    }
    if (weightController.text.trim().isEmpty) {
      ErrorBanner.show(message: 'Gewicht des Haustiers ist erforderlich');
      return false;
    }
    return true;
  }

  bool _validateFormData() {
    final weight = weightController.text.trim();
    if (weight.isEmpty) {
      ErrorBanner.show(message: 'Bitte ein gültiges Gewicht eingeben');
      return false;
    }
    if (showPregnancy.value && pregnancyDateController.text.isNotEmpty) {
      final parts = pregnancyDateController.text.split('/');
      if (parts.length != 3) {
        ErrorBanner.show(message: 'Bitte ein gültiges Trächtigkeitsdatum eingeben');
        return false;
      }
    }
    return true;
  }

  Future<Map<String, String?>> _uploadImages() async {
    debugPrint('[AddNewPetController] _uploadImages: Starting image upload');
    final Map<String, String?> urls = <String, String?>{'profile': null, 'cover': null};
    isUploadingImage.value = true;

    try {
      if (localProfilePath.value != null) {
        debugPrint('[AddNewPetController] _uploadImages: Uploading profile image from ${localProfilePath.value}');
        final result = await _petRepository.uploadImage(localProfilePath.value!);
        result.fold(
          (f) {
            debugPrint('[AddNewPetController] _uploadImages: Profile image upload failed: ${f.message}');
            throw Exception(f.message);
          },
          (url) {
            debugPrint('[AddNewPetController] _uploadImages: Profile image uploaded successfully: $url');
            urls['profile'] = url;
          },
        );
      } else {
        debugPrint('[AddNewPetController] _uploadImages: No profile image to upload');
      }

      if (localCoverPath.value != null) {
        debugPrint('[AddNewPetController] _uploadImages: Uploading cover image from ${localCoverPath.value}');
        final result = await _petRepository.uploadImage(localCoverPath.value!);
        result.fold(
          (f) {
            debugPrint('[AddNewPetController] _uploadImages: Cover image upload failed: ${f.message}');
            throw Exception(f.message);
          },
          (url) {
            debugPrint('[AddNewPetController] _uploadImages: Cover image uploaded successfully: $url');
            urls['cover'] = url;
          },
        );
      } else {
        debugPrint('[AddNewPetController] _uploadImages: No cover image to upload');
      }

      debugPrint(
        '[AddNewPetController] _uploadImages: Image upload completed. Profile: ${urls['profile']}, Cover: ${urls['cover']}',
      );
      return urls;
    } catch (e, stackTrace) {
      debugPrint('[AddNewPetController] _uploadImages: Exception during upload: $e');
      debugPrint('[AddNewPetController] _uploadImages: Stack trace: $stackTrace');
      rethrow;
    } finally {
      isUploadingImage.value = false;
      debugPrint('[AddNewPetController] _uploadImages: isUploadingImage set to false');
    }
  }

  Future<void> addPet(BuildContext context) async {
    debugPrint('[AddNewPetController] addPet: Starting pet creation');

    if (!_validateRequiredFields() || !_validateFormData()) {
      debugPrint('[AddNewPetController] addPet: Validation failed');
      return;
    }

    debugPrint('[AddNewPetController] addPet: Validation passed');
    isSavingChanges.value = true;
    debugPrint('[AddNewPetController] addPet: isSavingChanges set to true');

    try {
      debugPrint('[AddNewPetController] addPet: Getting user ID');
      final userId = await _secureStorage.readUserId();
      if (userId == null) {
        debugPrint('[AddNewPetController] addPet: User ID is null');
        ErrorBanner.show(message: 'Benutzer nicht gefunden');
        isSavingChanges.value = false;
        return;
      }
      debugPrint('[AddNewPetController] addPet: User ID: $userId');

      debugPrint('[AddNewPetController] addPet: Starting image upload');
      final imageUrls = await _uploadImages();
      debugPrint(
        '[AddNewPetController] addPet: Image upload completed. Profile: ${imageUrls['profile']}, Cover: ${imageUrls['cover']}',
      );

      debugPrint('[AddNewPetController] addPet: Creating PetModel');
      final pet = PetModel(
        petId: '',
        ownerId: userId,
        name: petNameController.text.trim(),
        profilePhoto: imageUrls['profile'],
        coverPhoto: imageUrls['cover'],
        age: selectedAge.value,
        weight: weightController.text.trim().isEmpty ? null : weightController.text.trim(),
        sex: selectedSex.value,
        currentMedications: noCurrentMed.value
            ? null
            : currentMedicationsController.text.trim().isEmpty
            ? null
            : currentMedicationsController.text.trim(),
        medicationAllergies: noMedAllergies.value
            ? null
            : medicationAllergiesController.text.trim().isEmpty
            ? null
            : medicationAllergiesController.text.trim(),
        healthConditions: noHealthCond.value
            ? null
            : healthConditionsController.text.trim().isEmpty
            ? null
            : healthConditionsController.text.trim(),
        dogBreed: selectedBreed.value,
        training: selectedTraining.value,
        dietPreferences: nutritionController.text.trim().isEmpty ? null : nutritionController.text.trim(),
        activityLevel: exerciseController.text.trim().isEmpty ? null : exerciseController.text.trim(),
        worms: wormsController.text.trim().isEmpty ? null : wormsController.text.trim(),
        fleasTicks: fleasController.text.trim().isEmpty ? null : fleasController.text.trim(),
        vaccination: vaccinationController.text.trim().isEmpty ? null : vaccinationController.text.trim(),
        pregnancyStartDate: showPregnancy.value && pregnancyDateController.text.isNotEmpty
            ? pregnancyDateController.text
            : null,
      );
      debugPrint(
        '[AddNewPetController] addPet: PetModel created. Name: ${pet.name}, Breed: ${pet.dogBreed}, Age: ${pet.age}',
      );

      debugPrint('[AddNewPetController] addPet: Calling createPet API');
      final result = await _petRepository.createPet(pet: pet);
      debugPrint('[AddNewPetController] addPet: createPet API call completed');

      await result.fold(
        (f) async {
          debugPrint('[AddNewPetController] addPet: createPet failed: ${f.message}');
          isSavingChanges.value = false;
          
          // Check if this is a free user trying to add a second pet
          final errorMessage = f.message.toLowerCase();
          if (errorMessage.contains('testbenutzer können nur 1 haustier') ||
              errorMessage.contains('upgraden sie auf premium')) {
            // Show subscription upgrade dialog
            final shouldUpgrade = await showSubscriptionUpgradeDialog();
            if (shouldUpgrade == true) {
              // Navigate to subscription screen
              Get.to(() => OnboardingScreen12(isFromSettings: true));
            }
          } else {
            // Show regular error banner for other errors
            ErrorBanner.show(message: f.message.isNotEmpty ? f.message : 'Es ist ein unbekannter Fehler aufgetreten');
          }
        },
        (createdPet) async {
          debugPrint('[AddNewPetController] addPet: Pet created successfully. Pet ID: ${createdPet.petId}');
          isSavingChanges.value = false;
          debugPrint('[AddNewPetController] addPet: Fetching pets list');
          Get.find<HomeController>().fetchPets(showLoading: true);
          debugPrint('[AddNewPetController] addPet: Navigating back');
          Get.back();
          debugPrint('[AddNewPetController] addPet: Navigation completed');
        },
      );
    } catch (e, stackTrace) {
      debugPrint('[AddNewPetController] addPet: Exception caught: $e');
      debugPrint('[AddNewPetController] addPet: Stack trace: $stackTrace');
      isSavingChanges.value = false;
      isUploadingImage.value = false;
      ErrorBanner.show(message: 'Unerwarteter Fehler beim Hinzufügen: ${e.toString()}');
    }
  }
}
