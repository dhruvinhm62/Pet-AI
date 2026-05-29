import 'package:dog_ai_app/modules/auth/repository/auth_repo.dart';
import 'package:dog_ai_app/modules/auth/views/otp_verification_screen.dart';
import 'package:dog_ai_app/widgets/error_banner.dart';
import 'package:dog_ai_app/widgets/loading_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgotPasswordController extends GetxController {
  final emailController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final AuthRepository _authRepository = Get.find<AuthRepository>();

  void requestResetPassword() async {
    if (!formKey.currentState!.validate()) return;

    LoadingDialog.show();
    final result = await _authRepository.requestResetPassword(emailController.text.trim());
    LoadingDialog.hide();

    result.fold(
      (failure) => ErrorBanner.show(message: failure.message),
      (_) {
        ErrorBanner.show(message: "Bestätigungscode wurde an Ihre E-Mail gesendet");
        Get.to(() => OtpVerificationScreen(email: emailController.text.trim()));
      },
    );
  }

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }
}