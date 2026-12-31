import 'dart:async';
import 'package:flutter/services.dart';

class DeviceSnapshot {
  final int batteryPct;
  final bool charging;
  final bool airplane;
  final bool wifiOn;
  final int wifiLevel;
  final int signalLevel;
  final String netType;
  final bool bluetoothOn;
  final int ringerMode;
  final bool dndOn;
  final bool alarmSet;
  final bool hotspotOn;
  final int notifCount;

  const DeviceSnapshot({
    this.batteryPct = 82,
    this.charging = false,
    this.airplane = false,
    this.wifiOn = true,
    this.wifiLevel = 3,
    this.signalLevel = 4,
    this.netType = '5G',
    this.bluetoothOn = false,
    this.ringerMode = 2,
    this.dndOn = false,
    this.alarmSet = true,
    this.hotspotOn = false,
    this.notifCount = 2,
  });

  factory DeviceSnapshot.fromMap(Map<dynamic, dynamic> m) => DeviceSnapshot(
        batteryPct: (m['batteryPct'] as num?)?.toInt() ?? 82,
        charging: (m['charging'] as bool?) ?? false,
        airplane: (m['airplane'] as bool?) ?? false,
        wifiOn: (m['wifiOn'] as bool?) ?? true,
        wifiLevel: (m['wifiLevel'] as num?)?.toInt() ?? 3,
        signalLevel: (m['signalLevel'] as num?)?.toInt() ?? 4,
        netType: (m['netType'] as String?) ?? '5G',
        bluetoothOn: (m['bluetoothOn'] as bool?) ?? false,
        ringerMode: (m['ringerMode'] as num?)?.toInt() ?? 2,
        dndOn: (m['dndOn'] as bool?) ?? false,
        alarmSet: (m['alarmSet'] as bool?) ?? false,
        hotspotOn: (m['hotspotOn'] as bool?) ?? false,
        notifCount: (m['notifCount'] as num?)?.toInt() ?? 0,
      );
}

class OverlayStatus {
  final bool accessibilityEnabled;
  final bool overlayRunning;
  final bool notificationEnabled;
  final bool phoneStateGranted;
  final bool ignoringBatteryOptimizations;
  final DeviceSnapshot snapshot;

  const OverlayStatus({
    this.accessibilityEnabled = false,
    this.overlayRunning = false,
    this.notificationEnabled = false,
    this.phoneStateGranted = false,
    this.ignoringBatteryOptimizations = false,
    this.snapshot = const DeviceSnapshot(),
  });
}

class OverlayBridge {
  OverlayBridge._();
  static const MethodChannel _method = MethodChannel('com.voltmood.emojibattery/native');
  static const EventChannel _events = EventChannel('com.voltmood.emojibattery/state');

  static Future<OverlayStatus> getStatus() async {
    try {
      final res = await _method.invokeMapMethod<dynamic, dynamic>('getStatus');
      if (res == null) return const OverlayStatus();
      final snap = res['snapshot'] is Map
          ? DeviceSnapshot.fromMap(res['snapshot'] as Map)
          : const DeviceSnapshot();
      return OverlayStatus(
        accessibilityEnabled: (res['accessibilityEnabled'] as bool?) ?? false,
        overlayRunning: (res['overlayRunning'] as bool?) ?? false,
        notificationEnabled: (res['notificationEnabled'] as bool?) ?? false,
        phoneStateGranted: (res['phoneStateGranted'] as bool?) ?? false,
        ignoringBatteryOptimizations: (res['ignoringBatteryOptimizations'] as bool?) ?? false,
        snapshot: snap,
      );
    } on MissingPluginException {
      return const OverlayStatus();
    } catch (_) {
      return const OverlayStatus();
    }
  }

  static Future<bool> saveConfig(String configJson) async {
    try {
      final ok = await _method.invokeMethod<bool>('saveConfig', {'configJson': configJson});
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Copies a picked image into persistent app storage (so temporary gallery URIs never expire)
  /// and returns its stable local file path, or null on failure/unsupported platform.
  static Future<String?> persistBgImage(String sourcePath) async {
    try {
      return await _method.invokeMethod<String>('persistBgImage', {'sourcePath': sourcePath});
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearBgImage() async {
    try {
      await _method.invokeMethod('clearBgImage');
    } catch (_) {}
  }

  static Future<void> openAccessibilitySettings() async {
    try {
      await _method.invokeMethod('openAccessibilitySettings');
    } catch (_) {}
  }

  static Future<void> openNotificationSettings() async {
    try {
      await _method.invokeMethod('openNotificationSettings');
    } catch (_) {}
  }

  static Future<bool> requestPhoneState() async {
    try {
      return await _method.invokeMethod<bool>('requestPhoneState') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> openBatteryOptimizationSettings() async {
    try {
      return await _method.invokeMethod<bool>('openBatteryOptimizationSettings') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> openAppInfo() async {
    try {
      await _method.invokeMethod('openAppInfo');
    } catch (_) {}
  }

  static Stream<DeviceSnapshot> watchState() {
    return _events
        .receiveBroadcastStream()
        .where((event) => event is Map)
        .map((event) => DeviceSnapshot.fromMap(event as Map))
        .handleError((_) {});
  }
}
