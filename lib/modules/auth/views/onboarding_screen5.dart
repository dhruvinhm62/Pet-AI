import 'dart:io';

import 'package:dog_ai_app/modules/auth/controllers/onboarding_screen5_controller.dart';
import 'package:dog_ai_app/modules/auth/views/onboarding_screen6.dart';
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

class OnboardingScreen5 extends GetView<OnboardingScreen5Controller> {
  OnboardingScreen5({super.key});
  @override
  final OnboardingScreen5Controller controller = Get.put(OnboardingScreen5Controller());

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
        behavior: HitTestBehavior.opaque,
        child: Scaffold(
          backgroundColor: backgroundColor,
          resizeToAvoidBottomInset: true,
          body: SafeArea(
            child: Column(
              children: [
                const ProgressHeader(progress: 0.4, expandBar: true),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + MediaQuery.of(context).viewInsets.bottom),
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    children: [
                      Text(
                        AppStrings.dogAgeTitle,
                        style: GoogleFonts.inter(fontSize: 30, fontWeight: FontWeight.w700, color: Colors.black),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        AppStrings.dogAgeSubtitle,
                        style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w400, color: Colors.black54),
                      ),
                      const SizedBox(height: 24),
                      GetBuilder<OnboardingScreen5Controller>(
                        builder: (_) {
                          return FadeTransition(
                            opacity: controller.dropdownFadeAnimation,
                            child: CustomTextField(
                              controller: controller.ageTextController,
                              focusNode: controller.ageFocusNode,
                              hintText: (!controller.ageFocusNode.hasFocus && controller.ageTextController.text.isEmpty)
                                  ? "Jahre eintippen"
                                  : "",
                              iconPath: AppAssets.cakeicon,
                              fillColor: Color(0xffF8F8FD),
                              isNumeric: true,
                              enabled: true,
                              onChanged: (value) {
                                controller.onboardingData.dogAge = value;
                                controller.update();
                              },
                              suffix: controller.ageTextController.text.trim().isNotEmpty
                                  ? Text(
                                      "Jahre",
                                      style: GoogleFonts.inter(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black54,
                                      ),
                                    )
                                  : null,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      GetBuilder<OnboardingScreen5Controller>(
                        builder: (_) {
                          return Column(
                            children: controller.options.asMap().entries.map((entry) {
                              final index = entry.key;
                              final option = entry.value;
                              return _AgeOptionRow(
                                option: option,
                                index: index,
                                animationController: controller.animationController,
                                selectedValue: controller.onboardingData.dogAge,
                                onSelect: controller.ageTextController.text.trim().isEmpty
                                    ? (value) {
                                        controller.selectOption(value);
                                        controller.update();
                                      }
                                    : null,
                              );
                            }).toList(),
                          );
                        },
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: GetBuilder<OnboardingScreen5Controller>(
            builder: (_) {
              final isEnabled = controller.onboardingData.dogAge.trim().isNotEmpty;
              return SafeArea(
                child: Container(
                  color: Colors.white,
                  padding: EdgeInsets.fromLTRB(24, 16, 24, Platform.isAndroid ? 10 : 0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PrimaryButton(
                        label: AppStrings.next,
                        onPressed: isEnabled
                            ? () {
                                controller.completeScreen5();
                                Get.to(() => OnboardingScreen6());
                              }
                            : null,
                        isEnabled: isEnabled,
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: UnderlineTapText(
                          text: "Ich kenne das Alter nicht",
                          style: const TextStyle(color: Colors.grey),
                          onTap: () => controller.selectUnknownAge(context),
                        ),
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

class _AgeOptionRow extends StatelessWidget {
  final String option;
  final int index;
  final AnimationController animationController;
  final String selectedValue;
  final ValueChanged<String>? onSelect;

  const _AgeOptionRow({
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
      child: GetBuilder<OnboardingScreen5Controller>(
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
