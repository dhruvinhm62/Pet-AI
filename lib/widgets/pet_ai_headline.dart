import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dog_ai_app/utils/app_strings.dart';

class PetAiHeadlineSection extends StatelessWidget {
  const PetAiHeadlineSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      AppStrings.petAiHeadline,
      style: GoogleFonts.inter(
        fontSize: 30,
        fontWeight: FontWeight.w700,
        color: Colors.black,
      ),
    );
  }
}
