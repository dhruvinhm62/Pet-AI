import 'package:dog_ai_app/modules/auth/controllers/logout_controller.dart';
import 'package:dog_ai_app/modules/auth/repository/auth_repo.dart';
import 'package:dog_ai_app/modules/auth/views/signup_screen.dart';
import 'package:dog_ai_app/modules/profile/controllers/profile_controller.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/widgets/error_banner.dart';
import 'package:dog_ai_app/widgets/personal_details_bottomsheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dog_ai_app/modules/profile/views/settings_screen.dart';

class ProfileScreen extends ConsumerWidget {
  ProfileScreen({super.key});

  final LogoutController controller = Get.put(LogoutController(Get.find<AuthRepository>()));
  final profileController = Get.put(ProfileController(), permanent: true);

  void _showPersonalDetailsSheet(BuildContext context) async {
    final token = await SecureStorage().readToken();
    final userId = await SecureStorage().readUserId();

    if (token == userId) {
      ErrorBanner.show(message: 'Bitte registrieren Sie sich, um Ihre Profildetails anzuzeigen');
      Get.to(() => SignupScreen(isGuest: true));
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const PersonalDetailsBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GetBuilder<LogoutController>(
      builder: (_) => Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Container(
            alignment: Alignment.topCenter,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 50),
                  child: SvgPicture.asset(AppAssets.doglogotext, height: 40),
                ),
                GestureDetector(
                  onTap: () => _showPersonalDetailsSheet(context),
                  child: const SettingItem(title: 'Profil bearbeiten', iconPath: AppAssets.personIcon, isSvg: true),
                ),
                const SizedBox(height: 36),
                GestureDetector(
                  onTap: () {
                    Get.to(() => const SettingsScreen());
                  },
                  child: const SettingItem(
                    title: 'Einstellungen',
                    iconPath: AppAssets.settingIcon,
                    isSvg: true,
                  ),
                ),
                const SizedBox(height: 36),
                GestureDetector(
                  onTap: profileController.getUserSubscriptionStatus,
                  child: const SettingItem(title: 'Abonnement', iconPath: AppAssets.crownIcon, isSvg: true),
                ),
                const SizedBox(height: 36),
                GestureDetector(
                  onTap: controller.isLoggingOut ? null : () => controller.logout(context: context, ref: ref),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: controller.isLoggingOut ? 0.6 : 1.0,
                    child: Text(
                      'Abmelden',
                      style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.red),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SettingItem extends StatelessWidget {
  final String title;
  final String? iconPath;
  final bool isSvg;
  final Widget? iconWidget;
  final Color? titleColor;

  const SettingItem({
    super.key,
    required this.title,
    this.iconPath,
    this.isSvg = false,
    this.iconWidget,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    Widget? icon;
    if (iconWidget != null) {
      icon = iconWidget;
    } else if (iconPath != null) {
      icon = isSvg
          ? SvgPicture.asset(iconPath!, width: 31, height: 31, fit: BoxFit.contain)
          : Image.asset(iconPath!, width: 31, height: 31, fit: BoxFit.contain);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (icon != null) ...[
          SizedBox(
            width: 31,
            height: 31,
            child: Center(child: icon),
          ),
          const SizedBox(width: 16),
        ],
        Text(
          title,
          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: titleColor ?? Colors.black),
        ),
      ],
    );
  }
}
