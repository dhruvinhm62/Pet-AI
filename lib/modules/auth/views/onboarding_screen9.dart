import 'package:dog_ai_app/modules/auth/controllers/onboarding_screen9_controller.dart';
import 'package:dog_ai_app/modules/auth/views/loading_screen.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/widgets/primary_button.dart';
import 'package:dog_ai_app/widgets/progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class OnboardingScreen9 extends GetView<OnboardingScreen9Controller> {
  @override
  final OnboardingScreen9Controller controller = Get.put(OnboardingScreen9Controller());
  OnboardingScreen9({super.key});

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
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 3),
                        FadeTransition(
                          opacity: controller.headerFadeAnimation,
                          child: const ProgressHeader(progress: 0.9, expandBar: true, onSkip: null),
                        ),
                        FadeTransition(
                          opacity: controller.imageFadeAnimation,
                          child: ScaleTransition(
                            scale: controller.imageScaleAnimation,
                            child: Center(child: Image.asset(AppAssets.fingerheart, fit: BoxFit.contain, width: 400)),
                          ),
                        ),
                        const SizedBox(height: 24),
                        FadeTransition(
                          opacity: controller.textFadeAnimation,
                          child: SlideTransition(
                            position: controller.textSlideAnimation,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgPicture.asset(AppAssets.shieldSvg),
                                const SizedBox(width: 8),
                                Text(
                                  'Alles ist bereit!',
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: FadeTransition(
                            opacity: controller.textFadeAnimation,
                            child: SlideTransition(
                              position: controller.textSlideAnimation,
                              child: Text(
                                "Wir erstellen jetzt den Terminkalender für deinen Hund!",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        const Spacer(),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 21),
            child: PrimaryButton(
              label: "Weiter",
              onPressed: () {
                controller.completeScreen9();
                Get.to(() => LoadingScreen());
              },
              isEnabled: true,
            ),
          ),
        ),
      ),
    );
  }
}
