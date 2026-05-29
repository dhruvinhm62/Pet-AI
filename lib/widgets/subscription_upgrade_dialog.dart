import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class _SubscriptionUpgradeDialogContent extends StatelessWidget {
  const _SubscriptionUpgradeDialogContent();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            'Premium erforderlich',
            style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black),
          ),
          const SizedBox(height: 16),

          // Message
          Text(
            'Für zwei oder mehr Haustiere, wird ein 3-Tage gratis Pet AI Abonnement benötigt.',
            style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[700], height: 1.4),
          ),
          const SizedBox(height: 24),

          // Buttons
          Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.grey[200],
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () => Get.back(result: false),
                      child: Text(
                        'Abbrechen',
                        style: GoogleFonts.inter(color: Colors.grey[700], fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: AppColors.darkBlue,
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                      ),
                      onPressed: () {
                        Get.back(result: true);
                      },
                      child: Text(
                        'Jetzt überprüfen',
                        style: GoogleFonts.inter(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Future<bool?> showSubscriptionUpgradeDialog() async {
  return await Get.dialog<bool>(
    Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: const _SubscriptionUpgradeDialogContent(),
    ),
    barrierDismissible: false,
  );
}
