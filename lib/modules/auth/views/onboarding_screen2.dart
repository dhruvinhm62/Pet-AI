import 'dart:io';

import 'package:dog_ai_app/modules/auth/controllers/onboarding_screen2_controller.dart';
import 'package:dog_ai_app/modules/auth/views/onboarding_screen3.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_strings.dart';
import 'package:dog_ai_app/widgets/custom_textfield.dart';
import 'package:dog_ai_app/widgets/primary_button.dart';
import 'package:dog_ai_app/widgets/progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class OnboardingScreen2 extends GetView<OnboardingScreen2Controller> {
  @override
  final OnboardingScreen2Controller controller = Get.put(OnboardingScreen2Controller());
  OnboardingScreen2({super.key});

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
          backgroundColor: backgroundColor,
          resizeToAvoidBottomInset: true,
          body: SafeArea(
            child: Column(
              children: [
                const ProgressHeader(progress: 0.1, expandBar: true),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 24),
                        Text(
                          AppStrings.chooseDogName,
                          style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppStrings.dogNamePurpose,
                          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w400, color: Colors.black54),
                        ),
                        const SizedBox(height: 24),
                        FadeTransition(
                          opacity: controller.textFieldFadeAnimation,
                          child: GetBuilder<OnboardingScreen2Controller>(
                            builder: (logic) {
                              return CustomTextField(
                                controller: logic.dogNameController,
                                hintText: AppStrings.enterDogName,
                                iconPath: AppAssets.dogIcon,
                                fillColor: Color(0xffF8F8FD),
                                iconHeight: 24,
                                iconWidth: 29,
                                maxLength: 7,
                                onChanged: (value) {
                                  logic.update();
                                },
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: GetBuilder<OnboardingScreen2Controller>(
            builder: (logic) {
              final isEnabled = logic.dogNameController.text.trim().isNotEmpty;
              return SafeArea(
                top: false,
                child: Container(
                  color: Colors.white,
                  padding: EdgeInsets.only(left: 24, right: 24, bottom: Platform.isAndroid ? 10 : 0, top: 0),
                  child: PrimaryButton(
                    label: AppStrings.next,
                    onPressed: isEnabled
                        ? () {
                            logic.completeScreen2();
                            Get.to(() => OnboardingScreen3());
                          }
                        : null,
                    isEnabled: isEnabled,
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
