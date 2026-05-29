import 'package:dog_ai_app/modules/auth/repository/auth_repo.dart';
import 'package:dog_ai_app/modules/auth/views/forgot_password_screen.dart';
import 'package:dog_ai_app/modules/auth/views/onboarding_screen1.dart';
import 'package:dog_ai_app/modules/chat/views/bottom_navigation_screen.dart';
import 'package:dog_ai_app/store/store_manager.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/utils/app_validations.dart';
import 'package:dog_ai_app/widgets/auth_field.dart';
import 'package:dog_ai_app/widgets/error_banner.dart';
import 'package:dog_ai_app/widgets/primary_button.dart';
import 'package:dog_ai_app/widgets/underline_tap_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../controllers/login_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final LoginController controller = Get.put(LoginController(Get.find<AuthRepository>()));
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final emailNode = FocusNode();
  final passwordNode = FocusNode();

  bool emailDirty = false;
  bool passwordDirty = false;
  bool emailValid = false;
  bool passwordFilled = false;

  @override
  void initState() {
    super.initState();
    emailNode.addListener(_onEmailFocusChange);
    passwordNode.addListener(_onPasswordFocusChange);
    emailController.addListener(_updateButtonState);
    passwordController.addListener(_updateButtonState);
  }

  @override
  void dispose() {
    emailNode.removeListener(_onEmailFocusChange);
    passwordNode.removeListener(_onPasswordFocusChange);
    emailNode.dispose();
    passwordNode.dispose();
    emailController.removeListener(_updateButtonState);
    passwordController.removeListener(_updateButtonState);
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _onEmailFocusChange() {
    if (!emailNode.hasFocus && emailController.text.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() => emailDirty = true);
        formKey.currentState?.validate();
      });
    }
  }

  void _onPasswordFocusChange() {
    if (!passwordNode.hasFocus && passwordController.text.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() => passwordDirty = true);
        formKey.currentState?.validate();
      });
    }
  }

  void _updateButtonState() {
    final email = emailController.text.trim();
    final password = passwordController.text;
    final newEmailValid = AuthValidators.validateLoginEmail(email) == null && email.isNotEmpty;
    final newPasswordFilled = password.isNotEmpty;
    if (emailValid != newEmailValid || passwordFilled != newPasswordFilled) {
      setState(() {
        emailValid = newEmailValid;
        passwordFilled = newPasswordFilled;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LoginController>(
      builder: (controller) => Scaffold(
        backgroundColor: AppColors.blueGrey,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
              child: Form(
                key: formKey,
                child: AutofillGroup(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 90),
                      Center(child: SvgPicture.asset(AppAssets.doglogotext, height: 60)),
                      const SizedBox(height: 40),
                      AuthField(
                        hintText: 'E-Mail Adresse',
                        controller: emailController,
                        focusNode: emailNode,
                        autofillHints: const [AutofillHints.email],
                        onChanged: (_) {
                          if (emailDirty) formKey.currentState?.validate();
                        },
                        validator: (value) {
                          if (!emailDirty && emailNode.hasFocus) return null;
                          return AuthValidators.validateLoginEmail(value);
                        },
                      ),
                      const SizedBox(height: 12),
                      AuthField(
                        hintText: 'Passwort',
                        isPassword: true,
                        controller: passwordController,
                        focusNode: passwordNode,
                        autofillHints: const [AutofillHints.password],
                        onChanged: (_) {
                          if (passwordDirty) formKey.currentState?.validate();
                        },
                        validator: (value) {
                          if (!passwordDirty && passwordNode.hasFocus) return null;
                          if (emailValid) {
                            return AuthValidators.validateLoginPassword(value);
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                    PrimaryButton(
                      label: 'Einloggen',
                      isLoading: controller.isLoading,
                      isEnabled: emailValid && passwordFilled,
                      onPressed: () {
                        setState(() {
                          emailDirty = true;
                          passwordDirty = true;
                        });
                        if (!formKey.currentState!.validate()) {
                          debugPrint('[LoginScreen] Form validation failed');
                          return;
                        }
                        controller
                            .login(email: emailController.text.trim(), password: passwordController.text.trim())
                            .then((success) {
                              if (success) {
                                ref.read(storeManagerProvider);
                                TextInput.finishAutofillContext();
                                Future.delayed(const Duration(milliseconds: 600), () {
                                  Get.offAll(() => BottomNavigationScreen());
                                });
                              } else {
                                ErrorBanner.show(message: controller.loginFailedMessage, showRetry: false);
                              }
                            });
                      },
                      enabledColor: AppColors.blue,
                      disabledColor: const Color(0x66006CE4),
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 36),
                      child: UnderlineTapText(
                        text: 'Passwort vergessen?',
                        style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.black),
                        onTap: () => Get.to(() => ForgotPasswordScreen()),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () => Get.offAll(() => OnboardingScreen1()),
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
                    'Neues Konto erstellen',
                    style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.black),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
