import 'dart:developer';

import 'package:dog_ai_app/modules/auth/repository/auth_repo.dart';
import 'package:dog_ai_app/modules/notifications/repository/notifcation_repository.dart';
import 'package:dog_ai_app/modules/pet_profile/models/article_model.dart';
import 'package:dog_ai_app/modules/pet_profile/models/pet_model.dart';
import 'package:dog_ai_app/services/api_service.dart';
import 'package:dog_ai_app/services/notification_service.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:dog_ai_app/widgets/error_banner.dart';
import 'package:dog_ai_app/widgets/pregnancy_share_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class PetPregnancyController extends GetxController {
  final RxBool isPregnancyUpdatesEnabled = true.obs;
  final _notifService = NotificationService();
  final _secureStorage = SecureStorage();
  final _notifRepo = NotificationRepositoryImpl();
  late final AuthRepository _authRepo;

  @override
  void onInit() {
    super.onInit();
    _authRepo = AuthRepository(ApiService());
    loadSettings();
  }

  Future<void> loadSettings() async {
    final user = await _secureStorage.readUser();
    if (user != null) {
      isPregnancyUpdatesEnabled.value = user.isPregnancyNotificationEnabled;
    } else {
      final granted = await _notifService.isPermissionGranted();
      isPregnancyUpdatesEnabled.value = granted;
    }
  }

  Future<void> toggleUpdates(PetModel pet, bool value) async {
    if (value) {
      bool granted = await _notifService.isPermissionGranted();
      if (!granted) {
        granted = await _notifService.requestPermissions();
        if (!granted) {
          ErrorBanner.show(
            message: 'Benachrichtigungsberechtigung ist erforderlich. Bitte aktiviere sie in den Einstellungen.',
            retryLabel: 'EINSTELLUNGEN',
            onRetry: () => _notifService.openSettings(),
          );
          isPregnancyUpdatesEnabled.value = false;
          isPregnancyUpdatesEnabled.refresh();
          return;
        }
      }
    }

    isPregnancyUpdatesEnabled.value = value;
    final user = await _secureStorage.readUser();

    if (user != null) {
      user.isPregnancyNotificationEnabled = value;
      await _secureStorage.writeUser(user);
    }

    final result = await _authRepo.updatePregnancyNotificationEnabled(value);

    result.fold(
      (failure) {
        log('[PetPregnancyController] Failed to toggle pregnancy notifications: ${failure.message}');
      },
      (success) async {
        log('[PetPregnancyController] Successfully toggled pregnancy notifications on server to $value');
        if (value) {
          print('==!pet.pragnanacyNotificationGenerated===${!pet.pragnanacyNotificationGenerated}');
          if (!pet.pragnanacyNotificationGenerated) {
            await generatePregnancyMilestones(pet);
          }
        } else {
          print('==!pet.else===${!pet.pragnanacyNotificationGenerated}');

          await _notifRepo.deletePregnancyNotifications(pet.petId);
        }
      },
    );
  }

  void updatePermissionStatus(bool granted) {
    isPregnancyUpdatesEnabled.value = granted;
    isPregnancyUpdatesEnabled.refresh();
  }

  Future<void> generatePregnancyMilestones(PetModel pet) async {
    final startDate = parsePregnancyDate(pet.pregnancyStartDate);
    if (startDate == null) return;

    final userId = await _secureStorage.readUserId() ?? '';

    debugPrint('--- GENERATING ALL 9 PREGNANCY NOTIFICATIONS FOR ${pet.name} ---');
    debugPrint('Start Date: $startDate');

    for (int i = 0; i < 9; i++) {
      final weekNumber = 9 - i;
      final day = (weekNumber - 1) * 7;
      final title = weekNumber == 9 ? 'Geburtstermin 🐾' : '$weekNumber. Woche';
      
      final body = articles[i];

      final milestoneDate = DateTime(
        startDate.year,
        startDate.month,
        startDate.day,
        10,
        0,
      ).add(Duration(days: day));

      debugPrint('Creating notification for $title (Day $day): $milestoneDate');
      print('Creating notification for $title (Day $day): $milestoneDate');
      log('Creating notification for $title (Day $day): $milestoneDate');

      await _notifRepo.addCustomNotification(
        title,
        body,
        pet.petId,
        userId,
        notificationType: 'pregnancy_week',
        scheduledFor: '${milestoneDate.toIso8601String()}Z',
      );
    }
    debugPrint('------------------------------------------------------------');
  }

  DateTime? parsePregnancyDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return null;
    try {
      if (dateStr.contains('/')) {
        final p = dateStr.split('/');
        return DateTime(int.parse(p[2]), int.parse(p[0]), int.parse(p[1]));
      }
      return DateTime.parse(dateStr.split('T').first);
    } catch (_) {
      return null;
    }
  }

  String calculateDueDateRange(PetModel pet) {
    final start = parsePregnancyDate(pet.pregnancyStartDate);
    if (start == null) return 'Unbekannt';
    final dueStart = start.add(const Duration(days: 57));
    final dueEnd = start.add(const Duration(days: 63));
    return '${DateFormat('d MMM', 'de').format(dueStart)}–${DateFormat('d MMM yyyy', 'de').format(dueEnd)}';
  }

  void sharePregnancyCard(PetModel pet) {
    final dueDateRange = calculateDueDateRange(pet);
    Get.to(() => PetPregnancyShareScreen(pet: pet, dueDateRange: dueDateRange));
  }
}
