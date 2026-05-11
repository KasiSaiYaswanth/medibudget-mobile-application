import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// MediBudget — Notification Service
/// Handles local reminders and push notifications
class NotificationService {
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    const initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const initializationSettingsIOS = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _localNotifications.initialize(initializationSettings);
    
    // Initialize Firebase Messaging
    await FirebaseMessaging.instance.requestPermission();
  }

  /// Show a simple immediate notification
  static Future<void> showNotification({
    int id = 0,
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'medibudget_channel',
      'MediBudget Notifications',
      importance: Importance.max,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(id, title, body, details, payload: payload);
  }

  /// Schedule a medicine reminder
  static Future<void> scheduleMedicineReminder({
    required int id,
    required String medicineName,
    required DateTime time,
  }) async {
    // This requires timezone initialization, adding just a placeholder for now
    await showNotification(
      id: id,
      title: 'Medicine Reminder',
      body: 'Time to take your $medicineName',
    );
  }
}
