import 'package:dog_ai_app/modules/auth/controllers/progress_complete_controller.dart';
import 'package:dog_ai_app/modules/auth/views/signup_screen.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/utils/app_icons.dart';
import 'package:dog_ai_app/widgets/pregnancy_date_calendar.dart';
import 'package:dog_ai_app/widgets/pregnancy_phase_card.dart';
import 'package:dog_ai_app/widgets/primary_button.dart';
import 'package:dog_ai_app/widgets/progress_bar.dart';
import 'package:dog_ai_app/widgets/source_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class PregnancyCompleteScreen extends GetView<PregnancyCompleteScreenController> {
  @override
  final PregnancyCompleteScreenController controller = Get.put(PregnancyCompleteScreenController());
  PregnancyCompleteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Colors.white;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: backgroundColor,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              FadeTransition(
                opacity: controller.headerFade,
                child: ProgressHeader(
                  progress: 1.0,
                  expandBar: true,
                  onSkip: null,

                  onBack: () {
                    Get.back();
                    Get.back();
                  },
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 8),
                      FadeTransition(
                        opacity: controller.tickFade,
                        child: SvgPicture.asset(AppIcons.checkicon, width: 30, height: 30, fit: BoxFit.contain),
                      ),
                      const SizedBox(height: 8),
                      FadeTransition(
                        opacity: controller.textFade,
                        child: Text(
                          "Gratuliere dein Hunde Terminkalender ist fertig!",
                          style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
                          textAlign: TextAlign.center,
                        ),
                      ),  
                      const SizedBox(height: 24),
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                          decoration: BoxDecoration(color: AppColors.grey2, borderRadius: BorderRadius.circular(10)),
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '${controller.calculateDueDateRange(controller.onboardingData.matingDate)}\n',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                                const TextSpan(
                                  text: '🎉 Geburtstermin',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black),
                                ),
                              ],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      FadeTransition(
                        opacity: controller.calendarFade,
                        child: PregnancyDateCalendar(
                          pregnancyStartDate: controller.onboardingData.matingDate,
                          showLeftIcon: true,
                          showRightIcon: true,
                        ),
                      ),
                      const SizedBox(height: 32),
                      FadeTransition(
                        opacity: controller.cardFade,
                        child: PregnancyPhaseCard(pregnancyStartDate: controller.onboardingData.matingDate),
                      ),
                      const SizedBox(height: 32),
                      FadeTransition(opacity: controller.sourceFade, child: const SourceLinks()),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            color: backgroundColor,
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: PrimaryButton(
              label: "Lass uns starten",
              onPressed: () {
                controller.completePregnancyCompleteScreen();
                Get.to(() => SignupScreen());
              },
              isEnabled: true,
            ),
          ),
        ),
      ),
    );
  }
}
