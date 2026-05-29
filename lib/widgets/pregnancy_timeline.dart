import 'package:dog_ai_app/modules/pet_profile/models/article_model.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class PregnancyTimeline extends StatelessWidget {
  final String? pregnancyStartDate;

  const PregnancyTimeline({super.key, this.pregnancyStartDate});

  int _calculateCurrentWeek() {
    if (pregnancyStartDate == null || pregnancyStartDate!.isEmpty) return 1;

    try {
      DateTime startDate;
      final dateStr = pregnancyStartDate!;

      if (dateStr.contains('/')) {
        final parts = dateStr.split('/');
        if (parts.length == 3) {
          startDate = DateTime(
            int.parse(parts[2]), 
            int.parse(parts[0]), 
            int.parse(parts[1]), 
          );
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
  int _getDisplayWeekNumber(int index) {
    return 9 - index;
  }

  String _getWeekStartDate(int weekNumber) {
    if (pregnancyStartDate == null || pregnancyStartDate!.isEmpty) {
      return 'Datum nicht verfügbar';
    }

    try {
      DateTime startDate;
      final dateStr = pregnancyStartDate!;

      
      if (dateStr.contains('/')) {
        final parts = dateStr.split('/');
        if (parts.length == 3) {
          startDate = DateTime(
            int.parse(parts[2]),
            int.parse(parts[0]), 
            int.parse(parts[1]), 
          );
        } else {
          return 'Datum nicht verfügbar';
        }
      } else {
        
        startDate = DateTime.parse(dateStr);
      }

      final weekStart = startDate.add(Duration(days: (weekNumber - 1) * 7));
      return DateFormat('dd.MM.yyyy', 'de').format(weekStart);
    } catch (e) {
      return 'Datum nicht verfügbar';
    }
  }

  
  String _getWeekTitle(int weekNumber) {
    final weekStartDate = _getWeekStartDate(weekNumber);
    return '$weekNumber. Woche (ab etwa $weekStartDate)';
  }

  @override
  Widget build(BuildContext context) {
    final currentWeek = _calculateCurrentWeek();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...articles.reversed.toList().asMap().entries.map((entry) {
                final index = entry.key;
                final article = articles[entry.key];
                final weekNumber = _getDisplayWeekNumber(index);
                final weekTitle = _getWeekTitle(weekNumber);

                final isCurrentOrPast = weekNumber <= currentWeek;
                final color = isCurrentOrPast ? AppColors.blue : AppColors.grey5;

                final isLast = index == articles.length - 1;
                final isFirst = index == 0;

                return Column(
                  children: [
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: 36,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                if (!isFirst)
                                  Positioned(
                                    left: 13,
                                    top: 0,
                                    child: Container(width: 10, height: 18, decoration: BoxDecoration(color: color)),
                                  ),
                                Positioned(
                                  left: 13,
                                  top: 18,
                                  bottom: 0,
                                  child: Container(
                                    width: 10,
                                    decoration: BoxDecoration(
                                      color: color,
                                      borderRadius: isLast
                                          ? const BorderRadius.only(
                                              bottomLeft: Radius.circular(6),
                                              bottomRight: Radius.circular(6),
                                            )
                                          : null,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 0,
                                  top: 0,
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: AppColors.black, width: 1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    weekTitle,
                                    style: GoogleFonts.inter(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.black,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    article,
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: Colors.black,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!isLast)
                      SizedBox(
                        height: 24,
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: SizedBox(
                            width: 36,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Positioned(
                                  left: 13,
                                  top: 0,
                                  bottom: 0,
                                  child: Container(width: 10, decoration: BoxDecoration(color: color)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
