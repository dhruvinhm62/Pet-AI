import 'package:dog_ai_app/modules/auth/controllers/forgot_password_controller.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/utils/app_validations.dart';
import 'package:dog_ai_app/widgets/auth_field.dart';
import 'package:dog_ai_app/widgets/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class ForgotPasswordScreen extends StatelessWidget {
  ForgotPasswordScreen({super.key});
  final controller = Get.put(ForgotPasswordController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.blueGrey,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Center(child: SvgPicture.asset(AppAssets.doglogotext, height: 60)),
              const SizedBox(height: 30),
              Form(
                key: controller.formKey,
                child: AuthField(
                  hintText: 'E-Mail-Adresse eingeben',
                  controller: controller.emailController,
                  validator: AuthValidators.validateEmail,
                  onChanged: (_) => controller.update(),
                ),
              ),
              const SizedBox(height: 30),
              GetBuilder<ForgotPasswordController>(
                builder: (_) {
                  return PrimaryButton(
                    label: 'Link zum Zurücksetzen senden',
                    isEnabled: controller.emailController.text.isNotEmpty,
                    disabledColor: const Color(0x66006CE4),
                    onPressed: () {
                      if (controller.formKey.currentState!.validate()) {
                        controller.requestResetPassword();
                      }
                    },
                    enabledColor: AppColors.blue,
                  );
                },
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 36.0),
                child: Text(
                  'Wir senden Ihnen einen Bestätigungscode (OTP) an Ihre E-Mail, um Ihr Passwort zurückzusetzen.',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.black),
                  textAlign: TextAlign.center,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: Get.back,
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.grey),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Zurück zum Login',
                    style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.black),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
