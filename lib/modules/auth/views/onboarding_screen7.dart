import 'package:dog_ai_app/modules/auth/controllers/onboarding_screen_7_controller.dart';
import 'package:dog_ai_app/modules/auth/views/onboarding_screen_8.dart';
import 'package:dog_ai_app/utils/app_strings.dart';
import 'package:dog_ai_app/widgets/before_after_comparison.dart';
import 'package:dog_ai_app/widgets/pet_ai_headline.dart';
import 'package:dog_ai_app/widgets/pet_bullet_list.dart';
import 'package:dog_ai_app/widgets/primary_button.dart';
import 'package:dog_ai_app/widgets/progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class OnboardingScreen7 extends GetView<OnboardingScreen7Controller> {
  @override
  final OnboardingScreen7Controller controller = Get.put(OnboardingScreen7Controller());
  OnboardingScreen7({super.key});

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Colors.white;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: backgroundColor,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              FadeTransition(
                opacity: controller.headerFade,
                child: const ProgressHeader(progress: 0.7, expandBar: true),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: FadeTransition(opacity: controller.headlineFade, child: const PetAiHeadlineSection()),
                      ),
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: FadeTransition(opacity: controller.listFade, child: const PetAiBulletList()),
                      ),
                      const SizedBox(height: 32),
                      FadeTransition(opacity: controller.comparisonFade, child: const BeforeAfterComparison()),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: PrimaryButton(
            label: AppStrings.next,
            onPressed: () {
              controller.completeScreen7();
              Get.to(() => OnboardingScreen8());
            },
            isEnabled: true,
          ),
        ),
      ),
    );
  }
}
