import 'package:dog_ai_app/modules/auth/repository/auth_repo.dart';
import 'package:dog_ai_app/modules/auth/views/login_screen.dart';
import 'package:dog_ai_app/modules/auth/views/onboarding_screen10.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/utils/app_validations.dart';
import 'package:dog_ai_app/widgets/auth_field.dart';
import 'package:dog_ai_app/widgets/error_banner.dart';
import 'package:dog_ai_app/widgets/primary_button.dart';
import 'package:dog_ai_app/widgets/underline_tap_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';

import '../controllers/signup_controller.dart';

class SignupScreen extends StatefulWidget {
  final bool isGuest;
  const SignupScreen({super.key, this.isGuest = false});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final SignupController controller = Get.put(SignupController(Get.find<AuthRepository>()));
  final formKey = GlobalKey<FormState>();
  final fullNameController = TextEditingController()..text = 'User';
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final emailFocusNode = FocusNode();
  final passwordFocusNode = FocusNode();
  bool emailDirty = false;
  bool passwordDirty = false;
  bool emailValid = false;
  bool passwordValid = false;

  @override
  void initState() {
    super.initState();
    emailFocusNode.addListener(_onEmailFocusChange);
    passwordFocusNode.addListener(_onPasswordFocusChange);
    emailController.addListener(_updateButtonState);
    passwordController.addListener(_updateButtonState);
  }

  @override
  void dispose() {
    emailFocusNode.removeListener(_onEmailFocusChange);
    passwordFocusNode.removeListener(_onPasswordFocusChange);
    emailFocusNode.dispose();
    passwordFocusNode.dispose();
    emailController.removeListener(_updateButtonState);
    passwordController.removeListener(_updateButtonState);
    fullNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _onEmailFocusChange() {
    if (!emailFocusNode.hasFocus && emailController.text.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() => emailDirty = true);
        formKey.currentState?.validate();
      });
    }
  }

  void _onPasswordFocusChange() {
    if (!passwordFocusNode.hasFocus && passwordController.text.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() => passwordDirty = true);
        formKey.currentState?.validate();
      });
    }
  }

  void _updateButtonState() {
    final email = emailController.text.trim();
    final password = passwordController.text;
    final newEmailValid = AuthValidators.validateEmail(email) == null && email.isNotEmpty;
    final newPasswordValid = AuthValidators.validatePassword(password) == null && password.isNotEmpty;
    if (emailValid != newEmailValid || passwordValid != newPasswordValid) {
      setState(() {
        emailValid = newEmailValid;
        passwordValid = newPasswordValid;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SignupController>(
      builder: (controller) => Scaffold(
        backgroundColor: AppColors.blueGrey,
        appBar: AppBar(
          surfaceTintColor: Colors.white,
          automaticallyImplyLeading: false,
          backgroundColor: AppColors.blueGrey,
          elevation: 0,
          title: Row(
            children: [
              Expanded(
                child: Text(
                  'Fortschritt speichern',
                  style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.black),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          actions: [
            Visibility(
              visible: !widget.isGuest,
              child: GetBuilder<SignupController>(
                builder: (c) => Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: UnderlineTapText(
                    onTap: c.isGuestLoading.value ? () {} : c.createGuestUser,
                    text: 'Überspringen',
                    style: TextStyle(color: c.isGuestLoading.value ? Colors.grey.shade300 : Colors.grey, fontSize: 13),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
            child: Form(
              key: formKey,
              child: AutofillGroup(
                child: Column(
                  children: [
                    const SizedBox(height: 90),
                    Center(child: SvgPicture.asset(AppAssets.doglogotext, height: 60)),
                    const SizedBox(height: 50),
                    AuthField(
                    hintText: 'E-Mail Adresse',
                    controller: emailController,
                    focusNode: emailFocusNode,
                    autofillHints: const [AutofillHints.email],
                    onChanged: (_) {
                      if (emailDirty) formKey.currentState?.validate();
                    },
                    validator: (_) {
                      return null;
                    },
                    // validator: (value) {
                    //   if (!emailDirty && emailFocusNode.hasFocus) return null;
                    //   final error = AuthValidators.validateEmail(value);
                    //   if (error != null && passwordDirty) {
                    //     return error;
                    //   }
                    //   return error;
                    // },
                  ),
                  const SizedBox(height: 12),
                  AuthField(
                    hintText: 'Passwort',
                    isPassword: true,
                    controller: passwordController,
                    focusNode: passwordFocusNode,
                    autofillHints: const [AutofillHints.newPassword],
                    onChanged: (_) {
                      if (passwordDirty) formKey.currentState?.validate();
                    },
                    validator: (value) {
                      if (!passwordDirty && passwordFocusNode.hasFocus) return null;
                      if (emailValid) {
                        return AuthValidators.validatePassword(value);
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: 'Registrieren',
                    isLoading: controller.isLoading.value,
                    // isEnabled: emailValid && passwordValid,
                    onPressed: () {
                      setState(() {
                        emailDirty = true;
                        passwordDirty = true;
                      });
                      if (!formKey.currentState!.validate()) {
                        debugPrint('[SignupScreen] Form validation failed');
                        return;
                      }
                      controller
                          .signup(
                            fullName: fullNameController.text.trim(),
                            email: emailController.text.trim(),
                            password: passwordController.text.trim(),
                            isGuest: widget.isGuest,
                          )
                          .then((success) {
                            if (success) {
                              TextInput.finishAutofillContext();
                              Future.delayed(const Duration(milliseconds: 600), () {
                                Get.offAll(() => OnboardingScreen10());
                              });
                            } else {
                              ErrorBanner.show(message: controller.signupFailedMessage, showRetry: false);
                            }
                          });
                    },
                    enabledColor: AppColors.blue,
                    disabledColor: const Color(0x66006CE4),
                  ),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 36),
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.black),
                        children: [
                          const TextSpan(text: 'Mit der Registrierung stimmst du unseren '),
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: GestureDetector(
                              onTap: () async {
                                const url = 'https://www.pet-ai.app/de-tc/';
                                if (await canLaunchUrl(Uri.parse(url))) {
                                  await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                                }
                              },
                              child: Text(
                                'Nutzungsbedingungen',
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.blue,
                                  decoration: TextDecoration.underline,
                                  decorationColor: AppColors.blue,
                                ),
                              ),
                            ),
                          ),
                          const TextSpan(text: ', '),
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: GestureDetector(
                              onTap: () async {
                                const url = 'https://www.pet-ai.app/de-pp';
                                if (await canLaunchUrl(Uri.parse(url))) {
                                  await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                                }
                              },
                              child: Text(
                                'Datenschutzrichtlinien',
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.blue,
                                  decoration: TextDecoration.underline,
                                  decorationColor: AppColors.blue,
                                ),
                              ),
                            ),
                          ),
                          const TextSpan(text: ' und Cookie-Richtlinien zu.'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: !widget.isGuest
            ? SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () => Get.to(() => LoginScreen()),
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
                          'Du hast bereits ein Konto? Einloggen',
                          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.black),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : null,
      ),
    );
  }
}
