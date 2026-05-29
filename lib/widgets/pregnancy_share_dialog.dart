import 'dart:async';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dog_ai_app/modules/pet_profile/models/pet_model.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_icons.dart';
import 'package:dog_ai_app/widgets/loading_dialog.dart';
import 'package:dog_ai_app/widgets/pregnancy_share_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class PetPregnancyShareScreen extends StatefulWidget {
  final PetModel pet;
  final String dueDateRange;
  final Uint8List? preloadedProfileImage;

  const PetPregnancyShareScreen({super.key, required this.pet, required this.dueDateRange, this.preloadedProfileImage});

  @override
  State<PetPregnancyShareScreen> createState() => _PetPregnancyShareScreenState();
}

class _PetPregnancyShareScreenState extends State<PetPregnancyShareScreen> {
  final screenshotController = ScreenshotController();
  bool _hasError = false;
  int _retryCount = 0;
  Uint8List? _screenshotData;
  bool _isLoading = true;

  void _openAppStore() async {
    const String universalLink = 'https://apps.apple.com/us/app/pet-ai/id6752663608';
    final Uri url = Uri.parse(universalLink);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _shareImage(Uint8List imageBytes) {
    Share.shareXFiles([XFile.fromData(imageBytes, mimeType: 'image/png', name: 'pregnancy_card.png')]);
  }

  Future<void> _waitForImageLoad() async {
    if (widget.pet.profilePhoto == null || widget.pet.profilePhoto!.isEmpty) {
      // Give a small delay even if no image to ensure rendering
      await Future.delayed(const Duration(milliseconds: 500));
      return;
    }

    try {
      final completer = Completer<void>();
      final imageProvider = CachedNetworkImageProvider(widget.pet.profilePhoto!);
      final imageStream = imageProvider.resolve(const ImageConfiguration());

      late ImageStreamListener listener;
      listener = ImageStreamListener(
        (ImageInfo info, bool synchronousCall) {
          imageStream.removeListener(listener);
          if (!completer.isCompleted) {
            completer.complete();
          }
        },
        onError: (exception, stackTrace) {
          imageStream.removeListener(listener);
          // Still proceed even if image fails - fallback will be shown
          if (!completer.isCompleted) {
            completer.complete();
          }
        },
      );

      imageStream.addListener(listener);

      // Wait for image to load with longer timeout for first attempt
      final timeoutDuration = _retryCount == 0 ? const Duration(seconds: 8) : const Duration(seconds: 5);

      await completer.future.timeout(
        timeoutDuration,
        onTimeout: () {
          imageStream.removeListener(listener);
          // Proceed anyway after timeout
        },
      );
    } catch (e) {
      debugPrint('Error waiting for image load: $e');
      // If image loading fails, proceed anyway
    }
  }

  Future<void> _captureScreenshot() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      // Wait for image to load first
      await _waitForImageLoad();

      // Additional delay to ensure rendering is complete - longer for first attempt
      final renderDelay = _retryCount == 0 ? const Duration(milliseconds: 800) : const Duration(milliseconds: 500);
      await Future.delayed(renderDelay);

      if (!mounted) return;

      final screenshotDelay = _retryCount == 0 ? const Duration(milliseconds: 500) : const Duration(milliseconds: 200);

      final imageBytes = await screenshotController
          .captureFromWidget(
            MediaQuery(
              data: MediaQuery.of(context),
              child: PregnancyShareCard(pet: widget.pet, dueDateRange: widget.dueDateRange),
            ),
            pixelRatio: 3.0,
            delay: screenshotDelay,
          )
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              throw TimeoutException('Screenshot capture timed out');
            },
          );

      // Reset retry count on success
      _retryCount = 0;

      if (mounted) {
        setState(() {
          _screenshotData = imageBytes;
          _isLoading = false;
          _hasError = false;
        });
      }
    } catch (e) {
      debugPrint('Error capturing screenshot: $e');
      _retryCount++;

      // Only show error after multiple retries
      if (_retryCount >= 2) {
        if (mounted) {
          setState(() {
            _hasError = true;
            _isLoading = false;
          });
        }
      } else {
        // Retry automatically
        if (mounted) {
          await Future.delayed(const Duration(milliseconds: 500));
          _captureScreenshot();
        }
      }
    }
  }

  @override
  void initState() {
    super.initState();
    // Start loading image and capturing screenshot after widget is fully built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Add additional delay to ensure widget tree is fully rendered
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          _captureScreenshot();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(left: 18),
            child: InkWell(
              onTap: () => Get.back(),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.grey.shade200.withOpacity(0.9)),
                child: SvgPicture.asset(AppIcons.backbutton, height: 30, width: 20),
              ),
            ),
          ),
        ),
        title: const Text(
          'Ereignis teilen',
          style: TextStyle(color: Colors.black87, fontSize: 25, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(padding: const EdgeInsets.all(20), child: _buildBody(width)),
      ),
    );
  }

  Widget _buildBody(double width) {
    if (_isLoading) {
      return const Column(mainAxisSize: MainAxisSize.min, children: [LoadingDialog()]);
    }

    if (_hasError) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Fehler beim Laden des Bildes', style: TextStyle(color: Colors.red)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _hasError = false;
                _retryCount = 0;
              });
              _captureScreenshot();
            },
            child: const Text('Erneut versuchen'),
          ),
        ],
      );
    }

    if (_screenshotData != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(28),
            onTap: _openAppStore,
            child: Container(
              width: width * 0.68,
              constraints: const BoxConstraints(maxWidth: 400),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.18), blurRadius: 35, offset: const Offset(0, 14)),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Image.memory(_screenshotData!, fit: BoxFit.cover),
              ),
            ),
          ),
          const SizedBox(height: 48),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ShareButton(
                icon: AppAssets.instagramsharebutton,
                label: 'Instagram Story',
                onTap: () => _shareImage(_screenshotData!),
              ),
              const SizedBox(width: 40),
              _ShareButton(
                icon: AppAssets.whatsappsharebutton,
                label: 'WhatsApp',
                onTap: () => _shareImage(_screenshotData!),
              ),
            ],
          ),
        ],
      );
    }

    return const Column(mainAxisSize: MainAxisSize.min, children: [LoadingDialog()]);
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
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(60),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: SvgPicture.asset(icon, width: 40, height: 40),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
