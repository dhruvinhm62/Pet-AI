import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/widgets/error_banner.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

Future<bool?> showNotificationSettingsDialog() async {
  final confirmed = await Get.dialog<bool>(
    Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        width: 320,
        // remove fixed height, let content dictate size
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min, // shrink to fit content
          children: [
            // Logo
            SvgPicture.asset(
              AppAssets.doglogotext,
              width: 60,
              height: 60,
            ),

            // Divider under logo
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(thickness: 1, color: CupertinoColors.black),
            ),

            // Texts wrapped in Flexible to avoid overflow
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: const [
                    Text(
                      'PET AI benötigt Berechtigungen',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Bitte aktivieren Sie Benachrichtigungen in den Einstellungen, '
                      'um wichtige Benachrichtigungen zu erhalten.',
                      style: TextStyle(
                        fontSize: 13,
                        color: CupertinoColors.systemGrey,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Divider above buttons
            const Divider(thickness: 1, color: CupertinoColors.black),

            // Buttons with divider between them
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () => Get.back(result: false),
                      child: const Text(
                        'Stornieren',
                        style: TextStyle(
                          color: CupertinoColors.destructiveRed,
                          fontSize: 14,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: CupertinoColors.black,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 8,
                        ),
                      ),
                      onPressed: () => Get.back(result: true),
                      child: const Text(
                        'Öffnen Sie Einstellungen',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
    barrierDismissible: true,
  );

  if (confirmed == true) {
    final opened = await openAppSettings();
    if (!opened) {
      ErrorBanner.show(message: "Einstellungen konnten nicht geöffnet werden, versuchen Sie es manuell");
    }
  }

  return confirmed;
}
