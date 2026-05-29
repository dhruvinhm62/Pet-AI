// modules/pet_profile/screens/pet_pregnancy_info_screen.dart
import 'package:dog_ai_app/modules/pet_profile/controllers/pet_pregnancy_controller.dart';
import 'package:dog_ai_app/modules/pet_profile/models/pet_model.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/utils/app_icons.dart';
import 'package:dog_ai_app/widgets/custom_network_image.dart';
import 'package:dog_ai_app/widgets/pregnancy_date_calendar.dart';
import 'package:dog_ai_app/widgets/pregnancy_phase_card.dart';
import 'package:dog_ai_app/widgets/pregnancy_timeline.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class PetPregnancyInfoScreen extends StatelessWidget {
  final PetModel pet;
  PetPregnancyInfoScreen({super.key, required this.pet});

  final controller = Get.put(PetPregnancyController());

  String? _normalizeDate(String? input) {
    final date = controller.parsePregnancyDate(input);
    if (date == null) return null;
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final dueDateRange = controller.calculateDueDateRange(pet);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 220,
                floating: false,
                pinned: false,
                automaticallyImplyLeading: false,
                backgroundColor: AppColors.blueGrey,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CustomNetworkImage(
                        removeBottomBorderRadius: true,
                        imageUrl: pet.coverPhoto ?? '',
                        errorImage: AppAssets.dogCut,
                        isPetImage: true,
                        fit: BoxFit.cover,
                      ),
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Colors.black26],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(100),
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      Container(
                        height: 50,
                        decoration: const BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                        ),
                      ),
                      Positioned(
                        top: -50,
                        left: 16,
                        child: SizedBox(
                          height: 95,
                          width: 95,
                          child: CustomNetworkImage(
                            imageUrl: pet.profilePhoto ?? '',
                            radius: 500,
                            isPetImage: true,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 10,
                        right: 16,
                        child: GestureDetector(
                          onTap: () => controller.sharePregnancyCard(pet),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: AppColors.black),
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SvgPicture.asset(AppAssets.share, height: 18),
                                const SizedBox(width: 6),
                                Text(
                                  'Ereignis teilen',
                                  style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                leading: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 18),
                    child: InkWell(
                      onTap: () => Get.back(),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.grey.shade200.withOpacity(0.9),
                        ),
                        child: SvgPicture.asset(AppIcons.backbutton, height: 30, width: 20),
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Trächtigkeits-Updates', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800)),
                                  const SizedBox(height: 4),
                                  Text('Trächtigkeits-Updates als Benachrichtigung erhalten', style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[600], fontWeight: FontWeight.w500)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Obx(() => Switch(
                              value: controller.isPregnancyUpdatesEnabled.value,
                              onChanged: (val) => controller.toggleUpdates(pet, val),
                              activeTrackColor: AppColors.green,
                              inactiveTrackColor: AppColors.white,
                            )),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(pet.name, style: GoogleFonts.inter(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.black)),
                      const SizedBox(height: 24),
                      Align(
                        alignment: Alignment.center,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
                          decoration: BoxDecoration(
                            color: AppColors.blue,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [BoxShadow(color: AppColors.blue.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))],
                          ),
                          child: Column(
                            children: [
                               Text(
                            controller.calculateDueDateRange(pet),
                            style: GoogleFonts.inter(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                              const SizedBox(height: 4),
                              Text('🎉 Geburtstermin', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.white)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      PregnancyDateCalendar(pregnancyStartDate: _normalizeDate(pet.pregnancyStartDate), showLeftIcon: true, showRightIcon: true),
                      const SizedBox(height: 28),
                      PregnancyPhaseCard(pregnancyStartDate: pet.pregnancyStartDate),
                      const SizedBox(height: 24),
                      Text('Trächtigkeitskalender', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 16),
                      PregnancyTimeline(pregnancyStartDate: pet.pregnancyStartDate),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}