import 'dart:convert';
import 'dart:developer';

import 'package:dog_ai_app/modules/auth/repository/auth_repo.dart';
import 'package:dog_ai_app/modules/notifications/models/notification_model.dart';
import 'package:dog_ai_app/modules/notifications/repository/notifcation_repository.dart';
import 'package:dog_ai_app/services/notification_service.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:dog_ai_app/services/subscription_access_service.dart';
import 'package:dog_ai_app/widgets/error_banner.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationController extends GetxController {
  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  final NotificationRepository _repo = Get.find<NotificationRepository>();
  final AuthRepository _authRepo = Get.find<AuthRepository>();
  final SecureStorage _storage = SecureStorage();
  final SubscriptionAccessService _subscriptionAccessService =
      SubscriptionAccessService();
  static const String _generatingFlagKey = 'is_generating_daily_notifications';
  static const String _seenNotificationsKey = 'seen_notification_ids';
  static const String _aiAccessWarningDismissedKey =
      'ai_access_warning_dismissed';

  final RxBool isLoading = false.obs;
  final RxBool isRefresh = false.obs;
  final RxBool showAddForm = false.obs;
  final RxBool isGeneratingDailyNotifications = false.obs;
  final RxBool isAiAccessRestricted = false.obs;
  final RxBool isAiAccessWarningDismissed = false.obs;
  final RxBool isUpdatingAiReminderPush = false.obs;
  final RxBool isAiReminderPushEnabled = true.obs;
  final RxList<String> _seenNotificationIds = <String>[].obs;

  final RxnString editingNotificationId = RxnString();
  final RxString editingTitle = ''.obs;
  final RxString editingBody = ''.obs;
  final RxString editingDate = ''.obs;
  final RxString editingTime = ''.obs;
  final RxString editingFrequency = 'Täglich'.obs;
  final RxString focusField = 'title'.obs;

  @override
  void onInit() {
    super.onInit();
    _checkGeneratingStatus();
    _loadSeenNotifications();
    _loadAiAccessWarningDismissedStatus();
    _checkAiAccessRestriction();
    _loadAiReminderPushFromServer();
    getNotifications();
  }

  Future<void> _loadAiReminderPushFromServer() async {
    try {
      final result = await _authRepo.getUser();
      result.fold(
        (failure) {},
        (user) => isAiReminderPushEnabled.value = user.isAiNotificationEnabled,
      );
    } catch (e) {
      log(
        '[NotificationController] Error loading AI reminder push from server: $e',
      );
    }
  }

  Future<void> _checkAiAccessRestriction() async {
    final isRestricted = await _subscriptionAccessService
        .isAiAccessRestricted();
    isAiAccessRestricted.value = isRestricted;
  }

  Future<void> _loadAiAccessWarningDismissedStatus() async {
    final prefs = await SharedPreferences.getInstance();
    isAiAccessWarningDismissed.value =
        prefs.getBool(_aiAccessWarningDismissedKey) ?? false;
  }

  void dismissAiAccessWarning() async {
    isAiAccessWarningDismissed.value = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_aiAccessWarningDismissedKey, true);
  }

  /// Load seen notification IDs from SharedPreferences
  Future<void> _loadSeenNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final seenIdsJson = prefs.getString(_seenNotificationsKey);
      if (seenIdsJson != null) {
        final List<dynamic> seenIdsList = jsonDecode(seenIdsJson);
        _seenNotificationIds.assignAll(
          seenIdsList.map((e) => e.toString()).toList(),
        );
        log(
          '[NotificationController] Loaded ${_seenNotificationIds.length} seen notification IDs',
        );
      }
    } catch (e) {
      log('[NotificationController] Error loading seen notifications: $e');
    }
  }

  /// Save seen notification IDs to SharedPreferences
  Future<void> _saveSeenNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Remove duplicates before saving
      final seenIdsList = _seenNotificationIds.toSet().toList();
      await prefs.setString(_seenNotificationsKey, jsonEncode(seenIdsList));
      log(
        '[NotificationController] Saved ${seenIdsList.length} seen notification IDs',
      );
    } catch (e) {
      log('[NotificationController] Error saving seen notifications: $e');
    }
  }

  /// Mark all current notifications as seen
  Future<void> markAllNotificationsAsSeen() async {
    final currentIds = notifications
        .where((n) => n.id != null && n.id!.isNotEmpty)
        .map((n) => n.id!)
        .toList();

    if (currentIds.isNotEmpty) {
      // Add only new IDs that aren't already in the list
      final newIds = currentIds
          .where((id) => !_seenNotificationIds.contains(id))
          .toList();
      if (newIds.isNotEmpty) {
        _seenNotificationIds.addAll(newIds);
        await _saveSeenNotifications();
        log(
          '[NotificationController] Marked ${newIds.length} notifications as seen',
        );
      }
    }
  }

  /// Get count of unseen AI recommendation notifications
  /// These are notifications that:
  /// - Are AI recommendations (notificationType is healthRecommendation)
  /// - Are not important (isImportant = false)
  /// - Have no schedule (scheduledFor == null)
  /// - Have not been seen yet
  int get unseenAiRecommendationCount {
    // Access reactive variables to ensure Obx tracks them
    final seenIds = _seenNotificationIds
        .toSet(); // Convert to Set for efficient lookup
    final notifs = notifications;

    return notifs.where((n) {
      // Must be AI recommendation
      if (n.notificationType != NotificationType.aiNotification) return false;

      // Must not be important
      if (n.isImportant) return false;

      // Must not be scheduled
      if (n.scheduledFor != null) return false;

      // Must not have been seen
      if (n.id == null || n.id!.isEmpty) return false;
      if (seenIds.contains(n.id)) return false;

      return true;
    }).length;
  }

  Future<void> _checkGeneratingStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final isGenerating = prefs.getBool(_generatingFlagKey) ?? false;
    if (isGenerating) {
      isGeneratingDailyNotifications.value = true;
    }
  }

  Future<void> getNotifications({bool isFromRefresh = false}) async {
    log('[NotificationController] Fetching notifications...');
    isLoading.value = true;
    if (isFromRefresh) isRefresh.value = true;
    // Check restriction status when fetching notifications
    await _checkAiAccessRestriction();
    final result = await _repo.getNotifications();
    await Future.delayed(Duration(seconds: 3));
    isLoading.value = false;
    if (isFromRefresh) isRefresh.value = false;

    result.fold((failure) => ErrorBanner.show(message: failure.message), (
      list,
    ) {
      notifications.assignAll(list);
      notifications.refresh();
      log(
        '[NotificationController] Successfully loaded ${list.length} notification(s)',
      );
      log(
        '[NotificationController] Unseen AI recommendations: $unseenAiRecommendationCount',
      );
    });
  }

  Future<void> toggleImportance(String id, bool makeImportant) async {
    log(
      '[NotificationController] Setting importance → $makeImportant for ID: $id',
    );
    final result = await _repo.updateNotification(id, makeImportant);

    result.fold((f) => ErrorBanner.show(message: f.message), (_) {
      final index = notifications.indexWhere((e) => e.id == id);
      if (index != -1) {
        notifications[index].isImportant = makeImportant;
        notifications.refresh();
        log('[NotificationController] Importance updated to $makeImportant');
      }
    });
  }

  Future<bool> updateNotificationSchedule(
    String notificationId,
    Map<String, dynamic> scheduleData,
  ) async {
    final result = await _repo.updateSchedule(notificationId, scheduleData);
    return result.fold(
      (f) {
        ErrorBanner.show(message: "Zeitplan konnte nicht aktualisiert werden");
        return false;
      },
      (responseData) {
        // Update local notification state from API response instead of refetching
        // This ensures scheduled notifications (status: pending) remain visible
        // even though they won't be returned by /notification/sent endpoint
        if (responseData is Map<String, dynamic>) {
          try {
            final updatedNotification = NotificationModel.fromJson(
              responseData,
            );
            final index = notifications.indexWhere(
              (n) => n.id == notificationId,
            );
            if (index != -1) {
              notifications[index] = updatedNotification;
              notifications.refresh();
              log(
                '[NotificationController] Updated notification locally from schedule response',
              );
            } else {
              // If notification not found locally, add it (in case it was filtered out)
              notifications.add(updatedNotification);
              notifications.refresh();
              log(
                '[NotificationController] Added notification to local state (was missing)',
              );
            }
          } catch (e) {
            log(
              '[NotificationController] Error parsing updated notification: $e',
            );
            // Fallback to refetching if parsing fails
            getNotifications();
          }
        } else {
          // If response doesn't contain notification data, refetch
          getNotifications();
        }
        return true;
      },
    );
  }

  Future<void> addCustomNotification(
    String title,
    String body,
    String petId, {
    int? year,
    int? month,
    int? day,
    int? hour,
    int? minute,
    String? repeat,
  }) async {
    final userId = await _storage.readUserId();
    if (userId == null) {
      ErrorBanner.show(message: 'Benutzer nicht gefunden');
      return;
    }

    final y = year ?? DateTime.now().year;
    final mo = month ?? DateTime.now().month;
    final d = day ?? DateTime.now().day;
    final h = hour ?? DateTime.now().hour;
    final mi = minute ?? 0;
    // Build the ISO string directly so the exact selected date/time is sent
    // as-is to the API without any local timezone conversion.
    final scheduledForStr =
        '${y.toString().padLeft(4, '0')}-${mo.toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}T${h.toString().padLeft(2, '0')}:${mi.toString().padLeft(2, '0')}:00.000Z';
    final localDateTime = DateTime(y, mo, d, h, mi);

    log(
      '[NotificationController] Creating manual notification (important by default)',
    );
    final createResult = await _repo.addCustomNotification(
      title,
      body,
      petId,
      userId,
      scheduledFor: scheduledForStr,
    );

    await createResult.fold(
      (failure) async {
        ErrorBanner.show(message: failure.message);
      },
      (notificationId) async {
        // Set importance first
        await toggleImportance(notificationId, true);

        // If schedule data is provided and it is recurring, set the schedule
        if (year != null &&
            month != null &&
            day != null &&
            hour != null &&
            repeat != null &&
            repeat != 'Nie') {
          final yearStr = year.toString();
          final monthStr = month.toString().padLeft(2, '0');
          final dayStr = day.toString().padLeft(2, '0');

          final repeatType = switch (repeat) {
            'Täglich' => 'daily',
            'An Wochentagen' => 'daily',
            'An Wochenenden' => 'weekly',
            'Wöchentlich' => 'weekly',
            'Alle 2 Wochen' => 'weekly',
            'Monatlich' => 'monthly',
            'Alle 3 Monate' => 'monthly',
            'Alle 6 Monate' => 'monthly',
            'Jährlich' => 'annually', // API expects 'annually', not 'yearly'
            _ => 'daily',
          };

          // API only supports: "daily", "weekly", "annually", "monthly"
          String frequency;

          // Send local hour/minute for frequencyDetails
          final localHour = localDateTime.hour;
          final localHourStr = localHour.toString().padLeft(2, '0');
          final localMinute = localDateTime.minute;
          final localMinuteStr = localMinute.toString().padLeft(2, '0');

          Map<String, dynamic> frequencyDetails = {
            'time': '$localHourStr:$localMinuteStr',
          };

          switch (repeatType) {
            case 'daily':
              frequency = 'daily';
              break;
            case 'annually':
              frequency = 'annually';
              frequencyDetails['date'] = '$monthStr-$dayStr'; // MM-DD format
              break;
            case 'weekly':
              frequency = 'weekly';
              final date = DateTime(year, month, day);
              final dayOfWeek = (date.weekday - 1) % 7; // Convert 1-7 to 0-6
              frequencyDetails['dayOfWeek'] = dayOfWeek;
              break;
            case 'monthly':
              frequency = 'monthly';
              frequencyDetails['dayOfMonth'] = day;
              break;
            default:
              frequency = 'daily';
              break;
          }

          final scheduleData = {
            "frequency": frequency,
            "frequencyDetails": frequencyDetails,
            "is_enabled": true,
          };
          final scheduleResult = await _repo.updateSchedule(
            notificationId,
            scheduleData,
          );

          await scheduleResult.fold(
            (f) async {
              log(
                '[NotificationController] Failed to set schedule: ${f.message}',
              );
              ErrorBanner.show(
                message:
                    'Benachrichtigung erstellt, aber Zeitplan konnte nicht gesetzt werden',
              );
              // Still refetch to get the notification we just created
              await getNotifications();
            },
            (responseData) async {
              log('[NotificationController] Schedule set successfully');
              if (responseData is Map<String, dynamic>) {
                try {
                  final updatedNotification = NotificationModel.fromJson(
                    responseData,
                  );
                  final index = notifications.indexWhere(
                    (n) => n.id == notificationId,
                  );
                  if (index != -1) {
                    notifications[index] = updatedNotification;
                    notifications.refresh();
                    log(
                      '[NotificationController] Updated notification locally from schedule response',
                    );
                  } else {
                    notifications.add(updatedNotification);
                    notifications.refresh();
                    log(
                      '[NotificationController] Added notification to local state',
                    );
                  }
                } catch (e) {
                  log(
                    '[NotificationController] Error parsing updated notification: $e',
                  );
                  await getNotifications();
                }
              } else {
                await getNotifications();
              }
            },
          );
        } else {
          log(
            '[NotificationController] Non-recurring notification or no schedule details provided - reloading',
          );
          await getNotifications();
        }

        showAddForm.value = false;
      },
    );
  }

  Future<void> deleteNotification(String id) async {
    log('[NotificationController] Deleting notification: $id');
    final result = await _repo.deleteNotification(id);
    result.fold((f) => ErrorBanner.show(message: f.message), (_) {
      notifications.removeWhere((n) => n.id == id);
      notifications.refresh();
    });
  }

  Future<void> setGeneratingDailyNotifications(bool value) async {
    isGeneratingDailyNotifications.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_generatingFlagKey, value);
  }

  Future<void> syncPermissionWithServer() async {
    final notifService = NotificationService();
    final granted = await notifService.isPermissionGranted();
    if (!granted && isAiReminderPushEnabled.value) {
      await toggleAiReminderPush(false);
    }
  }

  Future<void> forceEnableNotifications() async {
    await toggleAiReminderPush(true);
  }

  Future<void> toggleAiReminderPush(bool value) async {
    if (isUpdatingAiReminderPush.value) return;

    if (value) {
      final notifService = NotificationService();
      bool granted = await notifService.isPermissionGranted();
      if (!granted) {
        granted = await notifService.requestPermissions();
        if (!granted) {
          ErrorBanner.show(
            message:
                'Benachrichtigungsberechtigung ist erforderlich. Bitte aktiviere sie in den Einstellungen.',
            retryLabel: 'EINSTELLUNGEN',
            onRetry: () => notifService.openSettings(),
          );
          isAiReminderPushEnabled.value = false;
          isAiReminderPushEnabled.refresh();
          return;
        }
      }
    }

    isAiReminderPushEnabled.value = value;
    isUpdatingAiReminderPush.value = true;
    log(
      '[NotificationController] AI reminder push toggled to: $value — persisting to server...',
    );
    final result = await _authRepo.updateAiNotificationEnabled(value);
    result.fold(
      (failure) {
        isAiReminderPushEnabled.value = !value;
        ErrorBanner.show(
          message:
              'Benachrichtigungseinstellung konnte nicht gespeichert werden.',
        );
      },
      (_) {
        log(
          '[NotificationController] AI reminder push persisted to server: $value',
        );
      },
    );
    isUpdatingAiReminderPush.value = false;
  }

  void startEditing(
    NotificationModel notification, {
    String focus = 'title',
    String initialDate = '',
    String initialTime = '',
    String initialFrequency = 'Täglich',
  }) {
    editingNotificationId.value = notification.id;
    editingTitle.value = notification.title ?? '';
    editingBody.value = notification.body ?? '';
    editingDate.value = initialDate;
    editingTime.value = initialTime;
    editingFrequency.value = initialFrequency;
    focusField.value = focus;
  }

  Future<void> saveCurrentEdit() async {
    final id = editingNotificationId.value;
    if (id == null) return;

    final title = editingTitle.value.trim();
    final body = editingBody.value.trim();
    final dateStr = editingDate.value.trim();
    final timeStr = editingTime.value.trim();
    final freqStr = editingFrequency.value.trim();

    // Check if anything actually changed
    NotificationModel? original;
    for (var n in notifications) {
      if (n.id == id) {
        original = n;
        break;
      }
    }

    if (original != null && original.title == title && original.body == body) {
      log('[NotificationController] No changes detected, exiting edit mode.');
      editingNotificationId.value = null;
      return;
    }

    // Parse date and time if provided
    int? parsedHour;
    int? parsedMinute;
    int? parsedDay;
    int? parsedMonth;
    int? parsedYear;
    String parsedFrequency = 'daily';
    DateTime? updatedScheduledFor;

    if (timeStr.isNotEmpty) {
      final timeMatch = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(timeStr);
      if (timeMatch != null) {
        parsedHour = int.tryParse(timeMatch.group(1)!);
        parsedMinute = int.tryParse(timeMatch.group(2)!);
      }
    }

    if (dateStr.isNotEmpty) {
      final dateMatch = RegExp(
        r'(\d{1,2})\.(\d{1,2})\.(\d{2,4})',
      ).firstMatch(dateStr);
      if (dateMatch != null) {
        parsedDay = int.tryParse(dateMatch.group(1)!);
        parsedMonth = int.tryParse(dateMatch.group(2)!);
        parsedYear = int.tryParse(dateMatch.group(3)!);
        if (parsedYear != null && parsedYear < 100) {
          parsedYear += 2000;
        }
      }
    }

    if (parsedHour != null) {
      final now = DateTime.now();
      final localDateTime = DateTime(
        parsedYear ?? now.year,
        parsedMonth ?? now.month,
        parsedDay ?? now.day,
        parsedHour,
        parsedMinute ?? 0,
      );
      updatedScheduledFor = localDateTime;
    }

    // Build scheduledFor string directly to avoid local timezone conversion
    String? scheduledForStr;
    if (updatedScheduledFor != null) {
      final dt = updatedScheduledFor!;
      scheduledForStr =
          '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}T${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}:00.000Z';
    }

    isLoading.value = true;
    final result = await _repo.updateNotificationContent(
      id,
      title: title,
      body: body,
      scheduledFor: scheduledForStr,
    );

    // Update schedule if date/time/frequency are provided
    if (dateStr.isNotEmpty || timeStr.isNotEmpty) {
      final lowerFreq = freqStr.toLowerCase();
      if (lowerFreq.contains('täglich'))
        parsedFrequency = 'daily';
      else if (lowerFreq.contains('wöchentlich'))
        parsedFrequency = 'weekly';
      else if (lowerFreq.contains('monatlich'))
        parsedFrequency = 'monthly';
      else if (lowerFreq.contains('jährlich'))
        parsedFrequency = 'annually';
      else if (lowerFreq.contains('einmalig') ||
          lowerFreq.contains('nie') ||
          lowerFreq.contains('wichtig'))
        parsedFrequency = 'Nie';

      if (updatedScheduledFor != null) {
        String freq = parsedFrequency;
        if (freq != 'Nie') {
          Map<String, dynamic> frequencyDetails = {
            'time': '${updatedScheduledFor.hour.toString().padLeft(2, '0')}:00',
          };
          if (freq == 'annually') {
            frequencyDetails['date'] =
                '${(parsedMonth ?? DateTime.now().month).toString().padLeft(2, '0')}-${(parsedDay ?? DateTime.now().day).toString().padLeft(2, '0')}';
          } else if (freq == 'weekly') {
            frequencyDetails['dayOfWeek'] =
                (updatedScheduledFor.toLocal().weekday - 1) % 7;
          } else if (freq == 'monthly') {
            frequencyDetails['dayOfMonth'] = parsedDay ?? DateTime.now().day;
          }

          final scheduleData = {
            "frequency": freq,
            "frequencyDetails": frequencyDetails,
            "is_enabled": true,
          };
          await _repo.updateSchedule(id, scheduleData);
        }
      }
    }

    isLoading.value = false;

    result.fold((failure) => ErrorBanner.show(message: failure.message), (_) {
      // Update locally
      final index = notifications.indexWhere((n) => n.id == id);
      if (index != -1) {
        notifications[index] = NotificationModel(
          id: notifications[index].id,
          userId: notifications[index].userId,
          petId: notifications[index].petId,
          notificationType: notifications[index].notificationType,
          title: title,
          body: body,
          scheduledFor:
              updatedScheduledFor ?? notifications[index].scheduledFor,
          status: notifications[index].status,
          retryCount: notifications[index].retryCount,
          maxRetries: notifications[index].maxRetries,
          errorMessage: notifications[index].errorMessage,
          sentAt: notifications[index].sentAt,
          createdAt: notifications[index].createdAt,
          updatedAt: DateTime.now(),
          isImportant: notifications[index].isImportant,
          payload: notifications[index].payload,
        );
        notifications.refresh();
        log(
          '[NotificationController] Notification content and schedule updated locally',
        );
      }
      editingNotificationId.value = null;

      // Re-fetch to ensure all fields like scheduledFor are accurate
      getNotifications();
    });
  }
}
