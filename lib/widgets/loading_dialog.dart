import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoadingDialog extends StatelessWidget {
  final ValueNotifier<String>? uploadingStatus;

  const LoadingDialog({super.key, this.uploadingStatus});

  static void show({ValueNotifier<String>? uploadingStatus}) {
    if (Get.isDialogOpen == true) return;

    Get.dialog(
      LoadingDialog(uploadingStatus: uploadingStatus),
      barrierDismissible: false,
      useSafeArea: true,
    );
  }

  static void hide() {
    if (Get.isDialogOpen == true) {
      Get.back();
    }
  }

  static Future<T?> showDialog<T>({ValueNotifier<String>? uploadingStatus}) {
    return Get.context != null
        ? Navigator.of(Get.context!).push<T>(
            PageRouteBuilder(
              opaque: false,
              barrierColor: Colors.black.withOpacity(0.3),
              pageBuilder: (_, __, ___) => LoadingDialog(uploadingStatus: uploadingStatus),
              transitionDuration: Duration.zero,
            ),
          )
        : Future.value();
  }

  static void dismiss(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      elevation: 0,
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 0),
      child: SafeArea(
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CupertinoActivityIndicator(
                    radius: 12,
                    color: Colors.black,
                  ),
                  if (uploadingStatus != null) ...[
                    const SizedBox(height: 16),
                    ValueListenableBuilder<String>(
                      valueListenable: uploadingStatus!,
                      builder: (_, status, __) {
                        return Text(
                          status.isNotEmpty ? status : 'Wird hochgeladen...',
                          style: const TextStyle(color: Colors.black),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}