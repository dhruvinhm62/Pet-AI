import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:dog_ai_app/modules/notifications/models/notification_model.dart';
import 'package:dog_ai_app/modules/pet_profile/repository/pet_repo.dart';
import 'package:dog_ai_app/services/api_service.dart';
import 'package:dog_ai_app/utils/api_endpoints.dart';
import 'package:dog_ai_app/utils/methods.dart';

abstract class NotificationRepository {
  Future<Either<ApiFailure, List<NotificationModel>>> getNotifications();
  Future<Either<ApiFailure, String>> addCustomNotification(
    String title,
    String body,
    String petId,
    String userId, {
    String? notificationType,
    String? scheduledFor,
  });
  Future<Either<ApiFailure, bool>> updateNotification(
    String notificationId,
    bool value,
  );
  Future<Either<ApiFailure, bool>> deleteNotification(String notificationId);
  Future<Either<ApiFailure, bool>> deletePregnancyNotifications(String petId);
  Future<Either<ApiFailure, bool>> generateDailyNotifications();
  Future<Either<ApiFailure, dynamic>> updateSchedule(
    String notificationId,
    Map<String, dynamic> scheduleData,
  );
  Future<Either<ApiFailure, bool>> updateNotificationContent(
    String notificationId, {
    String? title,
    String? body,
    String? scheduledFor,
  });
}

class NotificationRepositoryImpl implements NotificationRepository {
  final ApiService _apiService = ApiService();

  @override
  Future<Either<ApiFailure, List<NotificationModel>>> getNotifications() async {
    try {
      BaseDeviceInfo device = await Methods.getDeviceInfo();
      final String? deviceId = device.data['identifierForVendor'];

      log(
        '[NotificationRepositoryImpl] Fetching ALL notifications with pagination...',
      );

      // Use a Map to deduplicate by ID during pagination (prevents duplicates across pages)
      final Map<String, NotificationModel> uniqueNotifications = {};
      int offset = 0;
      const int limit = 100;

      while (true) {
        final response = await _apiService.dio.get(
          ApiEndpoints.notification,
          queryParameters: {
            'limit': limit.toString(),
            'offset': offset.toString(),
          },
          options: Options(headers: {'X-Device-ID': deviceId}),
        );
        log('[NotificationRepositoryImpl] Response: ${response.data}');
        if (response.statusCode != 200) {
          log(
            '[NotificationRepositoryImpl] Failed at offset $offset, status: ${response.statusCode}',
          );
          break;
        }

        final List<dynamic> batch = response.data['data'] ?? [];
        if (batch.isEmpty) {
          log(
            '[NotificationRepositoryImpl] No more notifications at offset $offset → done',
          );
          break;
        }

        // Add to map to prevent duplicates (uses latest version if duplicate ID found)
        for (var item in batch) {
          final notification = NotificationModel.fromJson(
            item as Map<String, dynamic>,
          );
          if (notification.id != null && notification.id!.isNotEmpty) {
            uniqueNotifications[notification.id!] = notification;
          } else {
            log(
              '[NotificationRepositoryImpl] Warning: Notification without ID found, skipping',
            );
          }
        }

        log(
          '[NotificationRepositoryImpl] Loaded ${batch.length} notifications (unique so far: ${uniqueNotifications.length})',
        );

        if (batch.length < limit) {
          break;
        }

        offset += limit;
      }

      final allNotifications = uniqueNotifications.values.toList();
      log(
        '[NotificationRepositoryImpl] Successfully loaded ${allNotifications.length} unique notification(s) in total',
      );
      return Right(allNotifications);
    } on DioException catch (e) {
      final serverMsg = e.response?.data['message'];
      final errMsg =
          serverMsg != null &&
              serverMsg is String &&
              serverMsg.trim().isNotEmpty
          ? serverMsg
          : 'Netzwerkfehler. Bitte überprüfen Sie Ihre Internetverbindung und versuchen Sie es erneut.';
      log(
        '[NotificationRepositoryImpl] DioException in getNotifications: $errMsg',
      );
      return Left(ApiFailure(errMsg));
    } catch (e, s) {
      log(
        '[NotificationRepositoryImpl] Unexpected error in getNotifications: $e\n$s',
      );
      return Left(ApiFailure('Unerwarteter Fehler: $e'));
    }
  }

  @override
  Future<Either<ApiFailure, bool>> updateNotification(
    String notificationId,
    bool value,
  ) async {
    try {
      BaseDeviceInfo device = await Methods.getDeviceInfo();
      log(
        '[NotificationRepositoryImpl] Updating notification $notificationId to important: $value',
      );
      final response = await _apiService.dio.put(
        ApiEndpoints.notificationImportant(notificationId),
        data: {'is_important': value},
        options: Options(headers: {'Content-Type': 'application/json'}),
      );
      if (response.statusCode == 200) {
        log('[NotificationRepositoryImpl] Notification updated successfully');
        return Right(true);
      }
      log(
        '[NotificationRepositoryImpl] Failed to update notification, status: ${response.statusCode}',
      );
      return Left(
        ApiFailure(
          'Fehler beim Aktualisieren der Benachrichtigung. Versuchen Sie es bitte später erneut.',
        ),
      );
    } on DioException catch (e) {
      final serverMsg = e.response?.data['message'];
      final errMsg =
          serverMsg != null &&
              serverMsg is String &&
              serverMsg.trim().isNotEmpty
          ? serverMsg
          : 'Beim Aktualisieren ist ein Netzwerkproblem aufgetreten. Bitte Verbindung prüfen und erneut versuchen.';
      log(
        '[NotificationRepositoryImpl] DioException in updateNotification: $errMsg',
      );
      return Left(ApiFailure(errMsg));
    } catch (e) {
      log(
        '[NotificationRepositoryImpl] Unexpected error in updateNotification: $e',
      );
      return Left(ApiFailure('Unbekannter Fehler beim Aktualisieren: $e'));
    }
  }

  @override
  Future<Either<ApiFailure, String>> addCustomNotification(
    String title,
    String body,
    String petId,
    String userId, {
    String? scheduledFor,

    String? notificationType,
  }) async {
    try {
      final data = {
        "user_id": userId,
        "title": title,
        "body": body,
        "pet_id": petId,
      };
      if (scheduledFor != null) {
        data["scheduled_for"] = scheduledFor;
      }
      if (notificationType != null) {
        data["notification_type"] = notificationType;
      }

      final response = await _apiService.dio.post(
        ApiEndpoints.addNotification,
        data: data,
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final String newId = response.data['data']['id'] as String;
        log(
          '[NotificationRepositoryImpl] Manual notification created → ID: $newId',
        );
        return Right(newId);
      }

      return Left(ApiFailure('Failed to create notification'));
    } on DioException catch (e) {
      final errMsg =
          e.response?.data?['message'] ??
          'Network error while adding notification';
      log(
        '[NotificationRepositoryImpl] Error creating manual notification: $errMsg',
      );
      return Left(ApiFailure(errMsg));
    } catch (e) {
      log('[NotificationRepositoryImpl] Unexpected error: $e');
      return Left(ApiFailure('Unexpected error'));
    }
  }

  @override
  Future<Either<ApiFailure, bool>> deleteNotification(
    String notificationId,
  ) async {
    try {
      BaseDeviceInfo device = await Methods.getDeviceInfo();
      log('[NotificationRepositoryImpl] Deleting notification $notificationId');
      final response = await _apiService.dio.delete(
        ApiEndpoints.deleteNotification(notificationId),
        options: Options(
          headers: {'X-Device-ID': device.data['identifierForVendor']},
        ),
      );
      if (response.statusCode == 200) {
        log('[NotificationRepositoryImpl] Notification deleted successfully');
        return Right(true);
      }
      log(
        '[NotificationRepositoryImpl] Failed to delete notification, status: ${response.statusCode}',
      );
      return Left(ApiFailure('Fehler beim Löschen der Benachrichtigung.'));
    } on DioException catch (e) {
      final serverMsg = e.response?.data['message'];
      final errMsg =
          serverMsg != null &&
              serverMsg is String &&
              serverMsg.trim().isNotEmpty
          ? serverMsg
          : 'Netzwerkfehler beim Löschen. Bitte versuchen Sie es erneut.';
      log(
        '[NotificationRepositoryImpl] DioException in deleteNotification: $errMsg',
      );
      return Left(ApiFailure(errMsg));
    } catch (e) {
      log(
        '[NotificationRepositoryImpl] Unexpected error in deleteNotification: $e',
      );
      return Left(ApiFailure('Unerwarteter Fehler beim Löschen: $e'));
    }
  }

  @override
  Future<Either<ApiFailure, bool>> deletePregnancyNotifications(
    String petId,
  ) async {
    try {
      log(
        '[NotificationRepositoryImpl] Deleting all pregnancy notifications for pet $petId',
      );
      final eitherNotifs = await getNotifications();
      return eitherNotifs.fold((failure) => Left(failure), (notifs) async {
        final pregnancyNotifs = notifs
            .where(
              (n) =>
                  n.petId == petId &&
                  n.notificationType == NotificationType.pregnancyWeek,
            )
            .toList();

        log(
          '[NotificationRepositoryImpl] Found ${pregnancyNotifs.length} pregnancy notifications to delete',
        );
        bool allSuccess = true;
        for (var notif in pregnancyNotifs) {
          if (notif.id != null) {
            final result = await deleteNotification(notif.id!);
            if (result.isLeft()) {
              allSuccess = false;
            }
          }
        }
        return Right(allSuccess);
      });
    } catch (e) {
      log(
        '[NotificationRepositoryImpl] Unexpected error in deletePregnancyNotifications: $e',
      );
      return Left(
        ApiFailure('Fehler beim Löschen der Trächtigkeits-Benachrichtigungen.'),
      );
    }
  }

  @override
  Future<Either<ApiFailure, bool>> generateDailyNotifications() async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      BaseDeviceInfo device = await Methods.getDeviceInfo();
      log('[NotificationRepositoryImpl] Generating daily AI notifications');
      log(
        '[NotificationRepositoryImpl] Making POST request to ${ApiEndpoints.generateDaily}',
      );
      final response = await _apiService.dio.post(
        ApiEndpoints.generateDaily,
        data: {},
        options: Options(
          headers: {'Content-Type': 'application/json'},
          receiveTimeout: const Duration(seconds: 90),
          sendTimeout: const Duration(seconds: 90),
        ),
      );
      log(
        '[NotificationRepositoryImpl] Received response with status: ${response.statusCode}',
      );
      log('[NotificationRepositoryImpl] Response data: ${response.data}');
      if (response.statusCode == 200) {
        log(
          '[NotificationRepositoryImpl] Daily AI notifications generated successfully',
        );
        return Right(true);
      }
      log(
        '[NotificationRepositoryImpl] Failed to generate daily notifications, status: ${response.statusCode}',
      );
      return Left(
        ApiFailure(
          'Error generating daily notifications. Please try again later.',
        ),
      );
    } on DioException catch (e) {
      log('[NotificationRepositoryImpl] DioException type: ${e.type}');
      log('[NotificationRepositoryImpl] DioException message: ${e.message}');
      if (e.response != null) {
        log(
          '[NotificationRepositoryImpl] DioException response status: ${e.response?.statusCode}',
        );
        log(
          '[NotificationRepositoryImpl] DioException response data: ${e.response?.data}',
        );
      }
      final serverMsg = e.response?.data?['message'];
      final errMsg =
          serverMsg != null &&
              serverMsg is String &&
              serverMsg.trim().isNotEmpty
          ? serverMsg
          : 'Network error while generating. Please try again.';
      log(
        '[NotificationRepositoryImpl] DioException in generateDailyNotifications: $errMsg',
      );
      return Left(ApiFailure(errMsg));
    } catch (e, stackTrace) {
      log(
        '[NotificationRepositoryImpl] Unexpected error in generateDailyNotifications: $e',
      );
      log('[NotificationRepositoryImpl] Stack trace: $stackTrace');
      return Left(ApiFailure('Unexpected error while generating: $e'));
    }
  }

  @override
  Future<Either<ApiFailure, dynamic>> updateSchedule(
    String notificationId,
    Map<String, dynamic> scheduleData,
  ) async {
    try {
      BaseDeviceInfo device = await Methods.getDeviceInfo();
      final deviceId = device.data['identifierForVendor'] as String?;

      log(
        '[NotificationRepositoryImpl] Updating schedule for notification $notificationId',
      );
      log('[NotificationRepositoryImpl] Payload: $scheduleData');

      final response = await _apiService.dio.put(
        ApiEndpoints.notificationSchedule(notificationId),
        data: scheduleData,
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      if (response.statusCode == 200) {
        log('[NotificationRepositoryImpl] Schedule updated successfully');
        // Return the updated notification data so controller can update local state
        final updatedNotification = response.data['data'];
        if (updatedNotification != null) {
          return Right(updatedNotification);
        }
        return const Right(true);
      }

      log(
        '[NotificationRepositoryImpl] Failed to update schedule, status: ${response.statusCode}',
      );
      return Left(
        ApiFailure(
          'Zeitplan konnte nicht aktualisiert werden. Bitte später erneut versuchen.',
        ),
      );
    } on DioException catch (e) {
      final serverMsg = e.response?.data['message'];
      final errMsg = (serverMsg is String && serverMsg.trim().isNotEmpty)
          ? serverMsg
          : 'Netzwerkfehler beim Aktualisieren des Zeitplans.';
      log(
        '[NotificationRepositoryImpl] DioException in updateSchedule: $errMsg',
      );
      return Left(ApiFailure(errMsg));
    } catch (e, s) {
      log(
        '[NotificationRepositoryImpl] Unexpected error in updateSchedule: $e',
      );
      log(s.toString());
      return Left(
        ApiFailure('Unerwarteter Fehler beim Speichern des Zeitplans.'),
      );
    }
  }

  @override
  Future<Either<ApiFailure, bool>> updateNotificationContent(
    String notificationId, {
    String? title,
    String? body,
    String? scheduledFor,
  }) async {
    try {
      log(
        '[NotificationRepositoryImpl] Updating notification $notificationId content - title: $title, body: $body, scheduledFor: $scheduledFor',
      );

      final payload = {
        if (title != null) 'title': title,
        if (body != null) 'body': body,
        if (scheduledFor != null) 'scheduled_for': scheduledFor,
      };

      final response = await _apiService.dio.put(
        '/notification/$notificationId',
        data: payload,
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      if (response.statusCode == 200) {
        log(
          '[NotificationRepositoryImpl] Notification content updated successfully',
        );
        return const Right(true);
      }

      log(
        '[NotificationRepositoryImpl] Failed to update notification content, status: ${response.statusCode}',
      );
      return Left(
        ApiFailure('Fehler beim Aktualisieren der Benachrichtigung.'),
      );
    } on DioException catch (e) {
      final serverMsg = e.response?.data['message'];
      final errMsg = (serverMsg is String && serverMsg.trim().isNotEmpty)
          ? serverMsg
          : 'Netzwerkfehler beim Aktualisieren der Benachrichtigung.';
      log(
        '[NotificationRepositoryImpl] DioException in updateNotificationContent: $errMsg',
      );
      return Left(ApiFailure(errMsg));
    } catch (e) {
      log(
        '[NotificationRepositoryImpl] Unexpected error in updateNotificationContent: $e',
      );
      return Left(
        ApiFailure(
          'Unerwarteter Fehler beim Aktualisieren der Benachrichtigung.',
        ),
      );
    }
  }
}
