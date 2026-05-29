import 'package:dog_ai_app/modules/auth/controllers/onboarding_screen10_controller.dart';
import 'package:dog_ai_app/modules/auth/views/onboarding_screen11.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/widgets/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class OnboardingScreen10 extends GetView<OnboardingScreen10Controller> {
  @override
  final OnboardingScreen10Controller controller = Get.put(OnboardingScreen10Controller());
  OnboardingScreen10({super.key});

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Colors.white;
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: backgroundColor,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: backgroundColor,
          surfaceTintColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: false,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Wiederherstellen",
                style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w400, color: Colors.black54),
              ),
              GestureDetector(
                onTap: () {
                  controller.completeScreen10();
                  Get.to(() => OnboardingScreen11());
                },
                child: Text(
                  "Überspringen",
                  style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w400, color: Colors.black54),
                ),
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 16),
                    Text(
                      "Wir möchten,\n dass du Pet Ai gratis ausprobierst.",
                      style: GoogleFonts.inter(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        height: 1.1,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),

                    FittedBox(
                      fit: BoxFit.fitHeight,
                      child: Column(
                        children: [
                          const SizedBox(height: 16),
                          Container(
                            height: screenHeight * 0.6,
                            width: screenWidth * 0.7,
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(40),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Container(
                              margin: const EdgeInsets.all(8),
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32)),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(32),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'AI Hunde\nGesundheitsassistent',
                                        style: GoogleFonts.inter(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                      const SizedBox(height: 16),

                                      FadeTransition(
                                        opacity: controller.milaFade,
                                        child: Text(
                                          'Mila',
                                          style: GoogleFonts.inter(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),

                                      AnimatedBuilder(
                                        animation: controller.masterController,
                                        builder: (context, _) {
                                          return Opacity(
                                            opacity: controller.milaCard1Fade.value,
                                            child: SlideTransition(
                                              position: controller.milaCard1Slide,
                                              child: Transform.scale(
                                                scale: controller.milaCard1Scale.value,
                                                child: ClipRRect(
                                                  borderRadius: BorderRadius.circular(
                                                    controller.milaCard1BorderRadius.value,
                                                  ),
                                                  child: ConstrainedBox(
                                                    constraints: const BoxConstraints(maxWidth: 250),
                                                    child: _buildReminderCard(
                                                      'Mila',
                                                      'Teilweise generelle Leinenpflicht in Innenstädten und öffentlichen Parks.',
                                                      'Jährlich 01.04.2025 9 Uhr',
                                                      showSubtitleIcon: true,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                      const SizedBox(height: 8),

                                      AnimatedBuilder(
                                        animation: controller.masterController,
                                        builder: (context, _) {
                                          return Opacity(
                                            opacity: controller.milaCard2Fade.value,
                                            child: SlideTransition(
                                              position: controller.milaCard2Slide,
                                              child: Transform.scale(
                                                scale: controller.milaCard2Scale.value,
                                                child: ClipRRect(
                                                  borderRadius: BorderRadius.circular(
                                                    controller.milaCard2BorderRadius.value,
                                                  ),
                                                  child: ConstrainedBox(
                                                    constraints: const BoxConstraints(maxWidth: 250),
                                                    child: _buildReminderCard(
                                                      'Mila',
                                                      'Tollwutimpfung einplanen. Pflicht für unsere Auslandsreise.',
                                                      'Jährlich 01.01.2025 9 Uhr',
                                                      showSubtitleIcon: true,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                      const SizedBox(height: 18),

                                      FadeTransition(
                                        opacity: controller.thommyFade,
                                        child: Text(
                                          'Thommy',
                                          style: GoogleFonts.inter(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 10),

                                      AnimatedBuilder(
                                        animation: controller.masterController,
                                        builder: (context, _) {
                                          return Opacity(
                                            opacity: controller.thommyCardFade.value,
                                            child: SlideTransition(
                                              position: controller.thommyCardSlide,
                                              child: Transform.scale(
                                                scale: controller.thommyCardScale.value,
                                                child: ClipRRect(
                                                  borderRadius: BorderRadius.circular(
                                                    controller.thommyCardBorderRadius.value,
                                                  ),
                                                  child: ConstrainedBox(
                                                    constraints: const BoxConstraints(maxWidth: 250),
                                                    child: _buildReminderCard(
                                                      'Thommy',
                                                      'Sollte wegen seiner Fußverletzung in zwei Wochen zur Nachbehandlung.',
                                                      'Einmalig Donnerstags 9 Uhr',
                                                      showSubtitleIcon: true,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                      const SizedBox(height: 20),

                                      FadeTransition(
                                        opacity: controller.createdByAiFade,
                                        child: Center(
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(20),
                                              border: Border.all(color: Colors.grey.shade400, width: 1),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                SvgPicture.asset(
                                                  'assets/svgs/ai-icon.svg',
                                                  width: 12,
                                                  height: 12,
                                                  colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  'Erstellt mit AI',
                                                  style: GoogleFonts.inter(fontSize: 9, color: Colors.black),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),

            // Bottom actions
            Container(
              color: backgroundColor,
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check, size: 18, color: Colors.black),
                      const SizedBox(width: 6),
                      Text(
                        "Zahlung erst später fällig",
                        style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.black),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  PrimaryButton(
                    label: "Ausprobieren für 0,00 €",
                    onPressed: () {
                      controller.completeScreen10();
                      Get.to(() => OnboardingScreen11());
                    },
                    isEnabled: true,
                    borderRadius: 13,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Nur 34,99€ pro Jahr (2,91€/Mo)",
                    style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w400, color: Colors.grey[700]),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReminderCard(String name, String message, String subtitle, {bool showSubtitleIcon = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: AppColors.grey2, borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SvgPicture.asset(AppAssets.dogProfile, width: 20, height: 20),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      message,
                      style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w400, color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (subtitle.isNotEmpty)
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (showSubtitleIcon) Image.asset(AppAssets.recycle, width: 12, height: 12),
                if (showSubtitleIcon) const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    subtitle,
                    style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
