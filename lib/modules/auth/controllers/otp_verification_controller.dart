import 'dart:async';
import 'package:dog_ai_app/modules/auth/repository/auth_repo.dart';
import 'package:dog_ai_app/modules/auth/views/reset_password_screen.dart';
import 'package:dog_ai_app/widgets/error_banner.dart';
import 'package:dog_ai_app/widgets/loading_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OtpVerificationController extends GetxController {
  final List<TextEditingController> otpControllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> focusNodes = List.generate(6, (_) => FocusNode());
  final formKey = GlobalKey<FormState>();
  final AuthRepository _authRepository = Get.find<AuthRepository>();
  final String email;
  String? resetToken;

  final RxInt resendSeconds = 60.obs;
  Timer? _timer;

  OtpVerificationController({required this.email});

  String get otpCode => otpControllers.map((c) => c.text).join();
  bool get isOtpComplete => otpCode.length == 6;
  bool get canResend => resendSeconds.value == 0;

  @override
  void onInit() {
    super.onInit();
    startResendTimer();
  }

  @override
  void onClose() {
    for (var c in otpControllers) c.dispose();
    for (var f in focusNodes) f.dispose();
    _timer?.cancel();
    super.onClose();
  }

  void onOtpChanged(int index, String value) {
    if (value.length > 1) {
      _handlePaste(value);
      return;
    }

    if (value.isNotEmpty && index < 5) {
      focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      focusNodes[index - 1].requestFocus();
    }

    update();
  }

  void _handlePaste(String pasted) {
    final digits = pasted.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return;


    for (int i = 0; i < 6; i++) {
      final digit = i < digits.length ? digits[i] : '';
      otpControllers[i].text = digit;
      otpControllers[i].selection = TextSelection.fromPosition(
        TextPosition(offset: digit.length),
      );
    }

    FocusScope.of(Get.context!).requestFocus(focusNodes[5]);
    update();
  }

  void startResendTimer() {
    resendSeconds.value = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendSeconds.value > 0) {
        resendSeconds.value--;
      } else {
        timer.cancel();
      }
    });
  }

  void verifyOtp() async {
    if (!isOtpComplete) {
      ErrorBanner.show(message: "Bitte geben Sie den vollständigen 6-stelligen Code ein");
      return;
    }

    LoadingDialog.show();
    final result = await _authRepository.verifyResetCode(email, otpCode);
    LoadingDialog.hide();

    result.fold(
      (failure) => ErrorBanner.show(message: failure.message),
      (token) {
        resetToken = token;
        ErrorBanner.show(message: "Code erfolgreich verifiziert");
        Get.to(() => ResetPasswordScreen(resetToken: token));
      },
    );
  }

  void resendCode() async {
    if (!canResend) return;

    LoadingDialog.show();
    final result = await _authRepository.resendResetCode(email);
    LoadingDialog.hide();

    result.fold(
      (failure) => ErrorBanner.show(message: failure.message),
      (_) {
        ErrorBanner.show(message: "Neuer Code wurde gesendet");
        for (var c in otpControllers) c.clear();
        focusNodes[0].requestFocus();
        startResendTimer();
      },
    );
  }
}