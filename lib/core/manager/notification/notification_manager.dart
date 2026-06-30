import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../logger/talker.dart';

class NotificationManager {
  // final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
  //     FlutterLocalNotificationsPlugin();

  static const String _NOTIFICATION_CHANNEL_ID = "NOTIFICATION_CHANNEL_ID";
  static const String _NOTIFICATION_NAME = "REGULAR_NOTIFICATION";
  static const String _NOTIFICATION_DESCRIPTION = "NOTIFICATION_DESCRIPTION";
  static const String _SCHEDULE_NOTIFICATION_CHANNEL_ID =
      "SCHEDULE_NOTIFICATION_CHANNEL_ID";
  static const String _SCHEDULE_NOTIFICATION_NAME = "SCHEDULE_NOTIFICATION";
  static const String _SCHEDULE_NOTIFICATION_DESCRIPTION =
      "SCHEDULE_NOTIFICATION_DESCRIPTION";

  NotificationManager._privateConstructor();
  static final NotificationManager instance =
      NotificationManager._privateConstructor();

  void initialize() async {
    tz.initializeTimeZones();

    // const AndroidInitializationSettings initializationSettingsAndroid =
    //     AndroidInitializationSettings('@drawable/ic_notification');
    //
    // const InitializationSettings initializationSettings =
    //     InitializationSettings(android: initializationSettingsAndroid);

    // await _flutterLocalNotificationsPlugin.initialize(
    //   initializationSettings,
    //   onDidReceiveNotificationResponse:
    //       (NotificationResponse notificationResponse) {
    //     _handleNotificationClick(notificationResponse);
    //   },
    // );

    MyTalker.instance.info("NotificationManager initialized successfully.");
  }

  Future<void> showNotification(RemoteMessage message) async {
    // AndroidNotificationDetails androidPlatformChannelSpecifics =
    //     const AndroidNotificationDetails(
    //   _NOTIFICATION_CHANNEL_ID,
    //   _NOTIFICATION_NAME,
    //   channelDescription: _NOTIFICATION_DESCRIPTION,
    //   importance: Importance.max,
    //   priority: Priority.high,
    // );

    // NotificationDetails platformChannelSpecifics =
    //     NotificationDetails(android: androidPlatformChannelSpecifics);

    // await _flutterLocalNotificationsPlugin.show(
    //   0,
    //   message.notification?.title,
    //   message.notification?.body,
    //   platformChannelSpecifics,
    //   payload: 'notification_payload',
    // );

    MyTalker.instance
        .info("Notification shown: ${message.notification?.title}");
  }

  // Future<void> scheduleNotification(
  //   RemoteMessage message, {
  //   required tz.TZDateTime scheduledTime,
  // }) async {
  //   const AndroidNotificationDetails androidPlatformChannelSpecifics =
  //       AndroidNotificationDetails(
  //     _SCHEDULE_NOTIFICATION_CHANNEL_ID,
  //     _SCHEDULE_NOTIFICATION_NAME,
  //     channelDescription: _SCHEDULE_NOTIFICATION_DESCRIPTION,
  //     importance: Importance.max,
  //     priority: Priority.high,
  //   );

  //   const NotificationDetails platformChannelSpecifics =
  //       NotificationDetails(android: androidPlatformChannelSpecifics);
  //
  //   await _flutterLocalNotificationsPlugin.zonedSchedule(
  //     1,
  //     message.notification?.title,
  //     message.notification?.body,
  //     scheduledTime,
  //     platformChannelSpecifics,
  //     androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
  //     uiLocalNotificationDateInterpretation:
  //         UILocalNotificationDateInterpretation.absoluteTime,
  //     matchDateTimeComponents: DateTimeComponents.time,
  //   );
  //
  //   MyTalker.instance.info(
  //       "Notification scheduled: ${message.notification?.title} at $scheduledTime");
  // }

  // Future<void> _handleNotificationClick(NotificationResponse response) async {
  //   if (response.payload != null) {
  //     MyTalker.instance
  //         .info('Notification clicked with payload: ${response.payload}');
  //     // Implement your click handling logic here
  //   }
  // }
}
