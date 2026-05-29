import 'package:dog_ai_app/modules/auth/controllers/logout_controller.dart';
import 'package:dog_ai_app/modules/auth/models/user_model.dart';
import 'package:dog_ai_app/modules/auth/views/edit_user_details_screen.dart';
import 'package:dog_ai_app/modules/pet_profile/controllers/home_controller.dart';
import 'package:dog_ai_app/modules/pet_profile/models/pet_model.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:dog_ai_app/widgets/custom_network_image.dart';
import 'package:dog_ai_app/widgets/delete_account_confirmation_dialog.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class PersonalDetailsBottomSheet extends StatefulWidget {
  const PersonalDetailsBottomSheet({super.key});

  @override
  State<PersonalDetailsBottomSheet> createState() => _PersonalDetailsBottomSheetState();
}

class _PersonalDetailsBottomSheetState extends State<PersonalDetailsBottomSheet> {
  UserModel? currentUser;
  final SecureStorage _secureStorage = SecureStorage();
  final LogoutController logoutController = Get.find<LogoutController>();

  @override
  void initState() {
    super.initState();
    _secureStorage.readUser().then((value) {
      if (mounted) setState(() => currentUser = value);
    });
  }

  void _openPrivacyPolicy(BuildContext context) async {
    const privacyPolicyUrl = 'https://www.pet-ai.app/de-pp/';
    try {
      final uri = Uri.parse(privacyPolicyUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        Fluttertoast.showToast(
          msg: 'Datenschutzrichtlinie konnte nicht geöffnet werden',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Fehler beim Öffnen der Datenschutzrichtlinie',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    }
  }

  void _openTermsOfUse(BuildContext context) async {
    const termsOfUseUrl = 'https://www.pet-ai.app/de-tc/';
    try {
      final uri = Uri.parse(termsOfUseUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        Fluttertoast.showToast(
          msg: 'Nutzungsbedingungen konnten nicht geöffnet werden',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Fehler beim Öffnen der Nutzungsbedingungen',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black87),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Text(
                    'Persönliche Angaben',
                    style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Meta verwendet diese Informationen, um deine Identität zu überprüfen und unsere Community sicher zu halten. Du entscheidest, welche persönlichen Angaben für andere sichtbar sind.',
              style: GoogleFonts.inter(fontSize: 14, height: 1.4, color: Colors.black87),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () {
                      Get.back();
                      Get.to(() => const EditUserDetailsScreen());
                    },
                    child: PersonalDetailRow(label: 'Kontaktinformationen', value: currentUser?.email ?? ''),
                  ),
                  const SizedBox(height: 24),
                  GestureDetector(
                    onTap: () {
                      Get.back();
                      Get.to(() => const EditUserDetailsScreen());
                    },
                    child: const PersonalDetailRow(
                      label: 'Kontoverwaltung',
                      value:
                          'Verwalte deine Daten, lege einen Nachlasskontakt fest und deaktiviere oder lösche deine Konten und Profile.',
                      multiline: true,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            Text(
              'Rechtliches & Konto',
              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
            ),
            const SizedBox(height: 16),

            SettingItem(
              title: 'Datenschutzrichtlinie',
              iconWidget: const Icon(Icons.privacy_tip_outlined, size: 31, color: Colors.black),
              onTap: () => _openPrivacyPolicy(context),
            ),
            const SizedBox(height: 24),
            SettingItem(
              title: 'Nutzungsbedingungen',
              iconWidget: const Icon(Icons.description_outlined, size: 31, color: Colors.black),
              onTap: () => _openTermsOfUse(context),
            ),
            const SizedBox(height: 24),
            SettingItem(
              title: 'Konto löschen',
              iconWidget: const Icon(Icons.delete_outline, size: 31, color: Colors.red),
              titleColor: Colors.red,
              onTap: () async {
                if (currentUser?.email == null || currentUser!.email.isEmpty) {
                  Fluttertoast.showToast(
                    msg: 'E-Mail-Adresse nicht gefunden. Bitte versuchen Sie es erneut.',
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.BOTTOM,
                  );
                  return;
                }
                final confirmed = await showDeleteAccountConfirmationDialog(
                  email: currentUser!.email,
                );
                if (confirmed == true) {
                  logoutController.deleteAccount(context: context);
                }
              },
            ),

            const SizedBox(height: 40),
            PetListColumn(pets: Get.find<HomeController>().pets),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class PersonalDetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool multiline;

  const PersonalDetailRow({super.key, required this.label, required this.value, this.multiline = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w400, color: Colors.black87),
                maxLines: multiline ? null : 1,
                overflow: multiline ? TextOverflow.visible : TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right, color: Colors.black45),
      ],
    );
  }
}

class SettingItem extends StatelessWidget {
  final String title;
  final Widget? iconWidget;
  final Color? titleColor;
  final VoidCallback? onTap;

  const SettingItem({super.key, required this.title, this.iconWidget, this.titleColor, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          if (iconWidget != null) ...[iconWidget!, const SizedBox(width: 12)],
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: titleColor ?? Colors.black),
            ),
          ),
          if (onTap != null) const Icon(Icons.chevron_right, color: Colors.black45),
        ],
      ),
    );
  }
}

class PetListColumn extends StatelessWidget {
  final List<PetModel> pets;

  const PetListColumn({super.key, required this.pets});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Meine Hunde',
          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black),
        ),
        const SizedBox(height: 12),
        Column(
          children: pets
              .map(
                (pet) => Container(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      CustomNetworkImage(
                        imageUrl: pet.profilePhoto ?? '',
                        width: 28,
                        height: 28,
                        isPetImage: true,
                        radius: 100,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        pet.name,
                        style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
