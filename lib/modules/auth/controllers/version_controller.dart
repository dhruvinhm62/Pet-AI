import 'dart:async';
import 'dart:io';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';

class VersionController extends GetxController {
  final _remoteConfig = FirebaseRemoteConfig.instance;
  final isUpdateAvailable = false.obs;

  String get androidUrl =>
      'https://play.google.com/store/apps/details?id=com.teglax.petai&hl=en';
  String get iosUrl =>
      'https://apps.apple.com/pk/app/pet-ai-hundehalter-hilfe/id6752663608';

  String get storeUrl => Platform.isAndroid ? androidUrl : iosUrl;

  late StreamSubscription<RemoteConfigUpdate> _configSubscription;

  @override
  void onInit() {
    super.onInit();
    _initRemoteConfig();
    _listenToUpdates();
  }

  @override
  void onClose() {
    _configSubscription.cancel();
    super.onClose();
  }

  void _listenToUpdates() {
    _configSubscription = _remoteConfig.onConfigUpdated.listen((event) async {
      debugPrint('Remote Config updated: ${event.updatedKeys}');
      if (event.updatedKeys.contains('version')) {
        await fetchVersion();
      }
    });
  }

  Future<void> _initRemoteConfig() async {
    try {
      await _remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 5),
          minimumFetchInterval: const Duration(seconds: 5),
        ),
      );
      await _remoteConfig.setDefaults({'version': '1.0.0'});
      await fetchVersion();
    } catch (e) {
      debugPrint('Remote Config Init Error: $e');
    }
  }

  Future<void> fetchVersion() async {
    try {
      bool updated = await _remoteConfig.fetchAndActivate();
      debugPrint('Remote Config Updated: $updated');
      final remoteVersion = _remoteConfig.getString('version');
      debugPrint('Remote Version: $remoteVersion');
      await _checkVersion(remoteVersion);
    } catch (e) {
      debugPrint('Remote Config Fetch Error: $e');
    }
  }

  Future<void> _checkVersion(String remoteVersion) async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;
      debugPrint('Current Version: $currentVersion');

      if (_isRemoteNewer(currentVersion, remoteVersion)) {
        isUpdateAvailable.value = true;
      } else {
        isUpdateAvailable.value = false;
      }
    } catch (e) {
      debugPrint('Version Check Error: $e');
    }
  }

  bool _isRemoteNewer(String current, String remote) {
    try {
      List<String> currentParts = current.split('+')[0].split('.');
      List<String> remoteParts = remote.split('+')[0].split('.');

      int maxLength = currentParts.length > remoteParts.length
          ? currentParts.length
          : remoteParts.length;

      for (int i = 0; i < maxLength; i++) {
        int c = i < currentParts.length
            ? int.tryParse(currentParts[i]) ?? 0
            : 0;
        int r = i < remoteParts.length ? int.tryParse(remoteParts[i]) ?? 0 : 0;

        if (r > c) return true;
        if (r < c) return false;
      }
    } catch (e) {
      debugPrint('Version Comparison Error: $e');
    }
    return false;
  }
}
