import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:prop_crm/app/app_router.dart';
import 'package:prop_crm/core/constants/route_names.dart';
import 'package:prop_crm/core/storage/storage_keys.dart';
import 'package:prop_crm/core/storage/storage_service.dart';
import 'package:prop_crm/features/auth/domain/repositories/auth_repository.dart';
import 'package:prop_crm/firebase_options.dart';

const AndroidNotificationChannel notificationChannel =
    AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'Important application notifications.',
      importance: Importance.high,
    );

const String notificationIcon = '@mipmap/launcher_icon';

final FlutterLocalNotificationsPlugin backgroundNotifications =
    FlutterLocalNotificationsPlugin();

/// Must remain a top-level function.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  DartPluginRegistrant.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  debugPrint('[FCM][BACKGROUND] Message received: ${message.messageId}');

  // Notification payloads are automatically displayed by the OS
  // when the app is in the background.
  // Do not display them again.
  if (message.notification != null) {
    return;
  }

  // Data-only message: display a local notification.
  final title = message.data['title']?.toString();
  final body = message.data['body']?.toString();

  if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
    debugPrint('[FCM][BACKGROUND] Empty notification data.');
    return;
  }

  await backgroundNotifications.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings(notificationIcon),
      iOS: DarwinInitializationSettings(),
    ),
  );

  if (!kIsWeb && Platform.isAndroid) {
    await backgroundNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(notificationChannel);
  }

  await backgroundNotifications.show(
    id:
        message.messageId?.hashCode ??
        DateTime.now().microsecondsSinceEpoch.remainder(2147483647),
    title: title ?? 'Notification',
    body: body ?? '',
    notificationDetails: const NotificationDetails(
      android: AndroidNotificationDetails(
        'high_importance_channel',
        'High Importance Notifications',
        channelDescription: 'Important application notifications.',
        importance: Importance.high,
        priority: Priority.high,
        icon: notificationIcon,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    ),
    payload: jsonEncode(message.data),
  );

  debugPrint('[FCM][BACKGROUND] Local notification displayed.');
}

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  StorageService? _storageService;
  AuthRepository? _authRepository;

  String? _fcmToken;

  bool _initialized = false;
  bool _initializing = false;

  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<RemoteMessage>? _openedSubscription;
  StreamSubscription<String>? _tokenSubscription;

  Map<String, dynamic>? _pendingNavigation;

  String? get fcmToken => _fcmToken;

  // ------------------------------------------------------------
  // INITIALIZATION
  // ------------------------------------------------------------

  Future<void> initialize({
    required StorageService storageService,
    AuthRepository? authRepository,
  }) async {
    if (_initialized || _initializing) return;

    _initializing = true;

    try {
      _storageService = storageService;
      _authRepository = authRepository;

      // Register before handling incoming background messages.
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      await _initializeLocalNotifications();

      final messaging = FirebaseMessaging.instance;

      // Request permission.
      final permission = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      debugPrint('[FCM] Permission: ${permission.authorizationStatus}');

      if (!kIsWeb && Platform.isAndroid) {
        await _localNotifications
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission();
      }

      // Android channel.
      if (!kIsWeb && Platform.isAndroid) {
        await _localNotifications
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.createNotificationChannel(notificationChannel);
      }

      // iOS: We display foreground notifications ourselves.
      await messaging.setForegroundNotificationPresentationOptions(
        alert: false,
        badge: false,
        sound: false,
      );

      // Listen before fetching the token.
      _foregroundSubscription = FirebaseMessaging.onMessage.listen(
        _onForegroundMessage,
        onError: (error) {
          debugPrint('[FCM] Foreground stream error: $error');
        },
      );

      _openedSubscription = FirebaseMessaging.onMessageOpenedApp.listen(
        (message) {
          debugPrint('[FCM] Background notification tapped.');
          _queueNavigation(message.data);
        },
        onError: (error) {
          debugPrint('[FCM] Opened stream error: $error');
        },
      );

      _tokenSubscription = messaging.onRegistered.listen(
        (token) async {
          debugPrint('[FCM] Token refreshed.');

          await _saveToken(token);
          await syncTokenWithBackend();
        },
        onError: (error) {
          debugPrint('[FCM] Token refresh error: $error');
        },
      );

      // Terminated-state notification tap.
      final initialMessage = await messaging.getInitialMessage();

      if (initialMessage != null) {
        debugPrint('[FCM] App opened from terminated state.');
        _queueNavigation(initialMessage.data);
      }

      // Retrieve FCM token.
      await retrieveAndSyncToken();

      // Handle local notification launch.
      final launchDetails = await _localNotifications
          .getNotificationAppLaunchDetails();

      if (launchDetails?.didNotificationLaunchApp ?? false) {
        final payload = launchDetails?.notificationResponse?.payload;

        if (payload != null) {
          _handlePayload(payload);
        }
      }

      _initialized = true;

      debugPrint('[FCM] Notification service initialized.');
    } catch (e, stackTrace) {
      debugPrint('[FCM] Initialization failed: $e');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    } finally {
      _initializing = false;
    }
  }

  // ------------------------------------------------------------
  // LOCAL NOTIFICATION INITIALIZATION
  // ------------------------------------------------------------

  Future<void> _initializeLocalNotifications() async {
    await _localNotifications.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(notificationIcon),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        _handlePayload(response.payload);
      },
    );
  }

  // ------------------------------------------------------------
  // FCM TOKEN MANAGEMENT
  // ------------------------------------------------------------

  Future<void> retrieveAndSyncToken() async {
    try {
      final messaging = FirebaseMessaging.instance;

      if (!kIsWeb && Platform.isIOS) {
        String? apnsToken;

        for (int i = 0; i < 15; i++) {
          apnsToken = await messaging.getAPNSToken();

          if (apnsToken != null) break;

          await Future.delayed(const Duration(seconds: 1));
        }

        if (apnsToken == null) {
          debugPrint(
            '[FCM] APNs token unavailable. '
            'Cannot safely retrieve iOS FCM token yet.',
          );
          return;
        }
      }

      final token = await messaging.getToken();

      if (token == null || token.isEmpty) {
        debugPrint('[FCM] FCM token is null.');
        return;
      }

      await _saveToken(token);
      await syncTokenWithBackend();
    } catch (e, stackTrace) {
      debugPrint('[FCM] Token retrieval failed: $e');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> _saveToken(String token) async {
    _fcmToken = token;

    await _storageService?.setString(StorageKeys.fcmToken, token);

    debugPrint('[FCM] Token saved successfully.');
  }

  Future<bool> syncTokenWithBackend({AuthRepository? authRepository}) async {
    final repo = authRepository ?? _authRepository;

    final token = _fcmToken ?? _storageService?.getString(StorageKeys.fcmToken);

    if (token == null || token.isEmpty || repo == null) {
      debugPrint('[FCM] Missing token or repository.');
      return false;
    }

    final authToken = _storageService?.getString(StorageKeys.authToken);

    if (authToken == null || authToken.isEmpty) {
      debugPrint('[FCM] User not authenticated. Token cached.');
      return false;
    }

    try {
      final success = await repo.registerFcmToken(token);

      debugPrint('[FCM] Backend registration: $success');

      return success;
    } catch (e, stackTrace) {
      debugPrint('[FCM] Backend registration failed: $e');
      debugPrintStack(stackTrace: stackTrace);
      return false;
    }
  }

  void updateDependencies({
    StorageService? storageService,
    AuthRepository? authRepository,
  }) {
    if (storageService != null) {
      _storageService = storageService;
    }

    if (authRepository != null) {
      _authRepository = authRepository;
    }
  }

  // ------------------------------------------------------------
  // FOREGROUND MESSAGE
  // ------------------------------------------------------------

  Future<void> _onForegroundMessage(RemoteMessage message) async {
    debugPrint('[FCM][FOREGROUND] Received: ${message.messageId}');

    final title =
        message.notification?.title ??
        message.data['title']?.toString() ??
        'Notification';

    final body =
        message.notification?.body ?? message.data['body']?.toString() ?? '';

    if (title.isEmpty && body.isEmpty) {
      debugPrint('[FCM] Empty foreground notification.');
      return;
    }

    final id =
        message.messageId?.hashCode ??
        DateTime.now().microsecondsSinceEpoch.remainder(2147483647);

    await _localNotifications.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'high_importance_channel',
          'High Importance Notifications',
          channelDescription: 'Important application notifications.',
          icon: notificationIcon,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: jsonEncode(message.data),
    );
  }

  // ------------------------------------------------------------
  // NOTIFICATION NAVIGATION
  // ------------------------------------------------------------

  void _queueNavigation(Map<String, dynamic> data) {
    _pendingNavigation = Map<String, dynamic>.from(data);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      handlePendingNavigation();
    });
  }

  void handlePendingNavigation() {
    final data = _pendingNavigation;

    if (data == null) return;

    final navigator = AppRouter.navigatorKey.currentState;

    if (navigator == null) {
      debugPrint('[FCM] Navigator not ready. Navigation queued.');
      return;
    }

    _pendingNavigation = null;

    final route = data['route']?.toString() ?? data['screen']?.toString();

    if (route == null || route.isEmpty) {
      navigator.pushNamed(AppRoutes.notifications);
      return;
    }

    // Only navigate to routes registered by your application.
    final allowedRoutes = <String>{
      AppRoutes.notifications,
      // Add other valid route constants here.
    };

    if (!allowedRoutes.contains(route)) {
      debugPrint('[FCM] Invalid notification route: $route');

      navigator.pushNamed(AppRoutes.notifications);
      return;
    }

    navigator.pushNamed(route);
  }

  void _handlePayload(String? payload) {
    if (payload == null || payload.isEmpty) {
      _queueNavigation({});
      return;
    }

    try {
      final decoded = jsonDecode(payload);

      if (decoded is Map) {
        _queueNavigation(Map<String, dynamic>.from(decoded));
      } else {
        _queueNavigation({});
      }
    } catch (e) {
      debugPrint('[FCM] Invalid notification payload: $e');
      _queueNavigation({});
    }
  }

  // ------------------------------------------------------------
  // CLEANUP
  // ------------------------------------------------------------

  Future<void> disposeListeners() async {
    await _foregroundSubscription?.cancel();
    await _openedSubscription?.cancel();
    await _tokenSubscription?.cancel();

    _foregroundSubscription = null;
    _openedSubscription = null;
    _tokenSubscription = null;

    _initialized = false;
  }
}
