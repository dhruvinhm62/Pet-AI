import 'package:device_info_plus/device_info_plus.dart';

class Methods {
  static Future<BaseDeviceInfo> getDeviceInfo() async {
    final deviceInfo = await DeviceInfoPlugin().deviceInfo;
    return deviceInfo;
  }
}
