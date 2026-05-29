import 'dart:io';

import 'package:dog_ai_app/modules/pet_profile/controllers/edit_pet_controller.dart';
import 'package:dog_ai_app/modules/pet_profile/models/pet_model.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/utils/app_icons.dart';
import 'package:dog_ai_app/utils/app_strings.dart';
import 'package:dog_ai_app/widgets/basics_section.dart';
import 'package:dog_ai_app/widgets/custom_dropdown_menu.dart';
import 'package:dog_ai_app/widgets/custom_network_image.dart';
import 'package:dog_ai_app/widgets/delete_pet_confirmation_dialog.dart';
import 'package:dog_ai_app/widgets/health_section.dart';
import 'package:dog_ai_app/widgets/pet_name_field.dart';
import 'package:dog_ai_app/widgets/primary_button.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class PetEditProfileScreen extends StatelessWidget {
  final PetModel pet;
  const PetEditProfileScreen({super.key, required this.pet});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(EditPetController(initialPet: pet));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: Stack(
          children: [
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 170,
                        decoration: BoxDecoration(
                          color: AppColors.blueGrey,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(12),
                            topRight: Radius.circular(12),
                          ),
                        ),
                        child: Obx(
                          () => controller.localCoverPath.value != null
                              ? ClipRRect(
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(12),
                                    topRight: Radius.circular(12),
                                  ),
                                  child: Image.file(
                                    File(controller.localCoverPath.value!),
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: 170,
                                  ),
                                )
                              : CustomNetworkImage(
                                  imageUrl: pet.coverPhoto ?? '',
                                  errorImage: AppAssets.dogCut,
                                  removeBottomBorderRadius: true,
                                  isPetImage: true,
                                ),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        left: 16,
                        child: SafeArea(
                          child: InkWell(
                            onTap: () => Get.back(),
                            borderRadius: BorderRadius.circular(50),
                            child: Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.7)),
                              child: SvgPicture.asset(AppIcons.backbutton, height: 12, width: 12),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 10,
                        right: 10,
                        child: Obx(
                          () => Row(
                            children: [
                              if (controller.localCoverPath.value != null)
                                GestureDetector(
                                  onTap: controller.clearCoverImage,
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.red.withOpacity(0.9),
                                    ),
                                    child: const Icon(Icons.close, color: Colors.white, size: 18),
                                  ),
                                ),
                              if (controller.localCoverPath.value != null) const SizedBox(width: 8),
                              GestureDetector(
                                onTap: controller.pickCoverImage,
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(100),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.add_circle, color: AppColors.blue),
                                      const SizedBox(width: 6),
                                      Text(
                                        AppStrings.addProfileImage,
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.blue,
                                          shadows: [
                                            Shadow(
                                              offset: Offset(0, 1),
                                              blurRadius: 4,
                                              color: Colors.white.withOpacity(0.5),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -40,
                        left: 20,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            GestureDetector(
                              onTap: controller.pickProfileImage,
                              child: SizedBox(
                                height: 95,
                                width: 95,
                                child: Obx(
                                  () => controller.localProfilePath.value != null
                                      ? ClipRRect(
                                          borderRadius: BorderRadius.circular(100),
                                          child: Image.file(
                                            File(controller.localProfilePath.value!),
                                            fit: BoxFit.cover,
                                          ),
                                        )
                                      : CustomNetworkImage(
                                          imageUrl: pet.profilePhoto ?? '',
                                          radius: 500,
                                          isPetImage: true,
                                          width: 95,
                                          height: 95,
                                        ),
                                ),
                              ),
                            ),
                            Obx(
                              () => controller.localProfilePath.value != null
                                  ? Positioned(
                                      top: -2,
                                      right: -2,
                                      child: GestureDetector(
                                        onTap: controller.clearProfileImage,
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.red),
                                          child: const Icon(Icons.close, color: Colors.white, size: 16),
                                        ),
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 125, right: 14, top: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${AppStrings.profileOf}${pet.name}',
                          style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w800),
                        ),
                        GestureDetector(
                          onTap: controller.pickProfileImage,
                          child: Text(
                            AppStrings.changePhoto,
                            style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.blue),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // const SizedBox(height: 28),
                        PetNameField(controller: controller.petNameController),
                        const SizedBox(height: 40),
                        Obx(
                          () => BasicsSection(
                            selectedBreed: controller.selectedBreed.value,
                            isOtherBreed: controller.isOtherBreed.value,
                            selectedAge: controller.selectedAge.value,
                            onBreedChanged: controller.onBreedChanged,
                            onOtherBreedChanged: (v) => controller.isOtherBreed.value = v ?? false,
                            onAgeChanged: controller.onAgeChanged,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          AppStrings.training,
                          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                        ),
                        const SizedBox(height: 8),
                        Obx(() {
                          final items = List<String>.from(AppStrings.trainingOptions);
                          final current = controller.selectedTraining.value;

                          if (current != null && !AppStrings.trainingOptions.contains(current)) {
                            items.add(current);
                          }
                          return CustomDropdownMenu<String>(
                            value: current,
                            items: items,
                            hint: 'Training auswählen',
                            onChanged: controller.onTrainingChanged,
                            itemAsString: (item) => item,
                          );
                        }),
                        const SizedBox(height: 32),
                        Obx(
                          () => HealthSection(
                            showPregnancy: controller.showPregnancy.value,
                            weightController: TextEditingController(text: controller.selectedWeight.value ?? ''),
                            nutritionController: controller.nutritionController,
                            exerciseController: controller.exerciseController,
                            wormsController: controller.wormsController,
                            fleasController: controller.fleasController,
                            vaccinationController: controller.vaccinationController,
                            symptomsController: controller.symptomsController,
                            pregnancyDateController: controller.pregnancyDateController,
                            selectedSex: controller.selectedSex.value,
                            currentMedicationsController: controller.currentMedicationsController,
                            medicationAllergiesController: controller.medicationAllergiesController,
                            healthConditionsController: controller.healthConditionsController,
                            noCurrentMed: controller.noCurrentMed.value,
                            noMedAllergies: controller.noMedAllergies.value,
                            noHealthCond: controller.noHealthCond.value,
                            onPregnancyToggle: controller.onPregnancyToggle,
                            onWeightChanged: controller.onWeightChanged,
                            onSexChanged: controller.onSexChanged,
                            onCurrentMedicationsChanged: controller.onCurrentMedicationsChanged,
                            onMedicationAllergiesChanged: controller.onMedicationAllergiesChanged,
                            onHealthConditionsChanged: controller.onHealthConditionsChanged,
                            onNoCurrentMedChanged: controller.onNoCurrentMedChanged,
                            onNoMedAllergiesChanged: controller.onNoMedAllergiesChanged,
                            onNoHealthCondChanged: controller.onNoHealthCondChanged,
                            onPregnancyDateChanged: controller.onPregnancyDateChanged,
                          ),
                        ),

                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Obx(
              () =>
                  controller.isSavingChanges.value ||
                      controller.isUploadingImage.value ||
                      controller.isRefreshingData.value
                  ? Container(
                      color: Colors.white.withOpacity(0.9),
                      child: const Center(child: CupertinoActivityIndicator()),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Obx(
                  () => PrimaryButton(
                    label: AppStrings.saveChanges,
                    onPressed: (controller.isSavingChanges.value || controller.isUploadingImage.value)
                        ? null
                        : () => controller.saveChanges(context),
                    enabledColor: AppColors.darkBlue,
                  ),
                ),
                const SizedBox(height: 12),
                Obx(
                  () => TextButton(
                    onPressed: (controller.isSavingChanges.value || controller.isUploadingImage.value)
                        ? null
                        : () async {
                            final confirmed = await showDeletePetConfirmationDialog(petName: pet.name);
                            if (confirmed == true) {
                              controller.deletePet(pet.petId);
                            }
                          },
                    child: Text(
                      AppStrings.profileSaveOrRemove,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: (controller.isSavingChanges.value || controller.isUploadingImage.value)
                            ? AppColors.darkBlue.withOpacity(0.5)
                            : AppColors.darkBlue,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
