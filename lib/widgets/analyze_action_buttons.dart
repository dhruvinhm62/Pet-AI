import 'dart:io';

import 'package:dog_ai_app/modules/chat/controller/ai_chat_controller.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/widgets/error_banner.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

// Two quick-action buttons below the pet selector card.
// "Foto analysieren" sends a photo for AI analysis.
// "Bellen analysieren" records audio then sends a predefined bark-analysis prompt.
// Both responses appear in the SpeechBubbleWidget, not in the chat message list.
class AnalyzeActionButtons extends StatefulWidget {
  const AnalyzeActionButtons({super.key});

  @override
  State<AnalyzeActionButtons> createState() => _AnalyzeActionButtonsState();
}

class _AnalyzeActionButtonsState extends State<AnalyzeActionButtons> {
  final AiChatController _controller = Get.find<AiChatController>();
  final ImagePicker _imagePicker = ImagePicker();

  Future<void> _pickAndAnalyzePhoto() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        await _controller.analyzePhotoForSpeechBubble(File(image.path));
      }
    } catch (e) {
      ErrorBanner.show(message: 'Bildauswahl fehlgeschlagen.');
    }
  }

  String _formatDuration(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isRecording = _controller.isRecording.value;
      final seconds = _controller.recordingSeconds.value;
      final showHoldHint = _controller.showHoldHint.value;
      final analyzing = _controller.analyzingSource.value;
      final isPhotoLoading = analyzing == 'photo';
      final isBarkLoading = analyzing == 'bark' && !isRecording;

      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Foto analysieren
              GestureDetector(
                onTap: _pickAndAnalyzePhoto,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(color: AppColors.grey5, width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: Center(
                          child: isPhotoLoading
                              ? const CupertinoActivityIndicator(radius: 8)
                              : SvgPicture.asset(
                                  'assets/svgs/camera_fill.svg',
                                  width: 18,
                                  height: 14,
                                  colorFilter: const ColorFilter.mode(AppColors.grey7, BlendMode.srcIn),
                                ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Foto analysieren',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.grey7,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // Bellen analysieren — hold to record, release to analyze
              GestureDetector(
                onLongPressStart: (_) => _controller.startBarkRecording(),
                onLongPressEnd: (_) => _controller.stopBarkRecordingAndAnalyze(),
                onTap: () => _controller.showHoldHintMessage(),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.symmetric(
                    horizontal: isRecording ? 16 : 10,
                    vertical: isRecording ? 10 : 8,
                  ),
                  decoration: BoxDecoration(
                    color: isRecording ? Colors.black : Colors.white,
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: isRecording ? Colors.black : AppColors.grey5,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: Center(
                          child: isBarkLoading
                              ? const CupertinoActivityIndicator(radius: 8)
                              : SvgPicture.asset(
                                  'assets/svgs/waveform.svg',
                                  width: 14,
                                  height: 16,
                                  colorFilter: ColorFilter.mode(
                                    isRecording ? Colors.white : AppColors.grey7,
                                    BlendMode.srcIn,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Bellen analysieren',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isRecording ? Colors.white : AppColors.grey7,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // Recording timer with mic icon — visible while pressing.
          if (isRecording)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.mic, color: Color(0xFFB26B4A), size: 16),
                  const SizedBox(width: 4),
                  Text(
                    _formatDuration(seconds),
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.grey7,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            )
          // Hint shown when the user tapped instead of long-pressing.
          else if (showHoldHint)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.info, color: Color(0xFF6B7280), size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'Drücken und gedrückt halten um aufzunehmen.',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.grey7,
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    });
  }
}
