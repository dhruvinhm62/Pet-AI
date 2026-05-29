import 'package:dog_ai_app/modules/chat/controller/old_chats_controller.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/widgets/loading_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:markdown/markdown.dart' as md;

class OldChatsScreen extends StatelessWidget {
  const OldChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final OldChatsController controller = Get.put(OldChatsController());

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SafeArea(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Transform.translate(
                              offset: const Offset(-4, 0),
                              child: SvgPicture.asset(
                                AppAssets.doglogotext,
                                height: 45,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          InkWell(
                            onTap: Get.back,
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.grey2,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_back,
                                size: 18,
                                color: AppColors.black,
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          Text(
                            'Alte Chats',
                            style: GoogleFonts.inter(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: AppColors.black,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),
                Expanded(
                  child: Obx(() {
                    final groupedMessages = controller.getGroupedMessages();

                    if (controller.isLoading.value) {
                      return const SizedBox.shrink();
                    }

                    if (groupedMessages.isEmpty) {
                      return const Center(
                        child: Text(
                          'Keine Chat-Nachrichten gefunden',
                          style: TextStyle(color: Colors.black54, fontSize: 16),
                        ),
                      );
                    }
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: groupedMessages.entries.map((entry) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Expanded(child: SizedBox()),
                                  Text(
                                    entry.key,
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              const Divider(color: AppColors.grey),
                              const SizedBox(height: 12),
                              for (int i = 0; i < entry.value.length; i++) ...[
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 34,
                                      height: 34,
                                      margin: const EdgeInsets.only(right: 10),
                                      child: SvgPicture.asset(
                                        i % 2 == 0
                                            ? AppAssets.dogProfileSvg
                                            : AppAssets.blackdogsvg,
                                        width: 34,
                                        height: 34,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: _buildMarkdownMessage(
                                          entry.value[i].message,
                                        ),
                                        // child: Text(
                                        //   entry.value[i].message,
                                        //   style: GoogleFonts.inter(
                                        //     fontSize: 14,
                                        //     fontWeight: FontWeight.w400,
                                        //     color: AppColors.black,
                                        //   ),
                                        // ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                              ],
                              const SizedBox(height: 18),
                            ],
                          );
                        }).toList(),
                      ),
                    );
                  }),
                ),
              ],
            ),
            Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: LoadingDialog());
              }
              return const SizedBox.shrink();
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildMarkdownMessage(String text) {

    return MarkdownBody(
      data: text,
      selectable: true,
      softLineBreak: true,
      extensionSet: md.ExtensionSet.gitHubFlavored,
      styleSheet: MarkdownStyleSheet(
        blockSpacing: 12.0,
        pPadding: const EdgeInsets.only(bottom: 8),
        listBulletPadding: const EdgeInsets.only(bottom: 4),
        p: const TextStyle(
          color: Colors.black87,
          fontSize: 16,
          fontWeight: FontWeight.w400,
          height: 1.5,
        ),
        h1: const TextStyle(
          color: Colors.black87,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          height: 1.3,
        ),
        h2: const TextStyle(
          color: Colors.black87,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          height: 1.3,
        ),
        h3: const TextStyle(
          color: Colors.black87,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          height: 1.35,
        ),
        blockquote: const TextStyle(
          color: Color(0xff53585E),
          fontSize: 15,
          fontStyle: FontStyle.italic,
          height: 1.5,
        ),
        listBullet: const TextStyle(
          color: Colors.black87,
          fontSize: 16,
          fontWeight: FontWeight.w400,
          height: 1.5,
        ),
        code: const TextStyle(
          fontSize: 13,
          fontFamily: 'monospace',
          color: Colors.black87,
        ),
        codeblockDecoration: BoxDecoration(
          color: const Color(0xffF2F4F6),
          borderRadius: BorderRadius.circular(10),
        ),
        codeblockPadding: const EdgeInsets.all(12),
      ),
    );
  }
}
