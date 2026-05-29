import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomDropdownController extends GetxController {
  final RxString selectedValue = ''.obs;
  final RxList<String> options = <String>[].obs;
  final Map<int, AnimationController> animationControllers = {};

  void initialize(String? initialValue, List<String> initialOptions) {
    animationControllers.clear();
    selectedValue.value = initialValue ?? '';
    options.assignAll(initialOptions);
  }

  void registerAnimationController(int index, AnimationController controller) {
    if (animationControllers.containsKey(index)) {
      return;
    }

    animationControllers[index] = controller;
    Future.delayed(Duration(milliseconds: 50 * index), () {
      final ctrl = animationControllers[index];
      if (ctrl == null) return;

      try {
        ctrl.reset();
        ctrl.forward();
      } catch (_) {}
    });
  }

  void unregisterAnimationController(int index) {
    if (animationControllers.containsKey(index)) {
      animationControllers.remove(index);
    }
  }

  void updateSelectedValue(String value) {
    selectedValue.value = value;
  }

  @override
  void onClose() {
    animationControllers.clear();
    super.onClose();
  }
}
