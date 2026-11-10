import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../features/notifications/data/notification_database.dart';
import '../../features/notifications/domain/notification_model.dart';
import '../../features/transport/domain/line_model.dart';
import '../../features/transport/presentation/line_details_screen.dart';
import '../../firebase_options.dart';
import '../constants/firestore_paths.dart';
import '../constants/routes.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (kIsWeb) return;
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  debugPrint('Background message received: ${message.messageId}');

  // Save the notification received in the background to SQLite.
  final notification = message.notification;
  final title = notification?.title ?? message.data['title'] as String?;
  final body = notification?.body ?? message.data['body'] as String?;

  if ((title == null || title.isNotEmpty) &&
      (body == null || body.isNotEmpty) &&
      (title != null || body != null)) {
    try {
      await NotificationDatabase.instance.save(
        NotificationModel(
          id: message.messageId ?? '${DateTime.now().microsecondsSinceEpoch}',
          title: title ?? 'Waselni',
          body: body ?? '',
          receivedAt: DateTime.now(),
          targetScreen: _targetScreen(message.data),
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('Failed to save background notification: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}

String _targetScreen(Map<String, dynamic> data) {
  final screen = data['screen'];

  if (screen == Routes.home) {
    return Routes.home;
  }

  return Routes.home;
}

class NotificationService {
  NotificationService._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  /// Optional callback invoked whenever a foreground FCM message is saved to
  /// SQLite. Used by the Riverpod provider to refresh its state immediately.
  static VoidCallback? onNotificationReceived;

  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'waselni_updates',
    'Waselni updates',
    description: 'Notifications about transport updates and reports.',
    importance: Importance.high,
  );

  static Future<void> initialize() async {
    if (!kIsWeb) {
      await _localNotifications.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
        onDidReceiveNotificationResponse: _handleLocalNotificationTap,
      );

      await _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(_channel);
    }

    await _requestPermission();

    try {
      final token = await _messaging.getToken();
      debugPrint('FCM registration token: $token');
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null && token != null) {
        await saveTokenForUser(currentUser.uid, token: token);
      }
    } catch (error) {
      debugPrint('FCM token registration skipped or unavailable on this platform: $error');
    }

    _messaging.onTokenRefresh.listen((newToken) {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        saveTokenForUser(currentUser.uid, token: newToken);
      }
    });

    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleRemoteNotificationTap);

    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleRemoteNotificationTap(initialMessage);
    }
  }

  /// Saves the user's FCM push token to Firestore for Cloud Functions targeting.
  static Future<void> saveTokenForUser(
    String userId, {
    String? token,
    FirebaseFirestore? firestore,
  }) async {
    try {
      final fcmToken = token ?? await _messaging.getToken();
      if (fcmToken == null || fcmToken.isEmpty) return;

      final db = firestore ?? FirebaseFirestore.instance;
      await db.collection(FirestorePaths.users).doc(userId).update({
        'fcmToken': fcmToken,
      });
      debugPrint('FCM token saved for user $userId');
    } catch (e) {
      debugPrint('Failed to save FCM token for user $userId: $e');
    }
  }

  static Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint('Notification permission: ${settings.authorizationStatus}');
  }

  static Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final notification = message.notification;
    final title = notification?.title ?? message.data['title'] as String?;
    final body = notification?.body ?? message.data['body'] as String?;

    if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
      return;
    }

    final savedNotification = NotificationModel(
      id: message.messageId ?? '${DateTime.now().microsecondsSinceEpoch}',
      title: title ?? 'Waselni',
      body: body ?? '',
      receivedAt: DateTime.now(),
      targetScreen: _targetScreen(message.data),
    );

    try {
      await NotificationDatabase.instance.save(savedNotification);
      // Notify the Riverpod provider so the badge and list refresh instantly.
      onNotificationReceived?.call();
    } catch (error, stackTrace) {
      debugPrint('Failed to save notification: $error');
      debugPrintStack(stackTrace: stackTrace);
    }

    if (!kIsWeb) {
      await _localNotifications.show(
        id: savedNotification.id.hashCode,
        title: savedNotification.title,
        body: savedNotification.body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        payload: jsonEncode(message.data),
      );
    }
  }

  static void _handleRemoteNotificationTap(RemoteMessage message) {
    _navigateFromData(message.data);
  }

  static void _handleLocalNotificationTap(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null || payload.isEmpty) return;

    try {
      final decoded = jsonDecode(payload);

      if (decoded is Map<String, dynamic>) {
        _navigateFromData(decoded);
      }
    } catch (error) {
      debugPrint('Invalid notification payload: $error');
    }
  }

  static Future<void> _navigateFromData(Map<String, dynamic> data) async {
    final navigator = navigatorKey.currentState;

    if (navigator == null) {
      debugPrint('Navigator is not ready yet.');
      return;
    }

    final screen = data['screen'] as String?;
    final lineId = data['lineId'] as String?;

    if ((screen == Routes.lineDetails || lineId != null) && lineId != null) {
      try {
        final doc = await FirebaseFirestore.instance
            .collection(FirestorePaths.lines)
            .doc(lineId)
            .get();

        if (doc.exists && doc.data() != null) {
          final line = LineModel.fromMap(doc.data()!);
          final initialTab = data['initialTab'] == 'incidents' ? 3 : 0;
          navigator.pushNamed(
            Routes.lineDetails,
            arguments: LineDetailsArguments(
              line: line,
              initialTabIndex: initialTab,
            ),
          );
          return;
        }
      } catch (error) {
        debugPrint('Error navigating to line from notification: $error');
      }
    }

    navigator.pushNamed(_targetScreen(data));
  }
}
