import 'package:dog_ai_app/modules/auth/controllers/onboarding_screen12_controller.dart';
import 'package:dog_ai_app/modules/chat/views/bottom_navigation_screen.dart';
import 'package:dog_ai_app/store/store_manager.dart';
import 'package:dog_ai_app/widgets/error_banner.dart';
import 'package:dog_ai_app/widgets/plan_card.dart';
import 'package:dog_ai_app/widgets/primary_button.dart';
import 'package:dog_ai_app/widgets/timeline.dart';
import 'package:dog_ai_app/widgets/underline_tap_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:purchases_flutter/models/package_wrapper.dart';

class OnboardingScreen12 extends ConsumerStatefulWidget {
  final bool isFromSettings;
  const OnboardingScreen12({super.key, this.isFromSettings = false});

  @override
  ConsumerState<OnboardingScreen12> createState() => _OnboardingScreen12State();
}

class _OnboardingScreen12State extends ConsumerState<OnboardingScreen12> {
  final OnboardingScreen12Controller controller = Get.put(OnboardingScreen12Controller());
  Package? selectedPackage;

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Colors.white;
    final statusBarHeight = MediaQuery.of(context).padding.top;
    const headerHeight = 56.0;

    ref.read(storeManagerProvider);

    final storeState = ref.watch(storeManagerProvider);
    final store = ref.read(storeManagerProvider.notifier);
    final products = storeState.value?.availablePackages ?? [];

    Package? findByIdentifier(String? identifier) {
      if (identifier == null || identifier.isEmpty) return null;
      for (final package in products) {
        if (package.storeProduct.identifier == identifier) return package;
      }
      return null;
    }

    // Resolve monthly/yearly deterministically; never rely on list order.
    Package? monthlyPackage;
    Package? yearlyPackage;
    for (final p in products) {
      if (p.packageType.name == 'monthly') {
        monthlyPackage = p;
        continue;
      }
      if (p.packageType.name == 'annual') {
        yearlyPackage = p;
        continue;
      }

      final id = p.storeProduct.identifier.toLowerCase();
      if (monthlyPackage == null && (id.contains('monthly') || id.contains('monat'))) {
        monthlyPackage = p;
      } else if (yearlyPackage == null && (id.contains('yearly') || id.contains('year') || id.contains('annual'))) {
        yearlyPackage = p;
      }
    }

    // Keep selectedPackage synced with selected plan ID from controller.
    final selectedByPlanId = findByIdentifier(controller.onboardingData.selectedPlan);
    if (selectedByPlanId != null &&
        selectedPackage?.storeProduct.identifier != selectedByPlanId.storeProduct.identifier) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() => selectedPackage = selectedByPlanId);
      });
    }

    // Set yearly plan as default when products are loaded
    if (products.isNotEmpty &&
        selectedPackage == null &&
        controller.onboardingData.selectedPlan == null &&
        !storeState.isLoading) {
      final defaultPlan = yearlyPackage ?? monthlyPackage ?? products.first;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            selectedPackage = defaultPlan;
          });
          controller.setSelectedPlan(defaultPlan.storeProduct.identifier);
          controller.update();
        }
      });
    }

    ref.listen(storeManagerProvider, (previous, next) {
      // Handle successful purchase
      if (next.value?.activeEntitlement != null) {
        controller.completeScreen12();
        debugPrint(storeState.value?.activeEntitlement?.productIdentifier.toString());
        Get.offAll(() => BottomNavigationScreen());
        return;
      }

      // Handle errors (but not cancellations - those have null errorMessage)
      final errorMessage = next.value?.errorMessage;
      if (errorMessage != null && errorMessage.isNotEmpty) {
        // Only show error if it's not a cancellation and purchase state changed
        final wasPurchasing = previous?.value?.isPurchasing ?? false;
        final isPurchasing = next.value?.isPurchasing ?? false;

        // Show error when purchase fails (was purchasing, now not purchasing, and has error)
        if (wasPurchasing && !isPurchasing) {
          ErrorBanner.show(message: errorMessage);
        }
      }
    });
    return GetBuilder<OnboardingScreen12Controller>(
      builder: (controller) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark.copyWith(
            statusBarColor: backgroundColor,
            statusBarIconBrightness: Brightness.dark,
          ),
          child: Scaffold(
            backgroundColor: backgroundColor,
            body: Column(
              children: [
                SizedBox(
                  height: statusBarHeight + headerHeight,
                  child: Padding(
                    padding: EdgeInsets.only(top: statusBarHeight),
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
                        Visibility(
                          visible: !widget.isFromSettings,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 16),
                            child: UnderlineTapText(
                              text: "Überspringen",
                              onTap: () {
                                controller.completeScreen12();
                                Get.offAll(() => BottomNavigationScreen());
                              },
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: Colors.black54,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                    child: storeState.isLoading
                        ? Center(child: CupertinoActivityIndicator())
                        : storeState.error != null
                        ? Center(
                            child: Text(
                              "Can't fetch offers right now.",
                              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black),
                              textAlign: TextAlign.center,
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FadeTransition(
                                opacity: controller.textFade,
                                child: Text(
                                  "Starte deine 3-tägige KOSTENLOSE Testphase um fortzufahren",
                                  style: GoogleFonts.inter(
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(height: 20),
                              FadeTransition(opacity: controller.timelineFade, child: const Timeline()),
                              const SizedBox(height: 24),
                              FadeTransition(
                                opacity: controller.plansFade,
                                child: Row(
                                  children: [
                                    if (monthlyPackage != null)
                                      Expanded(
                                        child: PlanCard(
                                          label: 'Monatlich',
                                          price: "${monthlyPackage.storeProduct.priceString}/Monat",
                                          isActive:
                                              controller.onboardingData.selectedPlan ==
                                              monthlyPackage.storeProduct.identifier,
                                          onTap: () {
                                            final pkg = monthlyPackage!;
                                            setState(() {
                                              selectedPackage = pkg;
                                            });
                                            controller.setSelectedPlan(pkg.storeProduct.identifier);
                                            controller.update();
                                          },
                                        ),
                                      ),
                                    if (monthlyPackage != null && yearlyPackage != null) const SizedBox(width: 12),
                                    if (yearlyPackage != null)
                                      Expanded(
                                        child: PlanCard(
                                          label: 'Jährlich',
                                          price: "${yearlyPackage.storeProduct.priceString}/Jahr",
                                          isActive:
                                              controller.onboardingData.selectedPlan ==
                                              yearlyPackage.storeProduct.identifier,
                                          onTap: () {
                                            final pkg = yearlyPackage!;
                                            setState(() {
                                              selectedPackage = pkg;
                                            });
                                            controller.setSelectedPlan(pkg.storeProduct.identifier);
                                            controller.update();
                                          },
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                          ),
                  ),
                ),
                if (!storeState.isLoading && storeState.error == null)
                  Container(
                    color: backgroundColor,
                    padding: const EdgeInsets.fromLTRB(24, 2, 24, 24),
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
                              style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        PrimaryButton(
                          label: "Meine 3-Tage gratis Testphase starten",
                          onPressed: () {
                            final packageToPurchase =
                                selectedPackage ?? findByIdentifier(controller.onboardingData.selectedPlan);
                            if (packageToPurchase != null) {
                              store.purchase(packageToPurchase);
                            } else {
                              ErrorBanner.show(message: "Bitte wähle zuerst einen Plan aus.");
                            }
                          },
                          isEnabled: controller.onboardingData.selectedPlan != null,
                          borderRadius: 12,
                          isLoading: storeState.value?.isPurchasing ?? false,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "3 Tage gratis, dann pro Jahr (2,91€/Mo)",
                          style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w400, color: Colors.grey[700]),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
