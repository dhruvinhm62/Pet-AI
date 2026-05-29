import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dog_ai_app/utils/app_icons.dart';
import 'package:dog_ai_app/utils/app_strings.dart';

class PetAiBulletList extends StatefulWidget {
  const PetAiBulletList({super.key});

  @override
  State<PetAiBulletList> createState() => _PetAiBulletListState();
}

class _PetAiBulletListState extends State<PetAiBulletList> with TickerProviderStateMixin {
  final bulletItems = [
    AppStrings.petAiBullet1,
    AppStrings.petAiBullet2,
    AppStrings.petAiBullet3,
    AppStrings.petAiBullet4,
    AppStrings.petAiBullet5,
  ];

  late final List<AnimationController> _controllers;
  late final List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      bulletItems.length,
      (i) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 400),
      ),
    );

    _animations = _controllers.map((controller) {
      return CurvedAnimation(parent: controller, curve: Curves.easeOut);
    }).toList();

    _startAnimations();
  }

  void _startAnimations() {
    for (int i = 0; i < _controllers.length; i++) {
      Future.delayed(Duration(milliseconds: i * 300), () {
        if (mounted) _controllers[i].forward();
      });
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(bulletItems.length, (index) {
        return FadeTransition(
          opacity: _animations[index],
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                SvgPicture.asset(AppIcons.checkicon, width: 27, height: 25),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    bulletItems[index],
                    style: GoogleFonts.inter(
                      fontSize: 17,
                      fontWeight: FontWeight.w400,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
