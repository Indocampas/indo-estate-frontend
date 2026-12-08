// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
// import 'package:indo_estate/core/widgets/logout_confirm_dialog.dart';
//
// import '../../../app/router/app_router.dart';
// import '../../../app/theme/app_colors.dart';
// import '../../../core/auth/auth_provider.dart';
// import '../../../core/utils/app_session_store.dart';
// import '../../authentication/data/auth_repository.dart';
// import '../../favourites/data/favourites_provider.dart';
// import '../../notifications/data/notification_provider.dart';
// import '../../properties/data/property_api_repository.dart';
// import '../../role_switcher/data/app_mode_provider.dart';
// import '../../role_switcher/presentation/mode_switch.dart';
//
// class ProfileTab extends ConsumerWidget {
//   const ProfileTab({super.key, this.onMyProperties});
//
//   final VoidCallback? onMyProperties;
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final mode = ref.watch(appModeProvider) ?? AppMode.buyer;
//     final seller = mode == AppMode.seller;
//     final auth = ref.watch(authProvider);
//     final notifCount = ref.watch(unreadCountProvider).valueOrNull ?? 0;
//     final savedCount = ref.watch(favouritesProvider).length;
//     final listingCount = seller
//         ? (ref.watch(mySellerListingsProvider).valueOrNull?.length ?? 0)
//         : 0;
//
//     final account = <_ProfileItem>[
//       if (seller)
//         _ProfileItem(
//             Icons.home_work_outlined, 'My Properties', AppColors.royalBlue, () {
//           if (onMyProperties != null) {
//             onMyProperties!.call();
//           } else {
//             context.go(AppRoutes.sellerHome);
//           }
//         }),
//       _ProfileItem(Icons.manage_search_rounded, 'My Bookings',
//           const Color(0xFFE8590C), () => context.push(AppRoutes.purchases)),
//       _ProfileItem(Icons.favorite_border_rounded, 'Saved Properties',
//           AppColors.error, () => context.push(AppRoutes.saved)),
//       _ProfileItem(Icons.notifications_none_rounded, 'Notifications',
//           const Color(0xFF3B5BDB), () => context.push(AppRoutes.notifications),
//           badge: notifCount),
//     ];
//     final support = <_ProfileItem>[
//       _ProfileItem(Icons.settings_outlined, 'Settings', const Color(0xFF6B7C70),
//           () => context.push(AppRoutes.settings)),
//       _ProfileItem(Icons.help_outline_rounded, 'Help & Support',
//           AppColors.copper, () => context.push(AppRoutes.help)),
//       _ProfileItem(Icons.call_outlined, 'Contact Us', const Color(0xFF9C36B5),
//           () => context.push(AppRoutes.contact)),
//     ];
//
//     final topInset = MediaQuery.of(context).padding.top;
//     final initial = auth.isLoggedIn && auth.name.trim().isNotEmpty
//         ? auth.name.trim()[0].toUpperCase()
//         : 'G';
//
//     return ListView(
//       padding: EdgeInsets.zero,
//       children: [
//         Container(
//           clipBehavior: Clip.antiAlias,
//           decoration: BoxDecoration(
//             gradient: AppColors.brandGradient,
//             borderRadius:
//                 const BorderRadius.vertical(bottom: Radius.circular(30)),
//             boxShadow: [
//               BoxShadow(
//                 color: AppColors.royalBlueDark.withValues(alpha: .28),
//                 blurRadius: 18,
//                 offset: const Offset(0, 8),
//               ),
//             ],
//           ),
//           child: Stack(children: [
//             Positioned(
//               right: -40,
//               top: -50,
//               child: _bubble(170, .09),
//             ),
//             Positioned(
//               left: -30,
//               bottom: -60,
//               child: _bubble(140, .07),
//             ),
//             Padding(
//               padding: EdgeInsets.fromLTRB(20, topInset + 16, 20, 22),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text('My Profile',
//                       style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 20,
//                           fontWeight: FontWeight.w900)),
//                   const SizedBox(height: 18),
//                   Row(children: [
//                     Container(
//                       padding: const EdgeInsets.all(3),
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         color: Colors.white.withValues(alpha: .35),
//                       ),
//                       child: CircleAvatar(
//                         radius: 34,
//                         backgroundColor: Colors.white,
//                         child: Text(initial,
//                             style: const TextStyle(
//                                 fontSize: 28,
//                                 fontWeight: FontWeight.w900,
//                                 color: AppColors.royalBlue)),
//                       ),
//                     ),
//                     const SizedBox(width: 14),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(auth.isLoggedIn ? auth.name : 'Guest User',
//                               maxLines: 1,
//                               overflow: TextOverflow.ellipsis,
//                               style: const TextStyle(
//                                   color: Colors.white,
//                                   fontSize: 19,
//                                   fontWeight: FontWeight.w900)),
//                           if (auth.isLoggedIn && auth.mobile.isNotEmpty)
//                             Text('+91 ${auth.mobile}',
//                                 style: const TextStyle(
//                                     color: Colors.white70, fontSize: 13)),
//                           if (auth.isLoggedIn && auth.email.isNotEmpty)
//                             Text(auth.email,
//                                 maxLines: 1,
//                                 overflow: TextOverflow.ellipsis,
//                                 style: const TextStyle(
//                                     color: Colors.white70, fontSize: 12)),
//                           const SizedBox(height: 8),
//                           if (auth.isLoggedIn)
//                             Container(
//                               padding: const EdgeInsets.symmetric(
//                                   horizontal: 10, vertical: 4),
//                               decoration: BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.circular(20),
//                               ),
//                               child: const Row(
//                                 mainAxisSize: MainAxisSize.min,
//                                 children: [
//                                   Icon(Icons.verified_rounded,
//                                       size: 14, color: AppColors.royalBlue),
//                                   SizedBox(width: 4),
//                                   Text('Verified User',
//                                       style: TextStyle(
//                                           color: AppColors.royalBlue,
//                                           fontWeight: FontWeight.w800,
//                                           fontSize: 11)),
//                                 ],
//                               ),
//                             )
//                           else
//                             FilledButton(
//                               style: FilledButton.styleFrom(
//                                 backgroundColor: Colors.white,
//                                 foregroundColor: AppColors.royalBlue,
//                                 minimumSize: const Size(0, 34),
//                                 padding:
//                                     const EdgeInsets.symmetric(horizontal: 16),
//                               ),
//                               onPressed: () => context.go(AppRoutes.login),
//                               child: const Text('Login / Register'),
//                             ),
//                         ],
//                       ),
//                     ),
//                   ]),
//                   const SizedBox(height: 18),
//                   SizedBox(
//                     width: double.infinity,
//                     child: Material(
//                       color: Colors.white.withValues(alpha: .18),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(14),
//                         side: BorderSide(
//                             color: Colors.white.withValues(alpha: .3)),
//                       ),
//                       clipBehavior: Clip.antiAlias,
//                       child: InkWell(
//                         onTap: () => showSwitchModeDialog(context, ref),
//                         child: Padding(
//                           padding: const EdgeInsets.symmetric(vertical: 11),
//                           child: Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 const Icon(Icons.swap_horiz_rounded,
//                                     color: Colors.white, size: 20),
//                                 const SizedBox(width: 8),
//                                 Text(
//                                     'Switch Mode  (now ${seller ? 'Seller' : 'Buyer'})',
//                                     style: const TextStyle(
//                                         color: Colors.white,
//                                         fontWeight: FontWeight.w800,
//                                         fontSize: 13)),
//                               ]),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ]),
//         ),
//         Padding(
//           padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Container(
//                 padding: const EdgeInsets.symmetric(vertical: 14),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(18),
//                   border: Border.all(color: AppColors.border),
//                 ),
//                 child: Row(children: [
//                   if (seller) ...[
//                     _Stat('$listingCount', 'Listings'),
//                     _divider(),
//                   ],
//                   _Stat('$savedCount', 'Saved'),
//                   _divider(),
//                   _Stat('$notifCount', 'Alerts'),
//                 ]),
//               ),
//               const SizedBox(height: 18),
//               const _SectionLabel('Account'),
//               _MenuCard(items: account),
//               const SizedBox(height: 18),
//               const _SectionLabel('Support'),
//               _MenuCard(items: support),
//               const SizedBox(height: 18),
//               SizedBox(
//                 width: double.infinity,
//                 child: OutlinedButton.icon(
//                   style: OutlinedButton.styleFrom(
//                     foregroundColor: AppColors.error,
//                     side: BorderSide(
//                         color: AppColors.error.withValues(alpha: .5)),
//                     backgroundColor: AppColors.error.withValues(alpha: .05),
//                   ),
//                   onPressed: () async {
//                     if (auth.isLoggedIn && !await confirmLogout(context)) {
//                       return;
//                     }
//                     await AppSessionStore.clear();
//                     await AuthSessionStore.clear();
//                     ref.read(authProvider.notifier).signOut();
//                     if (context.mounted) context.go(AppRoutes.login);
//                   },
//                   icon: const Icon(Icons.logout_rounded),
//                   label: Text(auth.isLoggedIn ? 'Logout' : 'Exit guest mode'),
//                 ),
//               ),
//               const SizedBox(height: 16),
//               Center(
//                 child: Text('Indo Estate  •  Version 1.0.0',
//                     style: Theme.of(context).textTheme.bodySmall),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   static Widget _bubble(double size, double alpha) => Container(
//         width: size,
//         height: size,
//         decoration: BoxDecoration(
//           shape: BoxShape.circle,
//           color: Colors.white.withValues(alpha: alpha),
//         ),
//       );
//
//   static Widget _divider() =>
//       Container(width: 1, height: 32, color: AppColors.border);
// }
//
// class _Stat extends StatelessWidget {
//   const _Stat(this.value, this.label);
//
//   final String value, label;
//
//   @override
//   Widget build(BuildContext context) => Expanded(
//         child: Column(children: [
//           Text(value,
//               style: const TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.w900,
//                   color: AppColors.royalBlue)),
//           const SizedBox(height: 2),
//           Text(label,
//               style: const TextStyle(
//                   fontSize: 12, color: AppColors.textSecondary)),
//         ]),
//       );
// }
//
// class _SectionLabel extends StatelessWidget {
//   const _SectionLabel(this.text);
//
//   final String text;
//
//   @override
//   Widget build(BuildContext context) => Padding(
//         padding: const EdgeInsets.only(left: 4, bottom: 8),
//         child: Text(text,
//             style: const TextStyle(
//                 fontSize: 14,
//                 fontWeight: FontWeight.w900,
//                 color: AppColors.textPrimary)),
//       );
// }
//
// class _MenuCard extends StatelessWidget {
//   const _MenuCard({required this.items});
//
//   final List<_ProfileItem> items;
//
//   @override
//   Widget build(BuildContext context) => Material(
//         color: Colors.white,
//         clipBehavior: Clip.antiAlias,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(18),
//           side: const BorderSide(color: AppColors.border),
//         ),
//         child: Column(children: [
//           for (var i = 0; i < items.length; i++) ...[
//             ListTile(
//               contentPadding:
//                   const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
//               leading: Container(
//                 width: 40,
//                 height: 40,
//                 decoration: BoxDecoration(
//                   color: items[i].color.withValues(alpha: .12),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Icon(items[i].icon, color: items[i].color, size: 22),
//               ),
//               title: Text(items[i].title,
//                   style: const TextStyle(
//                       fontWeight: FontWeight.w700, fontSize: 14)),
//               trailing: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   if (items[i].badge > 0)
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 7, vertical: 3),
//                       decoration: const BoxDecoration(
//                           color: AppColors.error, shape: BoxShape.circle),
//                       child: Text('${items[i].badge}',
//                           style: const TextStyle(
//                               color: Colors.white,
//                               fontSize: 10,
//                               fontWeight: FontWeight.w800)),
//                     ),
//                   const Icon(Icons.chevron_right_rounded,
//                       color: AppColors.textSecondary),
//                 ],
//               ),
//               onTap: items[i].onTap,
//             ),
//             if (i != items.length - 1) const Divider(height: 1, indent: 68),
//           ],
//         ]),
//       );
// }
//
// class _ProfileItem {
//   const _ProfileItem(this.icon, this.title, this.color, this.onTap,
//       {this.badge = 0});
//
//   final IconData icon;
//   final String title;
//   final Color color;
//   final VoidCallback onTap;
//   final int badge;
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:indo_estate/core/widgets/logout_confirm_dialog.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/utils/app_session_store.dart';
import '../../authentication/data/auth_repository.dart';
import '../../favourites/data/favourites_provider.dart';
import '../../notifications/data/notification_provider.dart';
import '../../properties/data/property_api_repository.dart';
import '../../role_switcher/data/app_mode_provider.dart';
import '../../role_switcher/presentation/mode_switch.dart';
import 'edit_profile_sheet.dart';

class ProfileTab extends ConsumerWidget {
  const ProfileTab({super.key, this.onMyProperties});

  final VoidCallback? onMyProperties;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(appModeProvider) ?? AppMode.buyer;
    final seller = mode == AppMode.seller;
    final auth = ref.watch(authProvider);
    ref.watch(profileSyncProvider);
    final notifCount = ref.watch(unreadCountProvider).valueOrNull ?? 0;
    final savedCount = ref.watch(favouritesProvider).length;
    final listingCount = seller
        ? (ref.watch(mySellerListingsProvider).valueOrNull?.length ?? 0)
        : 0;

    final account = <_ProfileItem>[
      if (seller)
        _ProfileItem(
            Icons.home_work_outlined, 'My Properties', AppColors.royalBlue, () {
          if (onMyProperties != null) {
            onMyProperties!.call();
          } else {
            context.go(AppRoutes.sellerHome);
          }
        }),
      _ProfileItem(Icons.manage_search_rounded, 'My Bookings',
          const Color(0xFFE8590C), () => context.push(AppRoutes.purchases)),
      _ProfileItem(Icons.favorite_border_rounded, 'Saved Properties',
          AppColors.error, () => context.push(AppRoutes.saved)),
      _ProfileItem(Icons.history_rounded, 'Viewing History',
          const Color(0xFF0B7285), () => context.push(AppRoutes.history)),
      _ProfileItem(Icons.notifications_none_rounded, 'Notifications',
          const Color(0xFF3B5BDB), () => context.push(AppRoutes.notifications),
          badge: notifCount),
    ];
    final support = <_ProfileItem>[
      _ProfileItem(Icons.settings_outlined, 'Settings', const Color(0xFF6B7C70),
          () => context.push(AppRoutes.settings)),
      _ProfileItem(Icons.help_outline_rounded, 'Help & Support',
          AppColors.copper, () => context.push(AppRoutes.help)),
      _ProfileItem(Icons.call_outlined, 'Contact Us', const Color(0xFF9C36B5),
          () => context.push(AppRoutes.contact)),
    ];

    final topInset = MediaQuery.of(context).padding.top;
    final initial = auth.isLoggedIn && auth.name.trim().isNotEmpty
        ? auth.name.trim()[0].toUpperCase()
        : 'G';

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: AppColors.brandGradient,
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(30)),
            boxShadow: [
              BoxShadow(
                color: AppColors.royalBlueDark.withValues(alpha: .28),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(children: [
            Positioned(
              right: -40,
              top: -50,
              child: _bubble(170, .09),
            ),
            Positioned(
              left: -30,
              bottom: -60,
              child: _bubble(140, .07),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20, topInset + 16, 20, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('My Profile',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900)),
                  const SizedBox(height: 18),
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: .35),
                      ),
                      child: CircleAvatar(
                        radius: 34,
                        backgroundColor: Colors.white,
                        child: Text(initial,
                            style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: AppColors.royalBlue)),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Text(auth.isLoggedIn ? auth.name : 'Guest User',
                          //     maxLines: 1,
                          //     overflow: TextOverflow.ellipsis,
                          //     style: const TextStyle(
                          //         color: Colors.white,
                          //         fontSize: 19,
                          //         fontWeight: FontWeight.w900)),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  auth.isLoggedIn ? auth.name : 'Guest User',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              if (auth.isLoggedIn)
                                Tooltip(
                                  message: 'Edit profile',
                                  child: InkWell(
                                    onTap: () => showEditProfileSheet(context),
                                    customBorder: const CircleBorder(),
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color:
                                            Colors.white.withValues(alpha: .22),
                                        border: Border.all(
                                            color: Colors.white
                                                .withValues(alpha: .45)),
                                      ),
                                      child: const Icon(Icons.edit_rounded,
                                          size: 16, color: Colors.white),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          if (auth.isLoggedIn && auth.mobile.isNotEmpty)
                            Text('+91 ${auth.mobile}',
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 13)),
                          if (auth.isLoggedIn && auth.email.isNotEmpty)
                            Text(auth.email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 12)),
                          const SizedBox(height: 8),
                          if (auth.isLoggedIn)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.verified_rounded,
                                      size: 14, color: AppColors.royalBlue),
                                  SizedBox(width: 4),
                                  Text('Verified User',
                                      style: TextStyle(
                                          color: AppColors.royalBlue,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 11)),
                                ],
                              ),
                            )
                          else
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.royalBlue,
                                minimumSize: const Size(0, 34),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                              ),
                              onPressed: () => context.go(AppRoutes.login),
                              child: const Text('Login / Register'),
                            ),
                        ],
                      ),
                    ),
                  ]),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: Material(
                      color: Colors.white.withValues(alpha: .18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                            color: Colors.white.withValues(alpha: .3)),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => showSwitchModeDialog(context, ref),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.swap_horiz_rounded,
                                    color: Colors.white, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                    'Switch Mode  (now ${seller ? 'Seller' : 'Buyer'})',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13)),
                              ]),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(children: [
                  if (seller) ...[
                    _Stat('$listingCount', 'Listings'),
                    _divider(),
                  ],
                  _Stat('$savedCount', 'Saved'),
                  _divider(),
                  _Stat('$notifCount', 'Alerts'),
                ]),
              ),
              const SizedBox(height: 18),
              const _SectionLabel('Account'),
              _MenuCard(items: account),
              const SizedBox(height: 18),
              const _SectionLabel('Support'),
              _MenuCard(items: support),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: BorderSide(
                        color: AppColors.error.withValues(alpha: .5)),
                    backgroundColor: AppColors.error.withValues(alpha: .05),
                  ),
                  onPressed: () async {
                    if (auth.isLoggedIn && !await confirmLogout(context)) {
                      return;
                    }
                    await AppSessionStore.clear();
                    await AuthSessionStore.clear();
                    ref.read(authProvider.notifier).signOut();
                    if (context.mounted) context.go(AppRoutes.login);
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: Text(auth.isLoggedIn ? 'Logout' : 'Exit guest mode'),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text('Indo Estate  •  Version 1.0.0',
                    style: Theme.of(context).textTheme.bodySmall),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static Widget _bubble(double size, double alpha) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: alpha),
        ),
      );

  static Widget _divider() =>
      Container(width: 1, height: 32, color: AppColors.border);
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);

  final String value, label;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(children: [
          Text(value,
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppColors.royalBlue)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  fontSize: 12, color: AppColors.textSecondary)),
        ]),
      );
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(text,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: AppColors.textPrimary)),
      );
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.items});

  final List<_ProfileItem> items;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.border),
        ),
        child: Column(children: [
          for (var i = 0; i < items.length; i++) ...[
            ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: items[i].color.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(items[i].icon, color: items[i].color, size: 22),
              ),
              title: Text(items[i].title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 14)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (items[i].badge > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: const BoxDecoration(
                          color: AppColors.error, shape: BoxShape.circle),
                      child: Text('${items[i].badge}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800)),
                    ),
                  const Icon(Icons.chevron_right_rounded,
                      color: AppColors.textSecondary),
                ],
              ),
              onTap: items[i].onTap,
            ),
            if (i != items.length - 1) const Divider(height: 1, indent: 68),
          ],
        ]),
      );
}

class _ProfileItem {
  const _ProfileItem(this.icon, this.title, this.color, this.onTap,
      {this.badge = 0});

  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;
  final int badge;
}
