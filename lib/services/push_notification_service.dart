import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../core/network/api_client.dart';
import '../core/network/api_endpoints.dart';
import 'auth_service.dart';

const AndroidNotificationChannel _highImportanceChannel =
    AndroidNotificationChannel(
  'vaishnavi_beauty_high_importance',
  'Vaishnavi Beauty Notifications',
  description: 'Booking updates, reminders, and promotional offers.',
  importance: Importance.max,
  playSound: true,
  enableVibration: true,
);

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
  debugPrint(
    '📩 [FCM Background] ${message.notification?.title}: ${message.notification?.body}',
  );
}

class PushNotificationService {
  static final PushNotificationService instance =
      PushNotificationService._internal();
  PushNotificationService._internal();

  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  String? _fcmToken;
  String? _lastSyncedUserId;
  bool _initialized = false;

  String? get fcmToken => _fcmToken;

  Future<void> _initLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _localNotifications.initialize(settings: initSettings);

    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.createNotificationChannel(_highImportanceChannel);
      await androidPlugin.requestNotificationsPermission();
    }
  }

  Future<void> showLocalNotification({
    required String title,
    required String body,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      _highImportanceChannel.id,
      _highImportanceChannel.name,
      channelDescription: _highImportanceChannel.description,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      icon: '@mipmap/ic_launcher',
    );
    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    final details = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
    );

    await _localNotifications.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: body,
      notificationDetails: details,
    );
  }

  Future<void> init() async {
    if (_initialized || Firebase.apps.isEmpty) return;

    try {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      await _initLocalNotifications();

      final messaging = FirebaseMessaging.instance;

      // Request runtime notification permission (Android 13+ & iOS)
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      debugPrint('🔔 [FCM Permission]: ${settings.authorizationStatus}');

      // Show heads-up notifications while app is in foreground on iOS
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      // Listen for FCM registration token & token rotations
      messaging.onRegistered.listen((newToken) {
        if (newToken.isNotEmpty) {
          _fcmToken = newToken;
          _lastSyncedUserId = null;
          debugPrint('🔔 [FCM Token onRegistered]: $newToken');
          syncTokenWithBackend();
        }
      });

      // Also sync whenever auth state changes (e.g. user logs in after token is fetched)
      AuthService.instance.addListener(() {
        if (AuthService.instance.isLoggedIn) {
          syncTokenWithBackend();
        } else {
          _lastSyncedUserId = null;
        }
      });

      // Register & explicitly fetch the current FCM token
      await messaging.register();
      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        _fcmToken = token;
        debugPrint('🔔 [FCM Token]: $token');
        await syncTokenWithBackend();
      }

      // Handle foreground push messages -> display real Android heads-up notification
      FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
        final title =
            message.notification?.title ??
            message.data['title']?.toString() ??
            'Vaishnavi Beauty';
        final body =
            message.notification?.body ??
            message.data['body']?.toString() ??
            '';
        debugPrint('🔔 [FCM Foreground] $title: $body');

        await showLocalNotification(title: title, body: body);
      });

      _initialized = true;
    } catch (e) {
      debugPrint('⚠️ PushNotificationService init skipped: $e');
    }
  }

  /// Syncs the device FCM token to the logged-in user's profile in MongoDB
  Future<void> syncTokenWithBackend() async {
    var token = _fcmToken;
    if ((token == null || token.isEmpty) && Firebase.apps.isEmpty == false) {
      try {
        // ignore: deprecated_member_use
        token = await FirebaseMessaging.instance.getToken();
        if (token != null && token.isNotEmpty) {
          _fcmToken = token;
        }
      } catch (_) {}
    }

    final user = AuthService.instance.currentUser;
    if (token == null || token.isEmpty || user == null || user.token == null) {
      return;
    }
    if (user.role == 'admin') return;
    if (_lastSyncedUserId == user.id) return;

    try {
      final response = await ApiClient.instance.patch<Map<String, dynamic>>(
        ApiEndpoints.userProfile,
        body: {'fcmToken': token},
      );
      if (response.success) {
        _lastSyncedUserId = user.id;
        debugPrint('☁️ [FCM] Token synced to backend for user ${user.id}');
      }
    } catch (e) {
      debugPrint('⚠️ [FCM] Failed to sync token: $e');
    }
  }
}
