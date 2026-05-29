import 'package:dog_ai_app/modules/auth/controllers/breed_selection_controller.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_strings.dart';
import 'package:dog_ai_app/widgets/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class BreedSelectionBottomSheet extends StatefulWidget {
  final String? selectedBreed;

  const BreedSelectionBottomSheet({super.key, required this.selectedBreed});

  @override
  State<BreedSelectionBottomSheet> createState() => _BreedSelectionBottomSheetState();
}

class _BreedSelectionBottomSheetState extends State<BreedSelectionBottomSheet> {
  late final BreedSelectionController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<BreedSelectionController>();
    controller.initialize(widget.selectedBreed);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: Row(
              children: [
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: '${AppStrings.choosebreedtitle.split(' ').first} ',
                          style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
                        ),
                        TextSpan(
                          text: AppStrings.choosebreedtitle.split(' ').skip(1).join(' '),
                          style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
                        ),
                      ],
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: Get.back,
                  child: const Icon(Icons.close, size: 24, color: Colors.black),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Color(0xFFD7D7D7), width: 4),
                bottom: BorderSide(color: Color(0xFFD7D7D7), width: 4),
              ),
            ),
            child: TextField(
              controller: controller.searchController,
              decoration: InputDecoration(
                hintText: AppStrings.searchbreedhint,
                hintStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w400, color: const Color(0xFF666666)),
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(12),
                  child: SvgPicture.asset(
                    AppAssets.searchicon,
                    height: 24,
                    width: 24,
                    fit: BoxFit.contain,
                    colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
                  ),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 18),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12, top: 12),
                    child: Text(
                      AppStrings.popularbreedslabel,
                      style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black),
                    ),
                  ),
                  Expanded(
                    child: Obx(
                      () => ListView.builder(
                        padding: const EdgeInsets.only(bottom: 100),
                        itemCount: controller.filteredBreeds.length,
                        itemBuilder: (context, index) {
                          final breed = controller.filteredBreeds[index];
                          return _AnimatedBreedRow(
                            breed: breed,
                            index: index,
                            selectedBreed: controller.selectedBreed.value.isEmpty
                                ? null
                                : controller.selectedBreed.value,
                            onSelect: controller.updateSelectedBreed,
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            child: Obx(
              () => PrimaryButton(
                label: AppStrings.done,
                onPressed: () {
                  if (controller.selectedBreed.value.isNotEmpty) {
                    Get.back(result: controller.selectedBreed.value);
                  }
                },
                isEnabled: controller.selectedBreed.value.isNotEmpty,
                enabledColor: Colors.blue,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedBreedRow extends StatefulWidget {
  final String breed;
  final int index;
  final String? selectedBreed;
  final ValueChanged<String> onSelect;

  const _AnimatedBreedRow({
    required this.breed,
    required this.index,
    required this.selectedBreed,
    required this.onSelect,
  });

  @override
  State<_AnimatedBreedRow> createState() => _AnimatedBreedRowState();
}

class _AnimatedBreedRowState extends State<_AnimatedBreedRow> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;
  late final BreedSelectionController breedController;

  @override
  void initState() {
    super.initState();
    breedController = Get.find<BreedSelectionController>();

    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _scaleAnimation = Tween<double>(
      begin: 0.95,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    breedController.registerAnimationController(widget.index, _controller);

    if (!breedController.hasPlayedEntrance) {
      Future.delayed(Duration(milliseconds: 80 * widget.index), () {
        if (mounted && _controller.value == 0.0) {
          _controller.forward();
          if (widget.index == 0) {
            breedController.hasPlayedEntrance = true;
          }
        }
      });
    } else {
      _controller.value = 1.0;
    }
  }

  @override
  void dispose() {
    final breedController = Get.find<BreedSelectionController>();
    if (breedController.animationControllers[widget.index] == _controller) {
      breedController.unregisterAnimationController(widget.index);
    }
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<BreedSelectionController>();

    final isFrenchBulldog = widget.breed == 'Französische Bulldogge';
    final mainLabel = isFrenchBulldog ? 'Bulldogge' : widget.breed;
    final subLabel = isFrenchBulldog ? 'Französisch' : null;
    final isUnknownBreed = widget.breed == 'Ich kenne die Hunderasse nicht.';
    final iconPath = isUnknownBreed ? AppAssets.cross : AppAssets.dogIcon;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              widget.onSelect(widget.breed);
            },
            child: Obx(() {
              final isSelected = controller.selectedBreed.value == widget.breed;

              return Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0xFFD7D7D7), width: 1)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SvgPicture.asset(
                      iconPath,
                      height: 30,
                      width: 40,
                      colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mainLabel,
                            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
                          ),
                          if (subLabel != null)
                            Text(
                              subLabel,
                              style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black),
                            ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.blue),
                        child: const Icon(Icons.check, size: 16, color: Colors.white),
                      ),
                  ],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
