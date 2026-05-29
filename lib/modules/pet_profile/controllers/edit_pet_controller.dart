import 'dart:async';

import 'package:dog_ai_app/modules/pet_profile/controllers/home_controller.dart';
import 'package:dog_ai_app/modules/pet_profile/controllers/pet_profile_controller.dart';
import 'package:dog_ai_app/modules/pet_profile/models/pet_model.dart';
import 'package:dog_ai_app/modules/pet_profile/repository/pet_repo.dart';
import 'package:dog_ai_app/modules/pet_profile/controllers/pet_pregnancy_controller.dart';
import 'package:dog_ai_app/modules/notifications/repository/notifcation_repository.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:dog_ai_app/services/notification_service.dart';
import 'package:dog_ai_app/utils/image_compression_util.dart';
import 'package:dog_ai_app/widgets/error_banner.dart';
import 'package:dog_ai_app/widgets/loading_dialog.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class EditPetController extends GetxController {
  final PetModel initialPet;
  PetModel? updatedPet;

  EditPetController({required this.initialPet});
  final petRepo = PetRepository();

  final petNameController = TextEditingController();
  final pregnancyDateController = TextEditingController();
  final nutritionController = TextEditingController();
  final exerciseController = TextEditingController();
  final wormsController = TextEditingController();
  final fleasController = TextEditingController();
  final vaccinationController = TextEditingController();
  final symptomsController = TextEditingController();
  final currentMedicationsController = TextEditingController();
  final medicationAllergiesController = TextEditingController();
  final healthConditionsController = TextEditingController();

  final selectedBreed = Rx<String?>(null);
  final selectedAge = Rx<String?>(null);
  final selectedSex = Rx<String?>(null);
  final selectedTraining = Rx<String?>(null);
  final selectedWeight = Rx<String?>(null);

  final isOtherBreed = false.obs;
  final showAdoptionDate = true.obs;
  final showPregnancy = false.obs;
  final noCurrentMed = false.obs;
  final noMedAllergies = false.obs;
  final noHealthCond = false.obs;

  final localProfilePath = Rx<String?>(null);
  final localCoverPath = Rx<String?>(null);

  DateTime? adoptionDate;
  DateTime? pregnancyStartDate;

  final isUploadingImage = false.obs;
  final isSavingChanges = false.obs;
  final isRefreshingData = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadPetDataFrom(initialPet);
  }

  void _loadPetDataFrom(PetModel pet) {
    petNameController.text = pet.name;
    selectedWeight.value = pet.weight;
    nutritionController.text = pet.dietPreferences ?? '';
    exerciseController.text = pet.activityLevel ?? '';
    wormsController.text = pet.worms ?? '';
    fleasController.text = pet.fleasTicks ?? '';
    vaccinationController.text = pet.vaccination ?? '';
    symptomsController.text = '';

    selectedBreed.value = pet.dogBreed;
    selectedAge.value = pet.age;
    selectedSex.value = pet.sex;
    selectedTraining.value = pet.training?.isNotEmpty == true ? pet.training : null;

    final hasPregnancy = pet.pregnancyStartDate?.isNotEmpty == true;
    showPregnancy.value = hasPregnancy;
    if (hasPregnancy && pet.pregnancyStartDate != null) {
      pregnancyDateController.text = pet.pregnancyStartDate!;
      final parts = pet.pregnancyStartDate!.split('/');
      if (parts.length == 3) {
        try {
          pregnancyStartDate = DateTime(int.parse(parts[2]), int.parse(parts[0]), int.parse(parts[1]));
        } catch (_) {}
      }
    } else {
      pregnancyDateController.clear();
      pregnancyStartDate = null;
    }

    noCurrentMed.value = pet.currentMedications?.isEmpty ?? true;
    currentMedicationsController.text = noCurrentMed.value ? '' : (pet.currentMedications ?? '');

    noMedAllergies.value = pet.medicationAllergies?.isEmpty ?? true;
    medicationAllergiesController.text = noMedAllergies.value ? '' : (pet.medicationAllergies ?? '');

    noHealthCond.value = pet.healthConditions?.isEmpty ?? true;
    healthConditionsController.text = noHealthCond.value ? '' : (pet.healthConditions ?? '');
  }

  void onBreedChanged(String? value) => selectedBreed.value = value;
  void onAgeChanged(String? value) => selectedAge.value = value;
  void onSexChanged(String? value) => selectedSex.value = value;
  void onTrainingChanged(String? value) => selectedTraining.value = value;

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

  void onPregnancyToggle() => showPregnancy.value = !showPregnancy.value;

  void onPregnancyDateChanged(DateTime? date) {
    pregnancyStartDate = date;
    if (date != null) {
      pregnancyDateController.text =
          '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}';
    } else {
      pregnancyDateController.clear();
    }
  }

  void onWeightChanged(String value) {
    selectedWeight.value = value;
    update();
  }

  void onPregnancyDateTapped(BuildContext context) {
    _showCupertinoDatePicker(
      context: context,
      controller: pregnancyDateController,
      initialDate: pregnancyStartDate,
      onDateSelected: onPregnancyDateChanged,
    );
  }

  void _showCupertinoDatePicker({
    required BuildContext context,
    required TextEditingController controller,
    required DateTime? initialDate,
    required Function(DateTime?) onDateSelected,
  }) async {
    final now = DateTime.now();
    await showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        height: 250,
        color: Colors.white,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Abbrechen')),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Fertig', style: TextStyle(color: Colors.blue)),
                ),
              ],
            ),
            Expanded(
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date,
                initialDateTime: initialDate ?? now,
                minimumYear: 2000,
                maximumDate: now,
                onDateTimeChanged: (date) {
                  controller.text =
                      '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}';
                  onDateSelected(date);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> pickProfileImage() async => await _pickImage(isProfile: true);
  Future<void> pickCoverImage() async => await _pickImage(isProfile: false);

  void clearProfileImage() => localProfilePath.value = null;
  void clearCoverImage() => localCoverPath.value = null;

  Future<void> _pickImage({required bool isProfile}) async {
    if (isSavingChanges.value) return;

    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );
    if (pickedFile == null) {
      ErrorBanner.show(message: 'Kein Bild ausgewählt');
      return;
    }

    final compressedPath = await ImageCompressionUtil.compressImageSmart(
      imagePath: pickedFile.path,
      maxFileSizeKB: 500,
      minWidth: 720,
      minHeight: 720,
    );

    if (compressedPath == null) {
      ErrorBanner.show(message: 'Komprimierung fehlgeschlagen');
      return;
    }

    if (isProfile) {
      localProfilePath.value = compressedPath;
    } else {
      localCoverPath.value = compressedPath;
    }
  }

  Future<Map<String, String?>> _uploadImagesOnSave() async {
    final urls = <String, String?>{};

    if (localProfilePath.value != null) {
      final result = await petRepo.uploadImage(localProfilePath.value!);
      result.fold((l) => throw Exception(l.message), (r) => urls['profile'] = r);
    }
    if (localCoverPath.value != null) {
      final result = await petRepo.uploadImage(localCoverPath.value!);
      result.fold((l) => throw Exception(l.message), (r) => urls['cover'] = r);
    }

    return urls;
  }

  bool _hasChanges() {
    return petNameController.text.trim() != initialPet.name ||
        selectedBreed.value != initialPet.dogBreed ||
        selectedAge.value != initialPet.age ||
        selectedWeight.value != initialPet.weight ||
        selectedSex.value != initialPet.sex ||
        selectedTraining.value != initialPet.training ||
        nutritionController.text.trim() != (initialPet.dietPreferences ?? '') ||
        exerciseController.text.trim() != (initialPet.activityLevel ?? '') ||
        wormsController.text.trim() != (initialPet.worms ?? '') ||
        fleasController.text.trim() != (initialPet.fleasTicks ?? '') ||
        vaccinationController.text.trim() != (initialPet.vaccination ?? '') ||
        symptomsController.text.trim().isNotEmpty ||
        showPregnancy.value != (initialPet.pregnancyStartDate?.isNotEmpty ?? false) ||
        (showPregnancy.value && pregnancyDateController.text.trim() != (initialPet.pregnancyStartDate ?? '')) ||
        noCurrentMed.value != (initialPet.currentMedications?.isEmpty ?? true) ||
        (!noCurrentMed.value && currentMedicationsController.text.trim() != (initialPet.currentMedications ?? '')) ||
        noMedAllergies.value != (initialPet.medicationAllergies?.isEmpty ?? true) ||
        (!noMedAllergies.value &&
            medicationAllergiesController.text.trim() != (initialPet.medicationAllergies ?? '')) ||
        noHealthCond.value != (initialPet.healthConditions?.isEmpty ?? true) ||
        (!noHealthCond.value && healthConditionsController.text.trim() != (initialPet.healthConditions ?? '')) ||
        localProfilePath.value != null ||
        localCoverPath.value != null;
  }

  Map<String, dynamic> _getChangedFields({Map<String, String?>? imageUrls}) {
    final map = <String, dynamic>{};

    if (petNameController.text.trim() != initialPet.name) map['name'] = petNameController.text.trim();
    if (selectedBreed.value != initialPet.dogBreed) map['dog_breed'] = selectedBreed.value;
    if (selectedAge.value != initialPet.age) map['age'] = selectedAge.value;
    if (selectedWeight.value != initialPet.weight) map['weight'] = selectedWeight.value;
    if (selectedSex.value != initialPet.sex) map['sex'] = selectedSex.value;
    if (selectedTraining.value != initialPet.training) map['training'] = selectedTraining.value ?? '';
    if (nutritionController.text.trim() != (initialPet.dietPreferences ?? ''))
      map['diet_preferences'] = nutritionController.text.trim();
    if (exerciseController.text.trim() != (initialPet.activityLevel ?? ''))
      map['activity_level'] = exerciseController.text.trim();
    if (wormsController.text.trim() != (initialPet.worms ?? '')) map['worms'] = wormsController.text.trim();
    if (fleasController.text.trim() != (initialPet.fleasTicks ?? '')) map['fleas_ticks'] = fleasController.text.trim();
    if (vaccinationController.text.trim() != (initialPet.vaccination ?? ''))
      map['vaccination'] = vaccinationController.text.trim();

    if (symptomsController.text.trim().isNotEmpty) {
      final base = noHealthCond.value ? '' : healthConditionsController.text.trim();
      map['health_conditions'] = base.isEmpty
          ? symptomsController.text.trim()
          : '$base, ${symptomsController.text.trim()}';
    } else if (noHealthCond.value != (initialPet.healthConditions?.isEmpty ?? true)) {
      map['health_conditions'] = noHealthCond.value
          ? null
          : (healthConditionsController.text.trim().isEmpty ? null : healthConditionsController.text.trim());
    } else if (healthConditionsController.text.trim() != (initialPet.healthConditions ?? '')) {
      map['health_conditions'] = healthConditionsController.text.trim().isEmpty
          ? null
          : healthConditionsController.text.trim();
    }

    final pregnancyDate = showPregnancy.value ? pregnancyDateController.text.trim() : null;
    if (pregnancyDate != initialPet.pregnancyStartDate) map['pregnancy_start_date'] = pregnancyDate;

    if (noCurrentMed.value != (initialPet.currentMedications?.isEmpty ?? true)) {
      map['current_medications'] = noCurrentMed.value
          ? null
          : (currentMedicationsController.text.trim().isEmpty ? null : currentMedicationsController.text.trim());
    } else if (currentMedicationsController.text.trim() != (initialPet.currentMedications ?? '')) {
      map['current_medications'] = currentMedicationsController.text.trim().isEmpty
          ? null
          : currentMedicationsController.text.trim();
    }
    if (noMedAllergies.value != (initialPet.medicationAllergies?.isEmpty ?? true)) {
      map['medication_allergies'] = noMedAllergies.value
          ? null
          : (medicationAllergiesController.text.trim().isEmpty ? null : medicationAllergiesController.text.trim());
    } else if (medicationAllergiesController.text.trim() != (initialPet.medicationAllergies ?? '')) {
      map['medication_allergies'] = medicationAllergiesController.text.trim().isEmpty
          ? null
          : medicationAllergiesController.text.trim();
    }

    if (imageUrls != null) {
      if (imageUrls['profile'] != null) map['profile_photo'] = imageUrls['profile'];
      if (imageUrls['cover'] != null) map['cover_photo'] = imageUrls['cover'];
    }

    return map;
  }

  Future<void> saveChanges(BuildContext context) async {
    if (isSavingChanges.value || !_hasChanges()) {
      if (!_hasChanges()) ErrorBanner.show(message: 'Keine Änderungen erkannt');
      return;
    }

    isSavingChanges.value = true;

    try {
      final imageUrls = localProfilePath.value != null || localCoverPath.value != null
          ? await _uploadImagesOnSave()
          : <String, String?>{};

      final changedFields = _getChangedFields(imageUrls: imageUrls);
      if (changedFields.isEmpty && imageUrls.isEmpty) {
        Get.back();
        return;
      }

      final result = await petRepo.updatePetPartial(initialPet.petId, changedFields);
      result.fold(
        (l) => ErrorBanner.show(message: 'Fehler: ${l.message}', showRetry: true, onRetry: () => saveChanges(context)),
        (pet) async {
          localProfilePath.value = null;
          localCoverPath.value = null;

          if (changedFields.containsKey('pregnancy_start_date')) {
            try {
              final notifRepo = NotificationRepositoryImpl();
              await notifRepo.deletePregnancyNotifications(pet.petId);
              final user = await SecureStorage().readUser();
              final notifService = NotificationService();
              final hasPermission = await notifService.isPermissionGranted();
              if (hasPermission && user != null && user.isPregnancyNotificationEnabled && pet.pregnancyStartDate != null && pet.pregnancyStartDate!.isNotEmpty) {
                final pregCtrl = Get.put(PetPregnancyController());
                await pregCtrl.generatePregnancyMilestones(pet);
              }
            } catch (e) {
              debugPrint('[EditPetController] Error recreating pregnancy notifications: $e');
            }
          }

          Get.find<PetProfileController>().pet = pet;
          Get.find<PetProfileController>().update();
          await Get.find<HomeController>().fetchPets();
          Get.back();
        },
      );
    } catch (e) {
      ErrorBanner.show(message: 'Fehler beim Speichern');
    } finally {
      isSavingChanges.value = false;
    }
  }

  Future<void> deletePet(String petId) async {
    LoadingDialog.show();
    final result = await petRepo.deletePet(petId);
    result.fold(
      (l) => {Get.back(), ErrorBanner.show(message: l.message)},
      (_) => {Get.back(), Get.back(), Get.back(), Get.find<HomeController>().fetchPets()},
    );
  }

  @override
  void onClose() {
    petNameController.dispose();
    pregnancyDateController.dispose();
    nutritionController.dispose();
    exerciseController.dispose();
    wormsController.dispose();
    fleasController.dispose();
    vaccinationController.dispose();
    symptomsController.dispose();
    currentMedicationsController.dispose();
    medicationAllergiesController.dispose();
    healthConditionsController.dispose();
    super.onClose();
  }
}
