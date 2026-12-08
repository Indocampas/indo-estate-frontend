// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
//
// import '../../app/router/app_router.dart';
// import '../../features/authentication/data/session_provider.dart';
//
// void requireLogin(
//   BuildContext context,
//   WidgetRef ref, {
//   required String feature,
//   required VoidCallback onAllowed,
// }) {
//   if (ref.read(sessionProvider).isLoggedIn) {
//     onAllowed();
//     return;
//   }
//   ref
//       .read(returnToProvider.notifier)
//       .set(GoRouterState.of(context).uri.toString());
//   context.push(
//     '${AppRoutes.loginRequired}?feature=${Uri.encodeQueryComponent(feature)}',
//   );
// }
//
// void finishSignIn(BuildContext context, WidgetRef ref) {
//   final back = ref.read(returnToProvider);
//   if (back != null) {
//     ref.read(returnToProvider.notifier).set(null);
//     context.go(back);
//   } else {
//     context.go(AppRoutes.roleSelection);
//   }
// }
