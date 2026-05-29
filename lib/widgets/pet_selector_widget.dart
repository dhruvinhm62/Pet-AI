import 'package:dog_ai_app/modules/pet_profile/controllers/home_controller.dart';
import 'package:dog_ai_app/modules/pet_profile/models/pet_model.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class PetSelectorCard extends StatefulWidget {
  final Function(String) onPetSelected;
  const PetSelectorCard({super.key, required this.onPetSelected});

  @override
  State<PetSelectorCard> createState() => _PetSelectorCardState();
}

class _PetSelectorCardState extends State<PetSelectorCard> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _selectFirstPetIfAvailable();
    });
    try {
      final homeController = Get.find<HomeController>();
      homeController.addListener(_onHomeControllerUpdate);
    } catch (e) {
      debugPrint('🐾 PetSelector: HomeController not found: $e');
    }
  }

  @override
  void dispose() {
    try {
      final homeController = Get.find<HomeController>();
      homeController.removeListener(_onHomeControllerUpdate);
    } catch (e) {}
    super.dispose();
  }

  void _onHomeControllerUpdate() {
    if (mounted) {
      _selectFirstPetIfAvailable();
    }
  }

  void _selectFirstPetIfAvailable() {
    try {
      final homeController = Get.find<HomeController>();
      final pets = homeController.pets;
      debugPrint('🐾 PetSelector: Found ${pets.length} pets, loading: ${homeController.isLoading}');

      if (pets.isNotEmpty && !homeController.isLoading) {
        debugPrint('🐾 PetSelector: Auto-selecting first pet: ${pets[_currentIndex].petId}');
        widget.onPetSelected(pets[_currentIndex].petId);
      } else if (homeController.isLoading) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            _selectFirstPetIfAvailable();
          }
        });
      }
    } catch (e) {
      debugPrint('🐾 PetSelector: Error accessing HomeController: $e');
    }
  }

  void _nextDog() {
    final pets = Get.find<HomeController>().pets;
    if (pets.length > 1) {
      setState(() {
        _currentIndex = (_currentIndex + 1) % pets.length;
      });
      widget.onPetSelected(pets[_currentIndex].petId);
    }
  }

  void _previousDog() {
    final pets = Get.find<HomeController>().pets;
    if (pets.length > 1) {
      setState(() {
        _currentIndex = (_currentIndex - 1 + pets.length) % pets.length;
      });
      widget.onPetSelected(pets[_currentIndex].petId);
    }
  }

  @override
  Widget build(BuildContext context) {
    List<PetModel> pets = Get.find<HomeController>().pets;

    if (pets.isEmpty) {
      return SizedBox(
        height: 220,
        child: SvgPicture.asset(
          AppAssets.dogOutline,
          width: MediaQuery.of(context).size.width * 0.85,
          fit: BoxFit.contain,
          colorFilter: const ColorFilter.mode(AppColors.brown, BlendMode.srcIn),
        ),
      );
    }

    if (_currentIndex >= pets.length) {
      _currentIndex = 0;
    }

    final hasMultipleDogs = pets.length > 1;
    final isFirstDog = _currentIndex == 0;
    final isLastDog = _currentIndex == pets.length - 1;

    return SizedBox(
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (hasMultipleDogs && !isFirstDog)
            Positioned(
              left: 16,
              child: GestureDetector(
                onTap: _previousDog,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.black.withOpacity(0.05)),
                  child: const Icon(Icons.chevron_left, size: 30, color: Colors.black87),
                ),
              ),
            ),
          Center(
            child: Stack(
              children: [
                SvgPicture.asset(
                  AppAssets.dogWithColla,
                  width: 250,
                  fit: BoxFit.contain,
                  colorFilter: const ColorFilter.mode(AppColors.brown, BlendMode.srcIn),
                ),
                Positioned(
                  top: 53,
                  left: 145,
                  child: Transform.rotate(
                    angle: 0.75,
                    child: Container(
                      width: 59,
                      height: 17,
                      padding: EdgeInsets.only(left: 2),
                      alignment: Alignment.center,
                      child: Text(
                        pets[_currentIndex].name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (hasMultipleDogs && !isLastDog)
            Positioned(
              right: 16,
              child: GestureDetector(
                onTap: _nextDog,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.black.withOpacity(0.05)),
                  child: const Icon(Icons.chevron_right, size: 30, color: Colors.black87),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
