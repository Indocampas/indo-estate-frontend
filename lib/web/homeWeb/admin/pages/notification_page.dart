// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:indo_estate/web/homeWeb/admin/data/admin_api_repository.dart';
//
// class NotificationsPage extends ConsumerStatefulWidget {
//   const NotificationsPage({super.key});
//
//   @override
//   ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
// }
//
// class _NotificationsPageState extends ConsumerState<NotificationsPage> {
//   List<Map<String, dynamic>> _notifications = [];
//
//   bool _isLoading = true;
//   bool _isProcessing = false;
//   String _filter = 'All';
//   String? _error;
//
//   static const Color primaryColor = Color(0xFF7B1E2B);
//   static const Color backgroundColor = Color(0xFFF7F7F9);
//
//   @override
//   void initState() {
//     super.initState();
//     _loadNotifications();
//   }
//
//   Future<void> _loadNotifications() async {
//     setState(() {
//       _isLoading = true;
//       _error = null;
//     });
//
//     try {
//       final repository = ref.read(adminApiRepositoryProvider);
//       final result = await repository.adminNotifications();
//
//       if (!mounted) return;
//
//       setState(() {
//         _notifications = result;
//         _isLoading = false;
//       });
//     } catch (e) {
//       if (!mounted) return;
//
//       setState(() {
//         _isLoading = false;
//         _error = e.toString();
//       });
//     }
//   }
//
//   String _notificationId(Map<String, dynamic> item) {
//     return (item['id'] ?? item['_id'] ?? item['notificationId'] ?? '')
//         .toString();
//   }
//
//   String _notificationTitle(Map<String, dynamic> item) {
//     return (item['title'] ?? 'Notification').toString();
//   }
//
//   String _notificationBody(Map<String, dynamic> item) {
//     return (item['body'] ?? item['message'] ?? item['description'] ?? '')
//         .toString();
//   }
//
//   String _notificationType(Map<String, dynamic> item) {
//     return (item['type'] ?? 'GENERAL').toString();
//   }
//
//   bool _isRead(Map<String, dynamic> item) {
//     final value = item['read'] ?? item['isRead'] ?? false;
//
//     if (value is bool) return value;
//     if (value is num) return value != 0;
//
//     return value.toString().toLowerCase() == 'true';
//   }
//
//   DateTime? _createdAt(Map<String, dynamic> item) {
//     final value = item['createdAt'] ?? item['created_at'] ?? item['timestamp'];
//
//     if (value == null) return null;
//
//     if (value is int) {
//       return DateTime.fromMillisecondsSinceEpoch(value);
//     }
//
//     return DateTime.tryParse(value.toString());
//   }
//
//   String _formatDate(Map<String, dynamic> item) {
//     final date = _createdAt(item);
//
//     if (date == null) return 'Date unavailable';
//
//     final local = date.toLocal();
//
//     return '${local.day.toString().padLeft(2, '0')}/'
//         '${local.month.toString().padLeft(2, '0')}/'
//         '${local.year}  '
//         '${local.hour.toString().padLeft(2, '0')}:'
//         '${local.minute.toString().padLeft(2, '0')}';
//   }
//
//   int get _unreadCount => _notifications.where((item) => !_isRead(item)).length;
//
//   List<Map<String, dynamic>> get _filteredNotifications {
//     if (_filter == 'Unread') {
//       return _notifications.where((item) => !_isRead(item)).toList();
//     }
//
//     if (_filter == 'Read') {
//       return _notifications.where(_isRead).toList();
//     }
//
//     return _notifications;
//   }
//
//   Future<void> _markAsRead(Map<String, dynamic> item) async {
//     final id = _notificationId(item);
//
//     if (id.isEmpty) {
//       _showMessage('Notification ID is missing.');
//       return;
//     }
//
//     try {
//       final repository = ref.read(adminApiRepositoryProvider);
//
//       if (_isRead(item)) {
//         await repository.markAdminNotificationUnread(id);
//       } else {
//         await repository.markAdminNotificationRead(id);
//       }
//
//       await _loadNotifications();
//     } catch (e) {
//       _showMessage('Unable to update notification: $e');
//     }
//   }
//
//   Future<void> _markAllAsRead() async {
//     if (_unreadCount == 0) {
//       _showMessage('There are no unread notifications.');
//       return;
//     }
//
//     try {
//       setState(() => _isProcessing = true);
//
//       final repository = ref.read(adminApiRepositoryProvider);
//       await repository.markAllAdminNotificationsRead();
//
//       await _loadNotifications();
//
//       if (mounted) {
//         _showMessage('All notifications marked as read.');
//       }
//     } catch (e) {
//       _showMessage('Unable to mark notifications as read: $e');
//     } finally {
//       if (mounted) {
//         setState(() => _isProcessing = false);
//       }
//     }
//   }
//
//   Future<void> _deleteNotification(
//     Map<String, dynamic> item,
//   ) async {
//     final id = _notificationId(item);
//
//     if (id.isEmpty) {
//       _showMessage('Notification ID is missing.');
//       return;
//     }
//
//     final confirmed = await _confirm(
//       title: 'Delete notification?',
//       message: 'Are you sure you want to delete this notification?',
//       confirmText: 'Delete',
//     );
//
//     if (!confirmed || !mounted) return;
//
//     try {
//       final repository = ref.read(adminApiRepositoryProvider);
//       await repository.deleteAdminNotification(id);
//
//       await _loadNotifications();
//
//       if (mounted) {
//         _showMessage('Notification deleted successfully.');
//       }
//     } catch (e) {
//       _showMessage('Unable to delete notification: $e');
//     }
//   }
//
//   Future<void> _clearAllNotifications() async {
//     if (_notifications.isEmpty) return;
//
//     final confirmed = await _confirm(
//       title: 'Clear all notifications?',
//       message:
//           'This action will delete all notifications from the admin inbox.',
//       confirmText: 'Clear all',
//     );
//
//     if (!confirmed || !mounted) return;
//
//     try {
//       final repository = ref.read(adminApiRepositoryProvider);
//       await repository.clearAdminNotifications();
//
//       await _loadNotifications();
//
//       if (mounted) {
//         _showMessage('All notifications cleared.');
//       }
//     } catch (e) {
//       _showMessage('Unable to clear notifications: $e');
//     }
//   }
//
//   Future<bool> _confirm({
//     required String title,
//     required String message,
//     required String confirmText,
//   }) async {
//     return await showDialog<bool>(
//           context: context,
//           builder: (context) => AlertDialog(
//             title: Text(title),
//             content: Text(message),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context, false),
//                 child: const Text('Cancel'),
//               ),
//               FilledButton(
//                 style: FilledButton.styleFrom(
//                   backgroundColor: primaryColor,
//                 ),
//                 onPressed: () => Navigator.pop(context, true),
//                 child: Text(confirmText),
//               ),
//             ],
//           ),
//         ) ??
//         false;
//   }
//
//   void _showMessage(String message) {
//     if (!mounted) return;
//
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         behavior: SnackBarBehavior.floating,
//       ),
//     );
//   }
//
//   Future<void> _openBroadcastDialog() async {
//     final titleController = TextEditingController();
//     final bodyController = TextEditingController();
//
//     String selectedType = 'GENERAL';
//     String selectedAudience = 'ALL';
//
//     await showDialog<void>(
//       context: context,
//       builder: (dialogContext) {
//         return StatefulBuilder(
//           builder: (context, setDialogState) {
//             return AlertDialog(
//               title: const Text('Send Notification'),
//               content: SizedBox(
//                 width: 460,
//                 child: SingleChildScrollView(
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         'Notification Title',
//                         style: TextStyle(fontWeight: FontWeight.w600),
//                       ),
//                       const SizedBox(height: 8),
//                       TextField(
//                         controller: titleController,
//                         maxLength: 100,
//                         decoration: const InputDecoration(
//                           hintText: 'Enter notification title',
//                           border: OutlineInputBorder(),
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                       const Text(
//                         'Notification Message',
//                         style: TextStyle(fontWeight: FontWeight.w600),
//                       ),
//                       const SizedBox(height: 8),
//                       TextField(
//                         controller: bodyController,
//                         maxLines: 4,
//                         maxLength: 1000,
//                         decoration: const InputDecoration(
//                           hintText: 'Enter notification message',
//                           border: OutlineInputBorder(),
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                       const Text(
//                         'Notification Type',
//                         style: TextStyle(fontWeight: FontWeight.w600),
//                       ),
//                       const SizedBox(height: 8),
//                       DropdownButtonFormField<String>(
//                         initialValue: selectedType,
//                         decoration: const InputDecoration(
//                           border: OutlineInputBorder(),
//                         ),
//                         items: const [
//                           DropdownMenuItem(
//                             value: 'GENERAL',
//                             child: Text('General'),
//                           ),
//                         ],
//                         onChanged: (value) {
//                           if (value != null) {
//                             setDialogState(() => selectedType = value);
//                           }
//                         },
//                       ),
//                       const SizedBox(height: 12),
//                       const Text(
//                         'Send To',
//                         style: TextStyle(fontWeight: FontWeight.w600),
//                       ),
//                       const SizedBox(height: 8),
//                       DropdownButtonFormField<String>(
//                         initialValue: selectedAudience,
//                         decoration: const InputDecoration(
//                           border: OutlineInputBorder(),
//                         ),
//                         items: const [
//                           DropdownMenuItem(
//                             value: 'ALL',
//                             child: Text('All Users'),
//                           ),
//                           DropdownMenuItem(
//                             value: 'BUYER',
//                             child: Text('Buyers'),
//                           ),
//                           DropdownMenuItem(
//                             value: 'SELLER',
//                             child: Text('Sellers'),
//                           ),
//                         ],
//                         onChanged: (value) {
//                           if (value != null) {
//                             setDialogState(
//                               () => selectedAudience = value,
//                             );
//                           }
//                         },
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(dialogContext),
//                   child: const Text('Cancel'),
//                 ),
//                 FilledButton.icon(
//                   style: FilledButton.styleFrom(
//                     backgroundColor: primaryColor,
//                   ),
//                   onPressed: () async {
//                     final title = titleController.text.trim();
//                     final body = bodyController.text.trim();
//
//                     if (title.isEmpty || body.isEmpty) {
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(
//                           content: Text(
//                             'Please enter both title and message.',
//                           ),
//                         ),
//                       );
//                       return;
//                     }
//
//                     Navigator.pop(dialogContext);
//
//                     await _sendBroadcast(
//                       title: title,
//                       body: body,
//                       type: selectedType,
//                       audience: selectedAudience,
//                     );
//                   },
//                   icon: const Icon(Icons.send),
//                   label: const Text('Send'),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//
//     titleController.dispose();
//     bodyController.dispose();
//   }
//
//   Future<void> _sendBroadcast({
//     required String title,
//     required String body,
//     required String type,
//     required String audience,
//   }) async {
//     try {
//       setState(() => _isProcessing = true);
//
//       final repository = ref.read(adminApiRepositoryProvider);
//
//       final response = await repository.broadcastNotification(
//         title: title,
//         body: body,
//         type: type,
//         audience: audience,
//       );
//
//       await _loadNotifications();
//
//       final count = response['recipients'] ??
//           response['recipientCount'] ??
//           response['count'];
//
//       if (mounted) {
//         _showMessage(
//           count != null
//               ? 'Notification sent successfully to $count recipients.'
//               : 'Notification sent successfully.',
//         );
//       }
//     } catch (e) {
//       _showMessage('Unable to send notification: $e');
//     } finally {
//       if (mounted) {
//         setState(() => _isProcessing = false);
//       }
//     }
//   }
//
//   IconData _typeIcon(String type) {
//     switch (type.toUpperCase()) {
//       case 'PROPERTY':
//         return Icons.home_work_outlined;
//       case 'ENQUIRY':
//         return Icons.question_answer_outlined;
//       case 'USER':
//         return Icons.person_outline;
//       case 'SITE_VISIT':
//         return Icons.location_on_outlined;
//       case 'PURCHASE':
//         return Icons.shopping_bag_outlined;
//       case 'PAYMENT':
//         return Icons.payments_outlined;
//       default:
//         return Icons.notifications_active_outlined;
//     }
//   }
//
//   Color _typeColor(String type) {
//     switch (type.toUpperCase()) {
//       case 'PROPERTY':
//         return Colors.blue;
//       case 'ENQUIRY':
//         return Colors.orange;
//       case 'USER':
//         return Colors.purple;
//       case 'SITE_VISIT':
//         return Colors.teal;
//       case 'PURCHASE':
//         return Colors.green;
//       case 'PAYMENT':
//         return Colors.indigo;
//       default:
//         return primaryColor;
//     }
//   }
//
//   Widget _buildMetricCard({
//     required String title,
//     required String value,
//     required IconData icon,
//     required Color color,
//   }) {
//     return Container(
//       padding: const EdgeInsets.all(18),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: const Color(0xFFEAEAF0)),
//       ),
//       child: Row(
//         children: [
//           Container(
//             width: 46,
//             height: 46,
//             decoration: BoxDecoration(
//               color: color.withValues(alpha: 0.10),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Icon(icon, color: color),
//           ),
//           const SizedBox(width: 14),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   value,
//                   style: const TextStyle(
//                     fontSize: 23,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const SizedBox(height: 3),
//                 Text(
//                   title,
//                   style: const TextStyle(
//                     color: Colors.black54,
//                     fontSize: 13,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildNotificationCard(Map<String, dynamic> item) {
//     final isRead = _isRead(item);
//     final type = _notificationType(item);
//     final color = _typeColor(type);
//
//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       padding: const EdgeInsets.all(17),
//       decoration: BoxDecoration(
//         color: isRead ? Colors.white : const Color(0xFFFFF9F9),
//         borderRadius: BorderRadius.circular(13),
//         border: Border.all(
//           color: isRead
//               ? const Color(0xFFEAEAF0)
//               : primaryColor.withValues(alpha: 0.22),
//         ),
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             width: 45,
//             height: 45,
//             decoration: BoxDecoration(
//               color: color.withValues(alpha: 0.10),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Icon(
//               _typeIcon(type),
//               color: color,
//             ),
//           ),
//           const SizedBox(width: 14),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     Expanded(
//                       child: Text(
//                         _notificationTitle(item),
//                         style: TextStyle(
//                           fontSize: 15,
//                           fontWeight:
//                               isRead ? FontWeight.w600 : FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                     if (!isRead)
//                       Container(
//                         width: 8,
//                         height: 8,
//                         decoration: const BoxDecoration(
//                           color: primaryColor,
//                           shape: BoxShape.circle,
//                         ),
//                       ),
//                   ],
//                 ),
//                 const SizedBox(height: 7),
//                 Text(
//                   _notificationBody(item),
//                   style: const TextStyle(
//                     color: Colors.black54,
//                     height: 1.5,
//                     fontSize: 13,
//                   ),
//                 ),
//                 const SizedBox(height: 11),
//                 Wrap(
//                   spacing: 12,
//                   runSpacing: 8,
//                   crossAxisAlignment: WrapCrossAlignment.center,
//                   children: [
//                     Text(
//                       _formatDate(item),
//                       style: const TextStyle(
//                         fontSize: 11,
//                         color: Colors.black45,
//                       ),
//                     ),
//                     Text(
//                       type.replaceAll('_', ' '),
//                       style: TextStyle(
//                         fontSize: 11,
//                         color: color,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     Text(
//                       isRead ? 'Read' : 'Unread',
//                       style: TextStyle(
//                         fontSize: 11,
//                         color: isRead ? Colors.green : primaryColor,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//           PopupMenuButton<String>(
//             tooltip: 'Notification actions',
//             onSelected: (value) {
//               if (value == 'read') {
//                 _markAsRead(item);
//               } else if (value == 'delete') {
//                 _deleteNotification(item);
//               }
//             },
//             itemBuilder: (context) => [
//               PopupMenuItem(
//                 value: 'read',
//                 child: Row(
//                   children: [
//                     Icon(
//                       isRead
//                           ? Icons.mark_email_unread_outlined
//                           : Icons.mark_email_read_outlined,
//                       size: 19,
//                     ),
//                     const SizedBox(width: 10),
//                     Text(isRead ? 'Mark unread' : 'Mark read'),
//                   ],
//                 ),
//               ),
//               const PopupMenuItem(
//                 value: 'delete',
//                 child: Row(
//                   children: [
//                     Icon(Icons.delete_outline, color: Colors.red, size: 19),
//                     SizedBox(width: 10),
//                     Text('Delete'),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildEmptyState() {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.symmetric(vertical: 65, horizontal: 20),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: const Color(0xFFEAEAF0)),
//       ),
//       child: const Column(
//         children: [
//           Icon(
//             Icons.notifications_none_outlined,
//             size: 55,
//             color: Colors.black26,
//           ),
//           SizedBox(height: 15),
//           Text(
//             'No notifications found',
//             style: TextStyle(
//               fontSize: 17,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           SizedBox(height: 7),
//           Text(
//             'Notifications will appear here when available.',
//             textAlign: TextAlign.center,
//             style: TextStyle(color: Colors.black45),
//           ),
//         ],
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final filtered = _filteredNotifications;
//
//     return Scaffold(
//       backgroundColor: backgroundColor,
//       body: SafeArea(
//         child: RefreshIndicator(
//           onRefresh: _loadNotifications,
//           child: SingleChildScrollView(
//             physics: const AlwaysScrollableScrollPhysics(),
//             padding: const EdgeInsets.all(22),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     const Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             'Notifications',
//                             style: TextStyle(
//                               fontSize: 25,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                           SizedBox(height: 5),
//                           Text(
//                             'Manage and send notifications to users.',
//                             style: TextStyle(
//                               color: Colors.black54,
//                               fontSize: 13,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     IconButton(
//                       tooltip: 'Refresh',
//                       onPressed: _isLoading ? null : _loadNotifications,
//                       icon: const Icon(Icons.refresh),
//                     ),
//                     const SizedBox(width: 6),
//                     FilledButton.icon(
//                       style: FilledButton.styleFrom(
//                         backgroundColor: primaryColor,
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 15,
//                           vertical: 13,
//                         ),
//                       ),
//                       onPressed: _isProcessing ? null : _openBroadcastDialog,
//                       icon: const Icon(Icons.send, size: 17),
//                       label: const Text('Send Notification'),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 22),
//                 LayoutBuilder(
//                   builder: (context, constraints) {
//                     final columns = constraints.maxWidth > 850
//                         ? 3
//                         : constraints.maxWidth > 520
//                             ? 2
//                             : 1;
//
//                     final cardWidth =
//                         (constraints.maxWidth - (columns - 1) * 12) / columns;
//
//                     return Wrap(
//                       spacing: 12,
//                       runSpacing: 12,
//                       children: [
//                         SizedBox(
//                           width: cardWidth,
//                           child: _buildMetricCard(
//                             title: 'Total Notifications',
//                             value: _notifications.length.toString(),
//                             icon: Icons.notifications_outlined,
//                             color: Colors.blue,
//                           ),
//                         ),
//                         SizedBox(
//                           width: cardWidth,
//                           child: _buildMetricCard(
//                             title: 'Unread Notifications',
//                             value: _unreadCount.toString(),
//                             icon: Icons.mark_email_unread_outlined,
//                             color: primaryColor,
//                           ),
//                         ),
//                         SizedBox(
//                           width: cardWidth,
//                           child: _buildMetricCard(
//                             title: 'Read Notifications',
//                             value: (_notifications.length - _unreadCount)
//                                 .toString(),
//                             icon: Icons.mark_email_read_outlined,
//                             color: Colors.green,
//                           ),
//                         ),
//                       ],
//                     );
//                   },
//                 ),
//                 const SizedBox(height: 25),
//                 Row(
//                   children: [
//                     const Expanded(
//                       child: Text(
//                         'Notification Inbox',
//                         style: TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                     TextButton.icon(
//                       onPressed: _isProcessing ? null : _markAllAsRead,
//                       icon: const Icon(Icons.done_all, size: 17),
//                       label: const Text('Mark all read'),
//                     ),
//                     TextButton.icon(
//                       onPressed: _isProcessing || _notifications.isEmpty
//                           ? null
//                           : _clearAllNotifications,
//                       icon: const Icon(
//                         Icons.delete_outline,
//                         size: 17,
//                         color: Colors.red,
//                       ),
//                       label: const Text(
//                         'Clear all',
//                         style: TextStyle(color: Colors.red),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 10),
//                 Wrap(
//                   spacing: 8,
//                   children: [
//                     for (final filter in ['All', 'Unread', 'Read'])
//                       ChoiceChip(
//                         label: Text(filter),
//                         selected: _filter == filter,
//                         selectedColor: primaryColor.withValues(alpha: 0.13),
//                         onSelected: (_) {
//                           setState(() => _filter = filter);
//                         },
//                       ),
//                   ],
//                 ),
//                 const SizedBox(height: 17),
//                 if (_isLoading)
//                   const Padding(
//                     padding: EdgeInsets.all(45),
//                     child: Center(
//                       child: CircularProgressIndicator(
//                         color: primaryColor,
//                       ),
//                     ),
//                   )
//                 else if (_error != null)
//                   Container(
//                     width: double.infinity,
//                     padding: const EdgeInsets.all(20),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Column(
//                       children: [
//                         const Icon(
//                           Icons.error_outline,
//                           color: Colors.red,
//                           size: 35,
//                         ),
//                         const SizedBox(height: 10),
//                         const Text(
//                           'Unable to load notifications',
//                           style: TextStyle(fontWeight: FontWeight.bold),
//                         ),
//                         const SizedBox(height: 7),
//                         Text(
//                           _error!,
//                           textAlign: TextAlign.center,
//                           style: const TextStyle(
//                             color: Colors.black54,
//                             fontSize: 12,
//                           ),
//                         ),
//                         const SizedBox(height: 12),
//                         OutlinedButton.icon(
//                           onPressed: _loadNotifications,
//                           icon: const Icon(Icons.refresh),
//                           label: const Text('Try again'),
//                         ),
//                       ],
//                     ),
//                   )
//                 else if (filtered.isEmpty)
//                   _buildEmptyState()
//                 else
//                   ...filtered.map(_buildNotificationCard),
//                 if (_isProcessing)
//                   const Padding(
//                     padding: EdgeInsets.all(12),
//                     child: Center(
//                       child: CircularProgressIndicator(
//                         color: primaryColor,
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indo_estate/web/homeWeb/admin/data/admin_api_repository.dart';

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key, this.onOpenMessage});

  final void Function(String messageId)? onOpenMessage;

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  List<Map<String, dynamic>> _notifications = [];

  bool _isLoading = true;
  bool _isProcessing = false;
  String _filter = 'All';
  String? _error;

  static const Color primaryColor = Color(0xFF7B1E2B);
  static const Color backgroundColor = Color(0xFFF7F7F9);

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final repository = ref.read(adminApiRepositoryProvider);
      final result = await repository.adminNotifications();

      if (!mounted) return;

      setState(() {
        _notifications = result;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _error = e.toString();
      });
    }
  }

  String _notificationId(Map<String, dynamic> item) {
    return (item['id'] ?? item['_id'] ?? item['notificationId'] ?? '')
        .toString();
  }

  String _notificationTitle(Map<String, dynamic> item) {
    return (item['title'] ?? 'Notification').toString();
  }

  String _notificationBody(Map<String, dynamic> item) {
    return (item['body'] ?? item['message'] ?? item['description'] ?? '')
        .toString();
  }

  String _notificationType(Map<String, dynamic> item) {
    return (item['type'] ?? 'GENERAL').toString();
  }

  bool _isRead(Map<String, dynamic> item) {
    final value = item['read'] ?? item['isRead'] ?? false;

    if (value is bool) return value;
    if (value is num) return value != 0;

    return value.toString().toLowerCase() == 'true';
  }

  DateTime? _createdAt(Map<String, dynamic> item) {
    final value = item['createdAt'] ?? item['created_at'] ?? item['timestamp'];

    if (value == null) return null;

    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }

    return DateTime.tryParse(value.toString());
  }

  String _formatDate(Map<String, dynamic> item) {
    final date = _createdAt(item);

    if (date == null) return 'Date unavailable';

    final local = date.toLocal();

    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/'
        '${local.year}  '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  int get _unreadCount =>
      _notifications
          .where((item) => !_isRead(item))
          .length;

  List<Map<String, dynamic>> get _filteredNotifications {
    if (_filter == 'Unread') {
      return _notifications.where((item) => !_isRead(item)).toList();
    }

    if (_filter == 'Read') {
      return _notifications.where(_isRead).toList();
    }

    return _notifications;
  }

  Future<void> _markAsRead(Map<String, dynamic> item) async {
    final id = _notificationId(item);

    if (id.isEmpty) {
      _showMessage('Notification ID is missing.');
      return;
    }

    try {
      final repository = ref.read(adminApiRepositoryProvider);

      if (_isRead(item)) {
        await repository.markAdminNotificationUnread(id);
      } else {
        await repository.markAdminNotificationRead(id);
      }

      await _loadNotifications();
    } catch (e) {
      _showMessage('Unable to update notification: $e');
    }
  }

  Future<void> _markAllAsRead() async {
    if (_unreadCount == 0) {
      _showMessage('There are no unread notifications.');
      return;
    }

    try {
      setState(() => _isProcessing = true);

      final repository = ref.read(adminApiRepositoryProvider);
      await repository.markAllAdminNotificationsRead();

      await _loadNotifications();

      if (mounted) {
        _showMessage('All notifications marked as read.');
      }
    } catch (e) {
      _showMessage('Unable to mark notifications as read: $e');
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _deleteNotification(Map<String, dynamic> item,) async {
    final id = _notificationId(item);

    if (id.isEmpty) {
      _showMessage('Notification ID is missing.');
      return;
    }

    final confirmed = await _confirm(
      title: 'Delete notification?',
      message: 'Are you sure you want to delete this notification?',
      confirmText: 'Delete',
    );

    if (!confirmed || !mounted) return;

    try {
      final repository = ref.read(adminApiRepositoryProvider);
      await repository.deleteAdminNotification(id);

      await _loadNotifications();

      if (mounted) {
        _showMessage('Notification deleted successfully.');
      }
    } catch (e) {
      _showMessage('Unable to delete notification: $e');
    }
  }

  Future<void> _clearAllNotifications() async {
    if (_notifications.isEmpty) return;

    final confirmed = await _confirm(
      title: 'Clear all notifications?',
      message:
      'This action will delete all notifications from the admin inbox.',
      confirmText: 'Clear all',
    );

    if (!confirmed || !mounted) return;

    try {
      final repository = ref.read(adminApiRepositoryProvider);
      await repository.clearAdminNotifications();

      await _loadNotifications();

      if (mounted) {
        _showMessage('All notifications cleared.');
      }
    } catch (e) {
      _showMessage('Unable to clear notifications: $e');
    }
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String confirmText,
  }) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: primaryColor,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: Text(confirmText),
              ),
            ],
          ),
    ) ??
        false;
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _openBroadcastDialog() async {
    final titleController = TextEditingController();
    final bodyController = TextEditingController();

    String selectedType = 'GENERAL';
    String selectedAudience = 'ALL';

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Send Notification'),
              content: SizedBox(
                width: 460,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Notification Title',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: titleController,
                        maxLength: 100,
                        decoration: const InputDecoration(
                          hintText: 'Enter notification title',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Notification Message',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: bodyController,
                        maxLines: 4,
                        maxLength: 1000,
                        decoration: const InputDecoration(
                          hintText: 'Enter notification message',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Notification Type',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: selectedType,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'GENERAL',
                            child: Text('General'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => selectedType = value);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Send To',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: selectedAudience,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'ALL',
                            child: Text('All Users'),
                          ),
                          DropdownMenuItem(
                            value: 'BUYER',
                            child: Text('Buyers'),
                          ),
                          DropdownMenuItem(
                            value: 'SELLER',
                            child: Text('Sellers'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(
                                  () => selectedAudience = value,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: primaryColor,
                  ),
                  onPressed: () async {
                    final title = titleController.text.trim();
                    final body = bodyController.text.trim();

                    if (title.isEmpty || body.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Please enter both title and message.',
                          ),
                        ),
                      );
                      return;
                    }

                    Navigator.pop(dialogContext);

                    await _sendBroadcast(
                      title: title,
                      body: body,
                      type: selectedType,
                      audience: selectedAudience,
                    );
                  },
                  icon: const Icon(Icons.send),
                  label: const Text('Send'),
                ),
              ],
            );
          },
        );
      },
    );

    titleController.dispose();
    bodyController.dispose();
  }

  Future<void> _sendBroadcast({
    required String title,
    required String body,
    required String type,
    required String audience,
  }) async {
    try {
      setState(() => _isProcessing = true);

      final repository = ref.read(adminApiRepositoryProvider);

      final response = await repository.broadcastNotification(
        title: title,
        body: body,
        type: type,
        audience: audience,
      );

      await _loadNotifications();

      final count = response['recipients'] ??
          response['recipientCount'] ??
          response['count'];

      if (mounted) {
        _showMessage(
          count != null
              ? 'Notification sent successfully to $count recipients.'
              : 'Notification sent successfully.',
        );
      }
    } catch (e) {
      _showMessage('Unable to send notification: $e');
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  IconData _typeIcon(String type) {
    switch (type.toUpperCase()) {
      case 'PROPERTY':
        return Icons.home_work_outlined;
      case 'ENQUIRY':
        return Icons.question_answer_outlined;
      case 'USER':
        return Icons.person_outline;
      case 'SITE_VISIT':
        return Icons.location_on_outlined;
      case 'PURCHASE':
        return Icons.shopping_bag_outlined;
      case 'PAYMENT':
        return Icons.payments_outlined;
      default:
        return Icons.notifications_active_outlined;
    }
  }

  Color _typeColor(String type) {
    switch (type.toUpperCase()) {
      case 'PROPERTY':
        return Colors.blue;
      case 'ENQUIRY':
        return Colors.orange;
      case 'USER':
        return Colors.purple;
      case 'SITE_VISIT':
        return Colors.teal;
      case 'PURCHASE':
        return Colors.green;
      case 'PAYMENT':
        return Colors.indigo;
      default:
        return primaryColor;
    }
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEAEAF0)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String? _messageTarget(Map<String, dynamic> item) {
    if (widget.onOpenMessage == null) return null;
    if (_notificationType(item).toUpperCase() != 'CONTACT') return null;
    final id = (item['relatedId'] ?? '').toString().trim();
    return id.isEmpty ? null : id;
  }

  Future<void> _openNotification(Map<String, dynamic> item,
      String messageId) async {
    if (!_isRead(item)) {
      final id = _notificationId(item);
      if (id.isNotEmpty) {
        try {
          await ref
              .read(adminApiRepositoryProvider)
              .markAdminNotificationRead(id);
        } catch (_) {}
      }
    }
    widget.onOpenMessage?.call(messageId);
  }

  Widget _buildNotificationCard(Map<String, dynamic> item) {
    final target = _messageTarget(item);
    final card = _buildNotificationCardBody(item);
    if (target == null) return card;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _openNotification(item, target),
        child: card,
      ),
    );
  }

  Widget _buildNotificationCardBody(Map<String, dynamic> item) {
    final isRead = _isRead(item);
    final type = _notificationType(item);
    final color = _typeColor(type);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: isRead ? Colors.white : const Color(0xFFFFF9F9),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: isRead
              ? const Color(0xFFEAEAF0)
              : primaryColor.withValues(alpha: 0.22),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _typeIcon(type),
              color: color,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _notificationTitle(item),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight:
                          isRead ? FontWeight.w600 : FontWeight.bold,
                        ),
                      ),
                    ),
                    if (!isRead)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: primaryColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  _notificationBody(item),
                  style: const TextStyle(
                    color: Colors.black54,
                    height: 1.5,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 11),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      _formatDate(item),
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black45,
                      ),
                    ),
                    Text(
                      type.replaceAll('_', ' '),
                      style: TextStyle(
                        fontSize: 11,
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      isRead ? 'Read' : 'Unread',
                      style: TextStyle(
                        fontSize: 11,
                        color: isRead ? Colors.green : primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Notification actions',
            onSelected: (value) {
              if (value == 'read') {
                _markAsRead(item);
              } else if (value == 'delete') {
                _deleteNotification(item);
              }
            },
            itemBuilder: (context) =>
            [
              PopupMenuItem(
                value: 'read',
                child: Row(
                  children: [
                    Icon(
                      isRead
                          ? Icons.mark_email_unread_outlined
                          : Icons.mark_email_read_outlined,
                      size: 19,
                    ),
                    const SizedBox(width: 10),
                    Text(isRead ? 'Mark unread' : 'Mark read'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, color: Colors.red, size: 19),
                    SizedBox(width: 10),
                    Text('Delete'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 65, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEAEAF0)),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.notifications_none_outlined,
            size: 55,
            color: Colors.black26,
          ),
          SizedBox(height: 15),
          Text(
            'No notifications found',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 7),
          Text(
            'Notifications will appear here when available.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black45),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredNotifications;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadNotifications,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Notifications',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Manage and send notifications to users.',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Refresh',
                      onPressed: _isLoading ? null : _loadNotifications,
                      icon: const Icon(Icons.refresh),
                    ),
                    const SizedBox(width: 6),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: primaryColor,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 13,
                        ),
                      ),
                      onPressed: _isProcessing ? null : _openBroadcastDialog,
                      icon: const Icon(Icons.send, size: 17),
                      label: const Text('Send Notification'),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth > 850
                        ? 3
                        : constraints.maxWidth > 520
                        ? 2
                        : 1;

                    final cardWidth =
                        (constraints.maxWidth - (columns - 1) * 12) / columns;

                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: cardWidth,
                          child: _buildMetricCard(
                            title: 'Total Notifications',
                            value: _notifications.length.toString(),
                            icon: Icons.notifications_outlined,
                            color: Colors.blue,
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: _buildMetricCard(
                            title: 'Unread Notifications',
                            value: _unreadCount.toString(),
                            icon: Icons.mark_email_unread_outlined,
                            color: primaryColor,
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: _buildMetricCard(
                            title: 'Read Notifications',
                            value: (_notifications.length - _unreadCount)
                                .toString(),
                            icon: Icons.mark_email_read_outlined,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 25),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Notification Inbox',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _isProcessing ? null : _markAllAsRead,
                      icon: const Icon(Icons.done_all, size: 17),
                      label: const Text('Mark all read'),
                    ),
                    TextButton.icon(
                      onPressed: _isProcessing || _notifications.isEmpty
                          ? null
                          : _clearAllNotifications,
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 17,
                        color: Colors.red,
                      ),
                      label: const Text(
                        'Clear all',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final filter in ['All', 'Unread', 'Read'])
                      ChoiceChip(
                        label: Text(filter),
                        selected: _filter == filter,
                        selectedColor: primaryColor.withValues(alpha: 0.13),
                        onSelected: (_) {
                          setState(() => _filter = filter);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 17),
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.all(45),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: primaryColor,
                      ),
                    ),
                  )
                else
                  if (_error != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 35,
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Unable to load notifications',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: _loadNotifications,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Try again'),
                          ),
                        ],
                      ),
                    )
                  else
                    if (filtered.isEmpty)
                      _buildEmptyState()
                    else
                      ...filtered.map(_buildNotificationCard),
                if (_isProcessing)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: primaryColor,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
