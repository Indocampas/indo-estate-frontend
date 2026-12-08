// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/widgets.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import '../../app/router/app_router.dart';
// import '../../features/notifications/data/notification_provider.dart';
// import '../auth/auth_provider.dart';
// import 'push_manager.dart';
//
// class PushBinder extends ConsumerStatefulWidget {
//   const PushBinder({super.key, required this.child});
//
//   final Widget child;
//
//   @override
//   ConsumerState<PushBinder> createState() => _PushBinderState();
// }
//
// class _PushBinderState extends ConsumerState<PushBinder> {
//   @override
//   void initState() {
//     super.initState();
//
//     ref.listenManual<bool>(
//       authProvider.select((a) => a.isLoggedIn),
//       (previous, loggedIn) {
//         final manager = ref.read(pushManagerProvider);
//
//         if (loggedIn) {
//           manager.start(
//             onForeground: _onForeground,
//             onOpened: _onOpened,
//             onLocalOpened: _onLocalOpened,
//             guest: false,
//           );
//         } else if (!kIsWeb) {
//           manager.start(
//             onForeground: _onForeground,
//             onOpened: _onOpened,
//             onLocalOpened: _onLocalOpened,
//             guest: true,
//           );
//         }
//       },
//       fireImmediately: true,
//     );
//   }
//
//   void _onForeground(RemoteMessage message) {
//     ref.invalidate(notificationsProvider);
//     ref.invalidate(unreadCountProvider);
//   }
//
//   void _onOpened(RemoteMessage message) {
//     _openNotification(message.data);
//   }
//
//   void _onLocalOpened(Map<String, String> data) {
//     _openNotification(data);
//   }
//
//   void _openNotification(Map<String, dynamic> data) {
//     ref.invalidate(notificationsProvider);
//     ref.invalidate(unreadCountProvider);
//
//     final type = data['type']?.toString();
//     final id = data['relatedId']?.toString();
//     final router = ref.read(appRouterProvider);
//
//     if ((type == 'NEW_PROPERTY' || type == 'PRICE_DROP') &&
//         id != null &&
//         id.isNotEmpty) {
//       router.push(AppRoutes.propertyDetailsPath(id));
//     } else {
//       router.push(AppRoutes.notifications);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) => widget.child;
// }

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indo_estate/features/messages/data/conversation_provider.dart';

import '../../app/router/app_router.dart';
import '../../features/notifications/data/notification_provider.dart';
import '../auth/auth_provider.dart';
import 'notification_router.dart';
import 'push_manager.dart';

class PushBinder extends ConsumerStatefulWidget {
  const PushBinder({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PushBinder> createState() => _PushBinderState();
}

class _PushBinderState extends ConsumerState<PushBinder> {
  @override
  void initState() {
    super.initState();

    ref.listenManual<bool>(
      authProvider.select((a) => a.isLoggedIn),
      (previous, loggedIn) {
        final manager = ref.read(pushManagerProvider);

        if (loggedIn) {
          manager.start(
            onForeground: _onForeground,
            onOpened: _onOpened,
            onLocalOpened: _onLocalOpened,
            guest: false,
          );
        } else if (!kIsWeb) {
          manager.start(
            onForeground: _onForeground,
            onOpened: _onOpened,
            onLocalOpened: _onLocalOpened,
            guest: true,
          );
        }
      },
      fireImmediately: true,
    );
  }

  void _onForeground(RemoteMessage message) {
    ref.invalidate(notificationsProvider);
    ref.invalidate(unreadCountProvider);
    refreshConversations(ref);
  }

  void _onOpened(RemoteMessage message) {
    _openNotification(message.data);
  }

  void _onLocalOpened(Map<String, String> data) {
    _openNotification(data);
  }

  void _openNotification(Map<String, dynamic> data) {
    ref.invalidate(notificationsProvider);
    ref.invalidate(unreadCountProvider);
    refreshConversations(ref);

    final route = routeForNotification(
          data['type']?.toString(),
          data['relatedId']?.toString(),
        ) ??
        AppRoutes.notifications;
    _navigateWhenReady(route);
  }

  Future<void> _navigateWhenReady(String route) async {
    final router = ref.read(appRouterProvider);

    for (var attempt = 0; attempt < 60; attempt++) {
      if (!mounted) return;

      final loggedIn = ref.read(authProvider).isLoggedIn;
      final location = router.routerDelegate.currentConfiguration.uri.path;
      final booting =
          location == AppRoutes.splash || location == AppRoutes.login;

      if (loggedIn && !booting) {
        if (location != route) router.push(route);
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
