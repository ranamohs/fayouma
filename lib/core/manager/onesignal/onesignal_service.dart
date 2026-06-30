import 'dart:convert';

import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:fayouma/core/caching/caching.dart';
import 'package:fayouma/core/logger/talker.dart';
import 'package:fayouma/core/navigation/navigation.dart';

class OneSignalService {
  OneSignalService._();

  static final OneSignalService instance = OneSignalService._();

  static const String _oneSignalAppId =
      '64726202-0963-4906-ba35-7dd3f44c0d0d';

  Future<void> initialize() async {
    try {
      OneSignal.Debug.setLogLevel(OSLogLevel.verbose);

      OneSignal.initialize(_oneSignalAppId);

      await OneSignal.Notifications.requestPermission(true);

      OneSignal.Notifications.addClickListener((event) async {
        final data = event.notification.additionalData ?? {};

        MyTalker.instance.info('OneSignal notification clicked: $data');

        await _handleNotificationClick(data);
      });

      final isLoggedIn =
          Caching.instance?.readBoolean(CachingKey.IS_LOGIN) ?? false;

      if (isLoggedIn) {
        final userId =
            await Caching.instance?.readSecret(CachingKey.USER_ID) ?? '';

        if (userId.isNotEmpty) {
          await login(userId);
        }
      }

      MyTalker.instance.info('OneSignal initialized successfully');
    } catch (e, stackTrace) {
      MyTalker.instance.error(
        'OneSignal initialization failed: $e',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> login(String userId) async {
    try {
      if (userId.isEmpty) return;

      OneSignal.login(userId);

      MyTalker.instance.info('OneSignal login external id: $userId');
    } catch (e, stackTrace) {
      MyTalker.instance.error(
        'OneSignal login failed: $e',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> logout() async {
    try {
      OneSignal.logout();

      MyTalker.instance.info('OneSignal logout successfully');
    } catch (e, stackTrace) {
      MyTalker.instance.error(
        'OneSignal logout failed: $e',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _handleNotificationClick(Map<String, dynamic> data) async {
    final notificationData = _parseNotificationData(data);

    final type = notificationData['type']?.toString();
    final userType = Caching.instance?.readString(CachingKey.USER_TYPE);

    MyTalker.instance.info('OneSignal notification type: $type');
    MyTalker.instance.info('OneSignal notification data: $notificationData');
    MyTalker.instance.info('Current user type: $userType');

    if (type == 'account_activated') {
      await _openLoginAfterAccountActivated();
      return;
    }

    if (type == 'chat_message') {
      await _openChat(notificationData);
      return;
    }

    if (type == 'trip_started') {
      _openActiveTrip(notificationData);
      return;
    }

    if (type == 'trip_confirmed') {
      if (userType == 'user') {
        _openClientBookingDetails(notificationData);
      } else {
        _openTripDetails(notificationData);
      }
      return;
    }

    if (_isClientBookingNotification(type)) {
      _openClientBookingDetails(notificationData);
      return;
    }

    if (_isDriverTripNotification(type)) {
      _openTripDetails(notificationData);
      return;
    }

    MyTalker.instance.info('Unhandled notification type: $type');
  }

  Future<void> _openLoginAfterAccountActivated() async {
    MyTalker.instance.info(
      'Open login screen from account_activated notification',
    );

    try {
      await logout();
    } catch (e) {
      MyTalker.instance.error('OneSignal logout before login screen failed: $e');
    }

    Caching.instance?.clear();
    await Caching.instance?.clearSecrets();

    NavigationHelper.navigateTo(
      AppRoute.LOGIN,
      clean: true,
    );
  }

  bool _isClientBookingNotification(String? type) {
    return type == 'booking_confirmed' ||
        type == 'booking_rejected' ||
        type == 'booking_declined' ||
        type == 'booking_accepted' ||
        type == 'booking_status_changed';
  }

  bool _isDriverTripNotification(String? type) {
    return type == 'booking_requested' ||
        type == 'booking_cancelled' ||
        type == 'booking';
  }

  Future<void> _openChat(Map<String, dynamic> chatData) async {
    final currentUserId =
        await Caching.instance?.readSecret(CachingKey.USER_ID) ?? '';

    final currentUserName =
        await Caching.instance?.readSecret(CachingKey.USERNAME) ?? '';

    if (currentUserId.isEmpty) {
      MyTalker.instance.error(
        'Can not open chat from notification because current user id is empty',
      );
      return;
    }

    NavigationHelper.navigateTo(
      AppRoute.CHAT,
      arguments: {
        'tripId': chatData['tripId']?.toString() ??
            chatData['trip_id']?.toString(),
        'driverId': chatData['driverId']?.toString() ??
            chatData['driver_id']?.toString(),
        'driverName': chatData['driverName']?.toString() ??
            chatData['driver_name']?.toString(),
        'passengerId': chatData['passengerId']?.toString() ??
            chatData['passenger_id']?.toString(),
        'passengerName': chatData['passengerName']?.toString() ??
            chatData['passenger_name']?.toString(),
        'currentUserId': currentUserId,
        'currentUserName': currentUserName,
        'userName': _getOtherUserName(
          chatData: chatData,
          currentUserId: currentUserId,
        ),
      },
    );
  }

  void _openClientBookingDetails(Map<String, dynamic> data) {
    final bookingId = data['bookingId']?.toString() ??
        data['booking_id']?.toString();

    final tripId = data['tripId']?.toString() ??
        data['trip_id']?.toString();

    MyTalker.instance.info(
      'Open client booking details from notification bookingId=$bookingId tripId=$tripId',
    );

    if (bookingId != null && bookingId.isNotEmpty) {
      NavigationHelper.navigateTo(
        AppRoute.CLIENT_BOOKING_DETAILS,
        arguments: int.tryParse(bookingId) ?? 0,
      );
      return;
    }

    if (tripId != null && tripId.isNotEmpty) {
      MyTalker.instance.error(
        'booking_id is empty, fallback to client trip details using trip_id=$tripId',
      );

      NavigationHelper.navigateTo(
        AppRoute.CLIENT_TRIP_DETAILS,
        arguments: int.tryParse(tripId) ?? 0,
      );
      return;
    }

    MyTalker.instance.error(
      'Can not open booking details because booking_id and trip_id are empty',
    );
  }

  void _openActiveTrip(Map<String, dynamic> data) {
    final tripId = data['tripId']?.toString() ??
        data['trip_id']?.toString();

    MyTalker.instance.info(
      'Open active trip from notification tripId=$tripId',
    );

    if (tripId == null || tripId.isEmpty) {
      MyTalker.instance.error(
        'Can not open active trip because trip_id is empty',
      );
      return;
    }

    final userType = Caching.instance?.readString(CachingKey.USER_TYPE);

    if (userType == 'user') {
      NavigationHelper.navigateTo(
        AppRoute.CLIENT_ACTIVE_TRIP,
        arguments: int.tryParse(tripId) ?? 0,
      );
      return;
    }

    NavigationHelper.navigateTo(
      AppRoute.ACTIVE_TRIP,
      arguments: int.tryParse(tripId) ?? 0,
    );
  }

  void _openTripDetails(Map<String, dynamic> data) {
    final tripId = data['tripId']?.toString() ??
        data['trip_id']?.toString();

    MyTalker.instance.info(
      'Open trip details from notification tripId=$tripId',
    );

    if (tripId == null || tripId.isEmpty) {
      MyTalker.instance.error(
        'Can not open trip details because trip_id is empty',
      );
      return;
    }

    NavigationHelper.navigateTo(
      AppRoute.TRIP_DETAILS,
      arguments: int.tryParse(tripId) ?? 0,
    );
  }

  String _getOtherUserName({
    required Map<String, dynamic> chatData,
    required String currentUserId,
  }) {
    final driverId = chatData['driverId']?.toString() ??
        chatData['driver_id']?.toString();

    final passengerId = chatData['passengerId']?.toString() ??
        chatData['passenger_id']?.toString();

    final driverName = chatData['driverName']?.toString() ??
        chatData['driver_name']?.toString() ??
        '';

    final passengerName = chatData['passengerName']?.toString() ??
        chatData['passenger_name']?.toString() ??
        '';

    if (currentUserId == driverId) {
      return passengerName;
    }

    if (currentUserId == passengerId) {
      return driverName;
    }

    return chatData['userName']?.toString() ??
        chatData['user_name']?.toString() ??
        '';
  }

  Map<String, dynamic> _parseNotificationData(Map<String, dynamic> data) {
    final rawData = data['data'];

    if (rawData is String) {
      try {
        final decoded = jsonDecode(rawData);

        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
      } catch (_) {}
    }

    return data;
  }
}