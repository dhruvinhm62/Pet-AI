import 'package:dog_ai_app/modules/pet_profile/controllers/pet_profile_controller.dart';
import 'package:dog_ai_app/modules/pet_profile/models/pet_model.dart';
import 'package:dog_ai_app/modules/pet_profile/views/components/pet_into_item.dart';
import 'package:dog_ai_app/modules/pet_profile/views/edit_pet_profile_screen.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/utils/app_icons.dart';
import 'package:dog_ai_app/widgets/context_section.dart';
import 'package:dog_ai_app/widgets/custom_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class PetProfileScreen extends StatelessWidget {
  final PetModel pet;
  const PetProfileScreen({super.key, required this.pet});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PetProfileController(pet: pet));
    print(pet.petId);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: GetBuilder<PetProfileController>(
        builder: (_) {
          final currentPet = controller.pet;

          return Stack(
            children: [
              Column(
                children: [
                  Stack(
                    children: [
                      Column(
                        children: [
                          Container(
                            width: double.infinity,
                            height: 170,
                            decoration: const BoxDecoration(
                              color: AppColors.blueGrey,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(12),
                                topRight: Radius.circular(12),
                              ),
                            ),
                            child: CustomNetworkImage(
                              imageUrl: currentPet.coverPhoto ?? '',
                              errorImage: AppAssets.dogCut,
                              isPetImage: true,
                              removeBottomBorderRadius: true,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Padding(
                            padding: const EdgeInsets.only(right: 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                GestureDetector(
                                  onTap: () => Get.to(() => PetEditProfileScreen(pet: currentPet)),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: AppColors.black),
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                    child: const Text('Bearbeiten'),
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Visibility(
                                  visible:
                                      currentPet.pregnancyStartDate != null &&
                                      currentPet.pregnancyStartDate!.isNotEmpty,
                                  child: GestureDetector(
                                    onTap: () => controller.sharePregnancyCard(pet),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        border: Border.all(color: AppColors.black),
                                        borderRadius: BorderRadius.circular(30),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.1),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          SvgPicture.asset(AppAssets.share, height: 18),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Teilen',
                                            style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Positioned(
                        bottom: 0,
                        left: 16,
                        child: SizedBox(
                          height: 95,
                          width: 95,
                          child: CustomNetworkImage(
                            imageUrl: currentPet.profilePhoto ?? '',
                            radius: 500,
                            isPetImage: true,
                            width: 95,
                            height: 95,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        left: 20,
                        child: SafeArea(
                          child: InkWell(
                            onTap: () => Get.back(),
                            borderRadius: BorderRadius.circular(50),
                            child: Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.7)),
                              child: SvgPicture.asset(AppIcons.backbutton, height: 15, width: 15),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 24, top: 16),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        currentPet.name.isNotEmpty ? currentPet.name : 'Nicht angegeben',
                        style: GoogleFonts.inter(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: controller.getTextColor(currentPet.name),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 36),
                          ProfileInfoItem(
                            title: 'Hundenamen',
                            value: controller.getErrorValue(currentPet.name, 'Hundenamen'),
                            textColor: controller.getTextColor(currentPet.name),
                            pet: currentPet,
                          ),
                          const SizedBox(height: 20),
                          _sectionHeader('Allgemein', 'assets/svgs/calendarpetprofile.svg'),
                          const SizedBox(height: 30),
                          ProfileInfoItem(
                            title: 'Hunderasse',
                            value: controller.getErrorValue(currentPet.dogBreed, 'Hunderasse'),
                            textColor: controller.getTextColor(currentPet.dogBreed),
                            pet: currentPet,
                          ),
                          const SizedBox(height: 20),
                          ProfileInfoItem(
                            title: 'Alter',
                            value: controller.getErrorValue(currentPet.age, 'Alter'),
                            textColor: controller.getTextColor(currentPet.age),
                            pet: currentPet,
                          ),
                          const SizedBox(height: 20),
                          ProfileInfoItem(
                            title: 'Gewicht',
                            value: controller.getErrorValue(currentPet.weight, 'Gewicht'),
                            textColor: controller.getTextColor(currentPet.weight),
                            pet: currentPet,
                          ),
                          const SizedBox(height: 20),
                          ProfileInfoItem(
                            title: 'Geschlecht',
                            value: controller.getErrorValue(currentPet.sex, 'Geschlecht'),
                            textColor: controller.getTextColor(currentPet.sex),
                            pet: currentPet,
                          ),
                          const SizedBox(height: 20),
                          ProfileInfoItem(
                            title: 'Trächtigkeit',
                            value: currentPet.pregnancyStartDate != null && currentPet.pregnancyStartDate!.isNotEmpty
                                ? '${currentPet.pregnancyStartDate}\nGeburtstermin'
                                : 'Trächtigkeit fehlt',
                            showButton:
                                currentPet.pregnancyStartDate != null && currentPet.pregnancyStartDate!.isNotEmpty,
                            textColor: controller.getTextColor(currentPet.pregnancyStartDate),
                            pet: currentPet,
                          ),
                          const SizedBox(height: 20),
                          ProfileInfoItem(
                            title: 'Training',
                            value: controller.getErrorValue(currentPet.training, 'Training'),
                            textColor: controller.getTextColor(currentPet.training),
                            pet: currentPet,
                          ),
                          const SizedBox(height: 36),
                          _sectionHeader('Gesundheit', 'assets/svgs/heartpetprofile.svg'),
                          const SizedBox(height: 20),
                          ProfileInfoItem(
                            title: 'Ernährung',
                            value: controller.getErrorValue(currentPet.dietPreferences, 'Ernährung'),
                            textColor: controller.getTextColor(currentPet.dietPreferences),
                            pet: currentPet,
                          ),
                          const SizedBox(height: 20),
                          ProfileInfoItem(
                            title: 'Bewegungsgewohnheiten',
                            value: controller.getErrorValue(currentPet.activityLevel, 'Bewegungsgewohnheiten'),
                            textColor: controller.getTextColor(currentPet.activityLevel),
                            pet: currentPet,
                          ),
                          const SizedBox(height: 20),
                          ProfileInfoItem(
                            title: 'Würmer',
                            value: controller.getErrorValue(currentPet.worms, 'Würmer'),
                            textColor: controller.getTextColor(currentPet.worms),
                            pet: currentPet,
                          ),
                          const SizedBox(height: 20),
                          ProfileInfoItem(
                            title: 'Flöhe & Zecken',
                            value: controller.getErrorValue(currentPet.fleasTicks, 'Flöhe & Zecken'),
                            textColor: controller.getTextColor(currentPet.fleasTicks),
                            pet: currentPet,
                          ),
                          const SizedBox(height: 20),
                          ProfileInfoItem(
                            title: 'Allergien & Unverträglichkeiten',
                            value: controller.getErrorValue(
                              currentPet.medicationAllergies,
                              'Allergien & Unverträglichkeiten',
                            ),
                            textColor: controller.getTextColor(currentPet.medicationAllergies),
                            pet: currentPet,
                          ),
                          const SizedBox(height: 20),
                          ProfileInfoItem(
                            title: 'Impfung',
                            value: controller.getErrorValue(currentPet.vaccination, 'Impfung'),
                            textColor: controller.getTextColor(currentPet.vaccination),
                            pet: currentPet,
                          ),
                          const SizedBox(height: 20),
                          ProfileInfoItem(
                            title: 'Symptome',
                            value: controller.getErrorValue(currentPet.healthConditions, 'Symptome'),
                            textColor: controller.getTextColor(currentPet.healthConditions),
                            pet: currentPet,
                          ),
                          const SizedBox(height: 20),
                          ProfileInfoItem(
                            title: 'Medikamente',
                            value: controller.getErrorValue(currentPet.currentMedications, 'Medikamente'),
                            textColor: controller.getTextColor(currentPet.currentMedications),
                            pet: currentPet,
                          ),
                          const SizedBox(height: 36),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Gespeicherter Kontext',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                color: AppColors.black,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 16),
                          GetBuilder<PetProfileController>(
                            builder: (ctrl) {
                              return ContextSection(
                                isLoading: ctrl.isLoadingContext.value,
                                contexts: ctrl.generalContexts,
                                showAll: ctrl.showAllContexts.value,
                                hasLoadedOnce: ctrl.hasLoadedContextOnce.value,
                                petName: currentPet.name,
                                onDelete: ctrl.deleteGeneralContext,
                                onDeleteAll: ctrl.deleteAllContexts,
                                onToggleShowAll: ctrl.toggleShowAll,
                              );
                            },
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _sectionHeader(String title, String svgAssetPath) {
    return Row(
      children: [
        SvgPicture.asset(
          svgAssetPath,
          width: 20,
          height: 20,
          fit: BoxFit.contain,
          colorFilter: const ColorFilter.mode(AppColors.black, BlendMode.srcIn),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.black),
        ),
      ],
    );
  }
}
