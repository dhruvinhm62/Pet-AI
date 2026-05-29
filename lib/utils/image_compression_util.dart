import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class ImageCompressionUtil {
  static Future<String?> compressImage({
    required String imagePath,
    int quality = 85,
    int minWidth = 720,
    int minHeight = 720,
  }) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final fileName = path.basename(imagePath);
      final nameWithoutExt = path.basenameWithoutExtension(fileName);
      final ext = path.extension(fileName);
      final compressedFileName = '${nameWithoutExt}_compressed$ext';
      final compressedPath = path.join(tempDir.path, compressedFileName);
      final originalFile = File(imagePath);
      final originalSize = await originalFile.length();
      final compressedFile = await FlutterImageCompress.compressAndGetFile(
        imagePath,
        compressedPath,
        quality: quality,
        minWidth: minWidth,
        minHeight: minHeight,
        keepExif: false,
      );

      if (compressedFile == null) {
        return null;
      }
      final compressedSize = await compressedFile.length();
      final compressionRatio = ((originalSize - compressedSize) / originalSize * 100).round();

      debugPrint(
        'Image compression: ${(originalSize / 1024).round()}KB -> ${(compressedSize / 1024).round()}KB ($compressionRatio% reduction)',
      );

      return compressedFile.path;
    } catch (e) {
      debugPrint('Error compressing image: $e');
      return null;
    }
  }

  static Future<String?> compressImageSmart({
    required String imagePath,
    int maxFileSizeKB = 500, 
    int minWidth = 720,
    int minHeight = 720,
  }) async {
    try {
      final originalFile = File(imagePath);
      final originalSizeKB = (await originalFile.length()) / 1024;
      if (originalSizeKB <= maxFileSizeKB) {
        return imagePath;
      }

      int quality = 90;
      String? compressedPath;
      while (quality >= 30) {
        compressedPath = await compressImage(
          imagePath: imagePath,
          quality: quality,
          minWidth: minWidth,
          minHeight: minHeight,
        );

        if (compressedPath == null) break;

        final compressedFile = File(compressedPath);
        final compressedSizeKB = (await compressedFile.length()) / 1024;
        if (compressedSizeKB <= maxFileSizeKB) {
          break;
        }
        quality -= 10;
      }

      return compressedPath;
    } catch (e) {
      debugPrint('Error in smart compression: $e');
      return null;
    }
  }
  static Future<double> getImageSizeKB(String imagePath) async {
    try {
      final file = File(imagePath);
      final size = await file.length();
      return size / 1024;
    } catch (e) {
      return 0;
    }
  }
}
