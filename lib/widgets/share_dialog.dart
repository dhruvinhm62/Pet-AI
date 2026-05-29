
import 'dart:io';
import 'package:dog_ai_app/modules/pet_profile/controllers/pet_pregnancy_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ShareDialog extends StatelessWidget {
  final File imageFile;
  final String petName;
  final String dueDateRange;
  final VoidCallback onClose;

  const ShareDialog({
    Key? key,
    required this.imageFile,
    required this.petName,
    required this.dueDateRange,
    required this.onClose,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PetPregnancyController>();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                GestureDetector(onTap: onClose, child: const Icon(Icons.close, size: 28)),
              ],
            ),
            const Text('Teilen', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.file(imageFile, fit: BoxFit.contain),
            ),

            const SizedBox(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ShareButton(
                  icon: 'assets/images/storyicon.png',
                  label: 'Instagram Story',
                  onTap: () => {},
                ),
                _ShareButton(
                  icon: 'assets/images/whatsappicon.png',
                  label: 'WhatsApp',
                  onTap: () => {},
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _ShareButton extends StatelessWidget {
  final String icon;
  final String label;
  final VoidCallback onTap;

  const _ShareButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(50),
            ),
            child: Image.asset(icon, width: 48, height: 48),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}