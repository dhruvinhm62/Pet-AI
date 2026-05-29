import 'package:dog_ai_app/modules/auth/controllers/onboarding_screen8_controller.dart';
import 'package:dog_ai_app/modules/auth/views/onboarding_screen9.dart';
import 'package:dog_ai_app/services/notification_service.dart';
import 'package:dog_ai_app/widgets/notification_permission.dart';
import 'package:dog_ai_app/widgets/progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class OnboardingScreen8 extends GetView<OnboardingScreen8Controller> {
  @override
  final OnboardingScreen8Controller controller = Get.put(OnboardingScreen8Controller());

  OnboardingScreen8({super.key});

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFFF9F9F9);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: backgroundColor,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 13),
                child: const ProgressHeader(progress: 0.8, expandBar: true, onSkip: null),
              ),
              Center(
                child: NotificationDialog(
                  onAllow: () async {
                  final notificationService = Get.find<NotificationService>(); 
                  await notificationService.initialize(requestPermission: true);
                    controller.completeScreen8();
                    Get.to(() => OnboardingScreen9());
                  },
                  onDeny: () {
                    controller.completeScreen8();
                    Get.to(() => OnboardingScreen9());
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}