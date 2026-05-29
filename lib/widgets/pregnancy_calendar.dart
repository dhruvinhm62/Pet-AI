import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dog_ai_app/utils/app_colors.dart';

class PregnancyCalendarWidget extends StatelessWidget {
  const PregnancyCalendarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 94),
              child: Text(
                'Nov',
                style: GoogleFonts.inter(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Colors.red,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _Divider(),
          _CalendarRow(['', '', '1', '2', '3', '4', '5']),
          _Divider(),
          _CalendarRow(['6', '7', '8', '9', '10', '11', '12'], highlightRange: [9, 10, 11, 12]),
          _Divider(),
          _CalendarRow(['13', '14', '15', '16', '17', '18', '19'], highlightRange: [13, 14, 15, 16, 17]),
          _Divider(),
          _CalendarRow(['20', '21', '22', '23', '24', '25', '26']),
          _Divider(),
          _CalendarRow(['27', '28', '29', '30', '', '', '']),
        ],
      ),
    );
  }

  Widget _Divider() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      height: 1,
      color: AppColors.grey,
    );
  }

  Widget _CalendarRow(List<String> cells, {List<int>? highlightRange}) {
    final greyDates = {6, 20, 27};

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: cells.map((day) {
        final int? dayInt = int.tryParse(day);
        final bool isHighlighted = highlightRange?.contains(dayInt) ?? false;
        final bool isGrey = greyDates.contains(dayInt);

        return Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: isHighlighted ? AppColors.blue : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(
            day,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isHighlighted
                  ? Colors.white
                  : isGrey
                      ? AppColors.grey
                      : Colors.black,
            ),
          ),
        );
      }).toList(),
    );
  }
}
