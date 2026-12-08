// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import '../data/admin_data_provider.dart';
// import '../models/admin_models.dart';
// import '../utils/csv_export.dart';
// import '../widgets/admin_widgets.dart';
//
// class EnquiriesPage extends ConsumerStatefulWidget {
//   const EnquiriesPage({super.key});
//
//   @override
//   ConsumerState<EnquiriesPage> createState() => _EnquiriesPageState();
// }
//
// class _EnquiriesPageState extends ConsumerState<EnquiriesPage> {
//   final _search = TextEditingController();
//
//   String _status = 'All statuses';
//   String _period = 'All dates';
//   DateTimeRange? _range;
//
//   static const _statuses = [
//     'New',
//     'Contacted',
//     'Converted',
//     'Closed',
//   ];
//
//   @override
//   void initState() {
//     super.initState();
//
//     WidgetsBinding.instance.addPostFrameCallback((_) async {
//       try {
//         await refreshAdminEnquiries(ref);
//       } catch (error) {
//         if (!mounted) return;
//         _showMessage('Unable to load enquiries: $error');
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     _search.dispose();
//     super.dispose();
//   }
//
//   void _showMessage(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text(message)),
//     );
//   }
//
//   DateTime? _parseDate(String value) {
//     final input = value.trim();
//
//     if (input.isEmpty) return null;
//
//     final iso = DateTime.tryParse(input);
//     if (iso != null) return iso;
//
//     final numericParts = input.split(RegExp(r'[/\-]'));
//
//     if (numericParts.length == 3) {
//       final day = int.tryParse(numericParts[0]);
//       final month = int.tryParse(numericParts[1]);
//       final year = int.tryParse(numericParts[2]);
//
//       if (day != null && month != null && year != null) {
//         if (month >= 1 && month <= 12 && day >= 1 && day <= 31) {
//           return DateTime(year, month, day);
//         }
//       }
//     }
//
//     final parts = input.split(RegExp(r'\s+'));
//
//     if (parts.length == 3) {
//       const months = {
//         'jan': 1,
//         'feb': 2,
//         'mar': 3,
//         'apr': 4,
//         'may': 5,
//         'jun': 6,
//         'jul': 7,
//         'aug': 8,
//         'sep': 9,
//         'oct': 10,
//         'nov': 11,
//         'dec': 12,
//       };
//
//       final day = int.tryParse(parts[0]);
//       final monthKey =
//           parts[1].length >= 3 ? parts[1].substring(0, 3).toLowerCase() : '';
//       final month = months[monthKey];
//       final year = int.tryParse(parts[2]);
//
//       if (day != null && month != null && year != null) {
//         return DateTime(year, month, day);
//       }
//     }
//
//     return null;
//   }
//
//   bool _inPeriod(AdminEnquiry enquiry) {
//     final date = _parseDate(enquiry.date);
//
//     if (date == null) return _period == 'All dates';
//
//     final now = DateTime.now();
//     final today = DateTime(now.year, now.month, now.day);
//
//     switch (_period) {
//       case 'Today':
//         return date.year == today.year &&
//             date.month == today.month &&
//             date.day == today.day;
//
//       case 'This week':
//         final start = today.subtract(
//           Duration(days: today.weekday - 1),
//         );
//         return !date.isBefore(start) && !date.isAfter(today);
//
//       case 'This month':
//         return date.year == today.year && date.month == today.month;
//
//       case 'This year':
//         return date.year == today.year;
//
//       case 'Custom range':
//         if (_range == null) return false;
//
//         final start = DateTime(
//           _range!.start.year,
//           _range!.start.month,
//           _range!.start.day,
//         );
//
//         final end = DateTime(
//           _range!.end.year,
//           _range!.end.month,
//           _range!.end.day,
//           23,
//           59,
//           59,
//         );
//
//         return !date.isBefore(start) && !date.isAfter(end);
//
//       default:
//         return true;
//     }
//   }
//
//   Future<void> _createEnquiry() async {
//     final formKey = GlobalKey<FormState>();
//
//     final buyerController = TextEditingController();
//     final propertyIdController = TextEditingController();
//     final propertyController = TextEditingController();
//     final messageController = TextEditingController();
//     final remarksController = TextEditingController();
//
//     String selectedStatus = 'New';
//
//     final result = await showDialog<bool>(
//       context: context,
//       builder: (dialogContext) {
//         return StatefulBuilder(
//           builder: (context, setDialogState) {
//             return AlertDialog(
//               title: const Text('Create new enquiry'),
//               content: SizedBox(
//                 width: 480,
//                 child: SingleChildScrollView(
//                   child: Form(
//                     key: formKey,
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         TextFormField(
//                           controller: buyerController,
//                           decoration: const InputDecoration(
//                             labelText: 'Buyer email *',
//                             hintText: 'buyer@example.com',
//                           ),
//                           keyboardType: TextInputType.emailAddress,
//                           validator: (value) {
//                             final email = value?.trim() ?? '';
//                             if (email.isEmpty) {
//                               return 'Buyer email is required';
//                             }
//                             if (!email.contains('@') || !email.contains('.')) {
//                               return 'Enter a valid email address';
//                             }
//                             return null;
//                           },
//                         ),
//                         const SizedBox(height: 12),
//                         TextFormField(
//                           controller: propertyIdController,
//                           decoration: const InputDecoration(
//                             labelText: 'Property ID *',
//                           ),
//                           validator: (value) =>
//                               value == null || value.trim().isEmpty
//                                   ? 'Property ID is required'
//                                   : null,
//                         ),
//                         const SizedBox(height: 12),
//                         TextFormField(
//                           controller: propertyController,
//                           decoration: const InputDecoration(
//                             labelText: 'Property title *',
//                           ),
//                           validator: (value) =>
//                               value == null || value.trim().isEmpty
//                                   ? 'Property title is required'
//                                   : null,
//                         ),
//                         const SizedBox(height: 12),
//                         TextFormField(
//                           controller: messageController,
//                           minLines: 3,
//                           maxLines: 5,
//                           decoration: const InputDecoration(
//                             labelText: 'Enquiry message *',
//                             alignLabelWithHint: true,
//                           ),
//                           validator: (value) =>
//                               value == null || value.trim().isEmpty
//                                   ? 'Message is required'
//                                   : null,
//                         ),
//                         const SizedBox(height: 12),
//                         DropdownButtonFormField<String>(
//                           initialValue: selectedStatus,
//                           decoration: const InputDecoration(
//                             labelText: 'Status',
//                           ),
//                           items: _statuses
//                               .map(
//                                 (status) => DropdownMenuItem(
//                                   value: status,
//                                   child: Text(status),
//                                 ),
//                               )
//                               .toList(),
//                           onChanged: (value) {
//                             if (value != null) {
//                               setDialogState(() {
//                                 selectedStatus = value;
//                               });
//                             }
//                           },
//                         ),
//                         const SizedBox(height: 12),
//                         TextFormField(
//                           controller: remarksController,
//                           minLines: 2,
//                           maxLines: 4,
//                           decoration: const InputDecoration(
//                             labelText: 'Admin remarks',
//                             alignLabelWithHint: true,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(dialogContext, false),
//                   child: const Text('Cancel'),
//                 ),
//                 FilledButton.icon(
//                   onPressed: () {
//                     if (formKey.currentState!.validate()) {
//                       Navigator.pop(dialogContext, true);
//                     }
//                   },
//                   icon: const Icon(Icons.add),
//                   label: const Text('Create enquiry'),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//
//     if (result == true) {
//       try {
//         await createAdminEnquiry(
//           ref,
//           buyerEmail: buyerController.text.trim(),
//           propertyId: propertyIdController.text.trim(),
//           propertyTitle: propertyController.text.trim(),
//           message: messageController.text.trim(),
//           status: selectedStatus,
//           adminRemarks: remarksController.text.trim(),
//         );
//
//         if (mounted) {
//           _showMessage('Enquiry created successfully');
//         }
//       } catch (error) {
//         if (mounted) {
//           _showMessage('Unable to create enquiry: $error');
//         }
//       }
//     }
//
//     buyerController.dispose();
//     propertyIdController.dispose();
//     propertyController.dispose();
//     messageController.dispose();
//     remarksController.dispose();
//   }
//
//   Future<void> _editEnquiry(AdminEnquiry enquiry) async {
//     final formKey = GlobalKey<FormState>();
//
//     final propertyIdController = TextEditingController(
//       text: enquiry.propertyId ?? '',
//     );
//     final propertyController = TextEditingController(
//       text: enquiry.property,
//     );
//     final messageController = TextEditingController(
//       text: enquiry.message,
//     );
//     final remarksController = TextEditingController(
//       text: enquiry.adminRemarks ?? '',
//     );
//
//     String selectedStatus =
//         _statuses.contains(enquiry.status) ? enquiry.status : 'New';
//
//     final result = await showDialog<bool>(
//       context: context,
//       builder: (dialogContext) {
//         return StatefulBuilder(
//           builder: (context, setDialogState) {
//             return AlertDialog(
//               title: Text('Edit enquiry • ${enquiry.id}'),
//               content: SizedBox(
//                 width: 480,
//                 child: SingleChildScrollView(
//                   child: Form(
//                     key: formKey,
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         TextFormField(
//                           initialValue: enquiry.buyer,
//                           readOnly: true,
//                           decoration: const InputDecoration(
//                             labelText: 'Buyer email',
//                             helperText: 'Buyer email cannot be changed here.',
//                           ),
//                         ),
//                         const SizedBox(height: 12),
//                         TextFormField(
//                           controller: propertyIdController,
//                           decoration: const InputDecoration(
//                             labelText: 'Property ID *',
//                           ),
//                           validator: (value) =>
//                               value == null || value.trim().isEmpty
//                                   ? 'Property ID is required'
//                                   : null,
//                         ),
//                         const SizedBox(height: 12),
//                         TextFormField(
//                           controller: propertyController,
//                           decoration: const InputDecoration(
//                             labelText: 'Property title *',
//                           ),
//                           validator: (value) =>
//                               value == null || value.trim().isEmpty
//                                   ? 'Property title is required'
//                                   : null,
//                         ),
//                         const SizedBox(height: 12),
//                         TextFormField(
//                           controller: messageController,
//                           minLines: 3,
//                           maxLines: 5,
//                           decoration: const InputDecoration(
//                             labelText: 'Enquiry message *',
//                             alignLabelWithHint: true,
//                           ),
//                           validator: (value) =>
//                               value == null || value.trim().isEmpty
//                                   ? 'Message is required'
//                                   : null,
//                         ),
//                         const SizedBox(height: 12),
//                         DropdownButtonFormField<String>(
//                           initialValue: selectedStatus,
//                           decoration: const InputDecoration(
//                             labelText: 'Status',
//                           ),
//                           items: _statuses
//                               .map(
//                                 (status) => DropdownMenuItem(
//                                   value: status,
//                                   child: Text(status),
//                                 ),
//                               )
//                               .toList(),
//                           onChanged: (value) {
//                             if (value != null) {
//                               setDialogState(() {
//                                 selectedStatus = value;
//                               });
//                             }
//                           },
//                         ),
//                         const SizedBox(height: 12),
//                         TextFormField(
//                           controller: remarksController,
//                           minLines: 2,
//                           maxLines: 4,
//                           decoration: const InputDecoration(
//                             labelText: 'Admin remarks',
//                             alignLabelWithHint: true,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(dialogContext, false),
//                   child: const Text('Cancel'),
//                 ),
//                 FilledButton.icon(
//                   onPressed: () {
//                     if (formKey.currentState!.validate()) {
//                       Navigator.pop(dialogContext, true);
//                     }
//                   },
//                   icon: const Icon(Icons.save),
//                   label: const Text('Save changes'),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//
//     if (result == true) {
//       final updated = enquiry.copyWith(
//         propertyId: propertyIdController.text.trim(),
//         property: propertyController.text.trim(),
//         message: messageController.text.trim(),
//         status: selectedStatus,
//         adminRemarks: remarksController.text.trim(),
//       );
//
//       await _save(updated);
//     }
//
//     propertyIdController.dispose();
//     propertyController.dispose();
//     messageController.dispose();
//     remarksController.dispose();
//   }
//
//   Future<void> _deleteEnquiry(AdminEnquiry enquiry) async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (dialogContext) => AlertDialog(
//         title: const Text('Delete enquiry?'),
//         content: Text(
//           'Are you sure you want to delete enquiry ${enquiry.id} '
//           'from ${enquiry.buyer}?\n\nThis action cannot be undone.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(dialogContext, false),
//             child: const Text('Cancel'),
//           ),
//           FilledButton(
//             style: FilledButton.styleFrom(
//               backgroundColor: Colors.red,
//             ),
//             onPressed: () => Navigator.pop(dialogContext, true),
//             child: const Text('Delete'),
//           ),
//         ],
//       ),
//     );
//
//     if (confirmed != true) return;
//
//     try {
//       await deleteAdminEnquiry(ref, enquiry.id);
//
//       if (mounted) {
//         _showMessage('Enquiry deleted successfully');
//       }
//     } catch (error) {
//       if (mounted) {
//         _showMessage('Unable to delete enquiry: $error');
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final all = ref.watch(adminEnquiriesProvider);
//     final query = _search.text.trim().toLowerCase();
//
//     final rows = all
//         .where(
//           (enquiry) =>
//               (query.isEmpty ||
//                   [
//                     enquiry.buyer,
//                     enquiry.phone ?? '',
//                     enquiry.property,
//                     enquiry.id,
//                   ].any(
//                     (value) => value.toLowerCase().contains(query),
//                   )) &&
//               (_status == 'All statuses' || enquiry.status == _status) &&
//               _inPeriod(enquiry),
//         )
//         .toList();
//
//     return AdminPageFrame(
//       children: [
//         Row(
//           children: [
//             const Expanded(
//               child: AdminPageHeading(
//                 title: 'Buyer enquiries',
//                 subtitle:
//                     'Review buyer requests, manage follow-ups and export filtered enquiry records.',
//               ),
//             ),
//             FilledButton.icon(
//               onPressed: _createEnquiry,
//               icon: const Icon(Icons.add),
//               label: const Text('Add enquiry'),
//             ),
//           ],
//         ),
//         const SizedBox(height: 16),
//         AdminResponsiveGrid(
//           maxColumns: 4,
//           children: [
//             AdminMetricCard(
//               title: 'Total enquiries',
//               value: '${all.length}',
//               icon: Icons.mark_email_unread,
//             ),
//             AdminMetricCard(
//               title: 'New',
//               value: '${all.where((e) => e.status == 'New').length}',
//               icon: Icons.schedule,
//               color: const Color(0xFFE18A24),
//             ),
//             AdminMetricCard(
//               title: 'Contacted',
//               value: '${all.where((e) => e.status == 'Contacted').length}',
//               icon: Icons.phone_in_talk,
//               color: adminBlue,
//             ),
//             AdminMetricCard(
//               title: 'Converted',
//               value: '${all.where((e) => e.status == 'Converted').length}',
//               icon: Icons.check_circle,
//               color: adminGreen,
//             ),
//           ],
//         ),
//         const SizedBox(height: 18),
//         AdminPanel(
//           title: 'Search & date filters',
//           subtitle:
//               'Filters are combined; export includes only the matching rows.',
//           child: Wrap(
//             spacing: 10,
//             runSpacing: 10,
//             crossAxisAlignment: WrapCrossAlignment.center,
//             children: [
//               SizedBox(
//                 width: 270,
//                 child: TextField(
//                   controller: _search,
//                   onChanged: (_) => setState(() {}),
//                   decoration: const InputDecoration(
//                     prefixIcon: Icon(Icons.search),
//                     hintText: 'Buyer, phone, property or enquiry ID',
//                     isDense: true,
//                   ),
//                 ),
//               ),
//               SizedBox(
//                 width: 155,
//                 child: DropdownButtonFormField<String>(
//                   initialValue: _status,
//                   isExpanded: true,
//                   decoration: const InputDecoration(
//                     labelText: 'Status',
//                     isDense: true,
//                   ),
//                   items: [
//                     'All statuses',
//                     ..._statuses,
//                   ]
//                       .map(
//                         (value) => DropdownMenuItem(
//                           value: value,
//                           child: Text(value),
//                         ),
//                       )
//                       .toList(),
//                   onChanged: (value) {
//                     setState(() {
//                       _status = value ?? 'All statuses';
//                     });
//                   },
//                 ),
//               ),
//               SizedBox(
//                 width: 150,
//                 child: DropdownButtonFormField<String>(
//                   initialValue: _period,
//                   isExpanded: true,
//                   decoration: const InputDecoration(
//                     labelText: 'Date range',
//                     isDense: true,
//                   ),
//                   items: [
//                     'All dates',
//                     'Today',
//                     'This week',
//                     'This month',
//                     'This year',
//                     'Custom range',
//                   ]
//                       .map(
//                         (value) => DropdownMenuItem(
//                           value: value,
//                           child: Text(value),
//                         ),
//                       )
//                       .toList(),
//                   onChanged: (value) async {
//                     final next = value ?? 'All dates';
//
//                     if (next == 'Custom range') {
//                       final picked = await showDateRangePicker(
//                         context: context,
//                         firstDate: DateTime(2020),
//                         lastDate: DateTime(2100),
//                         initialDateRange: _range,
//                       );
//
//                       if (picked != null && mounted) {
//                         setState(() {
//                           _range = picked;
//                           _period = next;
//                         });
//                       }
//                     } else {
//                       setState(() {
//                         _period = next;
//                         _range = null;
//                       });
//                     }
//                   },
//                 ),
//               ),
//               OutlinedButton.icon(
//                 onPressed: () {
//                   setState(() {
//                     _search.clear();
//                     _status = 'All statuses';
//                     _period = 'All dates';
//                     _range = null;
//                   });
//                 },
//                 icon: const Icon(Icons.filter_alt_off),
//                 label: const Text('Clear'),
//               ),
//               FilledButton.tonalIcon(
//                 onPressed: rows.isEmpty ? null : () => _export(rows),
//                 icon: const Icon(Icons.download),
//                 label: const Text('Download CSV / Excel'),
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 16),
//         if (rows.isEmpty)
//           const AdminEmptyState(
//             title: 'No enquiries found',
//             message: 'Try another search, status or date range.',
//           )
//         else
//           AdminPanel(
//             title: 'Enquiry inbox',
//             subtitle:
//                 '${rows.length} filtered records • CSV opens in Microsoft Excel',
//             child: Column(
//               children: rows
//                   .map(
//                     (enquiry) => _EnquiryTile(
//                       enquiry: enquiry,
//                       onStatus: (status) {
//                         _save(enquiry.copyWith(status: status));
//                       },
//                       onRemarks: () => _editRemarks(enquiry),
//                       onEdit: () => _editEnquiry(enquiry),
//                       onDelete: () => _deleteEnquiry(enquiry),
//                     ),
//                   )
//                   .toList(),
//             ),
//           ),
//       ],
//     );
//   }
//
//   Future<void> _save(AdminEnquiry enquiry) async {
//     try {
//       await updateAdminEnquiry(ref, enquiry);
//
//       if (!mounted) return;
//
//       _showMessage('Enquiry updated successfully');
//     } catch (error) {
//       if (!mounted) return;
//
//       _showMessage('Unable to update enquiry: $error');
//     }
//   }
//
//   Future<void> _editRemarks(AdminEnquiry enquiry) async {
//     final controller = TextEditingController(
//       text: enquiry.adminRemarks ?? '',
//     );
//
//     final value = await showDialog<String>(
//       context: context,
//       builder: (dialogContext) => AlertDialog(
//         title: Text('Admin remarks • ${enquiry.id}'),
//         content: SizedBox(
//           width: 420,
//           child: TextField(
//             controller: controller,
//             minLines: 3,
//             maxLines: 6,
//             decoration: const InputDecoration(
//               hintText: 'Add follow-up notes...',
//             ),
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(dialogContext),
//             child: const Text('Cancel'),
//           ),
//           FilledButton(
//             onPressed: () {
//               Navigator.pop(dialogContext, controller.text.trim());
//             },
//             child: const Text('Save remarks'),
//           ),
//         ],
//       ),
//     );
//
//     controller.dispose();
//
//     if (value != null) {
//       await _save(enquiry.copyWith(adminRemarks: value));
//     }
//   }
//
//   void _export(List<AdminEnquiry> list) {
//     final rows = <List<Object?>>[
//       [
//         'Enquiry ID',
//         'Buyer name',
//         'Phone',
//         'Address',
//         'Property name',
//         'Property ID',
//         'Message',
//         'Enquiry date',
//         'Status',
//         'Admin remarks',
//       ],
//       ...list.map(
//         (enquiry) => [
//           enquiry.id,
//           enquiry.buyer,
//           enquiry.phone ?? '',
//           enquiry.address ?? '',
//           enquiry.property,
//           enquiry.propertyId ?? '',
//           enquiry.message,
//           enquiry.date,
//           enquiry.status,
//           enquiry.adminRemarks ?? '',
//         ],
//       ),
//     ];
//
//     downloadAdminExcel(
//       filename:
//           'indo_campas_enquiries_${DateTime.now().millisecondsSinceEpoch}.csv',
//       rows: rows,
//     );
//   }
// }
//
// class _EnquiryTile extends StatelessWidget {
//   const _EnquiryTile({
//     required this.enquiry,
//     required this.onStatus,
//     required this.onRemarks,
//     required this.onEdit,
//     required this.onDelete,
//   });
//
//   final AdminEnquiry enquiry;
//   final ValueChanged<String> onStatus;
//   final VoidCallback onRemarks;
//   final VoidCallback onEdit;
//   final VoidCallback onDelete;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 8),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         border: Border.all(color: adminBorder),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: LayoutBuilder(
//         builder: (context, constraints) {
//           final narrow = constraints.maxWidth < 620;
//
//           final avatar = CircleAvatar(
//             backgroundColor: const Color(0xFFE8EEE9),
//             child: Text(
//               enquiry.buyer.isEmpty ? '?' : enquiry.buyer[0].toUpperCase(),
//               style: const TextStyle(
//                 color: adminNavy,
//                 fontWeight: FontWeight.w900,
//               ),
//             ),
//           );
//
//           final body = Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 enquiry.buyer,
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//                 style: const TextStyle(
//                   fontWeight: FontWeight.w900,
//                   fontSize: 13,
//                 ),
//               ),
//               Text(
//                 '${enquiry.property} • ${enquiry.id}',
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//                 style: const TextStyle(
//                   fontSize: 11,
//                   color: Colors.black87,
//                 ),
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 enquiry.message,
//                 style: const TextStyle(
//                   fontSize: 11,
//                   color: Color(0xFF687568),
//                 ),
//               ),
//               const SizedBox(height: 5),
//               Wrap(
//                 spacing: 12,
//                 runSpacing: 4,
//                 children: [
//                   Text(
//                     'Phone: ${enquiry.phone ?? 'Not provided'}',
//                     style: const TextStyle(fontSize: 10),
//                   ),
//                   Text(
//                     'Address: ${enquiry.address ?? 'Not provided'}',
//                     style: const TextStyle(fontSize: 10),
//                   ),
//                   Text(
//                     'Property ID: ${enquiry.propertyId ?? 'Not provided'}',
//                     style: const TextStyle(fontSize: 10),
//                   ),
//                   Text(
//                     'Date: ${enquiry.date}',
//                     style: const TextStyle(fontSize: 10),
//                   ),
//                 ],
//               ),
//               if ((enquiry.adminRemarks ?? '').isNotEmpty)
//                 Padding(
//                   padding: const EdgeInsets.only(top: 6),
//                   child: Text(
//                     'Admin remarks: ${enquiry.adminRemarks}',
//                     style: const TextStyle(
//                       fontSize: 11,
//                       fontStyle: FontStyle.italic,
//                     ),
//                   ),
//                 ),
//             ],
//           );
//
//           final trailing = Column(
//             crossAxisAlignment: CrossAxisAlignment.end,
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               DropdownButton<String>(
//                 value: [
//                   'New',
//                   'Contacted',
//                   'Converted',
//                   'Closed',
//                 ].contains(enquiry.status)
//                     ? enquiry.status
//                     : 'New',
//                 underline: const SizedBox.shrink(),
//                 isDense: true,
//                 items: [
//                   'New',
//                   'Contacted',
//                   'Converted',
//                   'Closed',
//                 ]
//                     .map(
//                       (status) => DropdownMenuItem(
//                         value: status,
//                         child: Text(
//                           status,
//                           style: const TextStyle(fontSize: 11),
//                         ),
//                       ),
//                     )
//                     .toList(),
//                 onChanged: (status) {
//                   if (status != null) onStatus(status);
//                 },
//               ),
//               Wrap(
//                 spacing: 2,
//                 children: [
//                   IconButton(
//                     tooltip: 'Edit enquiry',
//                     onPressed: onEdit,
//                     icon: const Icon(Icons.edit_outlined, size: 19),
//                     visualDensity: VisualDensity.compact,
//                   ),
//                   IconButton(
//                     tooltip: 'Delete enquiry',
//                     onPressed: onDelete,
//                     icon: const Icon(
//                       Icons.delete_outline,
//                       size: 19,
//                       color: Colors.red,
//                     ),
//                     visualDensity: VisualDensity.compact,
//                   ),
//                 ],
//               ),
//               TextButton.icon(
//                 onPressed: onRemarks,
//                 icon: const Icon(Icons.edit_note, size: 17),
//                 label: const Text(
//                   'Remarks',
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                   style: TextStyle(fontSize: 11),
//                 ),
//               ),
//             ],
//           );
//
//           if (narrow) {
//             return Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     avatar,
//                     const SizedBox(width: 12),
//                     Expanded(child: body),
//                   ],
//                 ),
//                 const SizedBox(height: 8),
//                 Align(
//                   alignment: Alignment.centerRight,
//                   child: trailing,
//                 ),
//               ],
//             );
//           }
//
//           return Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               avatar,
//               const SizedBox(width: 12),
//               Expanded(child: body),
//               const SizedBox(width: 8),
//               trailing,
//             ],
//           );
//         },
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/admin_data_provider.dart';
import '../models/admin_models.dart';
import '../utils/csv_export.dart';
import '../widgets/admin_widgets.dart';

class EnquiriesPage extends ConsumerStatefulWidget {
  const EnquiriesPage({
    super.key,
    this.initialSearch = '',
    this.email,
    this.isGuest = false,
  });

  final String initialSearch;
  final String? email;
  final bool isGuest;

  @override
  ConsumerState<EnquiriesPage> createState() => _EnquiriesPageState();
}

class _EnquiriesPageState extends ConsumerState<EnquiriesPage> {
  final _search = TextEditingController();

  String _status = 'All statuses';
  String _period = 'All dates';
  DateTimeRange? _range;

  static const _statuses = [
    'New',
    'Contacted',
    'Converted',
    'Closed',
  ];

  @override
  void initState() {
    super.initState();
    _search.text = widget.initialSearch;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await refreshAdminEnquiries(ref);
      } catch (error) {
        if (!mounted) return;
        _showMessage('Unable to load enquiries: $error');
      }
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  DateTime? _parseDate(String value) {
    final input = value.trim();

    if (input.isEmpty) return null;

    final iso = DateTime.tryParse(input);
    if (iso != null) return iso;

    final numericParts = input.split(RegExp(r'[/\-]'));

    if (numericParts.length == 3) {
      final day = int.tryParse(numericParts[0]);
      final month = int.tryParse(numericParts[1]);
      final year = int.tryParse(numericParts[2]);

      if (day != null && month != null && year != null) {
        if (month >= 1 && month <= 12 && day >= 1 && day <= 31) {
          return DateTime(year, month, day);
        }
      }
    }

    final parts = input.split(RegExp(r'\s+'));

    if (parts.length == 3) {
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
        'dec': 12,
      };

      final day = int.tryParse(parts[0]);
      final monthKey =
          parts[1].length >= 3 ? parts[1].substring(0, 3).toLowerCase() : '';
      final month = months[monthKey];
      final year = int.tryParse(parts[2]);

      if (day != null && month != null && year != null) {
        return DateTime(year, month, day);
      }
    }

    return null;
  }

  bool _inPeriod(AdminEnquiry enquiry) {
    final date = _parseDate(enquiry.date);

    if (date == null) return _period == 'All dates';

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    switch (_period) {
      case 'Today':
        return date.year == today.year &&
            date.month == today.month &&
            date.day == today.day;

      case 'This week':
        final start = today.subtract(
          Duration(days: today.weekday - 1),
        );
        return !date.isBefore(start) && !date.isAfter(today);

      case 'This month':
        return date.year == today.year && date.month == today.month;

      case 'This year':
        return date.year == today.year;

      case 'Custom range':
        if (_range == null) return false;

        final start = DateTime(
          _range!.start.year,
          _range!.start.month,
          _range!.start.day,
        );

        final end = DateTime(
          _range!.end.year,
          _range!.end.month,
          _range!.end.day,
          23,
          59,
          59,
        );

        return !date.isBefore(start) && !date.isAfter(end);

      default:
        return true;
    }
  }

  Future<void> _createEnquiry() async {
    final formKey = GlobalKey<FormState>();

    final buyerController = TextEditingController();
    final propertyIdController = TextEditingController();
    final propertyController = TextEditingController();
    final messageController = TextEditingController();
    final remarksController = TextEditingController();

    String selectedStatus = 'New';

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Create new enquiry'),
              content: SizedBox(
                width: 480,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: buyerController,
                          decoration: const InputDecoration(
                            labelText: 'Buyer email *',
                            hintText: 'buyer@example.com',
                          ),
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            final email = value?.trim() ?? '';
                            if (email.isEmpty) {
                              return 'Buyer email is required';
                            }
                            if (!email.contains('@') || !email.contains('.')) {
                              return 'Enter a valid email address';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: propertyIdController,
                          decoration: const InputDecoration(
                            labelText: 'Property ID *',
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Property ID is required'
                                  : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: propertyController,
                          decoration: const InputDecoration(
                            labelText: 'Property title *',
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Property title is required'
                                  : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: messageController,
                          minLines: 3,
                          maxLines: 5,
                          decoration: const InputDecoration(
                            labelText: 'Enquiry message *',
                            alignLabelWithHint: true,
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Message is required'
                                  : null,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: selectedStatus,
                          decoration: const InputDecoration(
                            labelText: 'Status',
                          ),
                          items: _statuses
                              .map(
                                (status) => DropdownMenuItem(
                                  value: status,
                                  child: Text(status),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() {
                                selectedStatus = value;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: remarksController,
                          minLines: 2,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Admin remarks',
                            alignLabelWithHint: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                FilledButton.icon(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      Navigator.pop(dialogContext, true);
                    }
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Create enquiry'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == true) {
      try {
        await createAdminEnquiry(
          ref,
          buyerEmail: buyerController.text.trim(),
          propertyId: propertyIdController.text.trim(),
          propertyTitle: propertyController.text.trim(),
          message: messageController.text.trim(),
          status: selectedStatus,
          adminRemarks: remarksController.text.trim(),
        );

        if (mounted) {
          _showMessage('Enquiry created successfully');
        }
      } catch (error) {
        if (mounted) {
          _showMessage('Unable to create enquiry: $error');
        }
      }
    }

    buyerController.dispose();
    propertyIdController.dispose();
    propertyController.dispose();
    messageController.dispose();
    remarksController.dispose();
  }

  Future<void> _editEnquiry(AdminEnquiry enquiry) async {
    final formKey = GlobalKey<FormState>();

    final propertyIdController = TextEditingController(
      text: enquiry.propertyId ?? '',
    );
    final propertyController = TextEditingController(
      text: enquiry.property,
    );
    final messageController = TextEditingController(
      text: enquiry.message,
    );
    final remarksController = TextEditingController(
      text: enquiry.adminRemarks ?? '',
    );

    String selectedStatus =
        _statuses.contains(enquiry.status) ? enquiry.status : 'New';

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Edit enquiry • ${enquiry.id}'),
              content: SizedBox(
                width: 480,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          initialValue: enquiry.buyer,
                          readOnly: true,
                          decoration: const InputDecoration(
                            labelText: 'Buyer email',
                            helperText: 'Buyer email cannot be changed here.',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: propertyIdController,
                          decoration: const InputDecoration(
                            labelText: 'Property ID *',
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Property ID is required'
                                  : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: propertyController,
                          decoration: const InputDecoration(
                            labelText: 'Property title *',
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Property title is required'
                                  : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: messageController,
                          minLines: 3,
                          maxLines: 5,
                          decoration: const InputDecoration(
                            labelText: 'Enquiry message *',
                            alignLabelWithHint: true,
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Message is required'
                                  : null,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: selectedStatus,
                          decoration: const InputDecoration(
                            labelText: 'Status',
                          ),
                          items: _statuses
                              .map(
                                (status) => DropdownMenuItem(
                                  value: status,
                                  child: Text(status),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() {
                                selectedStatus = value;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: remarksController,
                          minLines: 2,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Admin remarks',
                            alignLabelWithHint: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                FilledButton.icon(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      Navigator.pop(dialogContext, true);
                    }
                  },
                  icon: const Icon(Icons.save),
                  label: const Text('Save changes'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == true) {
      final updated = enquiry.copyWith(
        propertyId: propertyIdController.text.trim(),
        property: propertyController.text.trim(),
        message: messageController.text.trim(),
        status: selectedStatus,
        adminRemarks: remarksController.text.trim(),
      );

      await _save(updated);
    }

    propertyIdController.dispose();
    propertyController.dispose();
    messageController.dispose();
    remarksController.dispose();
  }

  Future<void> _deleteEnquiry(AdminEnquiry enquiry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete enquiry?'),
        content: Text(
          'Are you sure you want to delete enquiry ${enquiry.id} '
          'from ${enquiry.buyer}?\n\nThis action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await deleteAdminEnquiry(ref, enquiry.id);

      if (mounted) {
        _showMessage('Enquiry deleted successfully');
      }
    } catch (error) {
      if (mounted) {
        _showMessage('Unable to delete enquiry: $error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(adminEnquiriesProvider);
    final query = _search.text.trim().toLowerCase();

    final rows = all
        .where(
          (enquiry) =>
              (query.isEmpty ||
                  [
                    enquiry.buyer,
                    enquiry.phone ?? '',
                    enquiry.property,
                    enquiry.propertyId ?? '',
                    enquiry.message,
                    enquiry.id,
                  ].any(
                    (value) => value.toLowerCase().contains(query),
                  )) &&
              (_status == 'All statuses' || enquiry.status == _status) &&
              _inPeriod(enquiry),
        )
        .toList();

    return AdminPageFrame(
      children: [
        Row(
          children: [
            const Expanded(
              child: AdminPageHeading(
                title: 'Buyer enquiries',
                subtitle:
                    'Review buyer requests, manage follow-ups and export filtered enquiry records.',
              ),
            ),
            FilledButton.icon(
              onPressed: _createEnquiry,
              icon: const Icon(Icons.add),
              label: const Text('Add enquiry'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        AdminResponsiveGrid(
          maxColumns: 4,
          children: [
            AdminMetricCard(
              title: 'Total enquiries',
              value: '${all.length}',
              icon: Icons.mark_email_unread,
            ),
            AdminMetricCard(
              title: 'New',
              value: '${all.where((e) => e.status == 'New').length}',
              icon: Icons.schedule,
              color: const Color(0xFFE18A24),
            ),
            AdminMetricCard(
              title: 'Contacted',
              value: '${all.where((e) => e.status == 'Contacted').length}',
              icon: Icons.phone_in_talk,
              color: adminBlue,
            ),
            AdminMetricCard(
              title: 'Converted',
              value: '${all.where((e) => e.status == 'Converted').length}',
              icon: Icons.check_circle,
              color: adminGreen,
            ),
          ],
        ),
        const SizedBox(height: 18),
        AdminPanel(
          title: 'Search & date filters',
          subtitle:
              'Filters are combined; export includes only the matching rows.',
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 270,
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Buyer, phone, property or enquiry ID',
                    isDense: true,
                  ),
                ),
              ),
              SizedBox(
                width: 155,
                child: DropdownButtonFormField<String>(
                  initialValue: _status,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    isDense: true,
                  ),
                  items: [
                    'All statuses',
                    ..._statuses,
                  ]
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: Text(value),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _status = value ?? 'All statuses';
                    });
                  },
                ),
              ),
              SizedBox(
                width: 150,
                child: DropdownButtonFormField<String>(
                  initialValue: _period,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Date range',
                    isDense: true,
                  ),
                  items: [
                    'All dates',
                    'Today',
                    'This week',
                    'This month',
                    'This year',
                    'Custom range',
                  ]
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: Text(value),
                        ),
                      )
                      .toList(),
                  onChanged: (value) async {
                    final next = value ?? 'All dates';

                    if (next == 'Custom range') {
                      final picked = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                        initialDateRange: _range,
                      );

                      if (picked != null && mounted) {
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
                  },
                ),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    _search.clear();
                    _status = 'All statuses';
                    _period = 'All dates';
                    _range = null;
                  });
                },
                icon: const Icon(Icons.filter_alt_off),
                label: const Text('Clear'),
              ),
              FilledButton.tonalIcon(
                onPressed: rows.isEmpty ? null : () => _export(rows),
                icon: const Icon(Icons.download),
                label: const Text('Download CSV / Excel'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (rows.isEmpty)
          const AdminEmptyState(
            title: 'No enquiries found',
            message: 'Try another search, status or date range.',
          )
        else
          AdminPanel(
            title: 'Enquiry inbox',
            subtitle:
                '${rows.length} filtered records • CSV opens in Microsoft Excel',
            child: Column(
              children: rows
                  .map(
                    (enquiry) => _EnquiryTile(
                      enquiry: enquiry,
                      onStatus: (status) {
                        _save(enquiry.copyWith(status: status));
                      },
                      onRemarks: () => _editRemarks(enquiry),
                      onEdit: () => _editEnquiry(enquiry),
                      onDelete: () => _deleteEnquiry(enquiry),
                    ),
                  )
                  .toList(),
            ),
          ),
      ],
    );
  }

  Future<void> _save(AdminEnquiry enquiry) async {
    try {
      await updateAdminEnquiry(ref, enquiry);

      if (!mounted) return;

      _showMessage('Enquiry updated successfully');
    } catch (error) {
      if (!mounted) return;

      _showMessage('Unable to update enquiry: $error');
    }
  }

  Future<void> _editRemarks(AdminEnquiry enquiry) async {
    final controller = TextEditingController(
      text: enquiry.adminRemarks ?? '',
    );

    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Admin remarks • ${enquiry.id}'),
        content: SizedBox(
          width: 420,
          child: TextField(
            controller: controller,
            minLines: 3,
            maxLines: 6,
            decoration: const InputDecoration(
              hintText: 'Add follow-up notes...',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext, controller.text.trim());
            },
            child: const Text('Save remarks'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (value != null) {
      await _save(enquiry.copyWith(adminRemarks: value));
    }
  }

  void _export(List<AdminEnquiry> list) {
    final rows = <List<Object?>>[
      [
        'Enquiry ID',
        'Buyer name',
        'Phone',
        'Address',
        'Property name',
        'Property ID',
        'Message',
        'Enquiry date',
        'Status',
        'Admin remarks',
      ],
      ...list.map(
        (enquiry) => [
          enquiry.id,
          enquiry.buyer,
          enquiry.phone ?? '',
          enquiry.address ?? '',
          enquiry.property,
          enquiry.propertyId ?? '',
          enquiry.message,
          enquiry.date,
          enquiry.status,
          enquiry.adminRemarks ?? '',
        ],
      ),
    ];

    downloadAdminExcel(
      filename:
          'indo_campas_enquiries_${DateTime.now().millisecondsSinceEpoch}.csv',
      rows: rows,
    );
  }
}

class _EnquiryTile extends StatelessWidget {
  const _EnquiryTile({
    required this.enquiry,
    required this.onStatus,
    required this.onRemarks,
    required this.onEdit,
    required this.onDelete,
  });

  final AdminEnquiry enquiry;
  final ValueChanged<String> onStatus;
  final VoidCallback onRemarks;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: adminBorder),
        borderRadius: BorderRadius.circular(12),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 620;

          final avatar = CircleAvatar(
            backgroundColor: const Color(0xFFE8EEE9),
            child: Text(
              enquiry.buyer.isEmpty ? '?' : enquiry.buyer[0].toUpperCase(),
              style: const TextStyle(
                color: adminNavy,
                fontWeight: FontWeight.w900,
              ),
            ),
          );

          final body = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                enquiry.buyer,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                ),
              ),
              Text(
                '${enquiry.property} • ${enquiry.id}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                enquiry.message,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF687568),
                ),
              ),
              const SizedBox(height: 5),
              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  Text(
                    'Phone: ${enquiry.phone ?? 'Not provided'}',
                    style: const TextStyle(fontSize: 10),
                  ),
                  Text(
                    'Address: ${enquiry.address ?? 'Not provided'}',
                    style: const TextStyle(fontSize: 10),
                  ),
                  Text(
                    'Property ID: ${enquiry.propertyId ?? 'Not provided'}',
                    style: const TextStyle(fontSize: 10),
                  ),
                  Text(
                    'Date: ${enquiry.date}',
                    style: const TextStyle(fontSize: 10),
                  ),
                ],
              ),
              if ((enquiry.adminRemarks ?? '').isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'Admin remarks: ${enquiry.adminRemarks}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
            ],
          );

          final trailing = Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<String>(
                value: [
                  'New',
                  'Contacted',
                  'Converted',
                  'Closed',
                ].contains(enquiry.status)
                    ? enquiry.status
                    : 'New',
                underline: const SizedBox.shrink(),
                isDense: true,
                items: [
                  'New',
                  'Contacted',
                  'Converted',
                  'Closed',
                ]
                    .map(
                      (status) => DropdownMenuItem(
                        value: status,
                        child: Text(
                          status,
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (status) {
                  if (status != null) onStatus(status);
                },
              ),
              Wrap(
                spacing: 2,
                children: [
                  IconButton(
                    tooltip: 'Edit enquiry',
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 19),
                    visualDensity: VisualDensity.compact,
                  ),
                  IconButton(
                    tooltip: 'Delete enquiry',
                    onPressed: onDelete,
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 19,
                      color: Colors.red,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              TextButton.icon(
                onPressed: onRemarks,
                icon: const Icon(Icons.edit_note, size: 17),
                label: const Text(
                  'Remarks',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11),
                ),
              ),
            ],
          );

          if (narrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    avatar,
                    const SizedBox(width: 12),
                    Expanded(child: body),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: trailing,
                ),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              avatar,
              const SizedBox(width: 12),
              Expanded(child: body),
              const SizedBox(width: 8),
              trailing,
            ],
          );
        },
      ),
    );
  }
}
