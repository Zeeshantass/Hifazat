import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:hifazat/data/models/hazard_alert.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(const InitializationSettings(android: android));
    await _ensureChannels();
  }

  /// Call once from the main app to request the POST_NOTIFICATIONS permission.
  static Future<void> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
  }

  static Future<void> _ensureChannels() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return;

    await android.createNotificationChannel(const AndroidNotificationChannel(
      'hifazat_danger',
      'Hifazat — Danger',
      description: 'Critical hazard alerts requiring immediate action',
      importance: Importance.high,
      enableLights: true,
      ledColor: Color(0xFFE53935),
      playSound: true,
    ));
    await android.createNotificationChannel(const AndroidNotificationChannel(
      'hifazat_warning',
      'Hifazat — Warning',
      description: 'Elevated hazard warnings',
      importance: Importance.defaultImportance,
    ));
    await android.createNotificationChannel(const AndroidNotificationChannel(
      'hifazat_watch',
      'Hifazat — Watch',
      description: 'Hazard watch notifications',
      importance: Importance.low,
    ));
  }

  static Future<void> showAlert(HazardAlert alert) async {
    await initialize();

    final (channelId, importance, priority) = switch (alert.severity) {
      AlertSeverity.extreme ||
      AlertSeverity.danger =>
        ('hifazat_danger', Importance.high, Priority.high),
      AlertSeverity.warning =>
        ('hifazat_warning', Importance.defaultImportance, Priority.defaultPriority),
      AlertSeverity.caution =>
        ('hifazat_watch', Importance.low, Priority.low),
    };

    await _plugin.show(
      // Unique ID: hazard type × 100 + severity index
      alert.hazard.index * 100 + alert.severity.index,
      '${alert.titleUr}  |  ${alert.titleEn}',
      '${alert.bodyUr}\n${alert.bodyEn}',
      NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelId,
          importance: importance,
          priority: priority,
          styleInformation: const BigTextStyleInformation(''),
        ),
      ),
    );
  }
}
