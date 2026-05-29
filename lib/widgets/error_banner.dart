import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:dog_ai_app/utils/app_assets.dart';

class ErrorBanner {
  static OverlayEntry? _entry;

  static void hide() {
    _entry?.remove();
    _entry = null;
  }

  static void show({
    required String message,
    VoidCallback? onRetry,
    Duration duration = const Duration(seconds: 5),
    bool showRetry = true,
    String retryLabel = 'WIEDERHOLEN',
  }) {
    hide();

    final context = Get.context;
    if (context == null || !context.mounted) return;

    final overlay = Navigator.of(context).overlay!;
    final topPadding = MediaQuery.of(context).padding.top;

    _entry = OverlayEntry(
      builder: (_) => AnimatedPositioned(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        top: _entry == null ? -100 : topPadding + 12,
        left: 16,
        right: 16,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(AppAssets.doglogotext, height: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    message,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (showRetry && onRetry != null) ...[
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: () {
                      hide();
                      onRetry();
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.black,
                      side: const BorderSide(color: Colors.black, width: 2),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      minimumSize: const Size(0, 0),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      retryLabel,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    overlay.insert(_entry!);

    Future.delayed(const Duration(milliseconds: 100), () {
      _entry?.markNeedsBuild();
    });

    Future.delayed(duration, hide);
  }
}