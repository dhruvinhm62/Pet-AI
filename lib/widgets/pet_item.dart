import 'package:dog_ai_app/modules/pet_profile/models/pet_model.dart';
import 'package:dog_ai_app/modules/pet_profile/views/pet_profile_screen.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/widgets/custom_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart' hide Config;

class PetItem extends StatelessWidget {
  final PetModel pet;

  const PetItem({super.key, required this.pet});

  @override
  Widget build(BuildContext context) {
    debugPrint(pet.petId);
    return GestureDetector(
      onTap: () {
        debugPrint('[PetItem] Navigating to pet profile for petId: ${pet.petId}');
        Get.to(() => PetProfileScreen(pet: pet));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.grey, width: 2),
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            SizedBox(
              height: 170,
              child: Stack(
                children: [
                  // Cover image
                  Container(
                    width: double.infinity,
                    height: 118,
                    decoration: BoxDecoration(
                      color: AppColors.blueGrey,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                    ),
                    child: CustomNetworkImage(
                      removeBottomBorderRadius: true,
                      imageUrl: pet.coverPhoto ?? '',
                      errorImage: AppAssets.dogCut,
                      isPetImage: true,
                    ),
                  ),

                  // Profile image
                  Positioned(
                    bottom: 15,
                    left: 10,
                    child: Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.white, width: 2),
                      ),
                      child: CustomNetworkImage(
                        imageUrl: pet.profilePhoto ?? '',
                        fit: BoxFit.cover,
                        radius: 500,
                        isPetImage: true,
                      ),
                    ),
                  ),

                  // Pet name
                  Positioned(
                    bottom: 20,
                    left: 84,
                    child: Text(
                      pet.name.isNotEmpty ? pet.name : 'Unnamed Pet',
                      style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
