import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PetAppName extends StatelessWidget {
  final TextStyle? style;
  const PetAppName({super.key, this.style});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        'Pet Ai',
        textAlign: TextAlign.start,
        style: style ??
            GoogleFonts.inter(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
      ),
    );
  }
}
