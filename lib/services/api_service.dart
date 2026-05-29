import 'dart:developer';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:dog_ai_app/utils/api_endpoints.dart';
import 'package:flutter/foundation.dart';

class ApiService {
  final Dio dio;
  final SecureStorage _secureStorage = SecureStorage();

  ApiService()
    : dio = Dio(
        BaseOptions(
          baseUrl: ApiEndpoints.baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          responseType: ResponseType.json,
          headers: {'Accept': 'application/json'},
        ),
      ) {
    dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        requestHeader: true,
        responseHeader: false,
        logPrint: (object) {
          final s = object.toString();
          if (s.contains('ResponseBody') && s.contains('Instance of')) {
            debugPrint('[API_LOG] Response: <stream> (body not logged)');
            return;
          }
          debugPrint('[API_LOG] $object');
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _secureStorage.readToken();
          final userId = await _secureStorage.readUserId();
          String? deviceId;

          if (token != null && userId != null && userId.isNotEmpty) {
            deviceId = await _currentDeviceId();
            options.headers['Authorization'] = 'Bearer $token';
            log('[ApiService] Adding auth token to request $token');
          } else {
            deviceId = await _secureStorage.readGuestDeviceId() ?? await _currentDeviceId();
            log('[ApiService] No auth token, using device ID for guest');
          }

          if (deviceId != null && deviceId.isNotEmpty) {
            options.headers['X-Device-ID'] = deviceId;
            log('[ApiService] Adding device ID to headers');
          }

          handler.next(options);
        },
      ),
    );
  }

  Future<String?> _currentDeviceId() async {
    try {
      final info = await DeviceInfoPlugin().deviceInfo;
      if (info is AndroidDeviceInfo) {
        log('[ApiService] Retrieved Android device ID');
        return info.id;
      } else if (info is IosDeviceInfo) {
        log('[ApiService] Retrieved iOS device ID');
        return info.identifierForVendor;
      }
      log('[ApiService] No device ID available');
      return null;
    } catch (e) {
      debugPrint('[ApiService] Failed to read device id: $e');
      return null;
    }
  }

  String extractErrorMessage(dynamic data) {
    if (data == null) return 'Unknown error occurred';
    String msg = data['message']?.toString() ?? 'Unknown error';
    final errors = data['errors'];
    if (errors != null) {
      if (errors is List && errors.isNotEmpty) {
        msg += '\n${errors.map((e) => '${e['field'] ?? ''}: ${e['message']}').join('\n')}';
      } else if (errors is String) {
        msg += '\n$errors';
      }
    }
    return msg;
  }
}
