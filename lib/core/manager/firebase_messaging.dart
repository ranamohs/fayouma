import 'dart:convert';

import 'package:fayouma/core/logger/talker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:googleapis_auth/auth_io.dart' as auth;
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../caching/caching.dart';
import '../navigation/navigation.dart';
import 'notification/notification_manager.dart';

@pragma('vm:entry-point')
Future<void> _firebaseBackgroundMessageHandler(RemoteMessage message) async {
  try {
    MyTalker.instance.info(
        'Message received in BackgroundHandler: ${message.notification?.body}');
    MyTalker.instance.info('Data payload: ${message.data}');
    MyTalker.instance.info("------------------Background----------------");

    if (message.notification != null) {
      try {
        NotificationManager.instance.showNotification(message);
      } catch (e, stackTrace) {
        MyTalker.instance.error('Error showing notification');
        FirebaseCrashlytics.instance.recordError(e, stackTrace);
      }

      try {
        final data = message.data['data'] != null
            ? jsonDecode(message.data['data'])
            : {};
        final cardCode = data['cardCode']?.toString() ?? '';
        final invoiceCode = data['invoiceCode']?.toString() ?? '';
      } catch (e, stackTrace) {
        MyTalker.instance.error('Error parsing data or adding notification');
        FirebaseCrashlytics.instance.recordError(e, stackTrace);
      }
    }
  } catch (e, stackTrace) {
    MyTalker.instance.error('Unhandled error in BackgroundHandler');
    FirebaseCrashlytics.instance.recordError(e, stackTrace);
  }
}

class FCMService {
  final String _firebaseProjectName = 'sharex-b7705';

  // Access the singleton instance using this getter
  static final FCMService _instance = FCMService._privateConstructor();

  static FCMService get instance => _instance;

  // Private constructor to prevent external instantiation
  late final Dio _dio;

  FCMService._privateConstructor() {
    _dio = Dio(BaseOptions(contentType: 'application/json'));

    _dio.interceptors.add(PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseHeader: true,
    ));
  }

  static final FirebaseMessaging _firebase = FirebaseMessaging.instance;

  Future<void> initializeFCM() async {
    MyTalker.instance.info("FCM initialized Successfully");
    try {
      String? token = await getFCMToken();
      _firebase.requestPermission();
      NotificationSettings settings = await _firebase.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        MyTalker.instance.info('User granted permission');
        if (token != null) {
          MyTalker.instance.info('cached token : $token');
          Caching.instance?.writeData(CachingKey.FCM_TOKEN, token);
        }
      } else if (settings.authorizationStatus ==
          AuthorizationStatus.provisional) {
        MyTalker.instance.info('User granted provisional permission');
      } else {
        MyTalker.instance.error('User declined or has not accepted permission');
      }

      // Handle foreground notifications
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        MyTalker.instance.info(
            'Message received in foreground: ${message.notification?.body}');
        MyTalker.instance.info('Data payload: ${message.data}');
        _processNotification(message);
      });

      // Handle messages when the app is opened from a terminated state
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        MyTalker.instance.info(
            'Message opened from terminated state: ${message.notification?.body}');
        MyTalker.instance.info('Data payload: ${message.data}');
        _processNotification(message);
      });

      // Handle background messages
      FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundMessageHandler);
    } catch (e) {
      MyTalker.instance.info("Failed to initialize FCM: ${e.toString()}");
      throw ("Failed to initialize FCM: ${e.toString()}");
    }
  }

  Future<String?> getFCMToken() async {
    try {
      String? token = await _firebase.getToken();
      MyTalker.instance.info('FCM Token retrieved: $token');
      return token;
    } catch (e) {
      MyTalker.instance.info("Failed to get FCM token");
      throw ("Failed to get FCM token: ${e.toString()}");
    }
  }

  /// Topics
  /// [CreateOrder], [Approvals], [Comments], [CancelOrder], [EditOrder]
  ///
  /// [SAP] and [Manager] subscribe to all topics
  /// Case 1:
  /// Sales create order the notification goes to teh [SAP] and [Managers]
  /// Case 2:
  /// [SAP] and [Managers] when comment or approve on the order notification goes to only this sales
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _firebase.subscribeToTopic(topic);
      MyTalker.instance.info('Subscribed to topic: $topic');
    } catch (e) {
      MyTalker.instance.info("Failed to subscribe to topic $topic");
      throw ("Failed to subscribe to topic $topic: ${e.toString()}");
    }
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _firebase.unsubscribeFromTopic(topic);
      MyTalker.instance.info('Unsubscribed from topic: $topic');
    } catch (e) {
      MyTalker.instance.info("Failed to unsubscribe from topic $topic");
      throw ("Failed to unsubscribe from topic $topic: ${e.toString()}");
    }
  }

  Future<void> sendNotificationToToken({
    required Map<String, dynamic> data,
    required String toToken,
    required String screenTo,
    required String title,
    required String body,
    required String type,
  }) async {
    try {
      final endPoint =
          'https://fcm.googleapis.com/v1/projects/$_firebaseProjectName/messages:send';

      Map<String, dynamic> notificationPayload = {
        "message": {
          "token": toToken,
          "notification": {
            "title": title,
            "body": body,
          },
          "data": {
            "data": jsonEncode(data),
            "type": type,
            "screen_to": screenTo,
          },
          "android": {
            "notification": {
              "click_action": "FLUTTER_NOTIFICATION_CLICK",
              "sound": "default",
            },
            "priority": "high",
          },
        },
      };
      String token = await getFcmAccessToken();
      final response = await _dio.post(
        endPoint,
        data: notificationPayload,
        options: Options(headers: {
          'Authorization': 'Bearer $token',
        }),
      );

      MyTalker.instance.info('FCM Response: ${response.statusCode}');
      MyTalker.instance.info('Response body: ${response.data}');
    } catch (e) {
      MyTalker.instance.info('Error sending notification to token');
    }
  }

  Future<void> sendNotificationToTopic({
    required Map<String, dynamic> data,
    required String screenTo,
    required String title,
    required String body,
    required String topic,
    required String type,
  }) async {
    MyTalker.instance
        .info('send Notification to topic function with title $title');
    try {
      final endPoint =
          'https://fcm.googleapis.com/v1/projects/$_firebaseProjectName/messages:send';

      Map<String, dynamic> notificationPayload = {
        "message": {
          "topic": topic,
          "notification": {
            "title": title,
            "body": body,
          },
          "data": {
            "data": jsonEncode(data),
            "type": type,
            "screen_to": screenTo,
          },
          "android": {
            "notification": {
              "click_action": "FLUTTER_NOTIFICATION_CLICK",
              "sound": "default",
            },
            "priority": "high",
          },
        },
      };
      String token = await getFcmAccessToken();
      final response = await _dio.post(
        endPoint,
        data: notificationPayload,
        options: Options(headers: {
          'Authorization': 'Bearer $token',
        }),
      );

      MyTalker.instance.info('FCM Response: ${response.statusCode}');
      MyTalker.instance.info('Response body: ${response.data}');
    } catch (e) {
      MyTalker.instance.info('Error sending notification to topic');
    }
  }

  Future<String> getFcmAccessToken() async {
    try {
      final jsonString =
      await rootBundle.loadString('assets/json/service_account.json');
      final credentials =
      auth.ServiceAccountCredentials.fromJson(json.decode(jsonString));
      final scopes = ['https://www.googleapis.com/auth/firebase.messaging'];
      final client = await auth.clientViaServiceAccount(credentials, scopes);
      final accessToken = client.credentials.accessToken.data;
      MyTalker.instance.info('Access token retrieved');
      return accessToken;
    } catch (e) {
      MyTalker.instance.error('Error loading service account credentials');
      rethrow;
    }
  }

  Future<void> sendOrderNotification({
    required Map<String, dynamic> data,
    required String title,
    required String body,
    required String type,
  }) async {
    // Log the notification attempt
    MyTalker.instance.info("Order Created, now sending notification");

    // Fetch all admin users
    final adminUsers = await FirebaseFirestore.instance
        .collection('users')
        .where('AccountType', isEqualTo: 'Admin')
        .get();

    // Extract tokens
    final tokens = adminUsers.docs
        .map((doc) => doc.data()['Token'] as String?)
        .where((token) => token != null)
        .toList();

    // Check if tokens exist
    if (tokens.isEmpty) {
      MyTalker.instance.error("No admin tokens found");
      return;
    }

    // Send notifications to each token
    for (final token in tokens) {
      try {
        await sendNotificationToToken(
          toToken: token!,
          data: data,
          title: title,
          body: body,
          screenTo: AppRoute.CHAT,
          type: type,
        );
      } catch (e) {
        MyTalker.instance.error('Failed to send notification to token: $token');
      }
    }

    MyTalker.instance.info("Notifications sent to ${tokens.length} admin(s)");
  }
}

// Process and save notifications
void _processNotification(RemoteMessage message) {
  if (message.notification != null) {
    // MyTalker.instance.verbose("send notification");
    NotificationManager.instance.showNotification(message);

    final data =
    message.data['data'] != null ? jsonDecode(message.data['data']) : {};
    final cardCode = data['cardCode']?.toString() ?? '';
    final invoiceCode = data['invoiceCode']?.toString() ?? '';
  } else {
    MyTalker.instance.error("Failed to extract notification data.");
  }
}
