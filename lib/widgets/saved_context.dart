import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SavedContextSection extends StatelessWidget {
  final List<String> questionlist;
  final Function(int) onRemove;

  const SavedContextSection({
    super.key,
    required this.questionlist,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Gespeicherter Kontext',
          style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.black),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        ...List.generate(
          questionlist.length,
          (index) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.black),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Image.asset(AppAssets.dogProfile, width: 34),
                const SizedBox(width: 8),
                Expanded(child: Text(questionlist[index])),
                GestureDetector(
                  onTap: () => onRemove(index),
                  child: const Icon(Icons.close),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Was ist das? Hier kannst du Verhaltens-Eigenheiten, Fressgewohnheiten und permanente Krankheiten hinzufügen die Pet AI im Bezug Mila berücksichtigen sollte. Entferne Informationen sobald sie nichtmehr auf Mila zutreffen.',
          style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w400, color: AppColors.borderGrey3),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}