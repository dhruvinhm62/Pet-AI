import 'package:dog_ai_app/modules/pet_profile/controllers/home_controller.dart';
import 'package:dog_ai_app/modules/pet_profile/views/add_new_pet_screen.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/utils/app_strings.dart';
import 'package:dog_ai_app/widgets/loading_dialog.dart';
import 'package:dog_ai_app/widgets/pet_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart' as getx;
import 'package:google_fonts/google_fonts.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});
  final controller = getx.Get.put(HomeController(), permanent: true);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [SvgPicture.asset(AppAssets.doglogotext, height: 45)],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Meine Haustiere',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(width: 3,),
                      GestureDetector(
                        onTap: () => getx.Get.to(() => AddNewPetScreen()),
                        behavior: HitTestBehavior.translucent,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.blue),
                            borderRadius: BorderRadius.circular(32),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.add, color: AppColors.blue),
                              const SizedBox(width: 6),
                              Text(
                                'Haustier hinzufügen',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.blue,
                                ),
                              ),
                              const SizedBox(width: 3),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),
                  getx.GetBuilder<HomeController>(
                    builder: (_) {
                      return Visibility(
                        replacement: Expanded(
                          child: Center(child: LoadingDialog()),
                        ),
                        visible: !controller.isLoading,
                        child: controller.pets.isEmpty
                            ? Expanded(
                                child: RefreshIndicator.adaptive(
                                  onRefresh: () async {
                                    await controller.fetchPets();
                                  },
                                  child: ListView(
                                    children: [
                                      SizedBox(
                                        height:
                                            MediaQuery.of(context).size.height *
                                            0.24,
                                      ),
                                      Text(
                                        AppStrings.noPetFound,
                                        style: GoogleFonts.inter(
                                          fontSize: 16,
                                          color: Colors.grey,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : Expanded(
                                child: RefreshIndicator.adaptive(
                                  onRefresh: () async {
                                    await controller.fetchPets();
                                  },
                                  child: ListView(
                                    padding: EdgeInsets.zero,
                                    children: List.generate(
                                      controller.pets.length,
                                      (index) =>
                                          PetItem(pet: controller.pets[index]),
                                    ),
                                  ),
                                ),
                              ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
