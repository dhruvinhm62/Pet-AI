import 'package:dog_ai_app/modules/auth/models/onboarding_model.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class OnboardingScreen4Controller extends GetxController with GetSingleTickerProviderStateMixin {
  final StorageService storageService = Get.find<StorageService>();
  final OnboardingData onboardingData = Get.find<OnboardingData>();

  final RxInt selectedDay = DateTime.now().day.obs;
  final RxInt selectedMonth = DateTime.now().month.obs;
  final RxInt selectedYear = DateTime.now().year.obs;
  final RxBool showDateError = false.obs;

  late FixedExtentScrollController monthScrollController;
  late FixedExtentScrollController dayScrollController;
  late FixedExtentScrollController yearScrollController;

  late AnimationController animationController;
  late Animation<double> textFieldFadeAnimation;

  late int baseYear;
  late int totalYears;

  final RxInt _lastUpdateHash = RxInt(0);
  static const _debounceDuration = Duration(milliseconds: 100);

  @override
  void onInit() {
    super.onInit();

    baseYear = DateTime.now().year - 50;
    totalYears = 101;

    monthScrollController = FixedExtentScrollController(initialItem: selectedMonth.value - 1);
    dayScrollController = FixedExtentScrollController(initialItem: selectedDay.value - 1);
    yearScrollController = FixedExtentScrollController(
      initialItem: (selectedYear.value - baseYear).clamp(0, totalYears - 1),
    );

    animationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 850));
    textFieldFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: animationController,
        curve: const Interval(0.4, 0.8, curve: Curves.decelerate),
      ),
    );
    animationController.forward();

    _loadData();
  }

  void _loadData() async {
    final result = await storageService.readOnboardingData();
    result.fold(
      (failure) => debugPrint('Screen4 load failed: ${failure.message}'),
      (data) {
        onboardingData.fromJson(data.toJson());

        final matingDateStr = onboardingData.matingDate;
        if (matingDateStr.isNotEmpty) {
          try {
            final parsed = DateTime.parse(matingDateStr);
            selectedDay.value = parsed.day;
            selectedMonth.value = parsed.month;
            selectedYear.value = parsed.year;

            _syncControllerToIndex(monthScrollController, selectedMonth.value - 1);
            _syncControllerToIndex(dayScrollController, selectedDay.value - 1);
            _syncControllerToIndex(yearScrollController, (selectedYear.value - baseYear).clamp(0, totalYears - 1));

            debugPrint('Screen4 loaded matingDate: $matingDateStr → $parsed');
          } catch (e) {
            debugPrint('Screen4 date parse failed (ISO expected): $matingDateStr | Error: $e');
          }
        } else {
          debugPrint('Screen4: No matingDate found in storage (skipped)');
        }

        updateDate(animated: false);
        debugPrint('Screen4 data loaded');
      },
    );
  }

  void _syncControllerToIndex(FixedExtentScrollController controller, int index) {
    if (!controller.hasClients || index < 0) return;
    if (controller.selectedItem != index) {
      controller.jumpToItem(index);
    }
  }

  void updateDate({bool animated = false}) {
  final updateHash = '${selectedDay.value}_${selectedMonth.value}_${selectedYear.value}'.hashCode;
  if (_lastUpdateHash.value == updateHash) return;
  _lastUpdateHash.value = updateHash;

  Future.delayed(_debounceDuration, () {
    if (_lastUpdateHash.value != updateHash) return;

    int day = selectedDay.value;
    int month = selectedMonth.value;
    int year = selectedYear.value;

    final daysInMonth = DateUtils.getDaysInMonth(year, month);
    if (day > daysInMonth) {
      day = daysInMonth;
      selectedDay.value = day;
      if (animated) {
        dayScrollController.animateToItem(
          day - 1,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      } else {
        _syncControllerToIndex(dayScrollController, day - 1);
      }
    }

    final date = DateTime(year, month, day);
    final isoDate = DateFormat('yyyy-MM-dd').format(date);
    onboardingData.matingDate = isoDate;

    debugPrint('Screen4: Date selected → $isoDate');

    if (animated) {
      _syncControllerToIndex(monthScrollController, month - 1);
      _syncControllerToIndex(yearScrollController, (year - baseYear).clamp(0, totalYears - 1));
    }
    update();
  });
}


  DateTime get selectedDate => DateTime(selectedYear.value, selectedMonth.value, selectedDay.value);

  void completeScreen4({bool skip = false}) async {
    onboardingData.isScreen4Completed = true;

    if (skip) {
      onboardingData.matingDate = '';
      debugPrint('Screen4: SKIP pressed → matingDate cleared');
    } else {
      debugPrint('Screen4: Next pressed → matingDate = ${onboardingData.matingDate}');
    }

    final result = await storageService.writeOnboardingData(onboardingData);
    result.fold(
      (failure) => debugPrint('Screen4 save failed: ${failure.message}'),
      (_) {
        final status = skip ? 'SKIPPED' : 'SAVED with date';
        debugPrint('Screen4 data $status and marked completed');
      },
    );
    update();
  }

  @override
  void onClose() {
    monthScrollController.dispose();
    dayScrollController.dispose();
    yearScrollController.dispose();
    animationController.dispose();
    super.onClose();
  }
}