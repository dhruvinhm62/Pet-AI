import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class AiLottieWidget extends StatelessWidget {
  final double size;
  const AiLottieWidget({super.key, this.size = 24});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Lottie.asset(
        'assets/json/ai_animation.json',
        fit: BoxFit.contain,
      ),
    );
  }
}
