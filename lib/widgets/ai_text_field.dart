import 'dart:io';

import 'package:dog_ai_app/modules/chat/controller/ai_chat_controller.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/utils/app_icons.dart';
import 'package:dog_ai_app/widgets/error_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../utils/app_assets.dart';

class AiTextField extends StatefulWidget {
  final TextEditingController controller;
  final Function(String)? onChanged;

  const AiTextField({super.key, required this.controller, this.onChanged});

  @override
  State<AiTextField> createState() => _AiTextFieldState();
}

class _AiTextFieldState extends State<AiTextField> {
  final AiChatController _chatController = Get.find<AiChatController>();
  final ImagePicker _imagePicker = ImagePicker();
  File? _selectedImage;
  bool _canSend = false;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_updateSendButton);
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_updateSendButton);
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {});
  }

  void _updateSendButton() {
    final hasText = widget.controller.text.trim().isNotEmpty;
    final hasImage = _selectedImage != null;
    setState(() {
      _canSend = hasText || hasImage;
    });
  }

  void _sendMessage() {
    final message = widget.controller.text.trim();
    if (message.isNotEmpty || _selectedImage != null) {
      if (_selectedImage != null) {
        _chatController.sendMessageWithImage(message, _selectedImage!);
        _selectedImage = null;
      } else {
        _chatController.sendMessage(message);
      }
      widget.controller.clear();
      setState(() {});
    }
  }

  Future<void> _pickImage() async {
    try {
      if (Platform.isAndroid) {
        final status = await Permission.photos.request();
        if (status != PermissionStatus.granted) {
          ErrorBanner.show(message: 'Bitte gewähren Sie Zugriff auf die Fotofunktion zum Hochladen von Bildern.');
          return;
        }
      }

      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      ErrorBanner.show(message: 'Bildauswahl fehlgeschlagen');
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.grey5, width: 1),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_selectedImage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Stack(
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderGrey2.withOpacity(0.6), width: 1.2),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(11),
                        child: Image.file(_selectedImage!, fit: BoxFit.cover),
                      ),
                    ),
                    Positioned(
                      top: 5,
                      right: 5,
                      child: GestureDetector(
                        onTap: _removeImage,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: Colors.black87,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          child: const Icon(Icons.close, color: Colors.white, size: 13),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 120),
            child: Theme(
              data: Theme.of(context).copyWith(
                textSelectionTheme: const TextSelectionThemeData(
                  selectionColor: Colors.lightBlueAccent,
                  selectionHandleColor: Colors.transparent,
                ),
              ),
              child: TextField(
                controller: widget.controller,
                focusNode: _focusNode,
                onChanged: widget.onChanged,
                onSubmitted: (_) => _canSend ? _sendMessage() : null,
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                cursorColor: AppColors.black,
                minLines: 1,
                maxLines: null,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: Colors.black87,
                  height: 1.4,
                  letterSpacing: 0.15,
                ),
                decoration: InputDecoration(
                  hintText: 'Mein Hund kratzt sich ständig am Kopf.',
                  hintStyle: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                    height: 0,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.only(left: 6, top: 2, right: 6, bottom: 2),
                  isDense: true,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
               child: Row(
                 children: [
                   GestureDetector(
                     onTap: _pickImage,
                     child: Container(
                       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                       decoration: BoxDecoration(
                         borderRadius: BorderRadius.circular(100),
                         border: Border.all(color: AppColors.grey5, width: 1),
                       ),
                       child: Row(
                         mainAxisSize: MainAxisSize.min,
                         children: [
                           SvgPicture.asset(
                             AppAssets.attachFile,
                           ),
                           const SizedBox(width: 8),
                           Text(
                             'Hinzufügen',
                             style: GoogleFonts.inter(
                               fontSize: 12,
                               fontWeight: FontWeight.w500,
                               color: AppColors.grey7)
                           ),
                         ],
                       ),
                     ),
                   ),
                   SizedBox(width: 6,),
                   GestureDetector(
                     onTap: () {}, // Functionality to be added later as requested
                     child: Container(
                       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                       decoration: BoxDecoration(
                         borderRadius: BorderRadius.circular(100),
                         border: Border.all(color: AppColors.grey5, width: 1),
                       ),
                       child: Row(
                         mainAxisSize: MainAxisSize.min,
                         children: [
                           SvgPicture.asset(
                             AppAssets.plusCircle,
                           ),
                           const SizedBox(width: 8),
                           Text(
                             'Kontext speichern',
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
                 ],
               ),
              ),
              const SizedBox(width: 12),
              CircleAvatar(
                radius: 23,
                backgroundColor: const Color(0xFFB26B4A),
                child: InkWell(
                  borderRadius: BorderRadius.circular(21),
                  onTap: _canSend ? _sendMessage : null,
                  splashColor: Colors.white.withOpacity(0.3),
                  highlightColor: Colors.white.withOpacity(0.2),
                  child: Opacity(
                    opacity: _canSend ? 1.0 : 0.6,
                    child: const Icon(Icons.arrow_upward_rounded, color: Colors.white, size: 28),
                  ),
                ),
              )
            ],
          ),
        ],
      ),
    );
  }
}
