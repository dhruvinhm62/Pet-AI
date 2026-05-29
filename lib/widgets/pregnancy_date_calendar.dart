import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class PregnancyDateCalendar extends StatefulWidget {
  final String? pregnancyStartDate;
  final bool showLeftIcon;
  final bool showRightIcon;

  const PregnancyDateCalendar({
    super.key,
    this.pregnancyStartDate,
    this.showLeftIcon = true,
    this.showRightIcon = true,
  });

  @override
  State<PregnancyDateCalendar> createState() => _PregnancyDateCalendarState();
}

class _PregnancyDateCalendarState extends State<PregnancyDateCalendar> {
  late DateTime _focusedMonth;
  DateTime? _pregnancyStartDate;

  @override
  void initState() {
    super.initState();
    _parseStartDate();
  }

  @override
  void didUpdateWidget(covariant PregnancyDateCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pregnancyStartDate != widget.pregnancyStartDate) {
      _parseStartDate();
    }
  }

  void _parseStartDate() {
    final dateStr = widget.pregnancyStartDate?.trim();
    if (dateStr == null || dateStr.isEmpty) {
      _pregnancyStartDate = null;
      _focusedMonth = DateTime.now();
      if (mounted) setState(() {});
      return;
    }
    try {
      final cleaned = dateStr.split('T').first;
      _pregnancyStartDate = DateTime.parse(cleaned);
      final dueDate = _pregnancyStartDate!.add(const Duration(days: 57));
      _focusedMonth = DateTime(dueDate.year, dueDate.month);
    } catch (e) {
      _pregnancyStartDate = null;
      _focusedMonth = DateTime.now();
    }
    if (mounted) setState(() {});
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

  bool _isDueDateRange(DateTime date) {
    if (_pregnancyStartDate == null) return false;
    final days = date.difference(_pregnancyStartDate!).inDays;
    return days >= 57 && days <= 63;
  }

  bool _isPregnancyStartDate(DateTime date) {
    return _pregnancyStartDate != null &&
        date.year == _pregnancyStartDate!.year &&
        date.month == _pregnancyStartDate!.month &&
        date.day == _pregnancyStartDate!.day;
  }

  @override
  Widget build(BuildContext context) {
    final monthLabel = DateFormat('MMMM', 'de').format(_focusedMonth);
    final daysInMonth = DateUtils.getDaysInMonth(_focusedMonth.year, _focusedMonth.month);
    final firstWeekday = DateTime(_focusedMonth.year, _focusedMonth.month, 1).weekday;
    final startOffset = firstWeekday - 1;
    final totalCells = startOffset + daysInMonth;
    final totalRows = (totalCells / 7).ceil();
    final calendarCells = List.generate(totalRows * 7, (index) {
      final day = index - startOffset + 1;
      return (day > 0 && day <= daysInMonth) ? day.toString() : '';
    });
    const double cellSize = 24.0;
    const double gap = 10.0;
    const double iconSize = 34.0;
    const double iconPadding = 8.0;
    final double rowWidth = (cellSize * 8.5) + (gap * 6);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0.5),
      child: Column(
        children: [
          Text(
            monthLabel,
            style: GoogleFonts.inter(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0163E1),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: rowWidth,
            height: 1,
            color: const Color(0xFFE0E0E0),
          ),
          const SizedBox(height: 10),
          Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: iconSize + iconPadding * 2),
                child: Column(
                  children: List.generate(totalRows, (row) {
                    final start = row * 7;
                    final end = start + 7;
                    final isLastRow = row == totalRows - 1;
                    return Column(
                      children: [
                        _calendarRow(
                          calendarCells.sublist(start, end),
                          cellSize: cellSize,
                          gap: gap,
                        ),
                        if (!isLastRow) ...[
                          const SizedBox(height: 6),
                          Container(
                            width: rowWidth,
                            height: 1,
                            color: const Color(0xFFE0E0E0),
                          ),
                          const SizedBox(height: 6),
                        ],
                      ],
                    );
                  }),
                ),
              ),
              if (widget.showLeftIcon)
                Positioned(
                  left: 0,
                  child: IconButton(
                    icon: const Icon(Icons.chevron_left, size: iconSize, color: Colors.grey),
                    onPressed: _goToPreviousMonth,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ),
              if (widget.showRightIcon)
                Positioned(
                  right: 0,
                  child: IconButton(
                    icon: const Icon(Icons.chevron_right, size: iconSize, color: Colors.grey),
                    onPressed: _goToNextMonth,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _calendarRow(List<String> cells, {required double cellSize, required double gap}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: cells.map((day) {
        final dayInt = int.tryParse(day);
        if (dayInt == null) {
          return SizedBox(width: cellSize, height: cellSize);
        }
        final currentDate = DateTime(_focusedMonth.year, _focusedMonth.month, dayInt);
        final isDue = _isDueDateRange(currentDate);
        final isStart = _isPregnancyStartDate(currentDate);
        Color bg = Colors.transparent;
        Color textColor = Colors.black;
        if (isDue) {
          bg = const Color(0xFF0163E1);
          textColor = Colors.white;
        } else if (isStart) {
          bg = const Color(0xFF4CAF50);
          textColor = Colors.white;
        }
        return Container(
          width: cellSize,
          height: cellSize,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(6),
          ),
          alignment: Alignment.center,
          child: Text(
            day,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        );
      }).toList(),
    );
  }
}
