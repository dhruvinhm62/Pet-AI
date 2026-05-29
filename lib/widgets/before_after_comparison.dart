import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class BeforeAfterComparison extends StatelessWidget {
  const BeforeAfterComparison({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SvgPicture.asset(AppAssets.beforeafterSvg, fit: BoxFit.cover),
    );
  }
}
