import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PetNameField extends StatelessWidget {
  final TextEditingController controller;

  const PetNameField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Hundenamen',
              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.borderGrey3),
            ),
            Text(
              ' *',
              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.red),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          onTapOutside: (event) => FocusScope.of(context).unfocus(),
          cursorColor: AppColors.black,
          maxLines: null,
          minLines: 1,
          textInputAction: TextInputAction.newline,
          keyboardType: TextInputType.multiline,
          decoration: InputDecoration(
            hintText: 'Wie heißt dein Hund?',
            hintStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.borderGrey3),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.borderGrey3),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.borderGrey3),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.black),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black),
        ),
      ],
    );
  }
}
