// import 'dart:math' as math;
//
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../../features/authentication/data/auth_repository.dart';
// import 'package:go_router/go_router.dart';
// import 'package:indo_estate/core/widgets/logout_confirm_dialog.dart';
//
// import '../../app/router/app_router.dart';
// import '../../app/theme/app_colors.dart';
// import '../../core/auth/auth_provider.dart';
// import '../../core/utils/app_session_store.dart';
// import '../../features/role_switcher/data/app_mode_provider.dart';
// import '../../features/role_switcher/presentation/mode_switch.dart';
//
// class AppDrawer extends ConsumerWidget {
//   const AppDrawer({super.key});
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final auth = ref.watch(authProvider);
//     final seller =
//         (ref.watch(appModeProvider) ?? AppMode.buyer) == AppMode.seller;
//     final screen = MediaQuery.of(context).size;
//     final topInset = MediaQuery.of(context).padding.top;
//
//     final width = math.min(screen.width * 0.72, 290.0);
//
//     Widget item(IconData icon, Color color, String label,
//         void Function(BuildContext) onTap) {
//       return Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
//         child: ListTile(
//           dense: true,
//           visualDensity: const VisualDensity(vertical: -1),
//           shape:
//               RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 10),
//           leading: Container(
//             width: 34,
//             height: 34,
//             decoration: BoxDecoration(
//               color: color.withValues(alpha: .12),
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Icon(icon, size: 19, color: color),
//           ),
//           title: Text(label,
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//               style:
//                   const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
//           onTap: () {
//             final navContext =
//                 Navigator.of(context, rootNavigator: true).context;
//             Navigator.of(context).pop();
//             onTap(navContext);
//           },
//         ),
//       );
//     }
//
//     final initial = auth.isLoggedIn && auth.name.trim().isNotEmpty
//         ? auth.name.trim()[0].toUpperCase()
//         : 'G';
//
//     return Drawer(
//       width: width,
//       backgroundColor: AppColors.background,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             width: double.infinity,
//             padding: EdgeInsets.fromLTRB(16, topInset + 16, 16, 16),
//             decoration: const BoxDecoration(gradient: AppColors.brandGradient),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(children: [
//                   Container(
//                     width: 30,
//                     height: 30,
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(9),
//                     ),
//                     child: const Icon(Icons.home_rounded,
//                         size: 19, color: AppColors.royalBlueDark),
//                   ),
//                   const SizedBox(width: 8),
//                   const Text.rich(TextSpan(children: [
//                     TextSpan(
//                         text: 'Indo ',
//                         style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 17,
//                             fontWeight: FontWeight.w900)),
//                     TextSpan(
//                         text: 'Estate',
//                         style: TextStyle(
//                             color: Color(0xFF9BE58F),
//                             fontSize: 17,
//                             fontWeight: FontWeight.w900)),
//                   ])),
//                 ]),
//                 const SizedBox(height: 16),
//                 Row(children: [
//                   CircleAvatar(
//                     radius: 22,
//                     backgroundColor: Colors.white,
//                     child: Text(initial,
//                         style: const TextStyle(
//                             fontSize: 20,
//                             fontWeight: FontWeight.w900,
//                             color: AppColors.royalBlue)),
//                   ),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(auth.isLoggedIn ? auth.name : 'Guest',
//                             maxLines: 1,
//                             overflow: TextOverflow.ellipsis,
//                             style: const TextStyle(
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.w800,
//                                 fontSize: 15)),
//                         Text(seller ? 'Seller mode' : 'Buyer mode',
//                             style: const TextStyle(
//                                 color: Colors.white70, fontSize: 12)),
//                       ],
//                     ),
//                   ),
//                 ]),
//               ],
//             ),
//           ),
//           Expanded(
//             child: ListView(
//               padding: const EdgeInsets.only(top: 10, bottom: 6),
//               children: [
//                 item(Icons.swap_horiz_rounded, AppColors.royalBlue,
//                     'Switch Mode', (ctx) => showSwitchModeDialog(ctx, ref)),
//                 item(
//                     Icons.notifications_none_rounded,
//                     const Color(0xFF3B5BDB),
//                     'Notifications',
//                     (ctx) => ctx.push(AppRoutes.notifications)),
//                 item(Icons.favorite_border_rounded, AppColors.error,
//                     'Saved Properties', (ctx) => ctx.push(AppRoutes.saved)),
//                 item(Icons.settings_outlined, const Color(0xFF6B7C70),
//                     'Settings', (ctx) => ctx.push(AppRoutes.settings)),
//                 item(Icons.help_outline_rounded, AppColors.copper,
//                     'Help & Support', (ctx) => ctx.push(AppRoutes.help)),
//                 item(Icons.call_outlined, const Color(0xFF9C36B5), 'Contact Us',
//                     (ctx) => ctx.push(AppRoutes.contact)),
//               ],
//             ),
//           ),
//           const Divider(height: 1),
//           SafeArea(
//             top: false,
//             child: Padding(
//               padding: const EdgeInsets.symmetric(vertical: 6),
//               child: item(
//                 auth.isLoggedIn ? Icons.logout_rounded : Icons.login_rounded,
//                 auth.isLoggedIn ? AppColors.error : AppColors.royalBlue,
//                 auth.isLoggedIn ? 'Logout' : 'Login / Register',
//                 (ctx) async {
//                   if (auth.isLoggedIn && !await confirmLogout(ctx)) return;
//                   await AppSessionStore.clear();
//                   ref.read(authProvider.notifier).signOut();
//                   await AuthSessionStore.clear();
//                   if (ctx.mounted) ctx.go(AppRoutes.login);
//                 },
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/authentication/data/auth_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:indo_estate/core/widgets/logout_confirm_dialog.dart';

import '../../app/router/app_router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/auth/auth_provider.dart';
import '../../core/utils/app_session_store.dart';
import '../../features/role_switcher/data/app_mode_provider.dart';
import '../../features/role_switcher/presentation/mode_switch.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final seller =
        (ref.watch(appModeProvider) ?? AppMode.buyer) == AppMode.seller;
    final screen = MediaQuery.of(context).size;
    final topInset = MediaQuery.of(context).padding.top;

    final width = math.min(screen.width * 0.72, 290.0);

    Widget item(IconData icon, Color color, String label,
        void Function(BuildContext) onTap) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
        child: ListTile(
          dense: true,
          visualDensity: const VisualDensity(vertical: -1),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          leading: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 19, color: color),
          ),
          title: Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
          onTap: () {
            final navContext =
                Navigator.of(context, rootNavigator: true).context;
            Navigator.of(context).pop();
            onTap(navContext);
          },
        ),
      );
    }

    final initial = auth.isLoggedIn && auth.name.trim().isNotEmpty
        ? auth.name.trim()[0].toUpperCase()
        : 'G';

    return Drawer(
      width: width,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(16, topInset + 16, 16, 16),
            decoration: const BoxDecoration(gradient: AppColors.brandGradient),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(Icons.home_rounded,
                        size: 19, color: AppColors.royalBlueDark),
                  ),
                  const SizedBox(width: 8),
                  const Text.rich(TextSpan(children: [
                    TextSpan(
                        text: 'Indo ',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w900)),
                    TextSpan(
                        text: 'Estate',
                        style: TextStyle(
                            color: Color(0xFF9BE58F),
                            fontSize: 17,
                            fontWeight: FontWeight.w900)),
                  ])),
                ]),
                const SizedBox(height: 16),
                Row(children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: Colors.white,
                    child: Text(initial,
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: AppColors.royalBlue)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(auth.isLoggedIn ? auth.name : 'Guest',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 15)),
                        Text(seller ? 'Seller mode' : 'Buyer mode',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                ]),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(top: 10, bottom: 6),
              children: [
                item(Icons.swap_horiz_rounded, AppColors.royalBlue,
                    'Switch Mode', (ctx) => showSwitchModeDialog(ctx, ref)),
                item(
                    Icons.notifications_none_rounded,
                    const Color(0xFF3B5BDB),
                    'Notifications',
                    (ctx) => ctx.push(AppRoutes.notifications)),
                item(Icons.favorite_border_rounded, AppColors.error,
                    'Saved Properties', (ctx) => ctx.push(AppRoutes.saved)),
                item(
                    Icons.auto_graph_rounded,
                    AppColors.royalBlue,
                    'Smart Property Tools',
                    (ctx) => ctx.push(AppRoutes.saveSearch)),
                item(
                    Icons.compare_arrows_rounded,
                    AppColors.royalBlue,
                    'Compare Properties',
                    (ctx) => ctx.push(AppRoutes.compareProperties)),
                item(Icons.settings_outlined, const Color(0xFF6B7C70),
                    'Settings', (ctx) => ctx.push(AppRoutes.settings)),
                item(Icons.help_outline_rounded, AppColors.copper,
                    'Help & Support', (ctx) => ctx.push(AppRoutes.help)),
                item(Icons.call_outlined, const Color(0xFF9C36B5), 'Contact Us',
                    (ctx) => ctx.push(AppRoutes.contact)),
              ],
            ),
          ),
          const Divider(height: 1),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: item(
                auth.isLoggedIn ? Icons.logout_rounded : Icons.login_rounded,
                auth.isLoggedIn ? AppColors.error : AppColors.royalBlue,
                auth.isLoggedIn ? 'Logout' : 'Login / Register',
                (ctx) async {
                  if (auth.isLoggedIn && !await confirmLogout(ctx)) return;
                  await AppSessionStore.clear();
                  ref.read(authProvider.notifier).signOut();
                  await AuthSessionStore.clear();
                  if (ctx.mounted) ctx.go(AppRoutes.login);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
