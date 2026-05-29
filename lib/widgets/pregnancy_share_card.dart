import 'package:dog_ai_app/modules/pet_profile/models/pet_model.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/widgets/custom_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PregnancyShareCard extends StatelessWidget {
  final PetModel pet;
  final String dueDateRange;

  const PregnancyShareCard({super.key, required this.pet, required this.dueDateRange});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 400,
      height: 600,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 25, offset: const Offset(0, 12))],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 150,
                width: 150,
                child: CustomNetworkImage(
                  imageUrl: pet.profilePhoto ?? '',
                  radius: 500,
                  isPetImage: true,
                  width: 95,
                  height: 95,
                  fallbackAsset: AppAssets.profilephotoerror,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            pet.name,
            style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w800, color: const Color(0xFF1A1A1A)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            dueDateRange,
            style: GoogleFonts.inter(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1A1A1A),
              height: 1.3,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Text(
            '🎉 Geburtstermin',
            style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A1A)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
