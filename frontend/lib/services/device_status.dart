import 'package:flutter/services.dart';

abstract final class DeviceStatus {
  static const _channel = MethodChannel('elevora/attachment-settings');
  static const _storage = MethodChannel('elevora/storage');

  static Future<int?> cacheBytes() =>
      _storage.invokeMethod<int>('cacheBytes').timeout(const Duration(seconds: 15));

  static Future<Map<String, String>> read() async {
    try {
      return await _channel.invokeMapMethod<String, String>('status')
              .timeout(const Duration(seconds: 3)) ??
          const {};
    } catch (_) {
      return const {};
    }
  }

  static Future<bool> openSettings() async {
    try {
      return await _channel.invokeMethod<bool>('open') ?? false;
    } catch (_) {
      return false;
    }
  }
}
