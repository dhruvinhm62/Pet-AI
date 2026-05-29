import 'package:dog_ai_app/modules/auth/models/onboarding_model.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OnboardingScreen10Controller extends GetxController
    with GetTickerProviderStateMixin {
  final StorageService storageService = Get.find<StorageService>();
  final OnboardingData onboardingData = Get.find<OnboardingData>();

  late AnimationController masterController;

  late Animation<double> milaFade;
  late Animation<Offset> milaCard1Slide;
  late Animation<double> milaCard1Fade;
  late Animation<double> milaCard1BorderRadius;
  late Animation<double> milaCard1Scale;

  late Animation<Offset> milaCard2Slide;
  late Animation<double> milaCard2Fade;
  late Animation<double> milaCard2BorderRadius;
  late Animation<double> milaCard2Scale;

  late Animation<double> thommyFade;
  late Animation<Offset> thommyCardSlide;
  late Animation<double> thommyCardFade;
  late Animation<double> thommyCardBorderRadius;
  late Animation<double> thommyCardScale;

  late Animation<Offset> createdByAiSlide;
  late Animation<double> createdByAiFade;
  late Animation<double> createdByAiBorderRadius;
  late Animation<double> createdByAiScale;

  late Animation<double> footerFade;
  late Animation<Offset> footerSlide;

  bool _isLooping = true;

  @override
  void onInit() {
    super.onInit();
    _loadData();
    _setupAnimations();
  }

  Future<void> _loadData() async {
    final result = await storageService.readOnboardingData();
    result.fold(
      (failure) => debugPrint('Screen10 load failed: ${failure.message}'),
      (data) {
        onboardingData.fromJson(data.toJson());
        debugPrint('Screen10 data loaded');
        update();
      },
    );
  }

  void _setupAnimations() {
    masterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    );

    milaFade = _fade(0.00, 0.10);
    milaCard1Slide = _slideUp(0.05, 0.25);
    milaCard1Fade = _fade(0.05, 0.25);
    milaCard1BorderRadius = _liquidBorder(0.05, 0.25);
    milaCard1Scale = _scale3D(0.05, 0.25);

    milaCard2Slide = _slideUp(0.25, 0.45);
    milaCard2Fade = _fade(0.25, 0.45);
    milaCard2BorderRadius = _liquidBorder(0.25, 0.45);
    milaCard2Scale = _scale3D(0.25, 0.45);

    thommyFade = _fade(0.45, 0.55);
    thommyCardSlide = _slideUp(0.50, 0.70);
    thommyCardFade = _fade(0.50, 0.70);
    thommyCardBorderRadius = _liquidBorder(0.50, 0.70);
    thommyCardScale = _scale3D(0.50, 0.70);

    createdByAiSlide = _slideUp(0.72, 0.88);
    createdByAiFade = _fade(0.74, 0.90);
    createdByAiBorderRadius = _liquidBorder(0.74, 0.90);
    createdByAiScale = _scale3D(0.74, 0.90);

    footerFade = _fade(0.90, 1.00);
    footerSlide = _slideUp(0.90, 1.00);

    _loopWithDelay();
  }

  Future<void> _loopWithDelay() async {
    while (_isLooping) {
      await masterController.forward(from: 0.0);
      await Future.delayed(const Duration(milliseconds: 1000));
    }
  }

  Animation<double> _fade(double start, double end) {
    return CurvedAnimation(
      parent: masterController,
      curve: Interval(start, end, curve: Curves.easeIn),
    );
  }

  Animation<Offset> _slideUp(double start, double end) {
    return Tween<Offset>(
      begin: const Offset(0.0, 1.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: masterController,
        curve: Interval(start, end, curve: Curves.easeOutCubic),
      ),
    );
  }

  Animation<double> _scale3D(double start, double end) {
    return Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: masterController,
        curve: Interval(start, end, curve: Curves.easeOutCubic),
      ),
    );
  }

  Animation<double> _liquidBorder(double start, double end) {
    return TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 12.0, end: 12.0), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 12.0, end: 16.0), weight: 50),
    ]).animate(
      CurvedAnimation(parent: masterController, curve: Interval(start, end)),
    );
  }

  Future<void> completeScreen10() async {
    _isLooping = false;
    masterController.stop();

    onboardingData.isScreen10Completed = true;
    update();

    final result = await storageService.writeOnboardingData(onboardingData);
    result.fold(
      (failure) => debugPrint('Screen10 save failed: ${failure.message}'),
      (_) => debugPrint('Screen10 data saved'),
    );
  }

  @override
  void onClose() {
    _isLooping = false;
    masterController.dispose();
    super.onClose();
  }
}
