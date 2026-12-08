// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:indo_estate/web/homeWeb/admin/widgets/admin_property_map.dart';
//
// import '../data/admin_data_provider.dart';
// import '../data/admin_api_repository.dart';
// import '../models/admin_models.dart';
// import '../widgets/admin_widgets.dart';
//
// class DashboardPage extends ConsumerWidget {
//   const DashboardPage({super.key, required this.onOpen});
//
//   final ValueChanged<int> onOpen;
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final properties = ref.watch(adminPropertiesProvider);
//     final users = ref.watch(adminUsersProvider);
//     final enquiries = ref.watch(adminEnquiriesProvider);
//     final summaryAsync = ref.watch(adminSummaryProvider);
//     final summary = summaryAsync.asData?.value ?? const <String, dynamic>{};
//
//     final totalProperties =
//         (summary['totalProperties'] as num?)?.toInt() ?? properties.length;
//     final totalUsers = (summary['totalUsers'] as num?)?.toInt() ?? users.length;
//     final verified = (summary['verifiedProperties'] as num?)?.toInt() ??
//         properties.where((p) => p.status == 'Verified').length;
//     final pending = (summary['pendingVerification'] as num?)?.toInt() ??
//         properties.where((p) => p.status == 'Pending').length;
//     final rejected = (summary['rejectedProperties'] as num?)?.toInt() ??
//         properties.where((p) => p.status == 'Rejected').length;
//     final openEnquiries = (summary['openEnquiries'] as num?)?.toInt() ??
//         enquiries.where((e) => e.status == 'New').length;
//
//     return AdminPageFrame(children: [
//       if (summaryAsync.isLoading) const LinearProgressIndicator(minHeight: 2),
//       if (summaryAsync.hasError)
//         Padding(
//             padding: const EdgeInsets.only(bottom: 8),
//             child: Text(
//                 'Live dashboard data unavailable: ${summaryAsync.error}',
//                 style: const TextStyle(color: Colors.red, fontSize: 12))),
//       _WelcomeBanner(onAddProperty: () => onOpen(1)),
//       const SizedBox(height: 20),
//       AdminResponsiveGrid(children: [
//         AdminMetricCard(
//             title: 'Total Properties',
//             value: '$totalProperties',
//             icon: Icons.apartment_rounded,
//             color: const Color(0xFF2878C8),
//             note: 'All property listings',
//             onTap: () => onOpen(1)),
//         AdminMetricCard(
//             title: 'Registered Users',
//             value: '$totalUsers',
//             icon: Icons.people_alt_rounded,
//             color: const Color(0xFF398B5C),
//             note: 'Buyers and sellers',
//             onTap: () => onOpen(2)),
//         AdminMetricCard(
//             title: 'Open Enquiries',
//             value: '$openEnquiries',
//             icon: Icons.mark_email_unread_rounded,
//             color: const Color(0xFFE18A24),
//             note: 'Awaiting response',
//             onTap: () => onOpen(3)),
//         AdminMetricCard(
//             title: 'Pending Verification',
//             value: '$pending',
//             icon: Icons.verified_user_rounded,
//             color: const Color(0xFF8A5AD6),
//             note: 'Needs admin review',
//             onTap: () => onOpen(4)),
//         AdminMetricCard(
//             title: 'Site Visits',
//             value: '${(summary['siteVisits'] as num?)?.toInt() ?? 0}',
//             icon: Icons.event_available_rounded,
//             color: const Color(0xFF00897B),
//             note: 'Requested by buyers',
//             onTap: () => onOpen(5)),
//         AdminMetricCard(
//             title: 'Purchases',
//             value: '${(summary['purchases'] as num?)?.toInt() ?? 0}',
//             icon: Icons.handshake_rounded,
//             color: const Color(0xFFB68A5A),
//             note: 'Offers and purchase journeys',
//             onTap: () => onOpen(6)),
//       ]),
//       const SizedBox(height: 20),
//       AdminPanel(
//         title: 'Quick Actions',
//         subtitle: 'Open a management section',
//         child: Wrap(spacing: 10, runSpacing: 10, children: [
//           _QuickAction('Add Property', Icons.add_home_work_rounded,
//               const Color(0xFF2878C8), () => onOpen(1)),
//           _QuickAction('Manage Users', Icons.people_alt_rounded,
//               const Color(0xFF398B5C), () => onOpen(2)),
//           _QuickAction('View Enquiries', Icons.forum_rounded,
//               const Color(0xFFE18A24), () => onOpen(3)),
//           _QuickAction('Verify Properties', Icons.verified_rounded,
//               const Color(0xFF8A5AD6), () => onOpen(4)),
//           _QuickAction('Site Visits', Icons.event_available_rounded,
//               const Color(0xFF00897B), () => onOpen(5)),
//           _QuickAction('Purchases', Icons.handshake_rounded,
//               const Color(0xFFB68A5A), () => onOpen(6)),
//           _QuickAction('Reports', Icons.analytics_rounded,
//               const Color(0xFF5267A8), () => onOpen(7)),
//           _QuickAction('Notifications', Icons.notifications_active_rounded,
//               const Color(0xFFD65B83), () => onOpen(8)),
//           _QuickAction('Notices & Ads', Icons.campaign_rounded,
//               const Color(0xFFB8791A), () => onOpen(9)),
//           _QuickAction('Settings', Icons.settings_rounded,
//               const Color(0xFF68766F), () => onOpen(10)),
//         ]),
//       ),
//       const SizedBox(height: 20),
//       LayoutBuilder(builder: (context, c) {
//         final status = _PropertyStatusPanel(
//             total: properties.length,
//             verified: verified,
//             pending: pending,
//             rejected: rejected,
//             onTap: () => onOpen(4));
//         final recent =
//             _RecentEnquiriesPanel(enquiries: enquiries, onTap: () => onOpen(3));
//         if (c.maxWidth < 760) {
//           return Column(children: [status, const SizedBox(height: 16), recent]);
//         }
//         return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
//           Expanded(child: status),
//           const SizedBox(width: 16),
//           Expanded(child: recent),
//         ]);
//       }),
//       const SizedBox(height: 20),
//       AdminPanel(
//         title: 'Property Map',
//         subtitle: 'Every listing with a GPS pin, coloured by status',
//         child:
//             AdminPropertyMap(properties: properties, onOpen: () => onOpen(4)),
//       ),
//       const SizedBox(height: 20),
//       AdminPanel(
//         title: 'Recently Added Properties',
//         subtitle: 'Latest property listings in Indo Campas',
//         onTap: () => onOpen(1),
//         trailing: TextButton(
//             onPressed: () => onOpen(1), child: const Text('View All →')),
//         child: properties.isEmpty
//             ? const AdminEmptyState(
//                 title: 'No properties yet',
//                 message: 'New property listings will appear here.')
//             : Column(
//                 children: properties
//                     .take(5)
//                     .map((p) => _PropertyRow(property: p))
//                     .toList()),
//       ),
//       const SizedBox(height: 18),
//       Center(
//           child: Text('INDO CAMPAS • REAL ESTATE ADMINISTRATION',
//               style: TextStyle(
//                   color: Colors.grey.shade600,
//                   fontSize: 10,
//                   fontWeight: FontWeight.w800,
//                   letterSpacing: 1.1))),
//     ]);
//   }
// }
//
// class _WelcomeBanner extends StatelessWidget {
//   const _WelcomeBanner({required this.onAddProperty});
//
//   final VoidCallback onAddProperty;
//
//   @override
//   Widget build(BuildContext context) => Container(
//         width: double.infinity,
//         padding: const EdgeInsets.all(26),
//         decoration: BoxDecoration(
//             gradient: const LinearGradient(colors: [
//               Color(0xFF173D32),
//               Color(0xFF315D49),
//               Color(0xFF527C5E)
//             ]),
//             borderRadius: BorderRadius.circular(19)),
//         child: LayoutBuilder(builder: (context, c) {
//           final intro =
//               Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//             const Text('Welcome to Indo Campas!',
//                 style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 25,
//                     fontWeight: FontWeight.w900)),
//             const SizedBox(height: 8),
//             const Text(
//                 'Manage properties, buyers, sellers, enquiries and your real estate platform from one place.',
//                 style: TextStyle(
//                     color: Color(0xFFDCE9DF), fontSize: 12, height: 1.6)),
//             const SizedBox(height: 18),
//             FilledButton.icon(
//                 onPressed: onAddProperty,
//                 style: FilledButton.styleFrom(
//                     backgroundColor: adminGold, foregroundColor: Colors.white),
//                 icon: const Icon(Icons.add_home_work_rounded),
//                 label: const Text('Add New Property')),
//           ]);
//           if (c.maxWidth < 520) {
//             return Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   intro,
//                   const SizedBox(height: 12),
//                   const Icon(Icons.location_city_rounded,
//                       color: Color(0xFFB8D2C7), size: 48)
//                 ]);
//           }
//           return Row(children: [
//             Expanded(child: intro),
//             const SizedBox(width: 20),
//             const Icon(Icons.location_city_rounded,
//                 color: Color(0xFFB8D2C7), size: 88)
//           ]);
//         }),
//       );
// }
//
// class _QuickAction extends StatelessWidget {
//   const _QuickAction(this.title, this.icon, this.color, this.onTap);
//
//   final String title;
//   final IconData icon;
//   final Color color;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) => SizedBox(
//         width: 145,
//         height: 88,
//         child: Material(
//           color: color.withValues(alpha: .08),
//           borderRadius: BorderRadius.circular(13),
//           child: InkWell(
//             onTap: onTap,
//             borderRadius: BorderRadius.circular(13),
//             child: Container(
//               padding: const EdgeInsets.all(10),
//               decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(13),
//                   border: Border.all(color: color.withValues(alpha: .20))),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(icon, color: color, size: 25),
//                   const SizedBox(height: 7),
//                   Text(title,
//                       textAlign: TextAlign.center,
//                       style: const TextStyle(
//                           fontSize: 10, fontWeight: FontWeight.w800)),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       );
// }
//
// class _PropertyStatusPanel extends StatelessWidget {
//   const _PropertyStatusPanel(
//       {required this.total,
//       required this.verified,
//       required this.pending,
//       required this.rejected,
//       required this.onTap});
//
//   final int total, verified, pending, rejected;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) => AdminPanel(
//       title: 'Property Status',
//       subtitle: 'Verification overview',
//       onTap: onTap,
//       child: Column(children: [
//         SizedBox(
//             height: 130,
//             child: Center(
//                 child: SizedBox(
//                     width: 116,
//                     height: 116,
//                     child: Stack(alignment: Alignment.center, children: [
//                       SizedBox.expand(
//                           child: CircularProgressIndicator(
//                               value: total == 0 ? 0 : verified / total,
//                               strokeWidth: 12,
//                               backgroundColor: const Color(0xFFE9EDE8),
//                               valueColor: const AlwaysStoppedAnimation(
//                                   Color(0xFF278B4A)))),
//                       Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Text('$total',
//                                 style: const TextStyle(
//                                     fontSize: 25,
//                                     fontWeight: FontWeight.w900,
//                                     color: adminBlue)),
//                             const Text('Total',
//                                 style: TextStyle(
//                                     fontSize: 10, color: Colors.grey)),
//                           ]),
//                     ])))),
//         _StatusLine('Verified', verified, total, const Color(0xFF278B4A)),
//         _StatusLine('Pending', pending, total, const Color(0xFFE18A24)),
//         _StatusLine('Rejected', rejected, total, const Color(0xFFE34B4B)),
//       ]));
// }
//
// class _StatusLine extends StatelessWidget {
//   const _StatusLine(this.label, this.value, this.total, this.color);
//
//   final String label;
//   final int value, total;
//   final Color color;
//
//   @override
//   Widget build(BuildContext context) => Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: Row(children: [
//         Container(
//             width: 8,
//             height: 8,
//             decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
//         const SizedBox(width: 8),
//         SizedBox(
//             width: 65,
//             child: Text(label,
//                 style: const TextStyle(
//                     fontSize: 10, fontWeight: FontWeight.w700))),
//         Expanded(
//             child: ClipRRect(
//                 borderRadius: BorderRadius.circular(8),
//                 child: LinearProgressIndicator(
//                     value: total == 0 ? 0 : value / total,
//                     minHeight: 6,
//                     backgroundColor: const Color(0xFFECEFEA),
//                     valueColor: AlwaysStoppedAnimation(color)))),
//         const SizedBox(width: 10),
//         Text('$value',
//             style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
//       ]));
// }
//
// class _RecentEnquiriesPanel extends StatelessWidget {
//   const _RecentEnquiriesPanel({required this.enquiries, required this.onTap});
//
//   final List<AdminEnquiry> enquiries;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) => AdminPanel(
//         title: 'Recent Enquiries',
//         subtitle: 'Latest buyer requests',
//         onTap: onTap,
//         trailing: TextButton(onPressed: onTap, child: const Text('View All →')),
//         child: enquiries.isEmpty
//             ? const AdminEmptyState(
//                 title: 'No enquiries',
//                 message: 'New buyer enquiries will appear here.')
//             : Column(
//                 children: enquiries
//                     .take(4)
//                     .map((e) => Padding(
//                         padding: const EdgeInsets.symmetric(vertical: 8),
//                         child: Row(children: [
//                           CircleAvatar(
//                               radius: 17,
//                               backgroundColor: const Color(0xFFE7EFE9),
//                               child: Text(
//                                   e.buyer.isEmpty
//                                       ? '?'
//                                       : e.buyer[0].toUpperCase(),
//                                   style: const TextStyle(
//                                       color: adminBlue,
//                                       fontWeight: FontWeight.w900))),
//                           const SizedBox(width: 10),
//                           Expanded(
//                               child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                 Text(e.buyer,
//                                     style: const TextStyle(
//                                         fontSize: 11,
//                                         fontWeight: FontWeight.w900)),
//                                 const SizedBox(height: 3),
//                                 Text(e.property,
//                                     maxLines: 1,
//                                     overflow: TextOverflow.ellipsis,
//                                     style: const TextStyle(
//                                         fontSize: 9, color: Colors.grey)),
//                                 Text('${e.id} • ${e.date}',
//                                     style: const TextStyle(
//                                         fontSize: 9, color: Colors.grey)),
//                               ])),
//                           AdminStatus(e.status),
//                         ])))
//                     .toList()),
//       );
// }
//
// class _PropertyRow extends StatelessWidget {
//   const _PropertyRow({required this.property});
//
//   final AdminProperty property;
//
//   @override
//   Widget build(BuildContext context) => Padding(
//         padding: const EdgeInsets.symmetric(vertical: 8),
//         child: Row(
//           children: [
//             AdminPropertyImage(property.imageUrl, width: 70, height: 56),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(property.title,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                           fontSize: 11, fontWeight: FontWeight.w900)),
//                   const SizedBox(height: 4),
//                   Text(property.location,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(fontSize: 9, color: Colors.grey)),
//                   Text(property.category,
//                       style: const TextStyle(
//                           fontSize: 9,
//                           color: adminBlue,
//                           fontWeight: FontWeight.w700)),
//                 ],
//               ),
//             ),
//             const SizedBox(width: 8),
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.end,
//               children: [
//                 Text(formatAdminMoney(property.price),
//                     style: const TextStyle(
//                         fontSize: 11,
//                         fontWeight: FontWeight.w900,
//                         color: adminBlue)),
//                 const SizedBox(height: 5),
//                 AdminStatus(property.status),
//               ],
//             ),
//           ],
//         ),
//       );
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indo_estate/web/homeWeb/admin/widgets/admin_property_map.dart';

import '../data/admin_data_provider.dart';
import '../data/admin_api_repository.dart';
import '../models/admin_models.dart';
import '../widgets/admin_widgets.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key, required this.onOpen});

  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final properties = ref.watch(adminPropertiesProvider);
    final users = ref.watch(adminUsersProvider);
    final enquiries = ref.watch(adminEnquiriesProvider);
    final summaryAsync = ref.watch(adminSummaryProvider);
    final summary = summaryAsync.asData?.value ?? const <String, dynamic>{};

    final totalProperties =
        (summary['totalProperties'] as num?)?.toInt() ?? properties.length;
    final totalUsers = (summary['totalUsers'] as num?)?.toInt() ?? users.length;
    final verified = (summary['verifiedProperties'] as num?)?.toInt() ??
        properties
            .where((p) => p.status == 'Verified' || p.status == 'Published')
            .length;
    final pending = (summary['pendingVerification'] as num?)?.toInt() ??
        properties.where((p) => p.status == 'Pending').length;
    final rejected = (summary['rejectedProperties'] as num?)?.toInt() ??
        properties.where((p) => p.status == 'Rejected').length;
    final openEnquiries = (summary['openEnquiries'] as num?)?.toInt() ??
        enquiries.where((e) => e.status == 'New').length;

    return AdminPageFrame(children: [
      if (summaryAsync.isLoading) const LinearProgressIndicator(minHeight: 2),
      if (summaryAsync.hasError)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            'Live dashboard data unavailable: ${summaryAsync.error}',
            style: const TextStyle(color: Colors.red, fontSize: 12),
          ),
        ),
      _WelcomeBanner(onAddProperty: () => onOpen(1)),
      const SizedBox(height: 20),
      AdminResponsiveGrid(children: [
        AdminMetricCard(
            title: 'Total Properties',
            value: '$totalProperties',
            icon: Icons.apartment_rounded,
            color: const Color(0xFF2878C8),
            note: 'All property listings',
            onTap: () => onOpen(1)),
        AdminMetricCard(
            title: 'Registered Users',
            value: '$totalUsers',
            icon: Icons.people_alt_rounded,
            color: const Color(0xFF398B5C),
            note: 'Buyers and sellers',
            onTap: () => onOpen(2)),
        AdminMetricCard(
            title: 'Open Enquiries',
            value: '$openEnquiries',
            icon: Icons.mark_email_unread_rounded,
            color: const Color(0xFFE18A24),
            note: 'Awaiting response',
            onTap: () => onOpen(3)),
        AdminMetricCard(
            title: 'Awaiting Review',
            value: '$pending',
            icon: Icons.verified_user_rounded,
            color: const Color(0xFF8A5AD6),
            note: 'New listings go live automatically',
            onTap: () => onOpen(4)),
        AdminMetricCard(
            title: 'Site Visits',
            value: '${(summary['siteVisits'] as num?)?.toInt() ?? 0}',
            icon: Icons.event_available_rounded,
            color: const Color(0xFF00897B),
            note: 'Requested by buyers',
            onTap: () => onOpen(5)),
        AdminMetricCard(
            title: 'Purchases',
            value: '${(summary['purchases'] as num?)?.toInt() ?? 0}',
            icon: Icons.handshake_rounded,
            color: const Color(0xFFB68A5A),
            note: 'Offers and purchase journeys',
            onTap: () => onOpen(6)),
      ]),
      const SizedBox(height: 20),
      AdminPanel(
        title: 'Quick Actions',
        subtitle: 'Open a management section',
        child: Wrap(spacing: 10, runSpacing: 10, children: [
          _QuickAction('Add Property', Icons.add_home_work_rounded,
              const Color(0xFF2878C8), () => onOpen(1)),
          _QuickAction('Manage Users', Icons.people_alt_rounded,
              const Color(0xFF398B5C), () => onOpen(2)),
          _QuickAction('View Enquiries', Icons.forum_rounded,
              const Color(0xFFE18A24), () => onOpen(3)),
          _QuickAction('Moderate Properties', Icons.verified_rounded,
              const Color(0xFF8A5AD6), () => onOpen(4)),
          _QuickAction('Site Visits', Icons.event_available_rounded,
              const Color(0xFF00897B), () => onOpen(5)),
          _QuickAction('Purchases', Icons.handshake_rounded,
              const Color(0xFFB68A5A), () => onOpen(6)),
          _QuickAction('Reports', Icons.analytics_rounded,
              const Color(0xFF5267A8), () => onOpen(7)),
          _QuickAction('Notifications', Icons.notifications_active_rounded,
              const Color(0xFFD65B83), () => onOpen(8)),
          _QuickAction('Notices & Ads', Icons.campaign_rounded,
              const Color(0xFFB8791A), () => onOpen(9)),
          _QuickAction('Settings', Icons.settings_rounded,
              const Color(0xFF68766F), () => onOpen(10)),
        ]),
      ),
      const SizedBox(height: 20),
      LayoutBuilder(builder: (context, c) {
        final status = _PropertyStatusPanel(
            total: properties.length,
            verified: verified,
            pending: pending,
            rejected: rejected,
            onTap: () => onOpen(4));
        final recent =
            _RecentEnquiriesPanel(enquiries: enquiries, onTap: () => onOpen(3));
        if (c.maxWidth < 760) {
          return Column(children: [status, const SizedBox(height: 16), recent]);
        }
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: status),
          const SizedBox(width: 16),
          Expanded(child: recent),
        ]);
      }),
      const SizedBox(height: 20),
      AdminPanel(
        title: 'Property Map',
        subtitle: 'Every listing with a GPS pin, coloured by status',
        child:
            AdminPropertyMap(properties: properties, onOpen: () => onOpen(4)),
      ),
      const SizedBox(height: 20),
      AdminPanel(
        title: 'Recently Added Properties',
        subtitle: 'Latest property listings in Indo Campas',
        onTap: () => onOpen(1),
        trailing: TextButton(
            onPressed: () => onOpen(1), child: const Text('View All →')),
        child: properties.isEmpty
            ? const AdminEmptyState(
                title: 'No properties yet',
                message: 'New property listings will appear here.')
            : Column(
                children: properties
                    .take(5)
                    .map((p) => _PropertyRow(property: p))
                    .toList()),
      ),
      const SizedBox(height: 18),
      Center(
          child: Text('INDO CAMPAS • REAL ESTATE ADMINISTRATION',
              style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1))),
    ]);
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({required this.onAddProperty});

  final VoidCallback onAddProperty;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(26),
        decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [
              Color(0xFF173D32),
              Color(0xFF315D49),
              Color(0xFF527C5E)
            ]),
            borderRadius: BorderRadius.circular(19)),
        child: LayoutBuilder(builder: (context, c) {
          final intro =
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Welcome to Indo Estate!',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            const Text(
                'Manage properties, buyers, sellers, enquiries and your real estate platform from one place.',
                style: TextStyle(
                    color: Color(0xFFDCE9DF), fontSize: 12, height: 1.6)),
            const SizedBox(height: 18),
            FilledButton.icon(
                onPressed: onAddProperty,
                style: FilledButton.styleFrom(
                    backgroundColor: adminGold, foregroundColor: Colors.white),
                icon: const Icon(Icons.add_home_work_rounded),
                label: const Text('Add New Property')),
          ]);
          if (c.maxWidth < 520) {
            return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  intro,
                  const SizedBox(height: 12),
                  const Icon(Icons.location_city_rounded,
                      color: Color(0xFFB8D2C7), size: 48)
                ]);
          }
          return Row(children: [
            Expanded(child: intro),
            const SizedBox(width: 20),
            const Icon(Icons.location_city_rounded,
                color: Color(0xFFB8D2C7), size: 88)
          ]);
        }),
      );
}

class _QuickAction extends StatelessWidget {
  const _QuickAction(this.title, this.icon, this.color, this.onTap);

  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 145,
        height: 88,
        child: Material(
          color: color.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(13),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(13),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: color.withValues(alpha: .20))),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: color, size: 25),
                  const SizedBox(height: 7),
                  Text(title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 10, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ),
        ),
      );
}

class _PropertyStatusPanel extends StatelessWidget {
  const _PropertyStatusPanel(
      {required this.total,
      required this.verified,
      required this.pending,
      required this.rejected,
      required this.onTap});

  final int total, verified, pending, rejected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AdminPanel(
      title: 'Property Status',
      subtitle: 'Verification overview',
      onTap: onTap,
      child: Column(children: [
        SizedBox(
            height: 130,
            child: Center(
                child: SizedBox(
                    width: 116,
                    height: 116,
                    child: Stack(alignment: Alignment.center, children: [
                      SizedBox.expand(
                          child: CircularProgressIndicator(
                              value: total == 0 ? 0 : verified / total,
                              strokeWidth: 12,
                              backgroundColor: const Color(0xFFE9EDE8),
                              valueColor: const AlwaysStoppedAnimation(
                                  Color(0xFF278B4A)))),
                      Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('$total',
                                style: const TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.w900,
                                    color: adminBlue)),
                            const Text('Total',
                                style: TextStyle(
                                    fontSize: 10, color: Colors.grey)),
                          ]),
                    ])))),
        _StatusLine('Live', verified, total, const Color(0xFF278B4A)),
        _StatusLine('Pending', pending, total, const Color(0xFFE18A24)),
        _StatusLine('Rejected', rejected, total, const Color(0xFFE34B4B)),
      ]));
}

class _StatusLine extends StatelessWidget {
  const _StatusLine(this.label, this.value, this.total, this.color);

  final String label;
  final int value, total;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        SizedBox(
            width: 65,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 10, fontWeight: FontWeight.w700))),
        Expanded(
            child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                    value: total == 0 ? 0 : value / total,
                    minHeight: 6,
                    backgroundColor: const Color(0xFFECEFEA),
                    valueColor: AlwaysStoppedAnimation(color)))),
        const SizedBox(width: 10),
        Text('$value',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
      ]));
}

class _RecentEnquiriesPanel extends StatelessWidget {
  const _RecentEnquiriesPanel({required this.enquiries, required this.onTap});

  final List<AdminEnquiry> enquiries;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AdminPanel(
        title: 'Recent Enquiries',
        subtitle: 'Latest buyer requests',
        onTap: onTap,
        trailing: TextButton(onPressed: onTap, child: const Text('View All →')),
        child: enquiries.isEmpty
            ? const AdminEmptyState(
                title: 'No enquiries',
                message: 'New buyer enquiries will appear here.')
            : Column(
                children: enquiries
                    .take(4)
                    .map((e) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(children: [
                          CircleAvatar(
                              radius: 17,
                              backgroundColor: const Color(0xFFE7EFE9),
                              child: Text(
                                  e.buyer.isEmpty
                                      ? '?'
                                      : e.buyer[0].toUpperCase(),
                                  style: const TextStyle(
                                      color: adminBlue,
                                      fontWeight: FontWeight.w900))),
                          const SizedBox(width: 10),
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                Text(e.buyer,
                                    style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w900)),
                                const SizedBox(height: 3),
                                Text(e.property,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 9, color: Colors.grey)),
                                Text('${e.id} • ${e.date}',
                                    style: const TextStyle(
                                        fontSize: 9, color: Colors.grey)),
                              ])),
                          AdminStatus(e.status),
                        ])))
                    .toList()),
      );
}

class _PropertyRow extends StatelessWidget {
  const _PropertyRow({required this.property});

  final AdminProperty property;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            AdminPropertyImage(property.imageUrl, width: 70, height: 56),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(property.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text(property.location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 9, color: Colors.grey)),
                  Text(property.category,
                      style: const TextStyle(
                          fontSize: 9,
                          color: adminBlue,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(formatAdminMoney(property.price),
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: adminBlue)),
                const SizedBox(height: 5),
                AdminStatus(property.status),
              ],
            ),
          ],
        ),
      );
}
