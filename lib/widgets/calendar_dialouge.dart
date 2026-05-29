import 'package:dog_ai_app/utils/app_strings.dart';
import 'package:dog_ai_app/widgets/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class CalendarBottomSheet extends StatefulWidget {
  const CalendarBottomSheet({super.key});

  @override
  State<CalendarBottomSheet> createState() => _CalendarBottomSheetState();
}

class _CalendarBottomSheetState extends State<CalendarBottomSheet> {
  DateTime _selectedDate = DateTime(2025, 8, 13);
  DateTime _displayMonth = DateTime(2025, 8); // ✅ Now mutable

  final List<String> _weekdays = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

  List<DateTime> _generateDays(DateTime month) {
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    final days = <DateTime>[];

    int weekdayOffset = firstDay.weekday == 7 ? 0 : firstDay.weekday;
    for (int i = 1 - weekdayOffset; i <= lastDay.day; i++) {
      days.add(DateTime(month.year, month.month, i));
    }
    return days;
  }

  void _goToPreviousMonth() {
    setState(() {
      _displayMonth = DateTime(_displayMonth.year, _displayMonth.month - 1);
    });
  }

  void _goToNextMonth() {
    setState(() {
      _displayMonth = DateTime(_displayMonth.year, _displayMonth.month + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final days = _generateDays(_displayMonth);

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Close button
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: Get.back,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.transparent),
                        child: const Icon(Icons.close, size: 20, color: Colors.black),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Kalender label
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Text(
                    'Kalender',
                    style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.blue),
                  ),
                ),

                const SizedBox(height: 6),

                // Half-filled underline
                Stack(
                  children: [
                    Container(height: 2, width: double.infinity, color: Colors.grey.shade300),
                    Container(height: 2, width: MediaQuery.of(context).size.width * 0.5, color: Colors.blue),
                  ],
                ),

                const SizedBox(height: 24),

                // Weekday labels
                Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: _weekdays
                          .map(
                            (day) => Expanded(
                              child: Center(
                                child: Text(
                                  day,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 6),
                    Container(height: 1, width: double.infinity, color: Colors.grey.shade300),
                  ],
                ),

                const SizedBox(height: 16),

                // Month and year with navigation
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left, color: Colors.black),
                      onPressed: _goToPreviousMonth,
                    ),
                    Text(
                      DateFormat.yMMMM('de_DE').format(_displayMonth),
                      style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right, color: Colors.black),
                      onPressed: _goToNextMonth,
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Calendar grid
                Expanded(
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                    ),
                    itemCount: days.length,
                    itemBuilder: (context, index) {
                      final day = days[index];
                      final isValid = day.month == _displayMonth.month;
                      final isSelected =
                          day.day == _selectedDate.day &&
                          day.month == _selectedDate.month &&
                          day.year == _selectedDate.year;

                      return GestureDetector(
                        onTap: isValid ? () => setState(() => _selectedDate = day) : null,
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF0057B7)
                                : isValid
                                ? Colors.white
                                : Colors.transparent,
                            border: isSelected
                                ? Border.all(color: const Color(0xFF0057B7), width: 2)
                                : Border.all(color: Colors.transparent),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${day.day}',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: isSelected
                                  ? Colors.white
                                  : isValid
                                  ? Colors.black
                                  : Colors.grey.shade400,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Done button
          Positioned(
            bottom: 32,
            left: 24,
            right: 24,
            child: PrimaryButton(
              label: AppStrings.done,
              onPressed: () => Get.back(result: _selectedDate),
              isEnabled: true,
              enabledColor: Colors.blue,
            ),
          ),
        ],
      ),
    );
  }
}
