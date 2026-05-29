import 'package:dog_ai_app/modules/auth/controllers/loading_screen_controller.dart';
import 'package:dog_ai_app/utils/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class LoadingScreen extends StatefulWidget {
  final LoadingScreenController controller = Get.put(LoadingScreenController());
  LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  final List<String> statusMessages = const [
    "Wir modellieren dein Hunde-Profil...",
    "Erstellt Gesundheitsplan für deinen Hund...",
    "Plant rassespezifische Trainings-Tipps...",
    "Sucht Tipps für artgerechte Haltung...",
    "Prüft rechtlichen Pflichten für Hund...",
  ];

  final List<String> checklistLabels = const [
    "Modelliert dein Hunde-Profil",
    "Erstellt Gesundheits-Empfehlungen",
    "Trainingshinweise deiner Rasse",
    "Erstellt Haltungshinweise-Tipps",
    "Deine rechtlichen Verpflichtungen",
  ];

  late final LoadingScreenController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<LoadingScreenController>();
    controller.startLoading(context);
  }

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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: AnimatedBuilder(
              animation: controller.progressAnimation,
              builder: (context, child) {
                final percent = (controller.progressAnimation.value * 100).toInt();
                final checkedItems = (percent / 20).floor();
                final statusIndex = checkedItems.clamp(0, statusMessages.length - 1);
                final currentStatus = statusMessages[statusIndex];

                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "$percent%",
                      style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w700, color: Colors.black),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "Wir richten alles\nfür dich ein",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: Colors.black),
                    ),
                    const SizedBox(height: 24),
                    CustomGradientProgressBar(controller.progressAnimation.value),
                    const SizedBox(height: 16),
                    Text(currentStatus, style: const TextStyle(fontSize: 14, color: Colors.black54)),
                    const SizedBox(height: 32),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9F9FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Tägliche Empfehlung für",
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.black),
                          ),
                          const SizedBox(height: 12),
                          ...List.generate(checklistLabels.length, (i) {
                            final shouldAppear = percent >= (i + 1) * 17;
                            return AnimatedOpacity(
                              duration: const Duration(milliseconds: 300),
                              opacity: shouldAppear ? 1.0 : 0.0,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        "• ${checklistLabels[i]}",
                                        style: const TextStyle(fontSize: 15, color: Colors.black),
                                      ),
                                    ),
                                    shouldAppear
                                        ? SvgPicture.asset(
                                            AppIcons.checkicon,
                                            width: 25,
                                            height: 25,
                                            colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
                                          )
                                        : const Icon(Icons.radio_button_unchecked, color: Colors.black, size: 25),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class CustomGradientProgressBar extends StatelessWidget {
  final double value;
  const CustomGradientProgressBar(this.value, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 10,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: const BorderRadius.all(Radius.circular(50.0)),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: value,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xffFA2424), Color(0xff7F56D9)]),
            borderRadius: BorderRadius.all(Radius.circular(50.0)),
          ),
        ),
      ),
    );
  }
}
