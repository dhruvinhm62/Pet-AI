import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class BeforeAfterWidget extends StatelessWidget {
  const BeforeAfterWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: Stack(
            children: [
              /// --- Titles ---
              Positioned(
                top: 30,
                left: 40,
                child: Text(
                  "Davor",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: Colors.black.withOpacity(0.9),
                  ),
                ),
              ),
              Positioned(
                top: 30,
                right: 40,
                child: Text(
                  "Danach",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: Colors.black.withOpacity(0.9),
                  ),
                ),
              ),

              /// --- DAVOR Section ---
              Positioned(
                left: 40,
                top: size.height * 0.20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _rotatedLabel(
                      rotation: -0.05,
                      icon: "assets/icons/worm.svg",
                      text: "Wann zur Wurmvorsorge?",
                    ),
                    const SizedBox(height: 10),
                    _rotatedLabel(
                      rotation: 0.04,
                      icon: "assets/icons/stethoscope.svg",
                      text: "Hat mein Hund schmerzen?",
                    ),
                    const SizedBox(height: 10),
                    _rotatedLabel(
                      rotation: -0.03,
                      icon: "assets/icons/virus.svg",
                      text: "Welche Hunde-Krankheiten kann ich vorbeugen?",
                    ),
                    const SizedBox(height: 10),
                    _rotatedLabel(
                      rotation: 0.02,
                      icon: "assets/icons/reminder.svg",
                      text: "Wichtige Behandlung vergessen?",
                    ),
                    const SizedBox(height: 10),
                    _rotatedLabel(
                      rotation: -0.04,
                      icon: "assets/icons/law.svg",
                      text: "Welche rechtlichen Verpflichtungen für Hund?",
                    ),
                    const SizedBox(height: 10),
                    _rotatedLabel(
                      rotation: 0.03,
                      icon: "assets/icons/sun.svg",
                      text: "Wieviel Bewegung braucht mein Hund?",
                    ),
                  ],
                ),
              ),

              /// --- DANACH Section ---
              Positioned(
                right: 40,
                top: size.height * 0.30,
                child: Column(
                  children: [
                    SvgPicture.asset(
                      "assets/icons/dog_shield.svg",
                      width: 120,
                      height: 120,
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF6C4EFF),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        "B",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Helper widget for rotated text + icon
  Widget _rotatedLabel({
    required String icon,
    required String text,
    required double rotation,
  }) {
    return Transform.rotate(
      angle: rotation,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(icon, width: 24, height: 24),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
