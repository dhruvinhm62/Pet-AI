import 'package:dog_ai_app/modules/auth/models/onboarding_model.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class ProgressCalendarWidget extends StatefulWidget {
  final bool showLeftIcon;
  final bool showRightIcon;

  const ProgressCalendarWidget({super.key, this.showLeftIcon = false, this.showRightIcon = false});

  @override
  State<ProgressCalendarWidget> createState() => _ProgressCalendarWidgetState();
}

class _ProgressCalendarWidgetState extends State<ProgressCalendarWidget> {
  DateTime _focusedMonth = DateTime.now();
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();

    final onboardingData = Get.find<OnboardingData>();

    // ✅ Fixed: removed .value because matingDate is a plain String
    if (onboardingData.matingDate.isNotEmpty) {
      try {
        _selectedDate = DateFormat("yyyy-MM-dd").parse(onboardingData.matingDate);
        _focusedMonth = DateTime(_selectedDate!.year, _selectedDate!.month);
      } catch (_) {
        _selectedDate = null;
      }
    }
  }

  void _goToPreviousMonth() {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1);
    });
  }

  void _goToNextMonth() {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final monthLabel = DateFormat('MMMM', 'de').format(_focusedMonth);
    final daysInMonth = DateUtils.getDaysInMonth(_focusedMonth.year, _focusedMonth.month);
    final firstWeekday = DateTime(_focusedMonth.year, _focusedMonth.month, 1).weekday;
    final startOffset = firstWeekday - 1;

    final totalCells = (startOffset + daysInMonth) <= 35 ? 35 : 42;

    final List<String> calendarCells = List.generate(totalCells, (index) {
      final day = index - startOffset + 1;
      return (day > 0 && day <= daysInMonth) ? day.toString() : '';
    });

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Column(
        children: [
          Column(
            children: [
              Center(
                child: Text(
                  monthLabel,
                  style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w700, color: const Color(0xFF0163E1)),
                ),
              ),
              Container(
                margin: const EdgeInsets.only(top: 4, bottom: 8, left: 90, right: 35),
                width: MediaQuery.of(context).size.width * 0.7,
                height: 1,
                color: AppColors.grey,
              ),
            ],
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              Column(
                children: List.generate(totalCells ~/ 7, (row) {
                  final start = row * 7;
                  final end = start + 7;
                  return Column(children: [_calendarRow(calendarCells.sublist(start, end)), _divider()]);
                }),
              ),
              if (widget.showLeftIcon)
                Positioned(
                  left: -20,
                  child: IconButton(
                    icon: const Icon(Icons.chevron_left, color: Colors.black12, size: 40),
                    onPressed: _goToPreviousMonth,
                  ),
                ),
              if (widget.showRightIcon)
                Positioned(
                  right: -20,
                  child: IconButton(
                    icon: const Icon(Icons.chevron_right, color: Colors.black12, size: 40),
                    onPressed: _goToNextMonth,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 30), height: 1, color: Colors.black12);
  }

  Widget _calendarRow(List<String> cells) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: cells.map((day) {
        final int? dayInt = int.tryParse(day);

        final bool isSelected =
            _selectedDate != null &&
            _selectedDate!.year == _focusedMonth.year &&
            _selectedDate!.month == _focusedMonth.month &&
            _selectedDate!.day == dayInt;

        return Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF0163E1) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(
            day.isEmpty ? '' : day,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : Colors.black,
            ),
          ),
        );
      }).toList(),
    );
  }
}
