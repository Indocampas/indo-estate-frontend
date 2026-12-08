// import 'dart:async';
//
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../../features/authentication/data/auth_repository.dart';
// import '../../firebase_options.dart';
// import '../network/api_client.dart';
//
// final GlobalKey<ScaffoldMessengerState> pushMessengerKey =
//     GlobalKey<ScaffoldMessengerState>();
//
// const String _vapidKey = String.fromEnvironment('FCM_VAPID_KEY');
// const String _tokenPref = 'indo_estate_fcm_token';
//
// @pragma('vm:entry-point')
// Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
// }
//
// class PushManager {
//   PushManager(this._api);
//
//   final ApiClient _api;
//   StreamSubscription<String>? _refreshSub;
//   StreamSubscription<RemoteMessage>? _foregroundSub;
//   StreamSubscription<RemoteMessage>? _openedSub;
//   bool _started = false;
//
//   static String get _platform => kIsWeb
//       ? 'web'
//       : (defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android');
//
//   Future<void> start({
//     void Function(RemoteMessage message)? onForeground,
//     void Function(RemoteMessage message)? onOpened,
//   }) async {
//     if (_started) return;
//     _started = true;
//     try {
//       final fm = FirebaseMessaging.instance;
//       final settings =
//           await fm.requestPermission(alert: true, badge: true, sound: true);
//       if (settings.authorizationStatus == AuthorizationStatus.denied) {
//         _started = false;
//         return;
//       }
//       if (!kIsWeb) {
//         await fm.setForegroundNotificationPresentationOptions(
//             alert: true, badge: true, sound: true);
//       }
//       final token = await fm.getToken(
//           vapidKey: kIsWeb && _vapidKey.isNotEmpty ? _vapidKey : null);
//       await _sync(token);
//       _refreshSub = fm.onTokenRefresh.listen(_sync);
//       _foregroundSub = FirebaseMessaging.onMessage.listen((m) {
//         showBanner(m);
//         onForeground?.call(m);
//       });
//       _openedSub = FirebaseMessaging.onMessageOpenedApp.listen((m) {
//         onOpened?.call(m);
//       });
//       final initial = await fm.getInitialMessage();
//       if (initial != null) onOpened?.call(initial);
//     } catch (e) {
//       debugPrint('Push setup skipped: $e');
//       _started = false;
//     }
//   }
//
//   Future<void> _sync(String? token) async {
//     if (token == null || token.isEmpty) return;
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.setString(_tokenPref, token);
//       await _api.postJson('/api/v1/devices', {
//         'token': token,
//         'platform': _platform,
//       });
//     } catch (e) {
//       debugPrint('Could not register device for push: $e');
//     }
//   }
//
//   Future<void> stop() async {
//     await _refreshSub?.cancel();
//     await _foregroundSub?.cancel();
//     await _openedSub?.cancel();
//     _refreshSub = _foregroundSub = _openedSub = null;
//     final wasStarted = _started;
//     _started = false;
//     if (!wasStarted) return;
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final token = prefs.getString(_tokenPref);
//       if (token != null && token.isNotEmpty) {
//         await _api
//             .delete('/api/v1/devices?token=${Uri.encodeQueryComponent(token)}');
//       }
//       await prefs.remove(_tokenPref);
//       await FirebaseMessaging.instance.deleteToken();
//     } catch (e) {
//       debugPrint('Push cleanup skipped: $e');
//     }
//   }
//
//   static void showBanner(RemoteMessage message) {
//     final n = message.notification;
//     final title = n?.title ?? message.data['title'] ?? '';
//     final body = n?.body ?? message.data['body'] ?? '';
//     if (title.toString().isEmpty && body.toString().isEmpty) return;
//     final messenger = pushMessengerKey.currentState;
//     if (messenger == null) return;
//     messenger
//       ..hideCurrentSnackBar()
//       ..showSnackBar(SnackBar(
//         behavior: SnackBarBehavior.floating,
//         duration: const Duration(seconds: 5),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             if (title.toString().isNotEmpty)
//               Text(title.toString(),
//                   style: const TextStyle(fontWeight: FontWeight.w800)),
//             if (body.toString().isNotEmpty)
//               Text(body.toString(),
//                   maxLines: 2, overflow: TextOverflow.ellipsis),
//           ],
//         ),
//       ));
//   }
// }
//
// final pushManagerProvider =
//     Provider<PushManager>((ref) => PushManager(ref.watch(apiClientProvider)));

import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/authentication/data/auth_repository.dart';
import '../../firebase_options.dart';
import '../network/api_client.dart';

const String _vapidKey = String.fromEnvironment('FCM_VAPID_KEY');
const String _tokenPref = 'indo_estate_fcm_token';

const AndroidNotificationChannel _notificationChannel =
    AndroidNotificationChannel(
  'indo_estate_alerts_v2',
  'IndoEstate Notifications',
  description: 'Property updates, enquiries and account notifications',
  importance: Importance.max,
  playSound: true,
  enableVibration: true,
);

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
}

enum PushStatus { enabled, denied, dismissed, failed }

class PushResult {
  const PushResult(this.status, {this.message});

  final PushStatus status;
  final String? message;

  bool get enabled => status == PushStatus.enabled;
}

class PushManager {
  PushManager(this._api);

  final ApiClient _api;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  StreamSubscription<String>? _refreshSub;
  StreamSubscription<RemoteMessage>? _foregroundSub;
  StreamSubscription<RemoteMessage>? _openedSub;

  bool _started = false;
  bool _localInitialized = false;
  bool _guest = false;
  String? _token;

  void Function(RemoteMessage message)? _onForeground;
  void Function(RemoteMessage message)? _onOpened;
  void Function(Map<String, String>)? _localOpenedHandler;

  static String get _platform => kIsWeb
      ? 'web'
      : (defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android');

  Future<void> _initializeLocalNotifications() async {
    if (kIsWeb || _localInitialized) return;
    try {
      const initializationSettings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      );
      await _localNotifications.initialize(
        settings: initializationSettings,
        onDidReceiveNotificationResponse: (response) {
          _handleLocalNotificationTap(response.payload);
        },
      );
      final androidPlugin =
          _localNotifications.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(_notificationChannel);
      _localInitialized = true;
    } catch (e, st) {
      debugPrint('Local notification setup failed: $e');
      debugPrintStack(stackTrace: st);
    }
  }

  void _handleLocalNotificationTap(String? payload) {
    if (payload == null || payload.isEmpty) return;
    try {
      final decoded = jsonDecode(payload);
      if (decoded is! Map) return;
      final data = decoded.map<String, String>(
        (key, value) => MapEntry(key.toString(), value.toString()),
      );
      _localOpenedHandler?.call(data);
    } catch (e) {
      debugPrint('Could not read notification payload: $e');
    }
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    if (!_localInitialized) return;

    final title =
        message.notification?.title ?? message.data['title']?.toString() ?? '';
    final body =
        message.notification?.body ?? message.data['body']?.toString() ?? '';
    if (title.isEmpty && body.isEmpty) return;

    try {
      await _localNotifications.show(
        id: message.hashCode,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'indo_estate_alerts_v2',
            'IndoEstate Notifications',
            channelDescription:
                'Property updates, enquiries and account notifications',
            importance: Importance.max,
            priority: Priority.max,
            playSound: true,
            enableVibration: true,
            icon: '@mipmap/ic_launcher',
            styleInformation: BigTextStyleInformation(''),
          ),
        ),
        payload: jsonEncode(message.data),
      );
    } catch (e) {
      debugPrint('Could not show foreground notification: $e');
    }
  }

  Future<AuthorizationStatus> permissionStatus() async {
    final s = await FirebaseMessaging.instance.getNotificationSettings();
    return s.authorizationStatus;
  }

  Future<PushResult> start({
    void Function(RemoteMessage message)? onForeground,
    void Function(RemoteMessage message)? onOpened,
    void Function(Map<String, String> data)? onLocalOpened,
    bool guest = false,
  }) async {
    if (onForeground != null) _onForeground = onForeground;
    if (onOpened != null) _onOpened = onOpened;
    if (onLocalOpened != null) _localOpenedHandler = onLocalOpened;

    if (_started) {
      final modeChanged = _guest != guest;
      _guest = guest;
      if (modeChanged) await _sync(_token);
      return const PushResult(PushStatus.enabled);
    }

    _guest = guest;
    _started = true;

    try {
      await _initializeLocalNotifications();

      final fm = FirebaseMessaging.instance;
      final settings = await fm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      final status = settings.authorizationStatus;
      if (status == AuthorizationStatus.denied) {
        _started = false;
        return const PushResult(
          PushStatus.denied,
          message: 'Notifications are blocked for this site/app.',
        );
      }
      if (status == AuthorizationStatus.notDetermined) {
        _started = false;
        return const PushResult(
          PushStatus.dismissed,
          message: 'The permission prompt was dismissed.',
        );
      }

      if (!kIsWeb) {
        await fm.setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
      }

      final token = await fm.getToken(
        vapidKey: kIsWeb && _vapidKey.isNotEmpty ? _vapidKey : null,
      );
      await _sync(token);

      _refreshSub = fm.onTokenRefresh.listen((newToken) {
        _sync(newToken);
      });

      _foregroundSub = FirebaseMessaging.onMessage.listen((message) async {
        await _showForegroundNotification(message);
        _onForeground?.call(message);
      });

      _openedSub = FirebaseMessaging.onMessageOpenedApp.listen((message) {
        _onOpened?.call(message);
      });

      final initial = await fm.getInitialMessage();
      if (initial != null) {
        _onOpened?.call(initial);
      }

      if (!kIsWeb) {
        final launchDetails =
            await _localNotifications.getNotificationAppLaunchDetails();
        if (launchDetails?.didNotificationLaunchApp == true) {
          _handleLocalNotificationTap(
            launchDetails?.notificationResponse?.payload,
          );
        }
      }

      return const PushResult(PushStatus.enabled);
    } catch (e, stackTrace) {
      debugPrint('Push setup failed: $e');
      debugPrintStack(stackTrace: stackTrace);
      _started = false;
      return PushResult(PushStatus.failed, message: e.toString());
    }
  }

  Future<Map<String, dynamic>> sendTest() =>
      _api.postJson('/api/v1/devices/test', <String, dynamic>{});

  Future<void> _sync(String? token) async {
    if (token == null || token.isEmpty) return;
    _token = token;

    final path = _guest ? '/api/v1/devices/guest' : '/api/v1/devices';

    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        await _api.postJson(path, {'token': token, 'platform': _platform});
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_tokenPref, token);
        debugPrint(
            'FCM device token registered (${_guest ? 'guest' : 'account'})');
        return;
      } catch (e) {
        debugPrint('Could not register device (try ${attempt + 1}): $e');
        await Future<void>.delayed(Duration(seconds: 2 * (attempt + 1)));
      }
    }
  }

  Future<void> stop() async {
    await _refreshSub?.cancel();
    await _foregroundSub?.cancel();
    await _openedSub?.cancel();
    _refreshSub = null;
    _foregroundSub = null;
    _openedSub = null;

    final wasStarted = _started;
    _started = false;
    _onForeground = null;
    _onOpened = null;
    _localOpenedHandler = null;
    if (!wasStarted) return;

    final prefs = await SharedPreferences.getInstance();
    final token = _token ?? prefs.getString(_tokenPref);
    await prefs.remove(_tokenPref);
    _token = null;

    try {
      if (token != null && token.isNotEmpty) {
        await _api.delete(
          '/api/v1/devices?token=${Uri.encodeQueryComponent(token)}',
        );
      }
    } catch (e) {
      debugPrint('Could not remove device token from backend: $e');
    }

    try {
      await FirebaseMessaging.instance.deleteToken();
    } catch (e) {
      debugPrint('Could not delete Firebase token: $e');
    }
  }
}

final pushManagerProvider = Provider<PushManager>(
  (ref) => PushManager(ref.watch(apiClientProvider)),
);
