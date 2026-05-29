import 'dart:io';

import 'package:dog_ai_app/modules/auth/controllers/onboarding_screen6_controller.dart';
import 'package:dog_ai_app/modules/auth/views/onboarding_screen7.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_strings.dart';
import 'package:dog_ai_app/widgets/custom_textfield.dart';
import 'package:dog_ai_app/widgets/primary_button.dart';
import 'package:dog_ai_app/widgets/progress_bar.dart';
import 'package:dog_ai_app/widgets/underline_tap_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class OnboardingScreen6 extends StatelessWidget {
  OnboardingScreen6({super.key});
  final OnboardingScreen6Controller controller = Get.put(OnboardingScreen6Controller());

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Colors.white;

    return GetBuilder<OnboardingScreen6Controller>(
      builder: (_) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark.copyWith(
            statusBarColor: backgroundColor,
            statusBarIconBrightness: Brightness.dark,
          ),
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            behavior: HitTestBehavior.opaque,
            child: Scaffold(
              backgroundColor: backgroundColor,
              body: SafeArea(
                child: Column(
                  children: [
                    const ProgressHeader(progress: 0.6, expandBar: true),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
                        children: [
                          Text(
                            AppStrings.dogWeightTitle,
                            style: GoogleFonts.inter(fontSize: 30, fontWeight: FontWeight.w700, color: Colors.black),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            AppStrings.dogWeightSubtitle,
                            style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w400, color: Colors.black54),
                          ),
                          const SizedBox(height: 24),

                          FadeTransition(
                            opacity: controller.dropdownFadeAnimation,
                            child: CustomTextField(
                              controller: controller.weightController,
                              focusNode: controller.weightFocusNode,
                              hintText:
                                  (!controller.weightFocusNode.hasFocus && controller.weightController.text.isEmpty)
                                  ? AppStrings.selectDogWeight
                                  : "",
                              iconPath: AppAssets.lockicon,
                              fillColor: Color(0xffF8F8FD),
                              isNumeric: true,
                              enabled: true,
                              onChanged: (value) {
                                controller.onboardingData.dogWeight = value;
                                controller.update();
                              },
                              suffix: controller.weightController.text.trim().isNotEmpty
                                  ? Text(
                                      "kg",
                                      style: GoogleFonts.inter(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black54,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 16),

                          ...controller.options.asMap().entries.map((entry) {
                            final index = entry.key;
                            final option = entry.value;
                            return _WeightOptionRow(
                              option: option,
                              index: index,
                              animationController: controller.animationController,
                              selectedValue: controller.onboardingData.dogWeight,
                              onSelect: controller.weightController.text.trim().isEmpty
                                  ? (selected) {
                                      controller.selectWeightOption(selected);
                                      controller.update();
                                    }
                                  : null,
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              bottomNavigationBar: SafeArea(
                child: Container(
                  color: Colors.white,
                  padding: EdgeInsets.fromLTRB(24, 16, 24, Platform.isAndroid ? 10 : 0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PrimaryButton(
                        label: AppStrings.next,
                        onPressed: controller.onboardingData.dogWeight.trim().isNotEmpty
                            ? () {
                                controller.completeScreen6();
                                Get.to(() => OnboardingScreen7());
                              }
                            : null,
                        isEnabled: controller.onboardingData.dogWeight.trim().isNotEmpty,
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: UnderlineTapText(
                          text: "Ich kenne das Gewicht nicht",
                          style: const TextStyle(color: Colors.grey),
                          onTap: () => controller.selectUnknownWeight(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WeightOptionRow extends StatelessWidget {
  final String option;
  final int index;
  final AnimationController animationController;
  final String selectedValue;
  final ValueChanged<String>? onSelect;

  const _WeightOptionRow({
    required this.option,
    required this.index,
    required this.animationController,
    required this.selectedValue,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    const delayStep = 0.15;
    final rawBegin = index * delayStep;
    final begin = rawBegin.clamp(0.0, 1.0);
    final end = (begin + 0.9).clamp(0.0, 1.0);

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
      child: GetBuilder<OnboardingScreen6Controller>(
        builder: (controller) {
          final isSelected = selectedValue == option;

          return GestureDetector(
            onTap: onSelect != null
                ? () {
                    HapticFeedback.selectionClick();
                    onSelect!(option);
                  }
                : null,
            child: Opacity(
              opacity: onSelect == null ? 0.5 : 1.0,
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.black : const Color(0xffF8F8FD),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        option,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
