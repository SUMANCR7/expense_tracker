
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin
  _notifications = FlutterLocalNotificationsPlugin();

static Future<void> initialize() async {
  AndroidInitializationSettings androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');

InitializationSettings settings = InitializationSettings(
  android: androidSettings,
);

await _notifications.initialize(settings);

await _notifications.resolvePlatformSpecificImplementation<
AndroidFlutterLocalNotificationsPlugin>()
  ?.requestNotificationsPermission();
}

static Future<void> showNotification({
  required int id,
  required String title,
  required String body,
})async {
  AndroidNotificationDetails androidDetails =
      AndroidNotificationDetails(
          'budget_channel',
          'Budget Notifications',
      channelDescription: 'Notifications about monthly budget usage',
        importance:  Importance.max,
        priority: Priority.high,
      );

  NotificationDetails details = NotificationDetails(
    android: androidDetails,
  );
  await _notifications.show(
      id,
      title,
      body,
      details);
}
}