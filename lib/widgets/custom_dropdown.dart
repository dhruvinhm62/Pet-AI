import 'package:dog_ai_app/modules/auth/controllers/custom_dropdown_controller.dart';
import 'package:dog_ai_app/utils/app_strings.dart';
import 'package:dog_ai_app/widgets/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomDropdownBottomSheet extends StatefulWidget {
  final String? selectedValue;
  final String title;
  final List<String> options;

  const CustomDropdownBottomSheet({super.key, required this.selectedValue, required this.title, required this.options});

  @override
  State<CustomDropdownBottomSheet> createState() => _CustomDropdownBottomSheetState();
}

class _CustomDropdownBottomSheetState extends State<CustomDropdownBottomSheet> {
  late final CustomDropdownController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(CustomDropdownController(), tag: widget.title);
    controller.initialize(widget.selectedValue, widget.options);
  }

  @override
  void dispose() {
    Get.delete<CustomDropdownController>(tag: widget.title);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
                  ),
                ),
                GestureDetector(
                  onTap: Get.back,
                  child: const Icon(Icons.close, size: 24, color: Colors.black),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Obx(
              () => SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    ...controller.options.asMap().entries.map((entry) {
                      final index = entry.key;
                      final option = entry.value;
                      return _AnimatedOptionRow(
                        option: option,
                        index: index,
                        selectedValue: controller.selectedValue.value.isEmpty ? null : controller.selectedValue.value,
                        onSelect: controller.updateSelectedValue,
                        totalItems: controller.options.length,
                        controllerTag: widget.title,
                      );
                    }),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            child: PrimaryButton(
              label: AppStrings.done,
              enabledColor: Colors.blue,
              onPressed: () {
                if (controller.selectedValue.value.isNotEmpty) {
                  Get.back(result: controller.selectedValue.value);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedOptionRow extends StatefulWidget {
  final String option;
  final int index;
  final String? selectedValue;
  final ValueChanged<String> onSelect;
  final int totalItems;
  final String controllerTag;

  const _AnimatedOptionRow({
    super.key,
    required this.option,
    required this.index,
    required this.selectedValue,
    required this.onSelect,
    required this.totalItems,
    required this.controllerTag,
  });

  @override
  State<_AnimatedOptionRow> createState() => _AnimatedOptionRowState();
}

class _AnimatedOptionRowState extends State<_AnimatedOptionRow> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    final dropdownController = Get.find<CustomDropdownController>(tag: widget.controllerTag);

    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _scaleAnimation = Tween<double>(
      begin: 0.95,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    dropdownController.registerAnimationController(widget.index, _controller);
  }

  @override
  void dispose() {
    final dropdownController = Get.find<CustomDropdownController>(tag: widget.controllerTag);
    dropdownController.unregisterAnimationController(widget.index);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dropdownController = Get.find<CustomDropdownController>(tag: widget.controllerTag);

    return Obx(() {
      final isSelected = dropdownController.selectedValue.value == widget.option;

      return FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                widget.onSelect(widget.option);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0xFFD7D7D7), width: 1)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.option,
                        style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black),
                      ),
                    ),
                    if (isSelected)
                      Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.blue),
                        child: const Icon(Icons.check, size: 16, color: Colors.white),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
