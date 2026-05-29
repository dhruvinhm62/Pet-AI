import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class PetLogo extends StatelessWidget {
  final double? width;
  const PetLogo({super.key, this.width});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRect(
        child: Align(
          alignment: Alignment.centerLeft, // Crop from the right
          widthFactor: 0.7, // Adjust this to trim white space
          child: SvgPicture.asset(
            AppAssets.logo, // Use your SVG path here
            width: width ?? 80,
            height: 62,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
