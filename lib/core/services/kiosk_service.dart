import 'package:flutter/services.dart';
import '../database/database_helper.dart';

class KioskService {
  static const MethodChannel _channel = MethodChannel('com.example.kiosk/kiosk_channel');

  static Future<bool> isDeviceOwner() async {
    try {
      final bool result = await _channel.invokeMethod('isDeviceOwner');
      return result;
    } on PlatformException catch (_) {
      return false;
    }
  }

  static Future<bool> enableKiosk() async {
    try {
      final bool result = await _channel.invokeMethod('enableKiosk');
      if (result) {
        await DatabaseHelper.setKioskEnabled(true);
      }
      return result;
    } on PlatformException catch (_) {
      return false;
    }
  }

  static Future<bool> disableKiosk() async {
    try {
      final bool result = await _channel.invokeMethod('disableKiosk');
      if (result) {
        await DatabaseHelper.setKioskEnabled(false);
      }
      return result;
    } on PlatformException catch (_) {
      return false;
    }
  }

  static Future<void> rebootDevice() async {
    try {
      await _channel.invokeMethod('rebootDevice');
    } on PlatformException catch (_) {
      // Handle gracefully
    }
  }

  static Future<void> openWifiSettings() async {
    try {
      await _channel.invokeMethod('openWifiSettings');
    } on PlatformException catch (_) {
      // Handle gracefully
    }
  }

  static Future<void> setBrightness(double value) async {
    try {
      await _channel.invokeMethod('setBrightness', {'value': value});
    } on PlatformException catch (_) {
      // Handle gracefully
    }
  }

  static Future<void> setSecureFlags(bool secure) async {
    try {
      await _channel.invokeMethod('setSecureFlags', {'secure': secure});
    } on PlatformException catch (_) {
      // Handle gracefully
    }
  }
}
