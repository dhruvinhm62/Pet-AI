import 'package:dog_ai_app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';

class ProgressHeader extends StatefulWidget {
  final double progress;
  final VoidCallback? onBack;
  final VoidCallback? onSkip;
  final bool expandBar;
  final String? backRoute;

  const ProgressHeader({
    super.key,
    required this.progress,
    this.onBack,
    this.onSkip,
    this.expandBar = false,
    this.backRoute,
  });

  @override
  State<ProgressHeader> createState() => _ProgressHeaderState();
}

class _ProgressHeaderState extends State<ProgressHeader> {
  double _previousProgress = 0.0;

  @override
  void didUpdateWidget(covariant ProgressHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.progress != oldWidget.progress) {
      _previousProgress = oldWidget.progress;
    }
  }

  @override
  Widget build(BuildContext context) {
    const backButtonWidth = 40.0;
    const spacing = 20.0;
    const skipButtonWidth = 82.0;
    final barHeight = widget.expandBar && widget.onSkip == null ? 5.0 : 3.0;

    Widget animatedBar(double width) {
      return TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: _previousProgress, end: widget.progress),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOut,
        builder: (context, value, _) {
          return SizedBox(
            width: width,
            child: LinearProgressIndicator(
              value: value,
              backgroundColor: Colors.grey[300],
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.black87),
              minHeight: barHeight,
            ),
          );
        },
      );
    }

    void handleBack() {
      Get.back();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Row(
        children: [
          SizedBox(
            width: backButtonWidth,
            child: InkWell(
              onTap: widget.onBack ?? handleBack,
              borderRadius: BorderRadius.circular(100),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.grey.shade200),
                child: const Icon(Icons.arrow_back, size: 18, color: Colors.black),
              ),
            ),
          ),
          const SizedBox(width: spacing),
          widget.expandBar && widget.onSkip == null
              ? Expanded(child: animatedBar(double.infinity))
              : Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: animatedBar(
                          MediaQuery.of(context).size.width - 24 * 2 - backButtonWidth - spacing * 2 - skipButtonWidth,
                        ),
                      ),
                      const SizedBox(width: spacing),
                      SizedBox(
                        child: widget.onSkip != null
                            ? GestureDetector(
                                onTap: widget.onSkip,
                                child: const Text(
                                  AppStrings.skip,
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: Colors.grey),
                                  maxLines: 1,
                                  textAlign: TextAlign.right,
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
        ],
      ),
    );
  }
}
