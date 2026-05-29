import 'package:dog_ai_app/modules/auth/repository/auth_repo.dart';
import 'package:dog_ai_app/modules/auth/views/login_screen.dart';
import 'package:dog_ai_app/widgets/error_banner.dart';
import 'package:dog_ai_app/widgets/loading_dialog.dart';
import 'package:dog_ai_app/widgets/reset_password_success_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ResetPasswordController extends GetxController {
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final String resetToken;
  final AuthRepository _repo = Get.find();

  ResetPasswordController(this.resetToken);

  void resetPassword() async {
    if (!formKey.currentState!.validate()) return;
    if (newPasswordController.text != confirmPasswordController.text) {
      ErrorBanner.show(message: "Die Passwörter stimmen nicht überein");
      return;
    }

    LoadingDialog.show();
    final result = await _repo.resetPassword(resetToken, newPasswordController.text);
    LoadingDialog.hide();

    result.fold(
      (failure) => ErrorBanner.show(message: 'Es ist ein unbekannter Fehler aufgetreten'),
      (_) async {
        Get.dialog(
          const PasswordResetSuccessDialog(),
        );
        await Future.delayed(const Duration(milliseconds: 3000));
        Get.offAll(() => const LoginScreen());
      },
    );
  }

  @override
  void onClose() {
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}