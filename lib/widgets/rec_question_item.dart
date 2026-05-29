import 'package:dog_ai_app/modules/chat/models/recommended_question_model.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';

class RecQuestionItem extends StatelessWidget {
  final RecommendedQuestionModel recommendedQuestions;
  final Function(String) onSelect;

  const RecQuestionItem({
    super.key,
    required this.recommendedQuestions,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: SvgPicture.asset(
                recommendedQuestions.icon,
                height: 22,
                width: 22,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                recommendedQuestions.title,
                style: GoogleFonts.inter(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                  height: 1.0,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        ...List.generate(
          recommendedQuestions.questions.length,
          (index) => GestureDetector(
            onTap: () {
              onSelect(recommendedQuestions.questions[index]);
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                color: AppColors.grey2,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                recommendedQuestions.questions[index],
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.darkGrey,
                ),
                softWrap: true,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
