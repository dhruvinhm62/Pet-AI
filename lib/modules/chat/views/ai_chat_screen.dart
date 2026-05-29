import 'dart:async';
import 'dart:io';

import 'package:dog_ai_app/modules/chat/controller/ai_chat_controller.dart';
import 'package:dog_ai_app/modules/chat/models/recommended_question_model.dart';
import 'package:dog_ai_app/modules/chat/views/old_chats_screen.dart';
import 'package:dog_ai_app/modules/notifications/controllers/notification_controller.dart';
import 'package:dog_ai_app/modules/pet_profile/controllers/home_controller.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/widgets/ai_text_field.dart';
import 'package:dog_ai_app/widgets/ai_chat_thinking_widget.dart';
import 'package:dog_ai_app/widgets/analyze_action_buttons.dart';
import 'package:dog_ai_app/widgets/speech_bubble_widget.dart';
import 'package:dog_ai_app/widgets/ai_tool_bar.dart';
import 'package:dog_ai_app/widgets/context_section.dart';
import 'package:dog_ai_app/widgets/custom_network_image.dart';
import 'package:dog_ai_app/widgets/error_banner.dart';
import 'package:dog_ai_app/widgets/loading_dialog.dart';
import 'package:dog_ai_app/widgets/notification_item.dart';
import 'package:dog_ai_app/widgets/pet_selector_widget.dart';
import 'package:dog_ai_app/widgets/rec_question_item.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  bool _toolbarMounted = true;
  bool _toolbarVisible = false;
  bool _isInlineInputOutOfSight = false;
  String _lastVisibleMessageSignature = '';
  Timer? _textFieldAnchorTimer;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _textController = TextEditingController();
  final GlobalKey _textFieldKey = GlobalKey();
  final controller = Get.put(AiChatController(), permanent: true);
  final notifController = Get.put(NotificationController(), permanent: true);
  final Duration _animDuration = const Duration(milliseconds: 360);
  static const String _toolbarAnimationShownKey = 'toolbarAnimationShown';

  static Future<bool> _hasToolbarAnimationShown() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_toolbarAnimationShownKey) ?? false;
  }

  static Future<void> _setToolbarAnimationShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_toolbarAnimationShownKey, true);
  }

  @override
  void initState() {
    super.initState();
    _showToolbarAnimationIfNeeded();
    _scrollController.addListener(_checkInlineInputVisibility);
  }

  Widget _buildMarkdownMessage(String text) {

    print("ssssssssss${text}");


    return MarkdownBody(
      data: text,
      selectable: true,
      softLineBreak: true,
      extensionSet: md.ExtensionSet.gitHubFlavored,
      styleSheet: MarkdownStyleSheet(
        blockSpacing: 12.0,
        pPadding: const EdgeInsets.only(bottom: 8),
        listBulletPadding: const EdgeInsets.only(bottom: 4),
        p: const TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.w400, height: 1.5),
        h1: const TextStyle(color: Colors.black87, fontSize: 22, fontWeight: FontWeight.w700, height: 1.3),
        h2: const TextStyle(color: Colors.black87, fontSize: 20, fontWeight: FontWeight.w700, height: 1.3),
        h3: const TextStyle(color: Colors.black87, fontSize: 18, fontWeight: FontWeight.w700, height: 1.35),
        blockquote: const TextStyle(color: Color(0xff53585E), fontSize: 15, fontStyle: FontStyle.italic, height: 1.5),
        listBullet: const TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.w400, height: 1.5),
        code: const TextStyle(fontSize: 13, fontFamily: 'monospace', color: Colors.black87),
        codeblockDecoration: BoxDecoration(color: const Color(0xffF2F4F6), borderRadius: BorderRadius.circular(10)),
        codeblockPadding: const EdgeInsets.all(12),
      ),
    );
  }

  List<Widget> _buildFilteredNotifications(
    AiChatController chatController,
    NotificationController notificationController,
  ) {
    final filtered = notificationController.notifications.where((n) => n.petId == chatController.currentPetId).toList();

    if (filtered.isEmpty) {
      return [
        Container(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Text(
            'Noch keine Benachrichtigung',
            style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.grey4),
          ),
        ),
      ];
    }

    return filtered.map((n) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: NotificationItem(notification: n, onDelete: () => notificationController.deleteNotification(n.id ?? '')),
      );
    }).toList();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_checkInlineInputVisibility);
    _textFieldAnchorTimer?.cancel();
    _scrollController.dispose();
    _textController.dispose();
    super.dispose();
  }

  void _checkInlineInputVisibility() {
    if (!mounted) return;
    try {
      final fieldContext = _textFieldKey.currentContext;
      if (fieldContext == null) {
        if (!_isInlineInputOutOfSight) {
          setState(() {
            _isInlineInputOutOfSight = true;
          });
        }
        return;
      }

      final scrollableState = Scrollable.maybeOf(fieldContext);
      final fieldBox = fieldContext.findRenderObject() as RenderBox?;
      final viewportBox = scrollableState?.context.findRenderObject() as RenderBox?;

      if (fieldBox != null && viewportBox != null) {
        final fieldTop = fieldBox.localToGlobal(Offset.zero, ancestor: viewportBox).dy;
        final fieldBottom = fieldTop + fieldBox.size.height;

        // Out of sight if completely above top or completely below bottom of viewport
        final bool outOfSight = fieldBottom <= 0 || fieldTop >= viewportBox.size.height;

        if (_isInlineInputOutOfSight != outOfSight) {
          setState(() {
            _isInlineInputOutOfSight = outOfSight;
          });
        }
      } else {
        if (!_isInlineInputOutOfSight) {
          setState(() {
            _isInlineInputOutOfSight = true;
          });
        }
      }
    } catch (e) {
      if (_scrollController.hasClients) {
        final bool outOfSight = _scrollController.offset > 300;
        if (_isInlineInputOutOfSight != outOfSight) {
          setState(() {
            _isInlineInputOutOfSight = outOfSight;
          });
        }
      }
    }
  }

  void _sendDockedMessage() {
    final message = _textController.text.trim();
    if (message.isNotEmpty) {
      controller.sendMessage(message);
      _textController.clear();
      FocusScope.of(context).unfocus();
    }
  }

  Widget _buildDockedChatBox(double safeWidth) {
    return Center(
      child: Container(
        width: safeWidth,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: KeyboardVisibilityBuilder(
            builder: (context, isKeyboardVisible) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: isKeyboardVisible ? 5 : 0,),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    crossAxisAlignment: isKeyboardVisible ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _textController,
                          onSubmitted: (_) => _sendDockedMessage(),
                          cursorColor: AppColors.black,
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: Colors.black87,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Stelle irgendeine Frage',
                            hintStyle: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xffB8B8B8),
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Padding(
                        padding: EdgeInsets.only(top: isKeyboardVisible ? 50 : 0),
                        child: GestureDetector(
                          onTap: _sendDockedMessage,
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: const BoxDecoration(
                              color: Color(0xFFB26B4A),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_upward_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 0.5,
                  color: const Color(0xFFE5E5E5),
                ),
              ],
            );
          }
        ),
      ),
    );
  }

  void _showToolbarAnimationIfNeeded() async {
    final shown = await _hasToolbarAnimationShown();
    if (shown) {
      if (mounted) setState(() => _toolbarMounted = false);
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _toolbarMounted = true;
        Future.delayed(const Duration(milliseconds: 50), () async {
          if (!mounted) return;
          setState(() => _toolbarVisible = true);
          await Future.delayed(_animDuration);
          await _setToolbarAnimationShown();
        });
      });
    });
  }

  Future<void> _hideToolbarWithAnimation() async {
    if (!mounted) return;
    setState(() => _toolbarVisible = false);
    await Future.delayed(_animDuration + const Duration(milliseconds: 40));
    if (!mounted) return;
    setState(() => _toolbarMounted = false);
  }

  void _keepTextFieldVisible() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final fieldContext = _textFieldKey.currentContext;
      if (fieldContext == null) return;

      final scrollableState = Scrollable.maybeOf(fieldContext);
      final fieldBox = fieldContext.findRenderObject() as RenderBox?;
      final viewportBox = scrollableState?.context.findRenderObject() as RenderBox?;

      if (fieldBox != null && viewportBox != null) {
        final fieldTop = fieldBox.localToGlobal(Offset.zero, ancestor: viewportBox).dy;
        final fieldBottom = fieldTop + fieldBox.size.height;
        const double topMargin = 8;
        const double bottomMargin = 8;
        final bool isVisible = fieldTop >= topMargin && fieldBottom <= (viewportBox.size.height - bottomMargin);
        if (isVisible) return;
      }

      Scrollable.ensureVisible(fieldContext, duration: Duration.zero, alignment: 0.88);
    });
  }

  void _scheduleTextFieldAnchor() {
    _textFieldAnchorTimer?.cancel();
    _textFieldAnchorTimer = Timer(const Duration(milliseconds: 70), _keepTextFieldVisible);
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double safeWidth = screenWidth > 600 ? 600 : screenWidth;

    return GetBuilder<HomeController>(
      builder: (homeController) {
        if (homeController.isLoading) {
          return const Center(child: LoadingDialog());
        }
        return SafeArea(
          child: Scaffold(
            backgroundColor: Colors.white,
            body: Stack(
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    return MediaQuery.removePadding(
                      context: context,
                      removeTop: true,
                      removeBottom: true,
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 100),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: constraints.maxHeight, maxWidth: safeWidth),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SafeArea(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 2),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Transform.translate(
                                        offset: const Offset(-4, 0),
                                        child: Padding(
                                          padding: const EdgeInsets.only(top: 10),
                                          child: SvgPicture.asset(AppAssets.doglogotext, height: 40),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 25),
                              Obx(() {
                                if (!controller.isSpeechBubbleVisible.value) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: GestureDetector(
                                    onTap: controller.hideSpeechBubble,
                                    child: SpeechBubbleWidget(
                                      isLoading: controller.isSpeechBubbleLoading.value,
                                      text: controller.speechBubbleText.value,
                                    ),
                                  ),
                                );
                              }),
                              PetSelectorCard(onPetSelected: (petId) => controller.setCurrentPet(petId)),
                              const SizedBox(height: 14),
                              const AnalyzeActionButtons(),
                              const SizedBox(height: 20),
                              GetBuilder<AiChatController>(
                                builder: (chatController) {
                                  if (chatController.messages.isNotEmpty) {
                                    return const SizedBox.shrink();
                                  }
                                  return Center(
                                    child: Text(
                                      'Welche Frage hast du heute?',
                                      style: GoogleFonts.inter(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.black,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 6),
                              GetBuilder<AiChatController>(
                                builder: (chatController) {
                                  // Show only last 4 messages
                                  final messagesToShow = chatController.messages.length > 4
                                      ? chatController.messages.sublist(chatController.messages.length - 4)
                                      : chatController.messages;
                                  final visibleSignature = messagesToShow.map((m) => m.id).join('|');
                                  if (visibleSignature.isNotEmpty && visibleSignature != _lastVisibleMessageSignature) {
                                    _lastVisibleMessageSignature = visibleSignature;
                                    _scheduleTextFieldAnchor();
                                  }

                                  return Column(
                                    children: [
                                      if (messagesToShow.isNotEmpty) SizedBox(height: 16) else SizedBox(height: 8),

                                      Column(
                                        children: messagesToShow.map((message) {
                                          final currentPet = homeController.pets.isNotEmpty
                                              ? homeController.pets.firstWhere(
                                                  (p) => p.petId == chatController.currentPetId,
                                                  orElse: () => homeController.pets.first,
                                                )
                                              : null;
                                          final petName = currentPet?.name ?? 'deinen Hund';
                                          return Column(
                                            children: [
                                              if (message.isUser) ...[
                                                if (messagesToShow.indexOf(message) != 0) SizedBox(height: 16),
                                                Align(
                                                  alignment: Alignment.centerRight,
                                                  child: Container(
                                                    constraints: BoxConstraints(maxWidth: safeWidth * 0.85),
                                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                                    decoration: BoxDecoration(
                                                      color: const Color(0xffF2F4F6),
                                                      borderRadius: BorderRadius.circular(20),
                                                    ),
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        if (message.imagePath != null ||
                                                            message.imageUrl != null) ...[
                                                          Container(
                                                            margin: const EdgeInsets.only(bottom: 8),
                                                            child: ClipRRect(
                                                              borderRadius: BorderRadius.circular(8),
                                                              child: message.imageUrl != null
                                                                  ? CustomNetworkImage(
                                                                      imageUrl: message.imageUrl!,
                                                                      width: 200,
                                                                      height: 150,
                                                                      fit: BoxFit.cover,
                                                                    )
                                                                  : Image.file(
                                                                      File(message.imagePath!),
                                                                      width: 200,
                                                                      height: 150,
                                                                      fit: BoxFit.cover,
                                                                    ),
                                                            ),
                                                          ),
                                                        ],
                                                        if (message.message.isNotEmpty)
                                                          Text(
                                                            message.message,
                                                            style: const TextStyle(
                                                              color: Colors.black87,
                                                              fontSize: 16,
                                                              fontWeight: FontWeight.w400,
                                                              height: 1.4,
                                                            ),
                                                          ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 16),
                                              ] else ...[
                                                Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Expanded(
                                                          child: message.isStreaming
                                                              ? Column(
                                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                                  children: [
                                                                    if (message.message.isNotEmpty) ...[
                                                                      Padding(
                                                                        padding: const EdgeInsets.symmetric(horizontal: 4),
                                                                        child: _buildMarkdownMessage(message.message),
                                                                      ),
                                                                      const SizedBox(height: 8),
                                                                    ],
                                                                    const Padding(
                                                                      padding: EdgeInsets.only(
                                                                        top: 4,
                                                                        bottom: 12,
                                                                      ),
                                                                      child: AiChatThinkingWidget(),
                                                                    ),
                                                                    // Image.asset(
                                                                    //   AppAssets.loadingGrey,
                                                                    //   width: 20,
                                                                    //   height: 20,
                                                                    // ),
                                                                  ],
                                                                )
                                                              :     Padding(
                                                            padding: const EdgeInsets.symmetric(horizontal: 2),
                                                            child: _buildMarkdownMessage(message.message),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    if (!message.isStreaming && message.message.isNotEmpty)
                                                      Padding(
                                                        padding: const EdgeInsets.only(top: 8, left: 0),
                                                        child: Align(
                                                          alignment: Alignment.topLeft,
                                                          child: Row(
                                                            children: [
                                                              RichText(
                                                                textAlign: TextAlign.center,
                                                                text: TextSpan(
                                                                  style: GoogleFonts.inter(
                                                                    fontSize: 11.5,
                                                                    fontWeight: FontWeight.w500,
                                                                  ),
                                                                  children: [
                                                                    TextSpan(
                                                                      text: 'AI Antworten können Fehler beinhalten.',
                                                                      style: TextStyle(
                                                                        color: Color(0xff53585E),
                                                                        fontSize: 11.5,
                                                                        fontWeight: FontWeight.w500,
                                                                        fontFamily: GoogleFonts.inter().fontFamily,
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                              Spacer(),
                                                              Padding(
                                                                padding: const EdgeInsets.only(right: 18),
                                                                child: IconButton(
                                                                  iconSize: 18,
                                                                  onPressed: () {
                                                                    Clipboard.setData(
                                                                      ClipboardData(text: message.message),
                                                                    );
                                                                    ErrorBanner.show(
                                                                      message: 'In Zwischenablage kopiert',
                                                                    );
                                                                  },
                                                                  icon: CircleAvatar(
                                                                    radius: 16,
                                                                    backgroundColor: AppColors.grey2,
                                                                    child: Icon(Icons.copy, color: AppColors.black),
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ],
                                            ],
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  );
                                },
                              ),
                              const SizedBox(height: 6),
                              GetBuilder<AiChatController>(
                                builder: (chatController) {
                                  return Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      AiTextField(key: _textFieldKey, controller: _textController),
                                      SizedBox(height: 10),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 7),
                                        child: Text(
                                          'Die AI bezieht sich auf deinen Hund.\nWenn du Informationen über deinen Hund hinzufügst, kann die AI darauf zugreifen, um dir eine hochwertigere Hilfestellung zu bieten. Besonders wichtige Informationen können als Kontext gespeichert werden.',
                                          style: GoogleFonts.inter(
                                            fontSize: 10,
                                            color: AppColors.grey6,
                                            fontWeight: FontWeight.w500,
                                            height: 0
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                      if (chatController.contextSuggestions.isNotEmpty)
                                        Container(
                                          margin: const EdgeInsets.only(top: 10),
                                          padding: const EdgeInsets.all(14),
                                          decoration: BoxDecoration(
                                            color: AppColors.grey.withOpacity(0.06),
                                            borderRadius: BorderRadius.circular(14),
                                            border: Border.all(color: AppColors.borderGrey3.withOpacity(0.5)),
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                "Gespeicherter Kontext vorschlagen",
                                                style: GoogleFonts.inter(
                                                  fontSize: 12,
                                                  color: AppColors.grey4,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              const SizedBox(height: 10),
                                              ...chatController.contextSuggestions.map(
                                                (ctx) => Padding(
                                                  padding: const EdgeInsets.only(bottom: 8),
                                                  child: InkWell(
                                                    borderRadius: BorderRadius.circular(10),
                                                    onTap: () {
                                                      final cur = _textController.text;
                                                      final newText = cur.isEmpty ? ctx.text : '$cur ${ctx.text}';
                                                      _textController.text = newText;
                                                      _textController.selection = TextSelection.fromPosition(
                                                        TextPosition(offset: newText.length),
                                                      );
                                                      chatController.contextSuggestions.clear();
                                                    },
                                                    child: Container(
                                                      width: double.infinity,
                                                      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
                                                      decoration: BoxDecoration(
                                                        color: Colors.white,
                                                        borderRadius: BorderRadius.circular(10),
                                                        border: Border.all(color: AppColors.borderGrey3),
                                                      ),
                                                      child: Text(
                                                        ctx.text,
                                                        style: GoogleFonts.inter(
                                                          fontSize: 14,
                                                          color: AppColors.black,
                                                          fontWeight: FontWeight.w500,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  );
                                },
                              ),
                              const SizedBox(height: 25),
                              Center(
                                child: GestureDetector(
                                  onTap: () => Get.to(() => OldChatsScreen()),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(100),
                                      border: Border.all(color: AppColors.grey5, width: 1),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SvgPicture.asset(AppAssets.archiveBox, height: 15,),
                                        const SizedBox(width:  8),
                                        Text(
                                          'Verlauf anzeigen',
                                          style: GoogleFonts.inter(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.grey7,
                                            height: 0
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 38),
                              Text(
                                'Gespeicherter Kontext',
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.black,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              GetBuilder<AiChatController>(
                                builder: (ctrl) {
                                  final currentPet = homeController.pets.isNotEmpty
                                      ? homeController.pets.firstWhere(
                                          (p) => p.petId == ctrl.currentPetId,
                                          orElse: () => homeController.pets.first,
                                        )
                                      : null;
                                  final petName = currentPet?.name ?? 'Mila';
                                  return ContextSection(
                                    isLoading: ctrl.isLoadingContext.value,
                                    contexts: ctrl.generalContexts,
                                    showAll: ctrl.showAllContexts.value,
                                    hasLoadedOnce: ctrl.hasLoadedContextOnce.value,
                                    petName: petName,
                                    onDelete: ctrl.deleteGeneralContext,
                                    onDeleteAll: ctrl.deleteAllContexts,
                                    onToggleShowAll: ctrl.toggleShowAll,
                                    onContextTap: (text) {
                                      _textController.text = text;
                                      _textController.selection = TextSelection.fromPosition(
                                        TextPosition(offset: text.length),
                                      );
                                    },
                                  );
                                },
                              ),
                              const SizedBox(height: 20),
                              const Divider(color: AppColors.grey),
                              const SizedBox(height: 20),
                              const Text(
                                'Häufig gestellte Fragen auswählen',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black),
                              ),
                              const SizedBox(height: 24),
                              ...List.generate(
                                recommendedQuestions.length,
                                (i) => RecQuestionItem(
                                  recommendedQuestions: recommendedQuestions[i],
                                  onSelect: (q) {
                                    _textController.text = q;
                                    // Scroll to text field
                                    WidgetsBinding.instance.addPostFrameCallback((_) {
                                      final context = _textFieldKey.currentContext;
                                      if (context != null) {
                                        Scrollable.ensureVisible(
                                          context,
                                          duration: const Duration(milliseconds: 300),
                                          curve: Curves.easeOut,
                                          alignment: 0.5, // Center the text field in the viewport
                                        );
                                      }
                                    });
                                    FocusScope.of(context).requestFocus(FocusNode());
                                  },
                                ),
                              ),
                              const SizedBox(height: 20),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Unsere KI wird von mit xAI betrieben. KI-Antworten können Fehler enthalten. Eine eigenständige Prüfung der Informationen wird empfohlen. Wir können keine Haftung für Schäden oder Nachteile, die aus der Nutzung der Antworten entstehen übernehmen.',
                                    style: GoogleFonts.inter(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w400,
                                      color: Color(0xff63686E),
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 10),
                                ],
                              ),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                // if (_toolbarMounted)
                //   Positioned(
                //     top: 0,
                //     left: 0,
                //     right: 0,
                //     child: SafeArea(
                //       child: AnimatedSlide(
                //         offset: _toolbarVisible ? Offset.zero : const Offset(0, -1),
                //         duration: _animDuration,
                //         curve: Curves.easeOutCubic,
                //         child: AnimatedOpacity(
                //           opacity: _toolbarVisible ? 1 : 0,
                //           duration: _animDuration,
                //           child: Padding(
                //             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                //             child: AiToolbar(onClose: _hideToolbarWithAnimation),
                //           ),
                //         ),
                //       ),
                //     ),
                //   ),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  bottom: _isInlineInputOutOfSight ? 0 : -90,
                  left: 0,
                  right: 0,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: _isInlineInputOutOfSight ? 1.0 : 0.0,
                    child: _buildDockedChatBox(safeWidth),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
