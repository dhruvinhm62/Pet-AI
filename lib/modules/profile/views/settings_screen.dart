import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dog_ai_app/modules/profile/views/notifications_settings_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 22),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Einstellungen und Aktivitäten' ,
          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.black, height: 0),
        ),
        centerTitle: true,
        bottom: PreferredSize(preferredSize: Size(Get.width, 5), child: Container(height: 0.099,color: Colors.grey,)),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Wie du PetOK nutzt',
              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xff65707B)),
            ),
            const SizedBox(height: 20),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: SvgPicture.asset(AppAssets.bellIcon, height: 32),
              title: Text(
                'Benachrichtigungen',
                style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w500, color: Colors.black),
              ),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 22, color: Color(0xff666F79)),
              onTap: () {
                Get.to(() => NotificationsSettingsScreen());
              },
            ),
          ],
        ),
      ),
    );
  }
}
