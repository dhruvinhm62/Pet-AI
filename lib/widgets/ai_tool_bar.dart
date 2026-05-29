import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';

class AiToolbar extends StatelessWidget {
  final VoidCallback onClose;
  const AiToolbar({super.key, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.grey2, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onClose,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.transparent,
              ),
              child: SvgPicture.asset(AppAssets.circleCross, width: 24),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Abgestimmt auf deinen Hund',
                  style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.black),
                ),
                const SizedBox(height: 6),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'Pet AI personalisier auf deinen Hund abgestimmt. Sie ist ein ',
                        style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400, color: Colors.black),
                      ),
                      TextSpan(
                        text: ' personalisierter Hunde-Ratgeber ',
                        style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.black),
                      ),
                      TextSpan(
                        text: ' und der integrierte ',
                        style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400, color: Colors.black),
                      ),
                      TextSpan(
                        text: 'Gesundheitsassistent ',
                        style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.black),
                      ),
                      TextSpan(
                        text:
                            'erzeugt Push-Benachrichtigungs die sich personalisiert an deinem Kontext und hinterlegten Informationen ausrichten.',
                        style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400, color: Colors.black),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
