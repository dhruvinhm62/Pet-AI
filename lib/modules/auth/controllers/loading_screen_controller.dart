import 'package:dog_ai_app/modules/auth/models/onboarding_model.dart';
import 'package:dog_ai_app/modules/auth/views/progress_complete_screen.dart';
import 'package:dog_ai_app/modules/auth/views/signup_screen.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:in_app_review/in_app_review.dart';

class LoadingScreenController extends GetxController with GetSingleTickerProviderStateMixin {
  final StorageService storageService = Get.find<StorageService>();
  final OnboardingData onboardingData = Get.find<OnboardingData>();
  final InAppReview _inAppReview = InAppReview.instance;

  late AnimationController animationController;
  late Animation<double> progressAnimation;

  bool _isNavigating = false;

  @override
  void onInit() {
    super.onInit();
    _initializeAnimation();
    _loadData();
  }

  void _initializeAnimation() {
    animationController = AnimationController(vsync: this, duration: const Duration(seconds: 6));
    progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: animationController, curve: Curves.linear),
    );
  }

  void _loadData() async {
    final result = await storageService.readOnboardingData();
    result.fold(
      (failure) => debugPrint('Failed to load onboarding data: ${failure.message}'),
      (data) {
        onboardingData.fromJson(data.toJson());
        debugPrint('Onboarding data loaded');
      },
    );
  }

  void startLoading(BuildContext context) {
    if (_isNavigating) return;
    _isNavigating = true;

    animationController
      ..reset()
      ..forward().whenComplete(() => completeAndNavigate(context));
  }

  Future<void> completeAndNavigate(BuildContext context) async {
    onboardingData.isLoadingScreenCompleted = true;

    final result = await storageService.writeOnboardingData(onboardingData);
    result.fold(
      (failure) => debugPrint('Failed to save onboarding data: ${failure.message}'),
      (_) async {
        debugPrint('Onboarding data saved');
        if (onboardingData.matingDate.isNotEmpty) {
          Get.to(() => PregnancyCompleteScreen());
        } else {
          Get.offAll(() => SignupScreen());
        }
        _requestInAppReviewAfterNavigation();
      },
    );
  }

  Future<void> _requestInAppReviewAfterNavigation() async {
    await Future.delayed(const Duration(milliseconds: 700));
    try {
      final isAvailable = await _inAppReview.isAvailable();
      if (!isAvailable) return;
      await _inAppReview.requestReview();
    } catch (e) {
      debugPrint('In-app review request failed: $e');
    }
  }

  @override
  void onClose() {
    animationController.dispose();
    super.onClose();
  }
}