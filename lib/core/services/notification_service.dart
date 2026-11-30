import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path_provider/path_provider.dart';
import 'package:prop_crm/app/app_router.dart';
import 'package:prop_crm/core/constants/route_names.dart';
import 'package:prop_crm/core/storage/storage_keys.dart';
import 'package:prop_crm/core/storage/storage_service.dart';
import 'package:prop_crm/features/auth/domain/repositories/auth_repository.dart';
import 'package:prop_crm/firebase_options.dart';

/// Background FCM handler — must be top-level and annotated.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint(
    '[FCM:BG] id=${message.messageId} | '
    'title=${message.notification?.title ?? message.data['title']}',
  );
}

/// Centralised notification service for Prop CRM (Salon Craft).
///
/// Handles FCM remote messages and flutter_local_notifications for both Android and iOS.
/// Call [NotificationService.initialize()] in [main()] after initializing Firebase.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  StorageService? _storageService;
  AuthRepository? _authRepository;
  String? _fcmToken;

  String? get fcmToken => _fcmToken;

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'Used for important Prop CRM notifications.',
    importance: Importance.high,
  );

  // ── Initialization ────────────────────────────────────────────────────────────

  static Future<void> initialize({
    StorageService? storageService,
    AuthRepository? authRepository,
  }) async {
    instance._storageService = storageService;
    instance._authRepository = authRepository;

    // 1. Register background handler
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    final messaging = FirebaseMessaging.instance;

    // 2. Request permissions for iOS and web
    final settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    debugPrint('[FCM] Permission status: ${settings.authorizationStatus}');

    // 3. Android 13+ runtime notification permission
    if (!kIsWeb && Platform.isAndroid) {
      await instance._localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    }

    // 4. Initialise local notifications plugin
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/launcher_icon',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await instance._localNotifications.initialize(
      settings: const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        debugPrint('[FCM:local] tapped payload=${response.payload}');
        instance._handleNotificationTap(response.payload);
      },
    );

    // 5. Create Android high-importance channel
    await instance._localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);

    // 6. Set iOS foreground presentation (delegated to flutter_local_notifications to avoid duplicates)
    await messaging.setForegroundNotificationPresentationOptions(
      alert: false,
      badge: true,
      sound: false,
    );

    // 7. Fetch & persist FCM token
    await instance._retrieveAndSyncToken(messaging);

    // Listen for token refreshes
    // ignore: deprecated_member_use
    messaging.onTokenRefresh.listen((token) async {
      debugPrint('[FCM] Token refreshed: $token');
      await instance._saveAndRegisterToken(token);
    });

    // 8. Listen for foreground messages
    FirebaseMessaging.onMessage.listen(instance._onForegroundMessage);

    // 9. Background open (app was in background, user tapped notification)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage msg) {
      debugPrint('[FCM:BG-open] id=${msg.messageId}');
      instance._handleMessageNavigation(msg.data);
    });

    // 10. Terminated open (app was terminated, user tapped notification)
    final initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) {
      debugPrint('[FCM:terminated-open] id=${initialMessage.messageId}');
      instance._handleMessageNavigation(initialMessage.data);
    }
  }

  // ── Token Management ──────────────────────────────────────────────────────────

  Future<void> _retrieveAndSyncToken(FirebaseMessaging messaging) async {
    try {
      if (!kIsWeb && Platform.isIOS) {
        String? apnsToken = await messaging.getAPNSToken();
        int attempts = 0;
        while (apnsToken == null && attempts < 10) {
          await Future.delayed(const Duration(seconds: 1));
          apnsToken = await messaging.getAPNSToken();
          attempts++;
        }

        if (apnsToken == null) {
          debugPrint(
            '[FCM] APNS token is null after $attempts attempts. Note: iOS Simulators cannot receive remote APNs notifications.',
          );
        } else {
          debugPrint('[FCM] APNS token obtained successfully.');
        }
      }

      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      if (token != null) {
        debugPrint('[FCM] FCM registration token: $token');
        await _saveAndRegisterToken(token);
      }
    } catch (e) {
      debugPrint('[FCM] Failed to get token: $e');
    }
  }

  Future<void> _saveAndRegisterToken(String token) async {
    _fcmToken = token;
    if (_storageService != null) {
      await _storageService!.setString(StorageKeys.fcmToken, token);
    }
    // If user is already authenticated, register with the backend
    await syncTokenWithBackend();
  }

  /// Syncs the current FCM token with the backend API
  Future<bool> syncTokenWithBackend([AuthRepository? authRepository]) async {
    final repo = authRepository ?? _authRepository;
    final token = _fcmToken ?? _storageService?.getString(StorageKeys.fcmToken);

    if (token == null || token.isEmpty || repo == null) {
      return false;
    }

    final authToken = _storageService?.getString(StorageKeys.authToken);
    if (authToken == null || authToken.isEmpty) {
      // User is not authenticated yet; token is cached and will sync on login
      return false;
    }

    try {
      final success = await repo.registerFcmToken(token);
      debugPrint('[FCM] Synced FCM token with backend: success=$success');
      return success;
    } catch (e) {
      debugPrint('[FCM] Failed to sync token with backend: $e');
      return false;
    }
  }

  void updateDependencies({
    StorageService? storageService,
    AuthRepository? authRepository,
  }) {
    if (storageService != null) _storageService = storageService;
    if (authRepository != null) _authRepository = authRepository;
  }

  // ── Foreground message handler ────────────────────────────────────────────────

  Future<void> _onForegroundMessage(RemoteMessage message) async {
    debugPrint(
      '[FCM:FG] id=${message.messageId} | '
      'title=${message.notification?.title ?? message.data['title']}',
    );

    final notification = message.notification;
    final title =
        notification?.title ??
        message.data['title'] as String? ??
        'Notification';
    final body = notification?.body ?? message.data['body'] as String? ?? '';

    final imageUrl =
        notification?.android?.imageUrl ??
        notification?.apple?.imageUrl ??
        message.data['image'] as String? ??
        message.data['imageUrl'] as String?;

    BigPictureStyleInformation? bigPicture;
    String? iosImagePath;

    if (imageUrl != null && imageUrl.isNotEmpty) {
      final androidBitmap = await _downloadBitmap(imageUrl);
      if (androidBitmap != null) {
        bigPicture = BigPictureStyleInformation(
          androidBitmap,
          largeIcon: androidBitmap,
          contentTitle: title,
          summaryText: body,
        );
      }
      iosImagePath = await _downloadFile(imageUrl, 'fcm_img.jpg');
    }

    final id =
        notification?.hashCode ??
        (DateTime.now().millisecondsSinceEpoch ~/ 1000).abs();

    await _localNotifications.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          icon: '@mipmap/launcher_icon',
          importance: Importance.high,
          priority: Priority.high,
          styleInformation: bigPicture,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          attachments: iosImagePath != null
              ? [DarwinNotificationAttachment(iosImagePath)]
              : null,
        ),
      ),
      payload: message.data.isNotEmpty ? jsonEncode(message.data) : null,
    );
  }

  // ── Notification Tap Navigation ───────────────────────────────────────────────

  void _handleNotificationTap(String? payload) {
    if (payload == null || payload.isEmpty) {
      _navigateTo(AppRoutes.notifications);
      return;
    }

    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map<String, dynamic>) {
        _handleMessageNavigation(decoded);
        return;
      }
    } catch (_) {}

    _navigateTo(AppRoutes.notifications);
  }

  void _handleMessageNavigation(Map<String, dynamic> data) {
    final route = data['route'] as String? ?? data['screen'] as String?;
    if (route != null && route.isNotEmpty) {
      _navigateTo(route);
    } else {
      _navigateTo(AppRoutes.notifications);
    }
  }

  void _navigateTo(String routeName) {
    final nav = AppRouter.navigatorKey.currentState;
    if (nav != null) {
      nav.pushNamed(routeName);
    } else {
      debugPrint(
        '[FCM] Navigator state was null when trying to route to $routeName',
      );
    }
  }

  // ── Image download helpers (using Dio) ────────────────────────────────────────

  static final _dio = Dio(
    BaseOptions(connectTimeout: const Duration(seconds: 10)),
  );

  static Future<ByteArrayAndroidBitmap?> _downloadBitmap(String url) async {
    try {
      final response = await _dio.get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      if (response.statusCode == 200 && response.data != null) {
        return ByteArrayAndroidBitmap(Uint8List.fromList(response.data!));
      }
    } catch (e) {
      debugPrint('[NotificationService] bitmap download error: $e');
    }
    return null;
  }

  static Future<String?> _downloadFile(String url, String fileName) async {
    try {
      final dir = await getTemporaryDirectory();
      final filePath = '${dir.path}/$fileName';
      final response = await _dio.get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      if (response.statusCode == 200 && response.data != null) {
        await File(filePath).writeAsBytes(response.data!);
        return filePath;
      }
    } catch (e) {
      debugPrint('[NotificationService] file download error: $e');
    }
    return null;
  }
}
