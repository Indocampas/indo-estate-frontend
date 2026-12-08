//
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import 'constants/app_strings.dart';
// import 'router/app_router.dart';
// import 'theme/app_theme.dart';
//
// class IndoCampasApp extends ConsumerWidget {
//   const IndoCampasApp({super.key});
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final router = ref.watch(appRouterProvider);
//     return MaterialApp.router(
//       title: AppStrings.appName,
//       debugShowCheckedModeBanner: false,
//       theme: AppTheme.light,
//       routerConfig: router,
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import '../core/push/push_binder.dart';
// import '../core/push/push_manager.dart';
// import 'constants/app_strings.dart';
// import 'router/app_router.dart';
// import 'theme/app_theme.dart';
//
// class IndoCampasApp extends ConsumerWidget {
//   const IndoCampasApp({super.key});
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final router = ref.watch(appRouterProvider);
//     return MaterialApp.router(
//       title: AppStrings.appName,
//       debugShowCheckedModeBanner: false,
//       theme: AppTheme.light,
//       scaffoldMessengerKey: pushMessengerKey,
//       builder: (context, child) =>
//           PushBinder(child: child ?? const SizedBox.shrink()),
//       routerConfig: router,
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/push/push_binder.dart';
import '../features/settings/data/language_provider.dart';
import 'constants/app_strings.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class IndoCampasApp extends ConsumerWidget {
  const IndoCampasApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GlobalKey<ScaffoldMessengerState> pushMessengerKey =
        GlobalKey<ScaffoldMessengerState>();
    final router = ref.watch(appRouterProvider);
    final language = ref.watch(languageProvider);
    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: language.locale,
      supportedLocales: [for (final l in AppLanguage.values) l.locale],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      scaffoldMessengerKey: pushMessengerKey,
      builder: (context, child) =>
          PushBinder(child: child ?? const SizedBox.shrink()),
      routerConfig: router,
    );
  }
}
