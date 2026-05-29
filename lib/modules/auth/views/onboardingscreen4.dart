import 'dart:io';
import 'dart:math' as math;

import 'package:dog_ai_app/modules/auth/controllers/onboarding_screen4_controller.dart';
import 'package:dog_ai_app/modules/auth/views/onboarding_screen5.dart';
import 'package:dog_ai_app/utils/app_strings.dart';
import 'package:dog_ai_app/widgets/primary_button.dart';
import 'package:dog_ai_app/widgets/progress_bar.dart';
import 'package:dog_ai_app/widgets/underline_tap_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class OnboardingScreen4 extends GetView<OnboardingScreen4Controller> {
  @override
  final OnboardingScreen4Controller controller = Get.put(OnboardingScreen4Controller());
  OnboardingScreen4({super.key});

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Colors.white;
    const titleColor = Colors.black;
    const subtitleColor = Color(0xFF6B6B6B);
    const topHorizontalPadding = 20.0;

    final media = MediaQuery.of(context);
    final screenHeight = media.size.height;
    final datePickerHeight = math.min(460.0, screenHeight * 0.52);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: backgroundColor,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          backgroundColor: backgroundColor,
          body: SafeArea(
            child: Column(
              children: [
                ProgressHeader(
                  progress: 0.33,
                  onBack: Get.back,
                  onSkip: () {
                    debugPrint('Screen4: Top Skip button tapped');
                    controller.completeScreen4(skip: true);
                    Get.to(() => OnboardingScreen5());
                  },
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: topHorizontalPadding),
                    physics: const ClampingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 22),
                        Text(
                          AppStrings.isDogPregnantTitle,
                          style: GoogleFonts.inter(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            color: titleColor,
                            height: 1.05,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          AppStrings.isDogPregnantSubtitle,
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w400,
                            color: subtitleColor,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: datePickerHeight,
                          child: GetBuilder<OnboardingScreen4Controller>(
                            builder: (ctrl) => _CustomDatePicker(controller: ctrl),
                          ),
                        ),
                        const _DateErrorMessage(),
                        SizedBox(height: math.max(24.0, media.padding.bottom)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: GetBuilder<OnboardingScreen4Controller>(
            builder: (ctrl) {
              final hasDate = ctrl.onboardingData.matingDate.trim().isNotEmpty;
              return SafeArea(
                child: Container(
                  color: Colors.white,
                  padding: EdgeInsets.fromLTRB(24, 16, 24, Platform.isAndroid ? 10 : 0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: PrimaryButton(
                          label: AppStrings.next,
                          onPressed: hasDate
                              ? () {
                                  debugPrint('Screen4: Next button pressed with date');
                                  ctrl.completeScreen4();
                                  Get.to(() => OnboardingScreen5());
                                }
                              : null,
                          isEnabled: hasDate,
                        ),
                      ),
                      const SizedBox(height: 12),
                      UnderlineTapText(
                        text: AppStrings.skip,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF7A7A7A),
                          height: 1.1,
                        ),
                        onTap: () {
                          debugPrint('Screen4: Bottom Skip tapped');
                          ctrl.completeScreen4(skip: true);
                          Get.to(() => OnboardingScreen5());
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DateErrorMessage extends StatelessWidget {
  const _DateErrorMessage();

  @override
  Widget build(BuildContext context) {
    return GetX<OnboardingScreen4Controller>(
      builder: (ctrl) {
        if (!ctrl.showDateError.value) {
          return const SizedBox(height: 20);
        }

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 40,
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.red.shade600, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 300),
                  style: GoogleFonts.inter(fontSize: 13, color: Colors.red.shade600, fontWeight: FontWeight.w500),
                  child: const Text('Das Deckdatum darf nicht in der Zukunft liegen.'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CustomDatePicker extends StatefulWidget {
  final OnboardingScreen4Controller controller;

  const _CustomDatePicker({required this.controller});

  @override
  State<_CustomDatePicker> createState() => _CustomDatePickerState();
}

class _CustomDatePickerState extends State<_CustomDatePicker> with SingleTickerProviderStateMixin {
  late FixedExtentScrollController yearController;
  late FixedExtentScrollController monthController;
  late FixedExtentScrollController dayController;

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  final now = DateTime.now();
  late DateTime today;
  late List<int> availableYears;
  List<int> availableMonths = [];
  List<int> availableDays = [];

  @override
  void initState() {
    super.initState();
    today = DateTime(now.year, now.month, now.day);

    _shakeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _shakeAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn));

    availableYears = List.generate(now.year - 2000 + 1, (index) => 2000 + index);

    final initialYearIndex = availableYears
        .indexOf(widget.controller.selectedYear.value)
        .clamp(0, availableYears.length - 1);
    final selectedYear = availableYears[initialYearIndex];

    if (selectedYear == now.year) {
      availableMonths = List.generate(now.month, (index) => index + 1);
    } else {
      availableMonths = List.generate(12, (index) => index + 1);
    }

    yearController = FixedExtentScrollController(initialItem: initialYearIndex);
    monthController = FixedExtentScrollController(
      initialItem: (widget.controller.selectedMonth.value - 1).clamp(0, availableMonths.length - 1),
    );

    final selectedMonth = availableMonths[monthController.initialItem.clamp(0, availableMonths.length - 1)];
    final daysInMonth = DateUtils.getDaysInMonth(selectedYear, selectedMonth);

    if (selectedYear == now.year && selectedMonth == now.month) {
      availableDays = List.generate(now.day, (index) => index + 1);
    } else {
      availableDays = List.generate(daysInMonth, (index) => index + 1);
    }

    dayController = FixedExtentScrollController(
      initialItem: (widget.controller.selectedDay.value - 1).clamp(0, availableDays.length - 1),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _updateAvailableMonths();
      }
    });
  }

  @override
  void dispose() {
    yearController.dispose();
    monthController.dispose();
    dayController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void _triggerShake() {
    _shakeController.forward(from: 0).then((_) {
      _shakeController.reset();
    });
  }

  void _updateAvailableMonths() {
    if (!yearController.hasClients || yearController.selectedItem >= availableYears.length) return;

    final selectedYear = availableYears[yearController.selectedItem];
    if (selectedYear == now.year) {
      availableMonths = List.generate(now.month, (index) => index + 1);
    } else {
      availableMonths = List.generate(12, (index) => index + 1);
    }

    if (monthController.hasClients && monthController.selectedItem >= availableMonths.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (monthController.hasClients) {
          monthController.jumpToItem(availableMonths.length - 1);
        }
      });
    }

    _updateAvailableDays();
  }

  void _updateAvailableDays() {
    if (availableMonths.isEmpty || !yearController.hasClients || !monthController.hasClients) {
      if (availableMonths.isEmpty) availableDays = [];
      return;
    }

    final selectedYear = availableYears[yearController.selectedItem];
    final monthIndex = monthController.selectedItem.clamp(0, availableMonths.length - 1);
    final selectedMonth = availableMonths[monthIndex];

    final daysInMonth = DateUtils.getDaysInMonth(selectedYear, selectedMonth);

    if (selectedYear == now.year && selectedMonth == now.month) {
      availableDays = List.generate(now.day, (index) => index + 1);
    } else {
      availableDays = List.generate(daysInMonth, (index) => index + 1);
    }

    if (dayController.hasClients && dayController.selectedItem >= availableDays.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (dayController.hasClients) {
          dayController.jumpToItem(availableDays.length - 1);
        }
      });
    }

    _notifyDateChange();
  }

  void _notifyDateChange() {
    if (!yearController.hasClients || !monthController.hasClients || !dayController.hasClients) return;
    if (availableYears.isEmpty || availableMonths.isEmpty || availableDays.isEmpty) return;

    try {
      final yearIndex = yearController.selectedItem.clamp(0, availableYears.length - 1);
      final monthIndex = monthController.selectedItem.clamp(0, availableMonths.length - 1);
      final dayIndex = dayController.selectedItem.clamp(0, availableDays.length - 1);

      final selectedYear = availableYears[yearIndex];
      final selectedMonth = availableMonths[monthIndex];
      final selectedDay = availableDays[dayIndex];

      final selectedDate = DateTime(selectedYear, selectedMonth, selectedDay);

      if (selectedDate.isAfter(today)) {
        debugPrint('Screen4: Future date blocked → $selectedDate (reverting to today)');
        widget.controller.showDateError.value = true;
        _triggerShake();
        final valid = today;
        widget.controller.selectedYear.value = valid.year;
        widget.controller.selectedMonth.value = valid.month;
        widget.controller.selectedDay.value = valid.day;
        yearController.jumpToItem(availableYears.indexOf(valid.year));
        monthController.jumpToItem(valid.month - 1);
        dayController.jumpToItem(valid.day - 1);

        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            widget.controller.showDateError.value = false;
          }
        });

        return;
      }

      widget.controller.showDateError.value = false;
      widget.controller.selectedYear.value = selectedYear;
      widget.controller.selectedMonth.value = selectedMonth;
      widget.controller.selectedDay.value = selectedDay;

      final isoDate = DateFormat('yyyy-MM-dd').format(selectedDate);
      widget.controller.onboardingData.matingDate = isoDate;
      debugPrint('Screen4: Valid date selected → $isoDate');

      widget.controller.updateDate(animated: false);
      widget.controller.completeScreen4();
    } catch (e) {
      debugPrint('Date picker error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        final shakeOffset = _shakeAnimation.value > 0.5
            ? (8 * (1 - _shakeAnimation.value) * math.sin(12 * _shakeAnimation.value * math.pi))
            : 0.0;

        return Transform.translate(offset: Offset(shakeOffset, 0), child: child);
      },
      child: Row(
        children: [
          Expanded(
            child: CupertinoPicker(
              scrollController: monthController,
              itemExtent: 40,
              onSelectedItemChanged: (index) {
                setState(() {
                  _updateAvailableDays();
                });
              },
              children: availableMonths.map((month) {
                return Center(
                  child: Text(
                    DateFormat('MMM').format(DateTime(2000, month, 1)),
                    style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w500),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: CupertinoPicker(
              scrollController: dayController,
              itemExtent: 40,
              onSelectedItemChanged: (index) {
                _notifyDateChange();
              },
              children: availableDays.map((day) {
                return Center(
                  child: Text(day.toString(), style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w500)),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: CupertinoPicker(
              scrollController: yearController,
              itemExtent: 40,
              onSelectedItemChanged: (index) {
                setState(() {
                  _updateAvailableMonths();
                });
              },
              children: availableYears.map((year) {
                return Center(
                  child: Text(year.toString(), style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w500)),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class FastFixedExtentScrollPhysics extends FixedExtentScrollPhysics {
  final double velocityMultiplier;

  const FastFixedExtentScrollPhysics({this.velocityMultiplier = 3.5, super.parent});

  @override
  FastFixedExtentScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return FastFixedExtentScrollPhysics(velocityMultiplier: velocityMultiplier, parent: buildParent(ancestor));
  }

  @override
  double get minFlingVelocity => 4.0;

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    return super.createBallisticSimulation(position, velocity * velocityMultiplier);
  }
}
