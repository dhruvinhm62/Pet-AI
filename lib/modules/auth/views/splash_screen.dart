import 'package:dog_ai_app/modules/auth/controllers/splash_screen_controller.dart';
import 'package:dog_ai_app/modules/auth/views/onboarding_screen1.dart';
import 'package:dog_ai_app/modules/chat/views/bottom_navigation_screen.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class SplashScreen extends GetView<SplashScreenController> {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SplashScreenController controller = Get.put(SplashScreenController());
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(const Duration(seconds: 3));
      final complete = await controller.isOnboardingComplete();
      if (complete) {
        Get.offAll(() => BottomNavigationScreen());
        return;
      }
      Get.offAll(() => OnboardingScreen1());
    });

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SvgPicture.asset(
          AppAssets.doglogotext, 
          height: 60,
        ),
      ),
    );
  }
}