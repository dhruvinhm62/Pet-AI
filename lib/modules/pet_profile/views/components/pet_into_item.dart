import 'package:dog_ai_app/modules/pet_profile/models/pet_model.dart';
import 'package:dog_ai_app/modules/pet_profile/views/pet_pregnancy_info_screen.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class ProfileInfoItem extends StatelessWidget {
  final String title;
  final String value;
  final bool showButton;
  final Color? textColor;
  final PetModel pet;
  const ProfileInfoItem({
    super.key,
    required this.title,
    required this.value,
    this.showButton = false,
    this.textColor,
    required this.pet,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.borderGrey3,
          ),
        ),
        const Divider(color: AppColors.borderGrey2),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: textColor ?? AppColors.black,
                ),
              ),
            ),
            if (showButton)
              GestureDetector(
                onTap: () => Get.to(() => PetPregnancyInfoScreen(pet: pet)),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.darkBlue),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    'Trächtigkeit anzeigen',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkBlue,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
