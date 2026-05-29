import 'package:dog_ai_app/services/notification_service.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsController extends GetxController {
  final RxBool pauseAllNotifications = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    pauseAllNotifications.value = prefs.getBool('pause_all_notifications') ?? false;
  }

  Future<void> togglePauseAll(bool value) async {
    pauseAllNotifications.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('pause_all_notifications', value);

    try {
      if (Get.isRegistered<NotificationService>()) {
        final notifService = Get.find<NotificationService>();
        await notifService.updateIOSPresentationOptions(!value);
      }
    } catch (e) {
      // NotificationService not yet registered or error updating options
    }
  }
}
