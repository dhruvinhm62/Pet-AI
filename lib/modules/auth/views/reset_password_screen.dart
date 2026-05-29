import 'package:dog_ai_app/modules/auth/controllers/reset_password_controller.dart';
import 'package:dog_ai_app/modules/auth/views/login_screen.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/utils/app_validations.dart';
import 'package:dog_ai_app/widgets/auth_field.dart';
import 'package:dog_ai_app/widgets/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class ResetPasswordScreen extends StatelessWidget {
  final String resetToken;
  const ResetPasswordScreen({super.key, required this.resetToken});

  @override
  Widget build(BuildContext context) {
    final String tag = resetToken.hashCode.toString();
    Get.put(ResetPasswordController(resetToken), tag: tag);
    final controller = Get.find<ResetPasswordController>(tag: tag);

    return Scaffold(
      backgroundColor: AppColors.blueGrey,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          SizedBox(height: 200),
                          Center(
                            child: SvgPicture.asset(
                              AppAssets.doglogotext,
                              height: 60,
                            ),
                          ),
                          const SizedBox(height: 60),
                          Form(
                            key: controller.formKey,
                            child: Column(
                              children: [
                                AuthField(
                                  hintText: 'Neues Passwort',
                                  controller: controller.newPasswordController,
                                  isPassword: true,
                                  validator: AuthValidators.validatePassword,
                                ),
                                const SizedBox(height: 12),
                                AuthField(
                                  hintText: 'Passwort bestätigen',
                                  controller: controller.confirmPasswordController,
                                  isPassword: true,
                                  validator: (val) {
                                    if (val != controller.newPasswordController.text) {
                                      return "Passwörter stimmen nicht überein";
                                    }
                                    return AuthValidators.validatePassword(val);
                                  },
                                ),
                                const SizedBox(height: 32),
                                PrimaryButton(
                                  label: 'Passwort zurücksetzen',
                                  onPressed: controller.resetPassword,
                                  enabledColor: AppColors.blue,
                                ),
                                const SizedBox(height: 24),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 20),
                                  child: Text(
                                    'Wähle ein sicheres Passwort, das du bisher noch nicht verwendet hast.',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.black.withOpacity(0.7),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 80),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 30,
              child: GestureDetector(
                onTap: () => Get.offAll(() => const LoginScreen()),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.grey),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Zurück zum Login',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}