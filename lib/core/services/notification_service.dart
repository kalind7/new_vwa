import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../config/app_config.dart';
import '../navigation/notification_navigation.dart';
import 'fcm_background_handler.dart';
import 'notification_refresh_notifier.dart';
import 'notification_remote_data_source.dart';

class NotificationService {
  NotificationService({
    FirebaseMessaging? firebaseMessaging,
    FlutterLocalNotificationsPlugin? localNotifications,
    NotificationRemoteDataSource? notificationRemote,
    NotificationRefreshNotifier? refreshNotifier,
  }) : _firebaseMessaging = firebaseMessaging ?? FirebaseMessaging.instance,
       _localNotifications =
           localNotifications ?? FlutterLocalNotificationsPlugin(),
       _notificationRemote = notificationRemote,
       _refreshNotifier = refreshNotifier;

  final FirebaseMessaging _firebaseMessaging;
  final FlutterLocalNotificationsPlugin _localNotifications;
  final NotificationRemoteDataSource? _notificationRemote;
  final NotificationRefreshNotifier? _refreshNotifier;

  static bool _backgroundHandlerRegistered = false;

  Future<void> initialize() async {
    if (!_backgroundHandlerRegistered) {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      _backgroundHandlerRegistered = true;
    }

    await _firebaseMessaging.requestPermission();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings();
    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (response) {
        NotificationNavigation.handlePayload(response.payload);
      },
    );

    final launchDetails =
        await _localNotifications.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp == true) {
      NotificationNavigation.handlePayload(
        launchDetails?.notificationResponse?.payload,
      );
    }

    FirebaseMessaging.onMessage.listen(_handleIncomingMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleOpenedMessage);

    final initialMessage = await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      _handleOpenedMessage(initialMessage);
    }

    _firebaseMessaging.onTokenRefresh.listen((token) {
      registerTokenWithBackend(token);
    });
  }

  Future<String?> getDeviceToken() {
    return _firebaseMessaging.getToken();
  }

  Future<void> registerTokenWithBackend(String token) async {
    if (!AppConfig.enableFirebaseNotifications) {
      return;
    }

    final remote = _notificationRemote;
    if (remote == null || token.isEmpty) {
      return;
    }

    final deviceType = Platform.isIOS ? 'ios' : 'android';
    final result = await remote.registerFcmToken(
      token: token,
      deviceType: deviceType,
    );

    result.fold(
      (failure) => debugPrint('FCM register failed: ${failure.message}'),
      (_) => debugPrint('FCM token registered'),
    );
  }

  Future<void> syncTokenWithBackend() async {
    final token = await getDeviceToken();
    if (token != null && token.isNotEmpty) {
      await registerTokenWithBackend(token);
    }
  }

  Future<void> _handleIncomingMessage(RemoteMessage message) async {
    _refreshNotifier?.notifyRefresh();
    await _showForegroundNotification(message);
  }

  void _handleOpenedMessage(RemoteMessage message) {
    _refreshNotifier?.notifyRefresh();
    final data = Map<String, dynamic>.from(message.data);
    if (data.isNotEmpty) {
      NotificationNavigation.handleRemoteData(data);
      return;
    }
    final notification = message.notification;
    if (notification != null) {
      NotificationNavigation.handlePayload(
        jsonEncode({
          'type': message.data['type'] ?? '',
          'data': message.data,
        }),
      );
    }
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    const androidDetails = AndroidNotificationDetails(
      'vwa_general',
      'General Notifications',
      channelDescription: 'General app notifications for Vehicle Washing App.',
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final payload = jsonEncode({
      'type': message.data['type'] ?? '',
      'data': message.data,
    });

    await _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      details,
      payload: payload,
    );
  }
}
