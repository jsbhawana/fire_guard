import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS initialization settings (macOS and others if needed)
    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );

    try {
      await flutterLocalNotificationsPlugin.initialize(
        initializationSettings,
      );
      _isInitialized = true;
    } catch (e) {
      // Catch initialization errors gracefully if running in a simulator/unsupported platform
      debugPrint("NotificationService Initialization Error: $e");
    }
  }

  Future<void> showFireAlertNotification({required double temp, required int smoke}) async {
    if (!_isInitialized) {
      await init();
    }

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'fireguard_alert_channel',
      'FireGuard Alerts',
      channelDescription: 'Emergency notifications for fire detection and water dispensing suppression system',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
      playSound: true,
      enableVibration: true,
      enableLights: true,
    );

    const DarwinNotificationDetails iosPlatformChannelSpecifics =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: 'default',
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iosPlatformChannelSpecifics,
    );

    try {
      await flutterLocalNotificationsPlugin.show(
        0,
        '🚨 FIRE ALARM DETECTED!',
        'Danger: Temp is $temp°C, Smoke is $smoke ppm. Water dispenser ACTIVATED!',
        platformChannelSpecifics,
      );
    } catch (e) {
      debugPrint("Error showing notification: $e");
    }
  }

  Future<void> showWarningNotification({required double temp, required int smoke}) async {
    if (!_isInitialized) {
      await init();
    }

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'fireguard_warn_channel',
      'FireGuard Warnings',
      channelDescription: 'Warning notifications for high temperature or smoke readings',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      ticker: 'ticker',
    );

    const DarwinNotificationDetails iosPlatformChannelSpecifics =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iosPlatformChannelSpecifics,
    );

    try {
      await flutterLocalNotificationsPlugin.show(
        1,
        '⚠️ High Risk Levels Detected',
        'Warning: Temp: $temp°C, Smoke: $smoke ppm. Monitoring closely.',
        platformChannelSpecifics,
      );
    } catch (e) {
      debugPrint("Error showing warning notification: $e");
    }
  }
}
