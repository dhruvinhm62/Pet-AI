// lib/utils/image_generator.dart
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:dog_ai_app/modules/pet_profile/models/pet_model.dart';
import 'package:dog_ai_app/widgets/pregnancy_share_card.dart';

class ImageGenerator {
  static final GlobalKey repaintKey = GlobalKey();

  static PetModel? _pet;
  static String? _dueDateRange;

  static void prepareShareCard({required PetModel pet, required String dueDateRange}) {
    _pet = pet;
    _dueDateRange = dueDateRange.replaceAll(' ', '\u{00A0}');
    debugPrint("ImageGenerator: Prepared share card for ${_pet?.name} – $_dueDateRange");
  }

  static Widget get shareWidget => RepaintBoundary(
        key: repaintKey,
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: 400,
            height: 630,
            color: const Color(0xFFF5F5F5),
            padding: const EdgeInsets.all(32),
            child: _pet == null
                ? const SizedBox.shrink()
                : PregnancyShareCard(pet: _pet!, dueDateRange: _dueDateRange!),
          ),
        ),
      );

  static Future<File?> captureAndSave() async {
    debugPrint("ImageGenerator: captureAndSave() started");

    if (_pet == null) {
      debugPrint("ImageGenerator: No pet data prepared!");
      return null;
    }

    try {
      // Give Flutter time to paint the offscreen widget
      await Future.delayed(const Duration(milliseconds: 600));

      final boundary = repaintKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        debugPrint("ImageGenerator: RenderRepaintBoundary not found!");
        return null;
      }

      // Ensure the widget is fully painted
      if (boundary.debugNeedsPaint) {
        debugPrint("ImageGenerator: Widget still needs paint, waiting extra 300ms...");
        await Future.delayed(const Duration(milliseconds: 300));
      }

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return null;

      final pngBytes = byteData.buffer.asUint8List();
      final dir = await Directory.systemTemp.createTemp('share');
      final file = File('${dir.path}/pregnancy_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(pngBytes);

      debugPrint("ImageGenerator: SUCCESS – Image saved: ${file.path}");
      return file;
    } catch (e, s) {
      debugPrint("ImageGenerator: FAILED → $e\n$s");
      return null;
    }
  }
}