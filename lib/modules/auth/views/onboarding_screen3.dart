import 'dart:io';

import 'package:dog_ai_app/modules/auth/controllers/breed_selection_controller.dart';
import 'package:dog_ai_app/modules/auth/controllers/onboarding_screen3_controller.dart';
import 'package:dog_ai_app/modules/auth/views/onboardingscreen4.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_strings.dart';
import 'package:dog_ai_app/widgets/custom_textfield.dart';
import 'package:dog_ai_app/widgets/primary_button.dart';
import 'package:dog_ai_app/widgets/progress_bar.dart';
import 'package:dog_ai_app/widgets/underline_tap_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class OnboardingScreen3 extends StatefulWidget {
  const OnboardingScreen3({super.key});

  @override
  State<OnboardingScreen3> createState() => _OnboardingScreen3State();
}

class _OnboardingScreen3State extends State<OnboardingScreen3> with SingleTickerProviderStateMixin {
  late final AnimationController _listAnimationController;
  final breedController = Get.put(BreedSelectionController());
  final onboardingController = Get.put(OnboardingScreen3Controller());

  @override
  void initState() {
    super.initState();
    _listAnimationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _listAnimationController.forward();
  }

  @override
  void dispose() {
    _listAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Colors.white;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: backgroundColor,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Column(
              children: [
                const ProgressHeader(progress: 0.2, expandBar: true),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 24),
                        Text(
                          AppStrings.choosebreed,
                          style: GoogleFonts.inter(fontSize: 35, fontWeight: FontWeight.bold, color: Colors.black),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppStrings.choosebreedsubtitle,
                          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w400, color: Colors.black54),
                        ),
                        const SizedBox(height: 24),
                        FadeTransition(
                          opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                            CurvedAnimation(
                              parent: _listAnimationController,
                              curve: const Interval(0.0, 0.25, curve: Curves.easeOut),
                            ),
                          ),
                          child: GetBuilder<BreedSelectionController>(
                            builder: (logic) {
                              return CustomTextField(
                                controller: logic.searchController,
                                hintText: AppStrings.race,
                                iconPath: AppAssets.searchicon,
                                fillColor: Color(0xffF8F8FD),
                                onChanged: (_) => logic.update(),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),

                        GetBuilder<BreedSelectionController>(
                          builder: (logic) {
                            return ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: logic.filteredBreeds.length,
                              itemBuilder: (context, index) {
                                final breed = logic.filteredBreeds[index];
                                return _BreedRow(
                                  breed: breed,
                                  index: index,
                                  animationController: _listAnimationController,
                                  selectedBreed: logic.selectedBreed.value,
                                  onSelect: (selected) {
                                    logic.updateSelectedBreed(selected);
                                    onboardingController.setDogBreed(selected);
                                    setState(() {});
                                  },
                                );
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: GetBuilder<OnboardingScreen3Controller>(
            builder: (logic) {
              final isEnabled = logic.onboardingData.dogBreed.trim().isNotEmpty;
              return SafeArea(
                child: Container(
                  color: Colors.white,
                  padding: EdgeInsets.fromLTRB(24, 16, 24, Platform.isAndroid ? 10 : 0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PrimaryButton(
                        label: AppStrings.next,
                        onPressed: isEnabled
                            ? () {
                                logic.completeScreen3();
                                Get.to(() => OnboardingScreen4());
                              }
                            : null,
                        isEnabled: isEnabled,
                      ),
                      const SizedBox(height: 12),

                      UnderlineTapText(
                        text: AppStrings.donthavebreed,
                        style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w400, color: Colors.grey[600]),
                        onTap: () {
                          logic.completeScreen3(skip: true);
                          Get.to(() => OnboardingScreen4());
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BreedRow extends StatelessWidget {
  final String breed;
  final int index;
  final AnimationController animationController;
  final String? selectedBreed;
  final ValueChanged<String> onSelect;

  const _BreedRow({
    required this.breed,
    required this.index,
    required this.animationController,
    required this.selectedBreed,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    const delayStep = 0.15;
    const totalItemsToShow = 15;

    double begin = index < totalItemsToShow ? index * delayStep : 0.0;
    double end = index < totalItemsToShow ? begin + 0.9 : 1.0;

    begin = begin.clamp(0.0, 1.0);
    end = end.clamp(0.0, 1.0);

    final animation = CurvedAnimation(
      parent: animationController,
      curve: Interval(begin, end, curve: Curves.easeOutBack),
    );

    return AnimatedBuilder(
      animation: animationController,
      builder: (context, child) {
        final value = animation.value;
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 30),
            child: Transform.scale(scale: 0.85 + value * 0.15, child: child),
          ),
        );
      },
      child: _BreedRowContent(breed: breed, selectedBreed: selectedBreed, onSelect: onSelect),
    );
  }
}

class _BreedRowContent extends StatelessWidget {
  final String breed;
  final String? selectedBreed;
  final ValueChanged<String> onSelect;
  final breedController = Get.find<BreedSelectionController>();

  _BreedRowContent({required this.breed, required this.selectedBreed, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final isFrenchBulldog = breed == 'Französische Bulldogge';
    final mainLabel = isFrenchBulldog ? 'Bulldogge' : breed;
    final subLabel = isFrenchBulldog ? 'Französisch' : null;
    final isUnknownBreed = breed == 'Ich kenne die Hunderasse nicht.';
    final isSelected = breedController.selectedBreed.value == breed;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onSelect(breed);
        breedController.update();
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: isUnknownBreed ? 24 : 14),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : const Color(0xffF8F8FD),
          borderRadius: BorderRadius.circular(12),
        ),
        child: isUnknownBreed
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      mainLabel,
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                    child: Center(
                      child: SvgPicture.asset(
                        AppAssets.dogIcon,
                        height: 24,
                        width: 24,
                        colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          mainLabel,
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? Colors.white : Colors.black,
                          ),
                        ),
                        if (subLabel != null)
                          Text(
                            subLabel,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: isSelected ? Colors.white70 : Colors.black87,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
