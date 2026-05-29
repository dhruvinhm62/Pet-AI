import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RatingPrompt extends StatefulWidget {
  const RatingPrompt({super.key});

  @override
  State<RatingPrompt> createState() => _RatingPromptState();
}

class _RatingPromptState extends State<RatingPrompt> {
  int selectedStars = 0;

  @override
  Widget build(BuildContext context) {
    const primaryColor = Colors.blue;
    const screenBackground = Colors.white;
    const cardBackground = Color(0xFFE0E0E0);
    const dividerColor = Color(0xFFB0B0B0);

    return Container(
      color: screenBackground,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Center(
              child: Container(
                height: 370,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                decoration: BoxDecoration(
                  color: cardBackground,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Image.asset(
                      'assets/images/calendaricon124.png',
                      width: 140,
                      height: 140,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Enjoying Calendar?",
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Tap a star to rate it on the App Store.",
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF333333),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const Spacer(),
                    const Divider(thickness: 1.5, color: dividerColor),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        final isSelected = index < selectedStars;
                        return GestureDetector(
                          onTap: () => setState(() => selectedStars = index + 1),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Icon(
                              isSelected ? Icons.star : Icons.star_border,
                              size: 28,
                              color: primaryColor,
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 4),
                    const Divider(thickness: 1.5, color: dividerColor),
                    TextButton(
                      onPressed: () {
                        // Handle "Not Now"
                      },
                      child: Text(
                        "Not Now",
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
            const _CalendarDatesRow(),
          ],
        ),
      ),
    );
  }
}

class _CalendarDatesRow extends StatelessWidget {
  const _CalendarDatesRow();

  @override
  Widget build(BuildContext context) {
    final dates = [
      "20", "21", "22", "23", "24", "25", "26",
      "27", "28", "29", "30",
    ];
    final markedDates = {"24", "26"};

    final firstRow = dates.sublist(0, 7);
    final secondRow = dates.sublist(7);

    Widget buildRow(List<String> rowDates, {bool alignLeft = true}) {
      return Column(
        crossAxisAlignment:
            alignLeft ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          const Divider(thickness: 1.5, color: Color(0xFFB0B0B0)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment:
                alignLeft ? MainAxisAlignment.start : MainAxisAlignment.center,
            children: rowDates.map((date) {
              final isMarked = markedDates.contains(date);
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Column(
                  children: [
                    Text(
                      date,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: isMarked ? const Color(0xFF888888) : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          buildRow(firstRow),
          const SizedBox(height: 12),
          buildRow(secondRow, alignLeft: true),
        ],
      ),
    );
  }
}
