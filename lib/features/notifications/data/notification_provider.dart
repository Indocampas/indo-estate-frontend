// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import '../../../core/auth/auth_provider.dart';
// import '../../authentication/data/auth_repository.dart';
//
// class AppNotification {
//   const AppNotification({
//     required this.id,
//     required this.title,
//     required this.body,
//     required this.type,
//     required this.read,
//     this.createdAt,
//   });
//
//   final String id, title, body, type;
//   final bool read;
//   final DateTime? createdAt;
//
//   factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
//         id: (j['id'] ?? '').toString(),
//         title: (j['title'] ?? '').toString(),
//         body: (j['body'] ?? '').toString(),
//         type: (j['type'] ?? 'GENERAL').toString().toUpperCase(),
//         read: j['read'] == true,
//         createdAt:
//             DateTime.tryParse((j['createdAt'] ?? '').toString())?.toLocal(),
//       );
//
//   IconData get icon => switch (type) {
//         'ENQUIRY' => Icons.question_answer_outlined,
//         'SITE_VISIT' => Icons.event_available_outlined,
//         'PURCHASE' => Icons.local_offer_outlined,
//         'PROPERTY' => Icons.verified_user_outlined,
//         'NEW_PROPERTY' => Icons.home_work_outlined,
//         'PRICE_DROP' => Icons.trending_down_rounded,
//         'AD' => Icons.campaign_outlined,
//         'NOTICE' => Icons.announcement_outlined,
//         'CONTACT' => Icons.support_agent_outlined,
//         'WELCOME' => Icons.waving_hand_outlined,
//         'USER' => Icons.person_add_alt_outlined,
//         _ => Icons.notifications_none_rounded,
//       };
//
//   String get timeAgo {
//     final d = createdAt;
//     if (d == null) return '';
//     final diff = DateTime.now().difference(d);
//     if (diff.inMinutes < 1) return 'Just now';
//     if (diff.inHours < 1) return '${diff.inMinutes}m ago';
//     if (diff.inDays < 1) return '${diff.inHours}h ago';
//     return '${diff.inDays}d ago';
//   }
// }
//
// final notificationsProvider =
//     FutureProvider.autoDispose<List<AppNotification>>((ref) async {
//   if (!ref.watch(authProvider.select((a) => a.isLoggedIn))) return const [];
//   final rows =
//       await ref.watch(apiClientProvider).getListJson('/api/v1/notifications');
//   return rows.map(AppNotification.fromJson).toList();
// });
//
// final unreadCountProvider = FutureProvider.autoDispose<int>((ref) async {
//   if (!ref.watch(authProvider.select((a) => a.isLoggedIn))) return 0;
//   final data = await ref
//       .watch(apiClientProvider)
//       .getJson('/api/v1/notifications/unread-count');
//   return (data['count'] as num?)?.toInt() ?? 0;
// });

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_provider.dart';
import '../../authentication/data/auth_repository.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.read,
    this.relatedId,
    this.createdAt,
  });

  final String id, title, body, type;

  final String? relatedId;
  final bool read;
  final DateTime? createdAt;

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: (j['id'] ?? '').toString(),
        title: (j['title'] ?? '').toString(),
        body: (j['body'] ?? '').toString(),
        type: (j['type'] ?? 'GENERAL').toString().toUpperCase(),
        read: j['read'] == true,
        relatedId: (j['relatedId'] ?? '').toString().isEmpty
            ? null
            : j['relatedId'].toString(),
        createdAt:
            DateTime.tryParse((j['createdAt'] ?? '').toString())?.toLocal(),
      );

  IconData get icon => switch (type) {
        'ENQUIRY' => Icons.question_answer_outlined,
        'SITE_VISIT' => Icons.event_available_outlined,
        'PURCHASE' => Icons.local_offer_outlined,
        'PROPERTY' => Icons.verified_user_outlined,
        'NEW_PROPERTY' => Icons.home_work_outlined,
        'PRICE_DROP' => Icons.trending_down_rounded,
        'AD' => Icons.campaign_outlined,
        'NOTICE' => Icons.announcement_outlined,
        'CONTACT' => Icons.support_agent_outlined,
        'WELCOME' => Icons.waving_hand_outlined,
        'USER' => Icons.person_add_alt_outlined,
        _ => Icons.notifications_none_rounded,
      };

  String get timeAgo {
    final d = createdAt;
    if (d == null) return '';
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

final notificationsProvider =
    FutureProvider.autoDispose<List<AppNotification>>((ref) async {
  if (!ref.watch(authProvider.select((a) => a.isLoggedIn))) return const [];
  final rows =
      await ref.watch(apiClientProvider).getListJson('/api/v1/notifications');
  return rows.map(AppNotification.fromJson).toList();
});

final unreadCountProvider = FutureProvider.autoDispose<int>((ref) async {
  if (!ref.watch(authProvider.select((a) => a.isLoggedIn))) return 0;
  final data = await ref
      .watch(apiClientProvider)
      .getJson('/api/v1/notifications/unread-count');
  return (data['count'] as num?)?.toInt() ?? 0;
});
