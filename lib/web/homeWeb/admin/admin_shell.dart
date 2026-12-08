// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:sidebarx/sidebarx.dart';
// import 'data/admin_api_repository.dart';
//
// import 'package:indo_estate/core/widgets/logout_confirm_dialog.dart';
// import 'package:indo_estate/web/homeWeb/admin/pages/communication_page.dart';
// import 'package:indo_estate/web/homeWeb/admin/pages/dashboard_page.dart';
// import 'package:indo_estate/web/homeWeb/admin/pages/engagement_pages.dart';
// import 'package:indo_estate/web/homeWeb/admin/pages/enquires_page.dart';
// import 'package:indo_estate/web/homeWeb/admin/pages/messages_page.dart';
// import 'package:indo_estate/web/homeWeb/admin/pages/notification_page.dart';
// import 'package:indo_estate/web/homeWeb/admin/pages/properties_page.dart';
// import 'package:indo_estate/web/homeWeb/admin/pages/purchases_page.dart';
// import 'package:indo_estate/web/homeWeb/admin/pages/reports_page.dart';
// import 'package:indo_estate/web/homeWeb/admin/pages/settings_page.dart';
// import 'package:indo_estate/web/homeWeb/admin/pages/site_visits_page.dart';
// import 'package:indo_estate/web/homeWeb/admin/pages/users_page.dart';
// import 'package:indo_estate/web/homeWeb/admin/pages/verification_page.dart';
// import 'package:indo_estate/web/homeWeb/admin/widgets/admin_widgets.dart';
//
// class AdminShell extends ConsumerStatefulWidget {
//   const AdminShell({super.key, required this.onLogout});
//
//   final VoidCallback onLogout;
//
//   @override
//   ConsumerState<AdminShell> createState() => _AdminShellState();
// }
//
// class _AdminShellState extends ConsumerState<AdminShell> {
//   int selected = 0;
//
//   final searchController = TextEditingController();
//   final scaffoldKey = GlobalKey<ScaffoldState>();
//   bool _globalSearchBusy = false;
//   String _pageSearchQuery = '';
//
//   late final SidebarXController sidebarController;
//
//   static const Color sidebarBackground = Color(0xFF263D35);
//   static const Color sidebarGold = Color(0xFFB68A5A);
//   static const Color sidebarSelected = Color(0xFFF5F1E9);
//
//   static const items = <_NavItem>[
//     _NavItem('Dashboard', Icons.dashboard_rounded),
//     _NavItem('Properties', Icons.apartment_rounded),
//     _NavItem('Users', Icons.people_alt_rounded),
//     _NavItem('Enquiries', Icons.mark_email_unread_rounded),
//     _NavItem('Moderation', Icons.verified_user_rounded),
//     _NavItem('Site visits', Icons.event_available_rounded),
//     _NavItem('Purchases', Icons.handshake_rounded),
//     _NavItem('Reports', Icons.bar_chart_rounded),
//     _NavItem('Notifications', Icons.notifications_active_rounded),
//     _NavItem('Notices & Ads', Icons.campaign_rounded),
//     _NavItem('Messages', Icons.mail_rounded),
//     _NavItem('Favourites', Icons.favorite_rounded),
//     _NavItem('History', Icons.history_rounded),
//     _NavItem('Settings', Icons.settings_rounded),
//   ];
//
//   @override
//   void initState() {
//     super.initState();
//
//     sidebarController = SidebarXController(
//       selectedIndex: 0,
//       extended: false,
//     );
//   }
//
//   @override
//   void dispose() {
//     sidebarController.dispose();
//     searchController.dispose();
//     super.dispose();
//   }
//
//   String _firstValue(Map<String, dynamic> row, List<String> keys) {
//     for (final key in keys) {
//       final value = row[key];
//       if (value != null && value.toString().trim().isNotEmpty) {
//         return value.toString().trim();
//       }
//     }
//     return '';
//   }
//
//   Future<void> _runGlobalSearch(String rawQuery) async {
//     final query = rawQuery.trim();
//     if (query.isEmpty || _globalSearchBusy) return;
//
//     setState(() => _globalSearchBusy = true);
//     final normalized = query.toLowerCase();
//     final hits = <_GlobalSearchHit>[];
//
//     try {
//       final api = ref.read(adminApiRepositoryProvider);
//
//       Future<void> loadUsers() async {
//         try {
//           final rows = await api.users();
//           for (final row in rows) {
//             final name = _firstValue(row, ['name', 'fullName', 'username']);
//             final email = _firstValue(row, ['email', 'userEmail']);
//             final phone = _firstValue(row, ['phone', 'mobile', 'phoneNumber']);
//             final id = _firstValue(row, ['id', '_id', 'userId']);
//             final role = _firstValue(row, ['role', 'userType']);
//             if ([name, email, phone, id].any(
//               (value) => value.toLowerCase().contains(normalized),
//             )) {
//               hits.add(_GlobalSearchHit(
//                 kind: 'User',
//                 title: name.isEmpty ? email : name,
//                 subtitle:
//                     [email, phone, role].where((v) => v.isNotEmpty).join(' • '),
//                 query: query,
//                 pageIndex: 2,
//                 priority: email.toLowerCase() == normalized ||
//                         id.toLowerCase() == normalized
//                     ? 0
//                     : 1,
//               ));
//             }
//           }
//         } catch (error) {
//           debugPrint('Global user search failed: $error');
//         }
//       }
//
//       Future<void> loadProperties() async {
//         try {
//           final rows = await api.properties();
//           for (final row in rows) {
//             final title = _firstValue(row, ['title', 'propertyTitle', 'name']);
//             final id = _firstValue(row, ['id', '_id', 'propertyId']);
//             final locality =
//                 _firstValue(row, ['locality', 'location', 'address']);
//             final category = _firstValue(row, ['category', 'propertyType']);
//             final seller = _firstValue(row, ['sellerName', 'ownerName']);
//             if ([title, id, locality, category, seller].any(
//               (value) => value.toLowerCase().contains(normalized),
//             )) {
//               hits.add(_GlobalSearchHit(
//                 kind: 'Property',
//                 title: title.isEmpty ? 'Property $id' : title,
//                 subtitle: [locality, category, seller, id]
//                     .where((v) => v.isNotEmpty)
//                     .join(' • '),
//                 query: query,
//                 pageIndex: 1,
//                 priority: id.toLowerCase() == normalized ? 0 : 1,
//               ));
//             }
//           }
//         } catch (error) {
//           debugPrint('Global property search failed: $error');
//         }
//       }
//
//       Future<void> loadEnquiries() async {
//         try {
//           final rows = await api.enquiries();
//           for (final row in rows) {
//             final buyer =
//                 _firstValue(row, ['userEmail', 'buyerEmail', 'email', 'name']);
//             final phone = _firstValue(row, ['phone', 'mobile', 'phoneNumber']);
//             final property =
//                 _firstValue(row, ['propertyTitle', 'property', 'title']);
//             final propertyId = _firstValue(row, ['propertyId']);
//             final id = _firstValue(row, ['id', '_id', 'enquiryId']);
//             final message = _firstValue(row, ['message', 'subject']);
//             if ([buyer, phone, property, propertyId, id, message].any(
//               (value) => value.toLowerCase().contains(normalized),
//             )) {
//               hits.add(_GlobalSearchHit(
//                 kind: 'Enquiry',
//                 title: property.isNotEmpty
//                     ? property
//                     : (buyer.isNotEmpty ? buyer : 'Enquiry $id'),
//                 subtitle:
//                     [buyer, phone, id].where((v) => v.isNotEmpty).join(' • '),
//                 query: query,
//                 pageIndex: 3,
//                 priority: id.toLowerCase() == normalized ||
//                         propertyId.toLowerCase() == normalized
//                     ? 0
//                     : 1,
//               ));
//             }
//           }
//         } catch (error) {
//           debugPrint('Global enquiry search failed: $error');
//         }
//       }
//
//       await Future.wait([loadUsers(), loadProperties(), loadEnquiries()]);
//       hits.sort((a, b) {
//         final priority = a.priority.compareTo(b.priority);
//         if (priority != 0) return priority;
//         return a.kind.compareTo(b.kind);
//       });
//
//       if (!mounted) return;
//       if (hits.isEmpty) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//               content: Text(
//                   'No users, properties or enquiries found for "$query".')),
//         );
//         return;
//       }
//
//       final selectedHit = await showDialog<_GlobalSearchHit>(
//         context: context,
//         builder: (dialogContext) => AlertDialog(
//           title: Text('Search results for "$query"'),
//           content: SizedBox(
//             width: 620,
//             child: ConstrainedBox(
//               constraints: const BoxConstraints(maxHeight: 520),
//               child: ListView.separated(
//                 shrinkWrap: true,
//                 itemCount: hits.length,
//                 separatorBuilder: (_, __) => const Divider(height: 1),
//                 itemBuilder: (context, index) {
//                   final hit = hits[index];
//                   final icon = switch (hit.kind) {
//                     'User' => Icons.person_outline,
//                     'Property' => Icons.home_work_outlined,
//                     _ => Icons.mark_email_unread_outlined,
//                   };
//                   return ListTile(
//                     leading: CircleAvatar(child: Icon(icon)),
//                     title: Text(hit.title,
//                         maxLines: 1, overflow: TextOverflow.ellipsis),
//                     subtitle: Text(
//                       '${hit.kind}  •  ${hit.subtitle}',
//                       maxLines: 2,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                     trailing: const Icon(Icons.open_in_new, size: 18),
//                     onTap: () => Navigator.of(dialogContext).pop(hit),
//                   );
//                 },
//               ),
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(dialogContext).pop(),
//               child: const Text('Close'),
//             ),
//           ],
//         ),
//       );
//
//       if (selectedHit == null || !mounted) return;
//       setState(() {
//         _pageSearchQuery = selectedHit.query;
//         selected = selectedHit.pageIndex;
//         searchController.clear();
//       });
//       sidebarController.selectIndex(selectedHit.pageIndex);
//     } catch (error) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Search failed: $error')),
//       );
//     } finally {
//       if (mounted) setState(() => _globalSearchBusy = false);
//     }
//   }
//
//   void _selectPage(int index) {
//     if (index < 0 || index >= items.length) return;
//
//     setState(() {
//       selected = index;
//     });
//
//     sidebarController.selectIndex(index);
//
//     if (MediaQuery.of(context).size.width < 900 &&
//         scaffoldKey.currentState?.isDrawerOpen == true) {
//       Navigator.of(context).pop();
//     }
//   }
//
//   Widget page() => switch (selected) {
//         0 => DashboardPage(
//             onOpen: (index) => _selectPage(index),
//           ),
//         1 => PropertiesPage(
//             key: ValueKey('properties-$_pageSearchQuery'),
//             initialSearch: _pageSearchQuery,
//           ),
//         2 => UsersPage(
//             key: ValueKey('users-$_pageSearchQuery'),
//             initialSearch: _pageSearchQuery,
//           ),
//         3 => EnquiriesPage(
//             key: ValueKey('enquiries-$_pageSearchQuery'),
//             initialSearch: _pageSearchQuery,
//           ),
//         4 => const VerificationPage(),
//         5 => const SiteVisitsPage(),
//         6 => const PurchasesPage(),
//         7 => const ReportsPage(),
//         8 => const NotificationsPage(),
//         9 => const CommunicationsPage(),
//         10 => const MessagesPage(),
//         11 => const FavouritesAdminPage(),
//         12 => const HistoryAdminPage(),
//         _ => const SettingsPage(),
//       };
//
//   List<SidebarXItem> get sidebarItems {
//     return List.generate(items.length, (index) {
//       final item = items[index];
//
//       return SidebarXItem(
//         icon: item.icon,
//         label: item.label,
//         onTap: () => _selectPage(index),
//       );
//     });
//   }
//
//   SidebarXTheme get sidebarTheme {
//     return SidebarXTheme(
//       width: 78,
//       decoration: const BoxDecoration(
//         color: sidebarBackground,
//       ),
//       padding: const EdgeInsets.symmetric(vertical: 12),
//       margin: EdgeInsets.zero,
//       iconTheme: const IconThemeData(
//         color: Color(0xFFB8D2C7),
//         size: 21,
//       ),
//       selectedIconTheme: const IconThemeData(
//         color: sidebarBackground,
//         size: 21,
//       ),
//       textStyle: const TextStyle(
//         color: Color(0xFFE5EEE9),
//         fontSize: 12,
//         fontWeight: FontWeight.w500,
//       ),
//       selectedTextStyle: const TextStyle(
//         color: sidebarBackground,
//         fontSize: 12,
//         fontWeight: FontWeight.w900,
//       ),
//       hoverColor: const Color(0xFF36564A),
//       itemMargin: const EdgeInsets.symmetric(
//         horizontal: 10,
//         vertical: 4,
//       ),
//       selectedItemMargin: const EdgeInsets.symmetric(
//         horizontal: 10,
//         vertical: 4,
//       ),
//       itemPadding: const EdgeInsets.symmetric(
//         vertical: 13,
//         horizontal: 12,
//       ),
//       selectedItemPadding: const EdgeInsets.symmetric(
//         vertical: 13,
//         horizontal: 12,
//       ),
//       itemDecoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       selectedItemDecoration: BoxDecoration(
//         color: sidebarSelected,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(
//           color: sidebarGold.withValues(alpha: .45),
//         ),
//       ),
//     );
//   }
//
//   SidebarXTheme get extendedSidebarTheme {
//     return sidebarTheme.copyWith(
//       width: 264,
//     );
//   }
//
//   Widget _sidebarHeader(BuildContext context, bool extended) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final hasEnoughWidth = constraints.maxWidth >= 180;
//
//         if (!hasEnoughWidth) {
//           return const Padding(
//             padding: EdgeInsets.symmetric(vertical: 14),
//             child: Center(
//               child: CircleAvatar(
//                 radius: 19,
//                 backgroundColor: Colors.white,
//                 child: Icon(
//                   Icons.home_work_rounded,
//                   color: sidebarBackground,
//                   size: 23,
//                 ),
//               ),
//             ),
//           );
//         }
//
//         return const Padding(
//           padding: EdgeInsets.fromLTRB(18, 14, 12, 22),
//           child: Row(
//             children: [
//               CircleAvatar(
//                 radius: 20,
//                 backgroundColor: Colors.white,
//                 child: Icon(
//                   Icons.home_work_rounded,
//                   color: sidebarBackground,
//                   size: 24,
//                 ),
//               ),
//               SizedBox(width: 11),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'INDO ESTATE',
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.w900,
//                         fontSize: 13,
//                         letterSpacing: .5,
//                       ),
//                     ),
//                     SizedBox(height: 3),
//                     Text(
//                       'REAL ESTATE • ADMIN',
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: TextStyle(
//                         color: Color(0xFFB8D2C7),
//                         fontSize: 9,
//                         letterSpacing: .5,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _sidebarFooter(BuildContext context, bool extended) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final hasEnoughWidth = constraints.maxWidth >= 180;
//
//         if (!hasEnoughWidth) {
//           return const Padding(
//             padding: EdgeInsets.symmetric(vertical: 12),
//             child: Center(
//               child: Tooltip(
//                 message: 'Administrator',
//                 child: CircleAvatar(
//                   radius: 16,
//                   backgroundColor: Color(0xFFE3EEE8),
//                   child: Icon(
//                     Icons.admin_panel_settings_rounded,
//                     color: sidebarBackground,
//                     size: 19,
//                   ),
//                 ),
//               ),
//             ),
//           );
//         }
//
//         return Container(
//           width: double.infinity,
//           margin: const EdgeInsets.symmetric(
//             horizontal: 8,
//             vertical: 10,
//           ),
//           padding: const EdgeInsets.all(10),
//           decoration: BoxDecoration(
//             color: const Color(0xFF314B41),
//             borderRadius: BorderRadius.circular(13),
//             border: Border.all(
//               color: sidebarGold.withValues(alpha: 0.25),
//             ),
//           ),
//           child: const Row(
//             children: [
//               CircleAvatar(
//                 radius: 16,
//                 backgroundColor: Color(0xFFE3EEE8),
//                 child: Icon(
//                   Icons.admin_panel_settings_rounded,
//                   color: sidebarBackground,
//                   size: 19,
//                 ),
//               ),
//               SizedBox(width: 9),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Text(
//                       'Administrator',
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 11,
//                         fontWeight: FontWeight.w800,
//                       ),
//                     ),
//                     SizedBox(height: 3),
//                     Text(
//                       'Workspace',
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: TextStyle(
//                         color: Color(0xFFB8D2C7),
//                         fontSize: 9,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _buildSidebar() {
//     return SidebarX(
//       controller: sidebarController,
//       items: sidebarItems,
//       theme: sidebarTheme,
//       extendedTheme: extendedSidebarTheme,
//       animationDuration: const Duration(milliseconds: 250),
//       headerBuilder: _sidebarHeader,
//       footerBuilder: _sidebarFooter,
//       showToggleButton: true,
//       extendIcon: Icons.arrow_forward_ios,
//       collapseIcon: Icons.arrow_back_ios,
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final width = constraints.maxWidth;
//
//         if (width == 0 || !width.isFinite) {
//           return const Scaffold(
//             body: SizedBox.shrink(),
//           );
//         }
//
//         final compact = width < 900;
//         final narrow = width < 600;
//
//         return Scaffold(
//           key: scaffoldKey,
//           backgroundColor: adminBg,
//           drawer: compact
//               ? Drawer(
//                   width: 270,
//                   backgroundColor: sidebarBackground,
//                   child: _buildSidebar(),
//                 )
//               : null,
//           body: Row(
//             children: [
//               if (!compact) _buildSidebar(),
//               Expanded(
//                 child: Column(
//                   children: [
//                     Container(
//                       height: 76,
//                       padding: EdgeInsets.symmetric(
//                         horizontal: narrow ? 12 : 25,
//                       ),
//                       decoration: const BoxDecoration(
//                         color: Colors.white,
//                         border: Border(
//                           bottom: BorderSide(color: adminBorder),
//                         ),
//                       ),
//                       child: Row(
//                         children: [
//                           if (compact)
//                             IconButton(
//                               tooltip: 'Open navigation',
//                               // onPressed: () {
//                               //   sidebarController.setExtended(true);
//                               //   scaffoldKey.currentState?.openDrawer();
//                               // },
//                               onPressed: () {
//                                 scaffoldKey.currentState?.openDrawer();
//                               },
//                               icon: const Icon(
//                                 Icons.menu_rounded,
//                                 color: adminBlue,
//                               ),
//                             ),
//                           if (!narrow) ...[
//                             Text(
//                               items[selected].label,
//                               style: const TextStyle(
//                                 fontSize: 18,
//                                 fontWeight: FontWeight.w900,
//                                 // color: Color(0xFF1D302B),
//                                 color: Colors.white,
//                               ),
//                             ),
//                             const SizedBox(width: 22),
//                           ],
//                           Expanded(
//                             child: SizedBox(
//                               height: 42,
//                               child: TextField(
//                                 controller: searchController,
//                                 textInputAction: TextInputAction.search,
//                                 onSubmitted: _runGlobalSearch,
//                                 decoration: InputDecoration(
//                                   hintText:
//                                       'Search users, properties, enquiries...',
//                                   prefixIcon: const Icon(
//                                     Icons.search,
//                                     size: 18,
//                                   ),
//                                   suffixIcon: _globalSearchBusy
//                                       ? const Padding(
//                                           padding: EdgeInsets.all(10),
//                                           child: SizedBox(
//                                             width: 18,
//                                             height: 18,
//                                             child: CircularProgressIndicator(
//                                                 strokeWidth: 2),
//                                           ),
//                                         )
//                                       : IconButton(
//                                           tooltip: 'Search',
//                                           onPressed: () => _runGlobalSearch(
//                                               searchController.text),
//                                           icon: const Icon(
//                                               Icons.arrow_forward_rounded,
//                                               size: 18),
//                                         ),
//                                   filled: true,
//                                   fillColor: adminBg,
//                                   contentPadding: EdgeInsets.zero,
//                                   border: OutlineInputBorder(
//                                     borderRadius: BorderRadius.circular(12),
//                                     borderSide: BorderSide.none,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ),
//                           const SizedBox(width: 10),
//                           IconButton(
//                             tooltip: 'Notifications',
//                             onPressed: () => _selectPage(8),
//                             icon: const Badge(
//                               smallSize: 8,
//                               child: Icon(
//                                 Icons.notifications_none_rounded,
//                               ),
//                             ),
//                           ),
//                           if (!narrow) ...[
//                             const SizedBox(width: 18),
//                             const CircleAvatar(
//                               backgroundColor: Color(0xFFE3EEE8),
//                               child: Icon(
//                                 Icons.person,
//                                 color: adminBlue,
//                               ),
//                             ),
//                             const SizedBox(width: 9),
//                             const Column(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   'Admin',
//                                   style: TextStyle(
//                                     fontWeight: FontWeight.w800,
//                                     fontSize: 11,
//                                   ),
//                                 ),
//                                 Text(
//                                   'Super Admin',
//                                   style: TextStyle(
//                                     fontSize: 9,
//                                     color: Colors.grey,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                           IconButton(
//                             tooltip: 'Sign out',
//                             onPressed: () async {
//                               if (await confirmLogout(context)) {
//                                 widget.onLogout();
//                               }
//                             },
//                             icon: const Icon(
//                               Icons.logout_rounded,
//                               color: adminStone,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     Expanded(
//                       child: page(),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }
//
// class _NavItem {
//   const _NavItem(this.label, this.icon);
//
//   final String label;
//   final IconData icon;
// }
//
// class _GlobalSearchHit {
//   const _GlobalSearchHit({
//     required this.kind,
//     required this.title,
//     required this.subtitle,
//     required this.query,
//     required this.pageIndex,
//     required this.priority,
//   });
//
//   final String kind;
//   final String title;
//   final String subtitle;
//   final String query;
//   final int pageIndex;
//   final int priority;
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sidebarx/sidebarx.dart';
import 'data/admin_api_repository.dart';

import 'package:indo_estate/core/widgets/logout_confirm_dialog.dart';
import 'package:indo_estate/web/homeWeb/admin/pages/communication_page.dart';
import 'package:indo_estate/web/homeWeb/admin/pages/dashboard_page.dart';
import 'package:indo_estate/web/homeWeb/admin/pages/engagement_pages.dart';
import 'package:indo_estate/web/homeWeb/admin/pages/enquires_page.dart';
import 'package:indo_estate/web/homeWeb/admin/pages/messages_page.dart';
import 'package:indo_estate/web/homeWeb/admin/pages/notification_page.dart';
import 'package:indo_estate/web/homeWeb/admin/pages/properties_page.dart';
import 'package:indo_estate/web/homeWeb/admin/pages/purchases_page.dart';
import 'package:indo_estate/web/homeWeb/admin/pages/reports_page.dart';
import 'package:indo_estate/web/homeWeb/admin/pages/settings_page.dart';
import 'package:indo_estate/web/homeWeb/admin/pages/site_visits_page.dart';
import 'package:indo_estate/web/homeWeb/admin/pages/users_page.dart';
import 'package:indo_estate/web/homeWeb/admin/pages/verification_page.dart';
import 'package:indo_estate/web/homeWeb/admin/widgets/admin_widgets.dart';

class AdminShell extends ConsumerStatefulWidget {
  const AdminShell({super.key, required this.onLogout});

  final VoidCallback onLogout;

  @override
  ConsumerState<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends ConsumerState<AdminShell> {
  int selected = 0;

  final searchController = TextEditingController();
  final scaffoldKey = GlobalKey<ScaffoldState>();
  bool _globalSearchBusy = false;
  String _pageSearchQuery = '';

  String? _openMessageId;

  late final SidebarXController sidebarController;

  static const Color sidebarBackground = Color(0xFF263D35);
  static const Color sidebarGold = Color(0xFFB68A5A);
  static const Color sidebarSelected = Color(0xFFF5F1E9);

  static const items = <_NavItem>[
    _NavItem('Dashboard', Icons.dashboard_rounded),
    _NavItem('Properties', Icons.apartment_rounded),
    _NavItem('Users', Icons.people_alt_rounded),
    _NavItem('Enquiries', Icons.mark_email_unread_rounded),
    _NavItem('Moderation', Icons.verified_user_rounded),
    _NavItem('Site visits', Icons.event_available_rounded),
    _NavItem('Purchases', Icons.handshake_rounded),
    _NavItem('Reports', Icons.bar_chart_rounded),
    _NavItem('Notifications', Icons.notifications_active_rounded),
    _NavItem('Notices & Ads', Icons.campaign_rounded),
    _NavItem('Messages', Icons.mail_rounded),
    _NavItem('Favourites', Icons.favorite_rounded),
    _NavItem('History', Icons.history_rounded),
    _NavItem('Settings', Icons.settings_rounded),
  ];

  @override
  void initState() {
    super.initState();

    sidebarController = SidebarXController(
      selectedIndex: 0,
      extended: false,
    );
  }

  @override
  void dispose() {
    sidebarController.dispose();
    searchController.dispose();
    super.dispose();
  }

  String _firstValue(Map<String, dynamic> row, List<String> keys) {
    for (final key in keys) {
      final value = row[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    return '';
  }

  Future<void> _runGlobalSearch(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.isEmpty || _globalSearchBusy) return;

    setState(() => _globalSearchBusy = true);
    final normalized = query.toLowerCase();
    final hits = <_GlobalSearchHit>[];

    try {
      final api = ref.read(adminApiRepositoryProvider);

      Future<void> loadUsers() async {
        try {
          final rows = await api.users();
          for (final row in rows) {
            final name = _firstValue(row, ['name', 'fullName', 'username']);
            final email = _firstValue(row, ['email', 'userEmail']);
            final phone = _firstValue(row, ['phone', 'mobile', 'phoneNumber']);
            final id = _firstValue(row, ['id', '_id', 'userId']);
            final role = _firstValue(row, ['role', 'userType']);
            if ([name, email, phone, id].any(
              (value) => value.toLowerCase().contains(normalized),
            )) {
              hits.add(_GlobalSearchHit(
                kind: 'User',
                title: name.isEmpty ? email : name,
                subtitle:
                    [email, phone, role].where((v) => v.isNotEmpty).join(' • '),
                query: query,
                pageIndex: 2,
                priority: email.toLowerCase() == normalized ||
                        id.toLowerCase() == normalized
                    ? 0
                    : 1,
              ));
            }
          }
        } catch (error) {
          debugPrint('Global user search failed: $error');
        }
      }

      Future<void> loadProperties() async {
        try {
          final rows = await api.properties();
          for (final row in rows) {
            final title = _firstValue(row, ['title', 'propertyTitle', 'name']);
            final id = _firstValue(row, ['id', '_id', 'propertyId']);
            final locality =
                _firstValue(row, ['locality', 'location', 'address']);
            final category = _firstValue(row, ['category', 'propertyType']);
            final seller = _firstValue(row, ['sellerName', 'ownerName']);
            if ([title, id, locality, category, seller].any(
              (value) => value.toLowerCase().contains(normalized),
            )) {
              hits.add(_GlobalSearchHit(
                kind: 'Property',
                title: title.isEmpty ? 'Property $id' : title,
                subtitle: [locality, category, seller, id]
                    .where((v) => v.isNotEmpty)
                    .join(' • '),
                query: query,
                pageIndex: 1,
                priority: id.toLowerCase() == normalized ? 0 : 1,
              ));
            }
          }
        } catch (error) {
          debugPrint('Global property search failed: $error');
        }
      }

      Future<void> loadEnquiries() async {
        try {
          final rows = await api.enquiries();
          for (final row in rows) {
            final buyer =
                _firstValue(row, ['userEmail', 'buyerEmail', 'email', 'name']);
            final phone = _firstValue(row, ['phone', 'mobile', 'phoneNumber']);
            final property =
                _firstValue(row, ['propertyTitle', 'property', 'title']);
            final propertyId = _firstValue(row, ['propertyId']);
            final id = _firstValue(row, ['id', '_id', 'enquiryId']);
            final message = _firstValue(row, ['message', 'subject']);
            if ([buyer, phone, property, propertyId, id, message].any(
              (value) => value.toLowerCase().contains(normalized),
            )) {
              hits.add(_GlobalSearchHit(
                kind: 'Enquiry',
                title: property.isNotEmpty
                    ? property
                    : (buyer.isNotEmpty ? buyer : 'Enquiry $id'),
                subtitle:
                    [buyer, phone, id].where((v) => v.isNotEmpty).join(' • '),
                query: query,
                pageIndex: 3,
                priority: id.toLowerCase() == normalized ||
                        propertyId.toLowerCase() == normalized
                    ? 0
                    : 1,
              ));
            }
          }
        } catch (error) {
          debugPrint('Global enquiry search failed: $error');
        }
      }

      await Future.wait([loadUsers(), loadProperties(), loadEnquiries()]);
      hits.sort((a, b) {
        final priority = a.priority.compareTo(b.priority);
        if (priority != 0) return priority;
        return a.kind.compareTo(b.kind);
      });

      if (!mounted) return;
      if (hits.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'No users, properties or enquiries found for "$query".')),
        );
        return;
      }

      final selectedHit = await showDialog<_GlobalSearchHit>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('Search results for "$query"'),
          content: SizedBox(
            width: 620,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 520),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: hits.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final hit = hits[index];
                  final icon = switch (hit.kind) {
                    'User' => Icons.person_outline,
                    'Property' => Icons.home_work_outlined,
                    _ => Icons.mark_email_unread_outlined,
                  };
                  return ListTile(
                    leading: CircleAvatar(child: Icon(icon)),
                    title: Text(hit.title,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                      '${hit.kind}  •  ${hit.subtitle}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () => Navigator.of(dialogContext).pop(hit),
                  );
                },
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );

      if (selectedHit == null || !mounted) return;
      setState(() {
        _pageSearchQuery = selectedHit.query;
        selected = selectedHit.pageIndex;
        searchController.clear();
      });
      sidebarController.selectIndex(selectedHit.pageIndex);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Search failed: $error')),
      );
    } finally {
      if (mounted) setState(() => _globalSearchBusy = false);
    }
  }

  void _selectPage(int index, {String? messageId}) {
    if (index < 0 || index >= items.length) return;

    setState(() {
      selected = index;
      _openMessageId = messageId;
    });

    sidebarController.selectIndex(index);

    if (MediaQuery.of(context).size.width < 900 &&
        scaffoldKey.currentState?.isDrawerOpen == true) {
      Navigator.of(context).pop();
    }
  }

  Widget page() => switch (selected) {
        0 => DashboardPage(
            onOpen: (index) => _selectPage(index),
          ),
        1 => PropertiesPage(
            key: ValueKey('properties-$_pageSearchQuery'),
            initialSearch: _pageSearchQuery,
          ),
        2 => UsersPage(
            key: ValueKey('users-$_pageSearchQuery'),
            initialSearch: _pageSearchQuery,
          ),
        3 => EnquiriesPage(
            key: ValueKey('enquiries-$_pageSearchQuery'),
            initialSearch: _pageSearchQuery,
          ),
        4 => const VerificationPage(),
        5 => const SiteVisitsPage(),
        6 => const PurchasesPage(),
        7 => const ReportsPage(),
        8 => NotificationsPage(
            // Tapping a "new message / reply" notification opens that message.
            onOpenMessage: (id) => _selectPage(10, messageId: id),
          ),
        9 => const CommunicationsPage(),
        10 => MessagesPage(
            key: ValueKey('messages-${_openMessageId ?? ''}'),
            initialOpenId: _openMessageId,
          ),
        11 => const FavouritesAdminPage(),
        12 => const HistoryAdminPage(),
        _ => const SettingsPage(),
      };

  List<SidebarXItem> get sidebarItems {
    return List.generate(items.length, (index) {
      final item = items[index];

      return SidebarXItem(
        icon: item.icon,
        label: item.label,
        onTap: () => _selectPage(index),
      );
    });
  }

  SidebarXTheme get sidebarTheme {
    return SidebarXTheme(
      width: 78,
      decoration: const BoxDecoration(
        color: sidebarBackground,
      ),
      padding: const EdgeInsets.symmetric(vertical: 12),
      margin: EdgeInsets.zero,
      iconTheme: const IconThemeData(
        color: Color(0xFFB8D2C7),
        size: 21,
      ),
      selectedIconTheme: const IconThemeData(
        color: sidebarBackground,
        size: 21,
      ),
      textStyle: const TextStyle(
        color: Color(0xFFE5EEE9),
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      selectedTextStyle: const TextStyle(
        color: sidebarBackground,
        fontSize: 12,
        fontWeight: FontWeight.w900,
      ),
      hoverColor: const Color(0xFF36564A),
      itemMargin: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      selectedItemMargin: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      itemPadding: const EdgeInsets.symmetric(
        vertical: 13,
        horizontal: 12,
      ),
      selectedItemPadding: const EdgeInsets.symmetric(
        vertical: 13,
        horizontal: 12,
      ),
      itemDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
      ),
      selectedItemDecoration: BoxDecoration(
        color: sidebarSelected,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: sidebarGold.withValues(alpha: .45),
        ),
      ),
    );
  }

  SidebarXTheme get extendedSidebarTheme {
    return sidebarTheme.copyWith(
      width: 264,
    );
  }

  Widget _sidebarHeader(BuildContext context, bool extended) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final hasEnoughWidth = constraints.maxWidth >= 180;

        if (!hasEnoughWidth) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Center(
              child: CircleAvatar(
                radius: 19,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.home_work_rounded,
                  color: sidebarBackground,
                  size: 23,
                ),
              ),
            ),
          );
        }

        return const Padding(
          padding: EdgeInsets.fromLTRB(18, 14, 12, 22),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.home_work_rounded,
                  color: sidebarBackground,
                  size: 24,
                ),
              ),
              SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'INDO ESTATE',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        letterSpacing: .5,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'REAL ESTATE • ADMIN',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Color(0xFFB8D2C7),
                        fontSize: 9,
                        letterSpacing: .5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sidebarFooter(BuildContext context, bool extended) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final hasEnoughWidth = constraints.maxWidth >= 180;

        if (!hasEnoughWidth) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: Tooltip(
                message: 'Administrator',
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: Color(0xFFE3EEE8),
                  child: Icon(
                    Icons.admin_panel_settings_rounded,
                    color: sidebarBackground,
                    size: 19,
                  ),
                ),
              ),
            ),
          );
        }

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 10,
          ),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF314B41),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: sidebarGold.withValues(alpha: 0.25),
            ),
          ),
          child: const Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: Color(0xFFE3EEE8),
                child: Icon(
                  Icons.admin_panel_settings_rounded,
                  color: sidebarBackground,
                  size: 19,
                ),
              ),
              SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Administrator',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Workspace',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Color(0xFFB8D2C7),
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSidebar() {
    return SidebarX(
      controller: sidebarController,
      items: sidebarItems,
      theme: sidebarTheme,
      extendedTheme: extendedSidebarTheme,
      animationDuration: const Duration(milliseconds: 250),
      headerBuilder: _sidebarHeader,
      footerBuilder: _sidebarFooter,
      showToggleButton: true,
      extendIcon: Icons.arrow_forward_ios,
      collapseIcon: Icons.arrow_back_ios,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        if (width == 0 || !width.isFinite) {
          return const Scaffold(
            body: SizedBox.shrink(),
          );
        }

        final compact = width < 900;
        final narrow = width < 600;

        return Scaffold(
          key: scaffoldKey,
          backgroundColor: adminBg,
          drawer: compact
              ? Drawer(
                  width: 270,
                  backgroundColor: sidebarBackground,
                  child: _buildSidebar(),
                )
              : null,
          body: Row(
            children: [
              if (!compact) _buildSidebar(),
              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: 76,
                      padding: EdgeInsets.symmetric(
                        horizontal: narrow ? 12 : 25,
                      ),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border: Border(
                          bottom: BorderSide(color: adminBorder),
                        ),
                      ),
                      child: Row(
                        children: [
                          if (compact)
                            IconButton(
                              tooltip: 'Open navigation',
                              // onPressed: () {
                              //   sidebarController.setExtended(true);
                              //   scaffoldKey.currentState?.openDrawer();
                              // },
                              onPressed: () {
                                scaffoldKey.currentState?.openDrawer();
                              },
                              icon: const Icon(
                                Icons.menu_rounded,
                                color: adminBlue,
                              ),
                            ),
                          if (!narrow) ...[
                            Text(
                              items[selected].label,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF1D302B),
                                // color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 22),
                          ],
                          Expanded(
                            child: SizedBox(
                              height: 42,
                              child: TextField(
                                controller: searchController,
                                textInputAction: TextInputAction.search,
                                onSubmitted: _runGlobalSearch,
                                decoration: InputDecoration(
                                  hintText:
                                      'Search users, properties, enquiries...',
                                  prefixIcon: const Icon(
                                    Icons.search,
                                    size: 18,
                                  ),
                                  suffixIcon: _globalSearchBusy
                                      ? const Padding(
                                          padding: EdgeInsets.all(10),
                                          child: SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                                strokeWidth: 2),
                                          ),
                                        )
                                      : IconButton(
                                          tooltip: 'Search',
                                          onPressed: () => _runGlobalSearch(
                                              searchController.text),
                                          icon: const Icon(
                                              Icons.arrow_forward_rounded,
                                              size: 18),
                                        ),
                                  filled: true,
                                  fillColor: adminBg,
                                  contentPadding: EdgeInsets.zero,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          IconButton(
                            tooltip: 'Notifications',
                            onPressed: () => _selectPage(8),
                            icon: const Badge(
                              smallSize: 8,
                              child: Icon(
                                Icons.notifications_none_rounded,
                              ),
                            ),
                          ),
                          if (!narrow) ...[
                            const SizedBox(width: 18),
                            const CircleAvatar(
                              backgroundColor: Color(0xFFE3EEE8),
                              child: Icon(
                                Icons.person,
                                color: adminBlue,
                              ),
                            ),
                            const SizedBox(width: 9),
                            const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Admin',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11,
                                  ),
                                ),
                                Text(
                                  'Super Admin',
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          IconButton(
                            tooltip: 'Sign out',
                            onPressed: () async {
                              if (await confirmLogout(context)) {
                                widget.onLogout();
                              }
                            },
                            icon: const Icon(
                              Icons.logout_rounded,
                              color: adminStone,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: page(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NavItem {
  const _NavItem(this.label, this.icon);

  final String label;
  final IconData icon;
}

class _GlobalSearchHit {
  const _GlobalSearchHit({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.query,
    required this.pageIndex,
    required this.priority,
  });

  final String kind;
  final String title;
  final String subtitle;
  final String query;
  final int pageIndex;
  final int priority;
}
