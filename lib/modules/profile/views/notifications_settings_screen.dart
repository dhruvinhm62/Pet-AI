import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/modules/notifications/controllers/notification_controller.dart';
import 'package:dog_ai_app/modules/profile/controllers/settings_controller.dart';

class NotificationsSettingsScreen extends StatelessWidget {
  NotificationsSettingsScreen({super.key});

  final NotificationController notifController = Get.find<NotificationController>();
  final SettingsController settingsController = Get.put(SettingsController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 24),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Benachrichtigungen',
          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info Box with Dividers
            Column(
              children: [
                const Divider(color: Color(0xFFE5E7EB), thickness: 1, height: 1),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16,horizontal: 20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
                        ),
                        child: Center(
                          child: SvgPicture.asset(
                            AppAssets.bellIcon,
                            width: 24,
                            height: 24,
                            colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Aktiviere Benachrichtigungen in deinen Geräteeinstellungen, um Updates auf deinem Sperrbildschirm zu sehen.',
                              style: GoogleFonts.inter(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFF6B7280),
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 6),
                            GestureDetector(
                              onTap: () {
                                openAppSettings();
                              },
                              child: Text(
                                'Zu den Geräteeinstellungen',
                                style: GoogleFonts.inter(
                                  fontSize: 13.5,
                                  color: const Color(0xFF2563EB),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(color: Color(0xFFE5E7EB), thickness: 1, height: 1),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 32),
                  Text(
                    'Push-Benachrichtigungen',
                    style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
                  ),
                  const SizedBox(height: 24),
                  // AI Toggle
                  Obx(() => _buildToggleRow(
                    title: 'Neue AI Benachrichtigungen pausieren',
                    subtitle: 'Du deaktivierst tägliche AI-Benachrichtigungen und erlaubst nur die wichtigsten und selbst erstellte Erinnerungen.',
                    value: !notifController.isAiReminderPushEnabled.value,
                    onChanged: (val) {
                      notifController.toggleAiReminderPush(!val);
                    },
                  )),
                  const SizedBox(height: 24),
                  // Pause All Toggle
                  Obx(() => _buildToggleRow(
                    title: 'Alle pausieren',
                    subtitle: 'Benachrichtigungen vorübergehend pausieren',
                    value: settingsController.pauseAllNotifications.value,
                    onChanged: (val) {
                      settingsController.togglePauseAll(val);
                    },
                  )),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildToggleRow({
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: GoogleFonts.inter(fontSize: 12,fontWeight: FontWeight.w500, color: Color(0xff65707B)),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // CupertinoSwitch(
        //   value: value,
        //   onChanged: onChanged,
        // ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeTrackColor: AppColors.green,
          inactiveTrackColor: AppColors.white,
        ),
      ],
    );
  }
}
