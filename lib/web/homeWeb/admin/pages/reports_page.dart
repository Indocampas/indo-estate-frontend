// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../data/admin_data_provider.dart';
// import '../models/admin_models.dart';
// import '../utils/csv_export.dart';
// import '../widgets/admin_widgets.dart';
//
// class ReportsPage extends ConsumerStatefulWidget {
//   const ReportsPage({super.key});
//
//   @override
//   ConsumerState<ReportsPage> createState() => _ReportsPageState();
// }
//
// class _ReportsPageState extends ConsumerState<ReportsPage> {
//   String _period = 'All dates';
//   DateTimeRange? _range;
//
//   DateTime? _date(String value) {
//     final parsed = DateTime.tryParse(value);
//     if (parsed != null) return parsed;
//     final p = value.trim().split(RegExp(r'\s+'));
//     if (p.length != 3) return null;
//     const months = {
//       'jan': 1,
//       'feb': 2,
//       'mar': 3,
//       'apr': 4,
//       'may': 5,
//       'jun': 6,
//       'jul': 7,
//       'aug': 8,
//       'sep': 9,
//       'oct': 10,
//       'nov': 11,
//       'dec': 12
//     };
//     final d = int.tryParse(p[0]);
//     final m = months[p[1].substring(0, 3).toLowerCase()];
//     final y = int.tryParse(p[2]);
//     if (d == null || m == null || y == null) return null;
//     return DateTime(y, m, d);
//   }
//
//   bool _matches(AdminEnquiry e) {
//     final d = _date(e.date);
//     if (d == null) return _period == 'All dates';
//     final now = DateTime.now();
//     final today = DateTime(now.year, now.month, now.day);
//     switch (_period) {
//       case 'Today':
//         return d.year == today.year &&
//             d.month == today.month &&
//             d.day == today.day;
//       case 'This week':
//         final start = today.subtract(Duration(days: today.weekday - 1));
//         return !d.isBefore(start) && !d.isAfter(today);
//       case 'This month':
//         return d.year == today.year && d.month == today.month;
//       case 'This year':
//         return d.year == today.year;
//       case 'Custom range':
//         return _range != null &&
//             !d.isBefore(DateTime(
//                 _range!.start.year, _range!.start.month, _range!.start.day)) &&
//             !d.isAfter(
//                 DateTime(_range!.end.year, _range!.end.month, _range!.end.day));
//       default:
//         return true;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final properties = ref.watch(adminPropertiesProvider);
//     final users = ref.watch(adminUsersProvider);
//     final allEnquiries = ref.watch(adminEnquiriesProvider);
//     final enquiries = allEnquiries.where(_matches).toList();
//     final categories = <String>{for (final p in properties) p.category}.toList()
//       ..sort();
//     final verified = properties.where((p) => p.status == 'Verified').length;
//     final pending = properties.where((p) => p.status == 'Pending').length;
//     final sold = properties.where((p) => p.status == 'Sold').length;
//     final converted = enquiries.where((e) => e.status == 'Converted').length;
//     final conversion =
//         enquiries.isEmpty ? 0.0 : converted / enquiries.length * 100;
//     return AdminPageFrame(children: [
//       const AdminPageHeading(
//           title: 'Reports & analytics',
//           subtitle: 'Metrics are calculated from the available admin records.'),
//       AdminPanel(
//           title: 'Report period',
//           subtitle:
//               'Enquiry metrics follow the selected date range. Property and user records have no reliable creation dates in the current model.',
//           child: Wrap(
//               spacing: 12,
//               runSpacing: 10,
//               crossAxisAlignment: WrapCrossAlignment.center,
//               children: [
//                 SizedBox(
//                     width: 180,
//                     child: DropdownButtonFormField<String>(
//                         initialValue: _period,
//                         decoration: const InputDecoration(
//                             labelText: 'Date range', isDense: true),
//                         items: [
//                           'All dates',
//                           'Today',
//                           'This week',
//                           'This month',
//                           'This year',
//                           'Custom range'
//                         ]
//                             .map((x) =>
//                                 DropdownMenuItem(value: x, child: Text(x)))
//                             .toList(),
//                         onChanged: (v) async {
//                           final next = v ?? 'All dates';
//                           if (next == 'Custom range') {
//                             final picked = await showDateRangePicker(
//                                 context: context,
//                                 firstDate: DateTime(2020),
//                                 lastDate: DateTime(2100),
//                                 initialDateRange: _range);
//                             if (picked != null) {
//                               setState(() {
//                                 _range = picked;
//                                 _period = next;
//                               });
//                             }
//                           } else {
//                             setState(() {
//                               _period = next;
//                               _range = null;
//                             });
//                           }
//                         })),
//                 OutlinedButton.icon(
//                     onPressed: () => setState(() {
//                           _period = 'All dates';
//                           _range = null;
//                         }),
//                     icon: const Icon(Icons.restart_alt),
//                     label: const Text('Reset')),
//                 FilledButton.tonalIcon(
//                     onPressed: () =>
//                         _export(properties, users, enquiries, _period),
//                     icon: const Icon(Icons.download),
//                     label: const Text('Download report CSV / Excel')),
//               ])),
//       const SizedBox(height: 16),
//       AdminResponsiveGrid(children: [
//         AdminMetricCard(
//             title: 'Total properties',
//             value: '${properties.length}',
//             icon: Icons.apartment),
//         AdminMetricCard(
//             title: 'Verified properties',
//             value: '$verified',
//             icon: Icons.verified,
//             color: adminGreen),
//         AdminMetricCard(
//             title: 'Pending properties',
//             value: '$pending',
//             icon: Icons.pending_actions,
//             color: const Color(0xFFB68A5A)),
//         AdminMetricCard(
//             title: 'Sold properties',
//             value: '$sold',
//             icon: Icons.sell_outlined),
//         AdminMetricCard(
//             title: 'Total users', value: '${users.length}', icon: Icons.people),
//         AdminMetricCard(
//             title: 'Enquiries in period',
//             value: '${enquiries.length}',
//             icon: Icons.mark_email_unread),
//         AdminMetricCard(
//             title: 'Converted enquiries',
//             value: '$converted',
//             icon: Icons.check_circle,
//             color: adminGreen),
//         AdminMetricCard(
//             title: 'Conversion rate',
//             value: '${conversion.toStringAsFixed(1)}%',
//             icon: Icons.trending_up),
//       ]),
//       const SizedBox(height: 18),
//       AdminPanel(
//           title: 'Property category breakdown',
//           subtitle:
//               'Based on all property records; creation dates are not available.',
//           child: categories.isEmpty
//               ? const AdminEmptyState(
//                   title: 'No property data',
//                   message:
//                       'Category reporting will appear when property records exist.')
//               : Column(
//                   children: categories.map((c) {
//                   final count = properties.where((p) => p.category == c).length;
//                   final ratio =
//                       properties.isEmpty ? 0.0 : count / properties.length;
//                   return Padding(
//                       padding: const EdgeInsets.only(bottom: 14),
//                       child: Row(children: [
//                         SizedBox(
//                             width: 160,
//                             child: Text(c,
//                                 style: const TextStyle(
//                                     fontSize: 11,
//                                     fontWeight: FontWeight.w700))),
//                         Expanded(
//                             child: ClipRRect(
//                                 borderRadius: BorderRadius.circular(20),
//                                 child: LinearProgressIndicator(
//                                     value: ratio,
//                                     minHeight: 9,
//                                     backgroundColor: const Color(0xFFEAE6DE),
//                                     color: const Color(0xFF263D35)))),
//                         const SizedBox(width: 12),
//                         Text('$count',
//                             style: const TextStyle(fontWeight: FontWeight.w900))
//                       ]));
//                 }).toList())),
//       const SizedBox(height: 16),
//       AdminPanel(
//           title: 'Enquiry status breakdown',
//           subtitle: 'Filtered by selected report period.',
//           child: Column(
//               children: ['New', 'Contacted', 'Converted', 'Closed'].map((s) {
//             final count = enquiries.where((e) => e.status == s).length;
//             final ratio = enquiries.isEmpty ? 0.0 : count / enquiries.length;
//             return Padding(
//                 padding: const EdgeInsets.only(bottom: 12),
//                 child: Row(children: [
//                   SizedBox(
//                       width: 100,
//                       child: Text(s,
//                           style: const TextStyle(
//                               fontSize: 11, fontWeight: FontWeight.w700))),
//                   Expanded(
//                       child: ClipRRect(
//                           borderRadius: BorderRadius.circular(20),
//                           child: LinearProgressIndicator(
//                               value: ratio,
//                               minHeight: 9,
//                               backgroundColor: const Color(0xFFEAE6DE),
//                               color: const Color(0xFFB68A5A)))),
//                   const SizedBox(width: 12),
//                   Text('$count',
//                       style: const TextStyle(fontWeight: FontWeight.w900))
//                 ]));
//           }).toList())),
//       const SizedBox(height: 12),
//       const Text(
//           'Data availability: purchase value, site-visit conversion, user registration dates and property listing trends are not present in the current admin source records, so those reports are not calculated.',
//           style: TextStyle(fontSize: 11, color: Color(0xFF687568))),
//     ]);
//   }
//
//   void _export(List<AdminProperty> p, List<AdminUser> u, List<AdminEnquiry> e,
//       String period) {
//     final rows = <List<Object?>>[
//       ['INDO CAMPAS REAL ESTATE - ADMIN REPORT'],
//       ['Selected period', period],
//       [],
//       ['SUMMARY', 'VALUE'],
//       ['Total properties', p.length],
//       ['Verified properties', p.where((x) => x.status == 'Verified').length],
//       ['Pending properties', p.where((x) => x.status == 'Pending').length],
//       ['Sold properties', p.where((x) => x.status == 'Sold').length],
//       ['Total users', u.length],
//       ['Enquiries in selected period', e.length],
//       ['Converted enquiries', e.where((x) => x.status == 'Converted').length],
//       [],
//       [
//         'ENQUIRY ID',
//         'BUYER',
//         'PHONE',
//         'ADDRESS',
//         'PROPERTY',
//         'PROPERTY ID',
//         'MESSAGE',
//         'DATE',
//         'STATUS',
//         'ADMIN REMARKS'
//       ],
//       ...e.map((x) => [
//             x.id,
//             x.buyer,
//             x.phone ?? '',
//             x.address ?? '',
//             x.property,
//             x.propertyId ?? '',
//             x.message,
//             x.date,
//             x.status,
//             x.adminRemarks ?? ''
//           ]),
//       [],
//       [
//         'PROPERTY ID',
//         'PROPERTY',
//         'CATEGORY',
//         'LOCATION',
//         'OWNER',
//         'PRICE',
//         'AREA SQ FT',
//         'STATUS'
//       ],
//       ...p.map((x) => [
//             x.id,
//             x.title,
//             x.category,
//             x.location,
//             x.seller,
//             x.price,
//             x.areaSqFt,
//             x.status
//           ]),
//     ];
//     downloadAdminExcel(
//         filename:
//             'indo_campas_admin_report_${DateTime.now().millisecondsSinceEpoch}.csv',
//         rows: rows);
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/admin_data_provider.dart';
import '../models/admin_models.dart';
import '../utils/csv_export.dart';
import '../widgets/admin_widgets.dart';

class ReportsPage extends ConsumerStatefulWidget {
  const ReportsPage({super.key});

  @override
  ConsumerState<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends ConsumerState<ReportsPage> {
  String _period = 'All dates';
  DateTimeRange? _range;

  DateTime? _date(String value) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed;
    final p = value.trim().split(RegExp(r'\s+'));
    if (p.length != 3) return null;
    const months = {
      'jan': 1,
      'feb': 2,
      'mar': 3,
      'apr': 4,
      'may': 5,
      'jun': 6,
      'jul': 7,
      'aug': 8,
      'sep': 9,
      'oct': 10,
      'nov': 11,
      'dec': 12
    };
    final d = int.tryParse(p[0]);
    final m = months[p[1].substring(0, 3).toLowerCase()];
    final y = int.tryParse(p[2]);
    if (d == null || m == null || y == null) return null;
    return DateTime(y, m, d);
  }

  bool _matches(AdminEnquiry e) {
    final d = _date(e.date);
    if (d == null) return _period == 'All dates';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    switch (_period) {
      case 'Today':
        return d.year == today.year &&
            d.month == today.month &&
            d.day == today.day;
      case 'This week':
        final start = today.subtract(Duration(days: today.weekday - 1));
        return !d.isBefore(start) && !d.isAfter(today);
      case 'This month':
        return d.year == today.year && d.month == today.month;
      case 'This year':
        return d.year == today.year;
      case 'Custom range':
        return _range != null &&
            !d.isBefore(DateTime(
                _range!.start.year, _range!.start.month, _range!.start.day)) &&
            !d.isAfter(
                DateTime(_range!.end.year, _range!.end.month, _range!.end.day));
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final properties = ref.watch(adminPropertiesProvider);
    final users = ref.watch(adminUsersProvider);
    final allEnquiries = ref.watch(adminEnquiriesProvider);
    final enquiries = allEnquiries.where(_matches).toList();
    final categories = <String>{for (final p in properties) p.category}.toList()
      ..sort();
    final verified = properties
        .where((p) => p.status == 'Verified' || p.status == 'Published')
        .length;
    final pending = properties.where((p) => p.status == 'Pending').length;
    final sold = properties.where((p) => p.status == 'Sold').length;
    final converted = enquiries.where((e) => e.status == 'Converted').length;
    final conversion =
        enquiries.isEmpty ? 0.0 : converted / enquiries.length * 100;
    return AdminPageFrame(children: [
      const AdminPageHeading(
          title: 'Reports & analytics',
          subtitle: 'Metrics are calculated from the available admin records.'),
      AdminPanel(
          title: 'Report period',
          subtitle:
              'Enquiry metrics follow the selected date range. Property and user records have no reliable creation dates in the current model.',
          child: Wrap(
              spacing: 12,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                    width: 180,
                    child: DropdownButtonFormField<String>(
                        initialValue: _period,
                        decoration: const InputDecoration(
                            labelText: 'Date range', isDense: true),
                        items: [
                          'All dates',
                          'Today',
                          'This week',
                          'This month',
                          'This year',
                          'Custom range'
                        ]
                            .map((x) =>
                                DropdownMenuItem(value: x, child: Text(x)))
                            .toList(),
                        onChanged: (v) async {
                          final next = v ?? 'All dates';
                          if (next == 'Custom range') {
                            final picked = await showDateRangePicker(
                                context: context,
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2100),
                                initialDateRange: _range);
                            if (picked != null) {
                              setState(() {
                                _range = picked;
                                _period = next;
                              });
                            }
                          } else {
                            setState(() {
                              _period = next;
                              _range = null;
                            });
                          }
                        })),
                OutlinedButton.icon(
                    onPressed: () => setState(() {
                          _period = 'All dates';
                          _range = null;
                        }),
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('Reset')),
                FilledButton.tonalIcon(
                    onPressed: () =>
                        _export(properties, users, enquiries, _period),
                    icon: const Icon(Icons.download),
                    label: const Text('Download report CSV / Excel')),
              ])),
      const SizedBox(height: 16),
      AdminResponsiveGrid(children: [
        AdminMetricCard(
            title: 'Total properties',
            value: '${properties.length}',
            icon: Icons.apartment),
        AdminMetricCard(
            title: 'Live properties',
            value: '$verified',
            icon: Icons.verified,
            color: adminGreen),
        AdminMetricCard(
            title: 'Pending properties',
            value: '$pending',
            icon: Icons.pending_actions,
            color: const Color(0xFFB68A5A)),
        AdminMetricCard(
            title: 'Sold properties',
            value: '$sold',
            icon: Icons.sell_outlined),
        AdminMetricCard(
            title: 'Total users', value: '${users.length}', icon: Icons.people),
        AdminMetricCard(
            title: 'Enquiries in period',
            value: '${enquiries.length}',
            icon: Icons.mark_email_unread),
        AdminMetricCard(
            title: 'Converted enquiries',
            value: '$converted',
            icon: Icons.check_circle,
            color: adminGreen),
        AdminMetricCard(
            title: 'Conversion rate',
            value: '${conversion.toStringAsFixed(1)}%',
            icon: Icons.trending_up),
      ]),
      const SizedBox(height: 18),
      AdminPanel(
          title: 'Property category breakdown',
          subtitle:
              'Based on all property records; creation dates are not available.',
          child: categories.isEmpty
              ? const AdminEmptyState(
                  title: 'No property data',
                  message:
                      'Category reporting will appear when property records exist.')
              : Column(
                  children: categories.map((c) {
                  final count = properties.where((p) => p.category == c).length;
                  final ratio =
                      properties.isEmpty ? 0.0 : count / properties.length;
                  return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Row(children: [
                        SizedBox(
                            width: 160,
                            child: Text(c,
                                style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700))),
                        Expanded(
                            child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: LinearProgressIndicator(
                                    value: ratio,
                                    minHeight: 9,
                                    backgroundColor: const Color(0xFFEAE6DE),
                                    color: const Color(0xFF263D35)))),
                        const SizedBox(width: 12),
                        Text('$count',
                            style: const TextStyle(fontWeight: FontWeight.w900))
                      ]));
                }).toList())),
      const SizedBox(height: 16),
      AdminPanel(
          title: 'Enquiry status breakdown',
          subtitle: 'Filtered by selected report period.',
          child: Column(
              children: ['New', 'Contacted', 'Converted', 'Closed'].map((s) {
            final count = enquiries.where((e) => e.status == s).length;
            final ratio = enquiries.isEmpty ? 0.0 : count / enquiries.length;
            return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(children: [
                  SizedBox(
                      width: 100,
                      child: Text(s,
                          style: const TextStyle(
                              fontSize: 11, fontWeight: FontWeight.w700))),
                  Expanded(
                      child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 9,
                              backgroundColor: const Color(0xFFEAE6DE),
                              color: const Color(0xFFB68A5A)))),
                  const SizedBox(width: 12),
                  Text('$count',
                      style: const TextStyle(fontWeight: FontWeight.w900))
                ]));
          }).toList())),
      const SizedBox(height: 12),
      const Text(
          'Data availability: purchase value, site-visit conversion, user registration dates and property listing trends are not present in the current admin source records, so those reports are not calculated.',
          style: TextStyle(fontSize: 11, color: Color(0xFF687568))),
    ]);
  }

  void _export(List<AdminProperty> p, List<AdminUser> u, List<AdminEnquiry> e,
      String period) {
    final rows = <List<Object?>>[
      ['INDO CAMPAS REAL ESTATE - ADMIN REPORT'],
      ['Selected period', period],
      [],
      ['SUMMARY', 'VALUE'],
      ['Total properties', p.length],
      [
        'Live properties',
        p.where((x) => x.status == 'Verified' || x.status == 'Published').length
      ],
      ['Pending properties', p.where((x) => x.status == 'Pending').length],
      ['Sold properties', p.where((x) => x.status == 'Sold').length],
      ['Total users', u.length],
      ['Enquiries in selected period', e.length],
      ['Converted enquiries', e.where((x) => x.status == 'Converted').length],
      [],
      [
        'ENQUIRY ID',
        'BUYER',
        'PHONE',
        'ADDRESS',
        'PROPERTY',
        'PROPERTY ID',
        'MESSAGE',
        'DATE',
        'STATUS',
        'ADMIN REMARKS'
      ],
      ...e.map((x) => [
            x.id,
            x.buyer,
            x.phone ?? '',
            x.address ?? '',
            x.property,
            x.propertyId ?? '',
            x.message,
            x.date,
            x.status,
            x.adminRemarks ?? ''
          ]),
      [],
      [
        'PROPERTY ID',
        'PROPERTY',
        'CATEGORY',
        'LOCATION',
        'OWNER',
        'PRICE',
        'AREA SQ FT',
        'STATUS'
      ],
      ...p.map((x) => [
            x.id,
            x.title,
            x.category,
            x.location,
            x.seller,
            x.price,
            x.areaSqFt,
            x.status
          ]),
    ];
    downloadAdminExcel(
        filename:
            'indo_campas_admin_report_${DateTime.now().millisecondsSinceEpoch}.csv',
        rows: rows);
  }
}
