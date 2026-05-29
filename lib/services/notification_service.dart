// import 'dart:async';
// import 'dart:developer';
// import 'dart:io';
// import 'package:permission_handler/permission_handler.dart';
//
// import 'package:dog_ai_app/services/storage_service.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:get/get.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// class NotificationService extends GetxService {
//   static final NotificationService _instance = NotificationService._internal();
//   factory NotificationService() => _instance;
//   NotificationService._internal();
//
//   final FirebaseMessaging _messaging = FirebaseMessaging.instance;
//   final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
//   final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
//   final SecureStorage _secureStorageService = SecureStorage();
//   static const String _tokenKey = 'fcm_token';
//   final StreamController<RemoteMessage> _messageStreamController = StreamController<RemoteMessage>.broadcast();
//   bool _initialized = false;
//   int _dailyCriticalCount = 0;
//
//   Stream<String?> get tokenStream => _messaging.onTokenRefresh;
//   Stream<RemoteMessage> get messageStream => _messageStreamController.stream;
//
//   Future<void> _initLocalNotifications() async {
//     debugPrint('[NotificationService] Initializing local notifications plugin...');
//     const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
//     const iosInit = DarwinInitializationSettings(
//       requestAlertPermission: false,
//       requestBadgePermission: false,
//       requestSoundPermission: false,
//     );
//     const initSettings = InitializationSettings(android: androidInit, iOS: iosInit);
//     await _localNotifications.initialize(initSettings);
//     debugPrint('[NotificationService] Local notifications plugin initialized successfully.');
//   }
//
//   Future<bool> requestPermissions() async {
//     debugPrint('[NotificationService] Requesting notification permissions...');
//     NotificationSettings settings;
//     if (Platform.isIOS) {
//       settings = await _messaging.requestPermission(
//         alert: true,
//         badge: true,
//         sound: true,
//         criticalAlert: false,
//         provisional: false,
//       );
//     } else {
//       settings = await _messaging.requestPermission();
//     }
//     debugPrint('[NotificationService] Permission status: ${settings.authorizationStatus}');
//     if (settings.authorizationStatus == AuthorizationStatus.denied && Platform.isIOS) {
//       debugPrint('[NotificationService] Permissions denied on iOS — retrying...');
//       settings = await _messaging.requestPermission(alert: true, badge: true, sound: true);
//       debugPrint('[NotificationService] Re-requested permission status: ${settings.authorizationStatus}');
//     }
//     final granted = settings.authorizationStatus == AuthorizationStatus.authorized;
//     debugPrint('[NotificationService] Notification permissions granted: $granted');
//     return granted;
//   }
//
//   Future<bool> isPermissionGranted() async {
//     if (Platform.isIOS) {
//       final settings = await _messaging.getNotificationSettings();
//       return settings.authorizationStatus == AuthorizationStatus.authorized;
//     } else {
//       final settings = await _messaging.getNotificationSettings();
//       return settings.authorizationStatus == AuthorizationStatus.authorized;
//     }
//   }
//
//   Future<void> openSettings() async {
//     await openAppSettings();
//   }
//
//   Future<String?> getToken() async {
//     try {
//       final token = await _messaging.getToken();
//       log('Notification token is $token');
//       return token;
//     } catch (e) {
//       log('Notification token error is $e');
//     }
//     return null;
//   }
//
//   Future<void> initialize({bool requestPermission = false}) async {
//     if (requestPermission) {
//       await requestPermissions();
//     }
//
//     if (_initialized) {
//       debugPrint('[NotificationService] Already initialized — skipping listeners setup.');
//       return;
//     }
//
//     debugPrint('[NotificationService] Starting initialization...');
//
//     // Check permission status FIRST before initializing local notifications
//     // This prevents iOS permission dialog from appearing when user skipped onboarding
//     bool permitted = true;
//     if (requestPermission) {
//       permitted = await requestPermissions();
//     } else {
//       // Check permission status without requesting (to avoid showing dialog)
//       final settings = await _messaging.getNotificationSettings();
//       permitted = settings.authorizationStatus == AuthorizationStatus.authorized;
//       debugPrint('[NotificationService] Permission status (without requesting): ${settings.authorizationStatus}');
//     }
//
//     // Only initialize local notifications if permission is granted
//     // This prevents iOS from showing permission dialog when initializing local notifications
//     if (permitted) {
//       await _initLocalNotifications();
//     } else {
//       debugPrint('[NotificationService] Permission not granted — skipping Firebase setup.');
//       return;
//     }
//
//     final token = await getToken();
//     debugPrint('[NotificationService] FCM token ready: $token');
//
//     tokenStream.listen((String? newToken) async {
//       debugPrint('[NotificationService] Token refreshed: $newToken');
//       if (newToken != null) {
//         await _secureStorage.write(key: _tokenKey, value: newToken);
//       }
//     });
//
//     FirebaseMessaging.onMessage.listen((message) {
//       debugPrint('[NotificationService] Foreground message received: ${message.messageId}');
//       _handleForegroundMessage(message);
//     });
//
//     FirebaseMessaging.onMessageOpenedApp.listen((message) {
//       debugPrint('[NotificationService] Message opened from terminated/background: ${message.messageId}');
//       _handleOpenedAppMessage(message);
//     });
//
//     FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
//
//     final initialMessage = await _messaging.getInitialMessage();
//     if (initialMessage != null) {
//       debugPrint('[NotificationService] Initial message detected on app launch: ${initialMessage.messageId}');
//       _handleInitialMessage(initialMessage);
//     }
//
//     await _loadCriticalCount();
//
//     _initialized = true;
//     debugPrint('[NotificationService] Initialization complete.');
//   }
//
//   void _handleForegroundMessage(RemoteMessage message) {
//     if (Platform.isAndroid) {
//       _showLocalNotification(
//         id: message.messageId.hashCode,
//         title: message.notification?.title ?? message.data['title'],
//         body: message.notification?.body ?? message.data['body'],
//       );
//     } else if (Platform.isIOS) {
//       _handleIOSForegroundMessage(message);
//     }
//     _messageStreamController.add(message);
//   }
//
//   void _handleOpenedAppMessage(RemoteMessage message) {
//     final typeString = message.data['type'];
//     if (typeString == 'critical' || typeString == 'NotificationType.aiCritical') {
//       if (_dailyCriticalCount >= 1) {
//         debugPrint('[NotificationService] AI critical limit reached for today — skipping.');
//         return;
//       }
//       _dailyCriticalCount++;
//       _saveCriticalCount();
//     }
//
//     if (Platform.isAndroid) {
//       _showLocalNotification(
//         id: message.messageId.hashCode,
//         title: message.notification?.title ?? message.data['title'],
//         body: message.notification?.body ?? message.data['body'],
//       );
//     } else if (Platform.isIOS) {
//       _handleIOSForegroundMessage(message);
//     }
//     _messageStreamController.add(message);
//   }
//
//   void _handleInitialMessage(RemoteMessage message) {
//     final typeString = message.data['type'];
//     if (typeString == 'critical' || typeString == 'NotificationType.aiCritical') {
//       if (_dailyCriticalCount >= 1) {
//         debugPrint('[NotificationService] AI critical limit reached for today — skipping.');
//         return;
//       }
//       _dailyCriticalCount++;
//       _saveCriticalCount();
//     }
//
//     if (Platform.isAndroid) {
//       _showLocalNotification(
//         id: message.messageId.hashCode,
//         title: message.notification?.title ?? message.data['title'],
//         body: message.notification?.body ?? message.data['body'],
//       );
//     } else if (Platform.isIOS) {
//       _handleIOSForegroundMessage(message);
//     }
//     _messageStreamController.add(message);
//   }
//
//   Future<void> _loadCriticalCount() async {
//     final prefs = await SharedPreferences.getInstance();
//     final lastDate = prefs.getString('last_critical_date');
//     final today = DateTime.now().toIso8601String().substring(0, 10);
//     if (lastDate != today) {
//       _dailyCriticalCount = 0;
//       await prefs.setString('last_critical_date', today);
//       await prefs.setInt('daily_critical_count', 0);
//       debugPrint('[NotificationService] Reset daily critical count for new day.');
//     } else {
//       _dailyCriticalCount = prefs.getInt('daily_critical_count') ?? 0;
//       debugPrint('[NotificationService] Loaded daily critical count: $_dailyCriticalCount');
//     }
//   }
//
//   Future<void> _saveCriticalCount() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setInt('daily_critical_count', _dailyCriticalCount);
//     debugPrint('[NotificationService] Saved daily critical count: $_dailyCriticalCount');
//   }
//
//   Future<void> subscribeToTopic(String topic, {String? userId, bool addUserIdPrefix = true}) async {
//     try {
//       // Get userId if not provided
//       final finalUserId = userId ?? await _secureStorageService.readUserId();
//
//       // Create topic with userId if available and addUserIdPrefix is true
//       // If topic IS the userId, don't add prefix (userId topic should be just the userId)
//       // For pet topics, if addUserIdPrefix is false, use just the petId
//       final topicName = (addUserIdPrefix && finalUserId != null && finalUserId.isNotEmpty && topic != finalUserId)
//           ? '${finalUserId}_$topic'
//           : topic;
//
//       final prefs = await SharedPreferences.getInstance();
//       final subscribedTopics = prefs.getStringList('subscribed_topics') ?? [];
//
//       if (subscribedTopics.contains(topicName)) {
//         debugPrint('[NotificationService] Already subscribed to topic: $topicName');
//         return;
//       }
//
//       await _messaging.subscribeToTopic(topicName);
//       debugPrint(
//         '[NotificationService] Subscribed to topic: $topicName (userId: $finalUserId, original topic: $topic, addUserIdPrefix: $addUserIdPrefix)',
//       );
//       subscribedTopics.add(topicName);
//       await prefs.setStringList('subscribed_topics', subscribedTopics);
//     } catch (e) {
//       debugPrint('[NotificationService] Error subscribing to topic $topic: $e');
//     }
//   }
//
//   Future<void> unsubscribeFromTopic(String topic, {String? userId, bool addUserIdPrefix = true}) async {
//     try {
//       // Get userId if not provided
//       final finalUserId = userId ?? await _secureStorageService.readUserId();
//
//       // Create topic with userId if available and addUserIdPrefix is true
//       // If topic IS the userId, don't add prefix (userId topic should be just the userId)
//       // For pet topics, if addUserIdPrefix is false, use just the petId
//       final topicName = (addUserIdPrefix && finalUserId != null && finalUserId.isNotEmpty && topic != finalUserId)
//           ? '${finalUserId}_$topic'
//           : topic;
//
//       await _messaging.unsubscribeFromTopic(topicName);
//       debugPrint(
//         '[NotificationService] Unsubscribed from topic: $topicName (userId: $finalUserId, original topic: $topic)',
//       );
//
//       // Also remove from local storage
//       final prefs = await SharedPreferences.getInstance();
//       final subscribedTopics = prefs.getStringList('subscribed_topics') ?? [];
//       subscribedTopics.remove(topicName);
//       await prefs.setStringList('subscribed_topics', subscribedTopics);
//     } catch (e) {
//       debugPrint('[NotificationService] Error unsubscribing from topic $topic: $e');
//     }
//   }
//
//   Future<void> _handleIOSForegroundMessage(RemoteMessage message) async {
//     debugPrint('[NotificationService] Handling iOS foreground message');
//     await _messaging.setForegroundNotificationPresentationOptions(alert: true, badge: true, sound: true);
//     await _showLocalNotification(
//       id: message.messageId.hashCode,
//       title: message.notification?.title ?? message.data['title'],
//       body: message.notification?.body ?? message.data['body'],
//     );
//   }
//
//   Future<void> _showLocalNotification({required int id, String? title, String? body}) async {
//     const androidDetails = AndroidNotificationDetails(
//       'default_channel',
//       'General Notifications',
//       importance: Importance.max,
//       priority: Priority.high,
//       showWhen: true,
//     );
//     const iosDetails = DarwinNotificationDetails(
//       presentAlert: true,
//       presentBadge: true,
//       presentSound: true,
//     );
//     const notificationDetails = NotificationDetails(android: androidDetails, iOS: iosDetails);
//     await _localNotifications.show(id, title, body, notificationDetails);
//   }
//
//
//   Future<void> cancelNotification(int id) async {
//     debugPrint('[NotificationService] Cancelling notification ID: $id');
//     await _localNotifications.cancel(id);
//   }
//
//   Future<void> cancelAllNotifications() async {
//     debugPrint('[NotificationService] Cancelling all local notifications');
//     await _localNotifications.cancelAll();
//   }
//
//   Future<List<PendingNotificationRequest>> getPendingNotifications() async {
//     return await _localNotifications.pendingNotificationRequests();
//   }
//
//   @override
//   void onClose() {
//     debugPrint('[NotificationService] Closing message stream...');
//     _messageStreamController.close();
//     super.onClose();
//   }
// }
//
// // Top-level function required for Firebase background message handling
// @pragma('vm:entry-point')
// Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   debugPrint('[NotificationService] Background message received: ${message.messageId}');
//
//   // Initialize local notifications for background handler
//   final FlutterLocalNotificationsPlugin localNotifications = FlutterLocalNotificationsPlugin();
//   const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
//   const iosInit = DarwinInitializationSettings();
//   const initSettings = InitializationSettings(android: androidInit, iOS: iosInit);
//   await localNotifications.initialize(initSettings);
//
//   final data = message.data;
//   String? typeString = data['type'];
//
//   if (typeString == 'critical' || typeString == 'NotificationType.aiCritical') {
//     final prefs = await SharedPreferences.getInstance();
//     final count = prefs.getInt('daily_critical_count') ?? 0;
//     if (count >= 1) {
//       debugPrint('[NotificationService] Background AI critical limit reached — skipping.');
//       return;
//     }
//     await prefs.setInt('daily_critical_count', count + 1);
//   }
//
//   // Show local notification
//   const androidDetails = AndroidNotificationDetails(
//     'default_channel',
//     'General Notifications',
//     importance: Importance.max,
//     priority: Priority.high,
//     showWhen: true,
//   );
//   const iosDetails = DarwinNotificationDetails(
//     presentAlert: true,
//     presentBadge: true,
//     presentSound: true,
//   );
//   const notificationDetails = NotificationDetails(android: androidDetails, iOS: iosDetails);
//   await localNotifications.show(
//     (message.messageId ?? '').hashCode,
//     message.notification?.title ?? data['title'],
//     message.notification?.body ?? data['body'],
//     notificationDetails,
//   );
// }



import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';

import 'package:dog_ai_app/services/storage_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService extends GetxService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  final SecureStorage _secureStorageService = SecureStorage();
  static const String _tokenKey = 'fcm_token';
  final StreamController<RemoteMessage> _messageStreamController = StreamController<RemoteMessage>.broadcast();
  bool _initialized = false;
  int _dailyCriticalCount = 0;

  Stream<String?> get tokenStream => _messaging.onTokenRefresh;
  Stream<RemoteMessage> get messageStream => _messageStreamController.stream;

  Future<void> _initLocalNotifications() async {
    debugPrint('[NotificationService] Initializing local notifications plugin...');
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const initSettings = InitializationSettings(android: androidInit, iOS: iosInit);
    await _localNotifications.initialize(initSettings);
    debugPrint('[NotificationService] Local notifications initialized successfully.');
  }

  Future<bool> requestPermissions() async {
    debugPrint('[NotificationService] Requesting notification permissions...');
    NotificationSettings settings;
    if (Platform.isIOS) {
      settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        criticalAlert: false,
        provisional: false,
      );
    } else {
      settings = await _messaging.requestPermission();
    }
    debugPrint('[NotificationService] Permission status: ${settings.authorizationStatus}');
    if (settings.authorizationStatus == AuthorizationStatus.denied && Platform.isIOS) {
      debugPrint('[NotificationService] Permissions denied on iOS — retrying...');
      settings = await _messaging.requestPermission(alert: true, badge: true, sound: true);
      debugPrint('[NotificationService] Re-requested permission status: ${settings.authorizationStatus}');
    }
    final granted = settings.authorizationStatus == AuthorizationStatus.authorized;
    debugPrint('[NotificationService] Notification permissions granted: $granted');
    return granted;
  }

  Future<bool> isPermissionGranted() async {
    final settings = await _messaging.getNotificationSettings();
    return settings.authorizationStatus == AuthorizationStatus.authorized;
  }

  Future<void> openSettings() async {
    await openAppSettings();
  }

  Future<String?> getToken() async {
    try {
      final token = await _messaging.getToken();
      log('Notification token is $token');
      return token;
    } catch (e) {
      log('Notification token error is $e');
    }
    return null;
  }

  Future<void> initialize({bool requestPermission = false}) async {
    if (requestPermission) {
      await requestPermissions();
    }

    if (_initialized) {
      debugPrint('[NotificationService] Already initialized — skipping.');
      return;
    }

    debugPrint('[NotificationService] Starting initialization...');

    // Check permission status FIRST before initializing local notifications
    // This prevents iOS permission dialog from appearing when user skipped onboarding
    bool permitted = true;
    if (requestPermission) {
      permitted = await requestPermissions();
    } else {
      // Check permission status without requesting (to avoid showing dialog)
      final settings = await _messaging.getNotificationSettings();
      permitted = settings.authorizationStatus == AuthorizationStatus.authorized;
      debugPrint('[NotificationService] Permission status (without requesting): ${settings.authorizationStatus}');
    }

    // Only initialize local notifications if permission is granted
    // This prevents iOS from showing permission dialog when initializing local notifications
    if (permitted) {
      await _initLocalNotifications();
      if (Platform.isIOS) {
        final prefs = await SharedPreferences.getInstance();
        final pauseAll = prefs.getBool('pause_all_notifications') ?? false;
        await _messaging.setForegroundNotificationPresentationOptions(
          alert: !pauseAll,
          badge: !pauseAll,
          sound: !pauseAll,
        );
        debugPrint('[NotificationService] iOS foreground notification presentation options set (pauseAll: $pauseAll).');
      }
    } else {
      debugPrint('[NotificationService] Permission not granted — skipping Firebase setup.');
      return;
    }

    final token = await getToken();
    debugPrint('[NotificationService] FCM token ready: $token');

    tokenStream.listen((String? newToken) async {
      debugPrint('[NotificationService] Token refreshed: $newToken');
      if (newToken != null) {
        await _secureStorage.write(key: _tokenKey, value: newToken);
      }
    });

    FirebaseMessaging.onMessage.listen((message) async {
      debugPrint('[NotificationService] Foreground message received: ${message.messageId}');
      await _handleForegroundMessage(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint('[NotificationService] Message opened from terminated/background: ${message.messageId}');
      _handleOpenedAppMessage(message);
    });

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      debugPrint('[NotificationService] Initial message detected on app launch: ${initialMessage.messageId}');
      _handleInitialMessage(initialMessage);
    }

    await _loadCriticalCount();

    _initialized = true;
    debugPrint('[NotificationService] Initialization complete.');
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final prefs = await SharedPreferences.getInstance();
    final pauseAll = prefs.getBool('pause_all_notifications') ?? false;
    if (pauseAll) {
      debugPrint('[NotificationService] Notifications are paused — ignoring foreground message.');
      return;
    }

    if (Platform.isAndroid) {
      _showLocalNotification(
        id: message.messageId.hashCode,
        title: message.notification?.title ?? message.data['title'],
        body: message.notification?.body ?? message.data['body'],
      );
    }
    // iOS: display is handled natively by Firebase — no manual show needed.
    _messageStreamController.add(message);
  }

  void _handleOpenedAppMessage(RemoteMessage message) {
    final typeString = message.data['type'];
    if (typeString == 'critical' || typeString == 'NotificationType.aiCritical') {
      if (_dailyCriticalCount >= 1) {
        debugPrint('[NotificationService] AI critical limit reached for today — skipping.');
        return;
      }
      _dailyCriticalCount++;
      _saveCriticalCount();
    }
    _messageStreamController.add(message);
  }

  void _handleInitialMessage(RemoteMessage message) {
    final typeString = message.data['type'];
    if (typeString == 'critical' || typeString == 'NotificationType.aiCritical') {
      if (_dailyCriticalCount >= 1) {
        debugPrint('[NotificationService] AI critical limit reached for today — skipping.');
        return;
      }
      _dailyCriticalCount++;
      _saveCriticalCount();
    }
    _messageStreamController.add(message);
  }

  Future<void> _loadCriticalCount() async {
    final prefs = await SharedPreferences.getInstance();
    final lastDate = prefs.getString('last_critical_date');
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (lastDate != today) {
      _dailyCriticalCount = 0;
      await prefs.setString('last_critical_date', today);
      await prefs.setInt('daily_critical_count', 0);
      debugPrint('[NotificationService] Reset daily critical count for new day.');
    } else {
      _dailyCriticalCount = prefs.getInt('daily_critical_count') ?? 0;
      debugPrint('[NotificationService] Loaded daily critical count: $_dailyCriticalCount');
    }
  }

  Future<void> _saveCriticalCount() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('daily_critical_count', _dailyCriticalCount);
    debugPrint('[NotificationService] Saved daily critical count: $_dailyCriticalCount');
  }

  Future<void> subscribeToTopic(String topic, {String? userId, bool addUserIdPrefix = true}) async {
    try {
      final finalUserId = userId ?? await _secureStorageService.readUserId();
      final topicName = (addUserIdPrefix && finalUserId != null && finalUserId.isNotEmpty && topic != finalUserId)
          ? '${finalUserId}_$topic'
          : topic;

      final prefs = await SharedPreferences.getInstance();
      final subscribedTopics = prefs.getStringList('subscribed_topics') ?? [];

      if (subscribedTopics.contains(topicName)) {
        debugPrint('[NotificationService] Already subscribed to topic: $topicName');
        return;
      }

      await _messaging.subscribeToTopic(topicName);
      debugPrint(
        '[NotificationService] Subscribed to topic: $topicName (userId: $finalUserId, original topic: $topic, addUserIdPrefix: $addUserIdPrefix)',
      );
      subscribedTopics.add(topicName);
      await prefs.setStringList('subscribed_topics', subscribedTopics);
    } catch (e) {
      debugPrint('[NotificationService] Error subscribing to topic $topic: $e');
    }
  }

  Future<void> unsubscribeFromTopic(String topic, {String? userId, bool addUserIdPrefix = true}) async {
    try {
      final finalUserId = userId ?? await _secureStorageService.readUserId();
      final topicName = (addUserIdPrefix && finalUserId != null && finalUserId.isNotEmpty && topic != finalUserId)
          ? '${finalUserId}_$topic'
          : topic;

      await _messaging.unsubscribeFromTopic(topicName);
      debugPrint(
        '[NotificationService] Unsubscribed from topic: $topicName (userId: $finalUserId, original topic: $topic)',
      );

      final prefs = await SharedPreferences.getInstance();
      final subscribedTopics = prefs.getStringList('subscribed_topics') ?? [];
      subscribedTopics.remove(topicName);
      await prefs.setStringList('subscribed_topics', subscribedTopics);
    } catch (e) {
      debugPrint('[NotificationService] Error unsubscribing from topic $topic: $e');
    }
  }

  Future<void> _showLocalNotification({required int id, String? title, String? body}) async {
    const androidDetails = AndroidNotificationDetails(
      'default_channel',
      'General Notifications',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    const notificationDetails = NotificationDetails(android: androidDetails, iOS: iosDetails);
    await _localNotifications.show(id, title, body, notificationDetails);
  }

  Future<void> updateIOSPresentationOptions(bool enabled) async {
    if (Platform.isIOS) {
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: enabled,
        badge: enabled,
        sound: enabled,
      );
      debugPrint('[NotificationService] iOS foreground presentation options updated: alert/badge/sound = $enabled');
    }
  }

  @override
  void onClose() {
    debugPrint('[NotificationService] Closing message stream...');
    _messageStreamController.close();
    super.onClose();
  }
}

// Top-level function required for Firebase background message handling
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('[NotificationService] Background message received: ${message.messageId}');

  final prefs = await SharedPreferences.getInstance();
  final pauseAll = prefs.getBool('pause_all_notifications') ?? false;
  if (pauseAll) {
    debugPrint('[NotificationService] Notifications are paused — ignoring background message.');
    return;
  }

  // Initialize local notifications for background handler
  final FlutterLocalNotificationsPlugin localNotifications = FlutterLocalNotificationsPlugin();
  const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
  const iosInit = DarwinInitializationSettings();
  const initSettings = InitializationSettings(android: androidInit, iOS: iosInit);
  await localNotifications.initialize(initSettings);

  final data = message.data;
  String? typeString = data['type'];

  if (typeString == 'critical' || typeString == 'NotificationType.aiCritical') {
    final count = prefs.getInt('daily_critical_count') ?? 0;
    if (count >= 1) {
      debugPrint('[NotificationService] Background AI critical limit reached — skipping.');
      return;
    }
    await prefs.setInt('daily_critical_count', count + 1);
  }

  if (Platform.isAndroid) {
    const androidDetails = AndroidNotificationDetails(
      'default_channel',
      'General Notifications',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );
    const notificationDetails = NotificationDetails(android: androidDetails);
    await localNotifications.show(
      (message.messageId ?? '').hashCode,
      message.notification?.title ?? data['title'],
      message.notification?.body ?? data['body'],
      notificationDetails,
    );
  }
}