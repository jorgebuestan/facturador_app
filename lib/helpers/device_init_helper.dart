import 'package:shared_preferences/shared_preferences.dart';

class DeviceInitHelper {
  static const String _initKey = 'device_initialized';

  /// Marca el dispositivo como inicializado (primer sync full completada)
  static Future<void> setDeviceInitialized() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_initKey, true);
  }

  /// Devuelve true si el dispositivo ya fue inicializado antes (ya se hizo sync full)
  static Future<bool> isDeviceInitialized() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_initKey) ?? false;
  }
}