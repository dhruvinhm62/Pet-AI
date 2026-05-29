import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Speech bubble displayed above the pet illustration.
// Used by both the photo-analysis and bark-analysis flows:
//   - isLoading = true  → compact "Nachdenken" bubble (matches design template)
//   - isLoading = false → expanded bubble holding the streamed AI answer
class SpeechBubbleWidget extends StatelessWidget {
  final bool isLoading;
  final String text;

  const SpeechBubbleWidget({
    super.key,
    required this.isLoading,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      alignment: Alignment.topLeft,
      child: isLoading ? _buildLoadingBubble() : _buildAnswerBubble(),
    );
  }

  Widget _buildLoadingBubble() {
    return CustomPaint(
      painter: _SpeechBubblePainter(),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 160),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 9, 16, 23),
          child: Text(
            'Nachdenken',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.grey7,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnswerBubble() {
    return CustomPaint(
      painter: _SpeechBubblePainter(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 28),
        child: Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: Colors.black87,
            height: 1.5,
          ),
        ),
      ),
    );
  }
}

class _SpeechBubblePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const radius = 16.0;
    const tailH = 14.0;
    const tailW = 22.0;
    final bodyH = size.height - tailH;
    // Tail at ~65% from left, pointing toward the dog below
    final tailCenterX = size.width * 0.65;

    final body = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, bodyH),
        const Radius.circular(radius),
      ));

    final tail = Path()
      ..moveTo(tailCenterX - tailW / 2, bodyH)
      ..lineTo(tailCenterX, size.height)
      ..lineTo(tailCenterX + tailW / 2, bodyH)
      ..close();

    final combined = Path.combine(PathOperation.union, body, tail);

    canvas.drawShadow(combined, Colors.black.withOpacity(0.12), 8, false);
    canvas.drawPath(combined, Paint()..color = Colors.white);
    canvas.drawPath(
      combined,
      Paint()
        ..color = AppColors.grey5
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
