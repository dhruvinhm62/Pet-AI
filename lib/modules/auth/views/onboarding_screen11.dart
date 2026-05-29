import 'package:dog_ai_app/modules/auth/controllers/onboarding_screen11_controller.dart';
import 'package:dog_ai_app/modules/auth/views/onboarding_screen12.dart';
import 'package:dog_ai_app/widgets/animated_notification_bell.dart';
import 'package:dog_ai_app/widgets/primary_button.dart';
import 'package:dog_ai_app/widgets/underline_tap_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class OnboardingScreen11 extends GetView<OnboardingScreen11Controller> {
  @override
  final OnboardingScreen11Controller controller = Get.put(OnboardingScreen11Controller());
  OnboardingScreen11({super.key});

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Colors.white;
    const footerHeight = 160.0;
    final statusBarHeight = MediaQuery.of(context).padding.top;
    const headerHeight = 56.0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: backgroundColor,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: Stack(
          children: [
            Positioned(
              top: statusBarHeight,
              left: 0,
              right: 0,
              child: SizedBox(
                height: headerHeight,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 30),
                      child: GestureDetector(
                        onTap: Get.back,
                        child: const Icon(Icons.arrow_back_ios, color: Colors.grey),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: UnderlineTapText(
                        text: "Überspringen",
                        onTap: () {
                          controller.completeScreen11();
                          Get.to(() => OnboardingScreen12());
                        },
                        style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w400, color: Colors.black54),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Positioned.fill(
              top: statusBarHeight + headerHeight,
              bottom: footerHeight,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    FadeTransition(
                      opacity: controller.titleFade,
                      child: Text(
                        "Wir senden Dir vor Ablauf Deiner kostenlosen Testphase eine Erinnerung.",
                        style: GoogleFonts.inter(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                          height: 1.1,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 32),
                    FadeTransition(
                      opacity: controller.imageFade,
                      child: const Center(child: AnimatedNotificationBell()),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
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
                      label: "Kostenlos fortfahren",
                      onPressed: () {
                        controller.completeScreen11();
                        Get.to(() => OnboardingScreen12());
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
            ),
          ],
        ),
      ),
    );
  }
}
