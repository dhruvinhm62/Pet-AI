import 'package:dog_ai_app/modules/pet_profile/models/article_model.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/utils/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class PregnancyPhaseCard extends StatelessWidget {
  final String? pregnancyStartDate;

  const PregnancyPhaseCard({super.key, this.pregnancyStartDate});
  int _calculateCurrentWeek() {
    if (pregnancyStartDate == null || pregnancyStartDate!.isEmpty) return 1;

    try {
      DateTime startDate;
      final dateStr = pregnancyStartDate!;
      if (dateStr.contains('/')) {
        final parts = dateStr.split('/');
        if (parts.length == 3) {
          startDate = DateTime(int.parse(parts[2]), int.parse(parts[0]), int.parse(parts[1]));
        } else {
          return 1;
        }
      } else {
        startDate = DateTime.parse(dateStr);
      }

      final today = DateTime.now();
      final daysDifference = today.difference(startDate).inDays;
      final week = (daysDifference ~/ 7) + 1;
      return week.clamp(1, 9);
    } catch (e) {
      return 1;
    }
  }

  String _calculateCurrentWeekRange() {
    if (pregnancyStartDate == null || pregnancyStartDate!.isEmpty) {
      return 'Berechnung nicht möglich';
    }

    try {
      DateTime startDate;
      final dateStr = pregnancyStartDate!;
      if (dateStr.contains('/')) {
        final parts = dateStr.split('/');
        if (parts.length == 3) {
          startDate = DateTime(int.parse(parts[2]), int.parse(parts[0]), int.parse(parts[1]));
        } else {
          return 'Berechnung nicht möglich';
        }
      } else {
        startDate = DateTime.parse(dateStr);
      }

      final currentWeek = _calculateCurrentWeek();
      final weekStart = startDate.add(Duration(days: (currentWeek - 1) * 7));
      final weekEnd = weekStart.add(const Duration(days: 6));
      final startFormatted = DateFormat('d.MM.yyyy', 'de').format(weekStart);
      final endFormatted = DateFormat('d.MM.yyyy', 'de').format(weekEnd);

      return '$startFormatted–$endFormatted';
    } catch (e) {
      return 'Berechnung nicht möglich';
    }
  }

  String _getCurrentWeekArticle() {
    final currentWeek = _calculateCurrentWeek();
    final articleIndex = 9 - currentWeek;
    return articles[articleIndex.clamp(0, articles.length - 1)];
  }

  String _getCurrentWeekBehaviorTips() {
    final currentWeek = _calculateCurrentWeek();
    final tipIndex = 9 - currentWeek;
    return behaviorTips[tipIndex.clamp(0, behaviorTips.length - 1)];
  }

  @override
  Widget build(BuildContext context) {
    final currentWeekRange = _calculateCurrentWeekRange();
    final currentWeekArticle = _getCurrentWeekArticle();
    final currentWeekBehaviorTips = _getCurrentWeekBehaviorTips();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Aktuelle Schwangerschaftswoche",
            style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 40),
          Row(
            children: [
              SvgPicture.asset(
                AppIcons.blackcalendar,
                width: 18,
                height: 18,
                colorFilter: const ColorFilter.mode(Colors.black87, BlendMode.srcIn),
              ),
              const SizedBox(width: 6),
              Text(
                currentWeekRange,
                style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
            ],
          ),

          const SizedBox(height: 8),
          _divider(),

          const SizedBox(height: 12),
          Text(
            currentWeekArticle,
            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w400, color: Colors.black),
          ),

          const SizedBox(height: 24),
          Row(
            children: [
              SvgPicture.asset(
                AppIcons.warning,
                width: 18,
                height: 18,
                colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
              ),
              const SizedBox(width: 6),
              Text(
                "Verhaltenstipps für dich",
                style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black),
              ),
            ],
          ),

          const SizedBox(height: 8),
          _divider(),

          const SizedBox(height: 12),
          Text(
            currentWeekBehaviorTips,
            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w400, color: Colors.black),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(width: double.infinity, height: 1, color: AppColors.grey);
  }
}
