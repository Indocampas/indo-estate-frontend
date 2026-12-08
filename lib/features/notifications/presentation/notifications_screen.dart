// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
//
// import '../../../app/theme/app_colors.dart';
// import '../../../core/utils/app_session_store.dart';
// import '../../authentication/data/auth_repository.dart';
// import '../../communication/data/communication_provider.dart';
// import '../../communication/presentation/home_communication.dart'
//     show NoticeCard;
// import '../data/notification_provider.dart';
//
// final _myAudienceProvider = FutureProvider.autoDispose<String>((ref) async {
//   final session = await AppSessionStore.restore();
//   final role = (session?['role'] ?? 'BUYER').toString().toUpperCase();
//   return role == 'SELLER' ? 'Seller' : 'Buyer';
// });
//
// final _myNoticesProvider =
//     FutureProvider.autoDispose<List<EstateNotice>>((ref) async {
//   final audience = await ref.watch(_myAudienceProvider.future);
//   return ref.watch(activeNoticesProvider(audience).future);
// });
//
// class NotificationsScreen extends ConsumerStatefulWidget {
//   const NotificationsScreen({super.key});
//
//   @override
//   ConsumerState<NotificationsScreen> createState() =>
//       _NotificationsScreenState();
// }
//
// class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
//   final Set<String> _removed = {};
//
//   Future<bool> _confirmDelete() async {
//     final yes = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Delete notification?'),
//         content: const Text(
//             'This notification will be removed from your app only. Other people are not affected.'),
//         actions: [
//           TextButton(
//               onPressed: () => Navigator.pop(ctx, false),
//               child: const Text('No')),
//           FilledButton(
//             style: FilledButton.styleFrom(backgroundColor: AppColors.error),
//             onPressed: () => Navigator.pop(ctx, true),
//             child: const Text('Yes, delete'),
//           ),
//         ],
//       ),
//     );
//     return yes == true;
//   }
//
//   Future<void> _delete(AppNotification n) async {
//     setState(() => _removed.add(n.id));
//     try {
//       await ref
//           .read(apiClientProvider)
//           .delete('/api/v1/notifications/${Uri.encodeComponent(n.id)}');
//     } catch (e) {
//       if (mounted) {
//         setState(() => _removed.remove(n.id));
//         ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text('Could not delete the notification: $e')));
//       }
//       return;
//     }
//     ref.invalidate(notificationsProvider);
//     ref.invalidate(unreadCountProvider);
//   }
//
//   Future<void> _longPressDelete(AppNotification n) async {
//     if (await _confirmDelete()) await _delete(n);
//   }
//
//   void _refresh(WidgetRef ref) {
//     ref.invalidate(notificationsProvider);
//     ref.invalidate(unreadCountProvider);
//     ref.invalidate(_myNoticesProvider);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final async = ref.watch(notificationsProvider);
//     final notices =
//         ref.watch(_myNoticesProvider).valueOrNull ?? const <EstateNotice>[];
//
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       appBar: AppBar(
//         title: const Text('Notifications',
//             style: TextStyle(fontWeight: FontWeight.w700)),
//         centerTitle: true,
//         leading: IconButton(
//             icon: const Icon(Icons.arrow_back_rounded),
//             onPressed: () => context.pop()),
//         actions: [
//           TextButton(
//             onPressed: () async {
//               try {
//                 await ref
//                     .read(apiClientProvider)
//                     .postJson('/api/v1/notifications/read-all', const {});
//               } catch (_) {}
//               _refresh(ref);
//             },
//             child: const Text('Mark all read'),
//           ),
//         ],
//       ),
//       body: SafeArea(
//         child: async.when(
//           loading: () => const Center(child: CircularProgressIndicator()),
//           error: (e, _) =>
//               Center(child: Text('Could not load notifications: $e')),
//           data: (allItems) {
//             final items =
//                 allItems.where((x) => !_removed.contains(x.id)).toList();
//             return RefreshIndicator(
//               onRefresh: () async => _refresh(ref),
//               child: (items.isEmpty && notices.isEmpty)
//                   ? ListView(children: const [
//                       SizedBox(height: 140),
//                       Center(child: Text('You are all caught up.')),
//                     ])
//                   : ListView.separated(
//                       padding: const EdgeInsets.all(20),
//                       itemCount: items.length + (notices.isEmpty ? 0 : 1),
//                       separatorBuilder: (_, __) => const SizedBox(height: 12),
//                       itemBuilder: (context, index) {
//                         if (notices.isNotEmpty && index == 0) {
//                           return Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 const Text('Announcements',
//                                     style: TextStyle(
//                                         fontWeight: FontWeight.w800,
//                                         fontSize: 15)),
//                                 const SizedBox(height: 8),
//                                 for (final notice in notices)
//                                   NoticeCard(notice: notice),
//                               ]);
//                         }
//                         final i = index - (notices.isEmpty ? 0 : 1);
//                         final n = items[i];
//                         return Dismissible(
//                           key: ValueKey('notification-${n.id}'),
//                           direction: DismissDirection.endToStart,
//                           confirmDismiss: (_) => _confirmDelete(),
//                           onDismissed: (_) => _delete(n),
//                           background: Container(
//                             alignment: Alignment.centerRight,
//                             padding: const EdgeInsets.only(right: 22),
//                             decoration: BoxDecoration(
//                               color: AppColors.error,
//                               borderRadius: BorderRadius.circular(14),
//                             ),
//                             child: const Icon(Icons.delete_outline_rounded,
//                                 color: Colors.white, size: 26),
//                           ),
//                           child: InkWell(
//                             borderRadius: BorderRadius.circular(14),
//                             onLongPress: () => _longPressDelete(n),
//                             onTap: () async {
//                               if (n.read) return;
//                               try {
//                                 await ref.read(apiClientProvider).postJson(
//                                     '/api/v1/notifications/${n.id}/read',
//                                     const {});
//                               } catch (_) {}
//                               _refresh(ref);
//                             },
//                             child: Container(
//                               padding: const EdgeInsets.all(14),
//                               decoration: BoxDecoration(
//                                 color: n.read
//                                     ? AppColors.surface
//                                     : AppColors.greenLight,
//                                 borderRadius: BorderRadius.circular(14),
//                                 border: Border.all(color: AppColors.border),
//                               ),
//                               child: Row(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     CircleAvatar(
//                                       backgroundColor: AppColors.skyBlue,
//                                       child: Icon(n.icon,
//                                           color: AppColors.royalBlue),
//                                     ),
//                                     const SizedBox(width: 12),
//                                     Expanded(
//                                       child: Column(
//                                           crossAxisAlignment:
//                                               CrossAxisAlignment.start,
//                                           children: [
//                                             Text(n.title,
//                                                 style: TextStyle(
//                                                     fontWeight: n.read
//                                                         ? FontWeight.w600
//                                                         : FontWeight.w800)),
//                                             const SizedBox(height: 2),
//                                             Text(n.body,
//                                                 style: Theme.of(context)
//                                                     .textTheme
//                                                     .bodySmall),
//                                           ]),
//                                     ),
//                                     Text(n.timeAgo,
//                                         style: const TextStyle(
//                                             fontSize: 11,
//                                             color: AppColors.textSecondary)),
//                                   ]),
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//             );
//           },
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/push/notification_router.dart';
import '../../../core/utils/app_session_store.dart';
import '../../authentication/data/auth_repository.dart';
import '../../communication/data/communication_provider.dart';
import '../../communication/presentation/home_communication.dart'
    show NoticeCard;
import '../data/notification_provider.dart';

final _myAudienceProvider = FutureProvider.autoDispose<String>((ref) async {
  final session = await AppSessionStore.restore();
  final role = (session?['role'] ?? 'BUYER').toString().toUpperCase();
  return role == 'SELLER' ? 'Seller' : 'Buyer';
});

final _myNoticesProvider =
    FutureProvider.autoDispose<List<EstateNotice>>((ref) async {
  final audience = await ref.watch(_myAudienceProvider.future);
  return ref.watch(activeNoticesProvider(audience).future);
});

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  final Set<String> _removed = {};

  Future<bool> _confirmDelete() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete notification?'),
        content: const Text(
            'This notification will be removed from your app only. Other people are not affected.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('No')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Yes, delete'),
          ),
        ],
      ),
    );
    return yes == true;
  }

  Future<void> _delete(AppNotification n) async {
    setState(() => _removed.add(n.id));
    try {
      await ref
          .read(apiClientProvider)
          .delete('/api/v1/notifications/${Uri.encodeComponent(n.id)}');
    } catch (e) {
      if (mounted) {
        setState(() => _removed.remove(n.id));
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not delete the notification: $e')));
      }
      return;
    }
    ref.invalidate(notificationsProvider);
    ref.invalidate(unreadCountProvider);
  }

  Future<void> _longPressDelete(AppNotification n) async {
    if (await _confirmDelete()) await _delete(n);
  }

  Future<void> _open(AppNotification n) async {
    final route = routeForNotification(n.type, n.relatedId);
    if (route != null && mounted) context.push(route);

    if (n.read) return;
    try {
      await ref
          .read(apiClientProvider)
          .postJson('/api/v1/notifications/${n.id}/read', const {});
    } catch (_) {}
    if (mounted) _refresh(ref);
  }

  void _refresh(WidgetRef ref) {
    ref.invalidate(notificationsProvider);
    ref.invalidate(unreadCountProvider);
    ref.invalidate(_myNoticesProvider);
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(notificationsProvider);
    final notices =
        ref.watch(_myNoticesProvider).valueOrNull ?? const <EstateNotice>[];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notifications',
            style: TextStyle(fontWeight: FontWeight.w700)),
        centerTitle: true,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => context.pop()),
        actions: [
          TextButton(
            onPressed: () async {
              try {
                await ref
                    .read(apiClientProvider)
                    .postJson('/api/v1/notifications/read-all', const {});
              } catch (_) {}
              _refresh(ref);
            },
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: SafeArea(
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) =>
              Center(child: Text('Could not load notifications: $e')),
          data: (allItems) {
            final items =
                allItems.where((x) => !_removed.contains(x.id)).toList();
            return RefreshIndicator(
              onRefresh: () async => _refresh(ref),
              child: (items.isEmpty && notices.isEmpty)
                  ? ListView(children: const [
                      SizedBox(height: 140),
                      Center(child: Text('You are all caught up.')),
                    ])
                  : ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: items.length + (notices.isEmpty ? 0 : 1),
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        if (notices.isNotEmpty && index == 0) {
                          return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Announcements',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15)),
                                const SizedBox(height: 8),
                                for (final notice in notices)
                                  NoticeCard(notice: notice),
                              ]);
                        }
                        final i = index - (notices.isEmpty ? 0 : 1);
                        final n = items[i];
                        return Dismissible(
                          key: ValueKey('notification-${n.id}'),
                          direction: DismissDirection.endToStart,
                          confirmDismiss: (_) => _confirmDelete(),
                          onDismissed: (_) => _delete(n),
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 22),
                            decoration: BoxDecoration(
                              color: AppColors.error,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.delete_outline_rounded,
                                color: Colors.white, size: 26),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onLongPress: () => _longPressDelete(n),
                            onTap: () => _open(n),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: n.read
                                    ? AppColors.surface
                                    : AppColors.greenLight,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: AppColors.skyBlue,
                                      child: Icon(n.icon,
                                          color: AppColors.royalBlue),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(n.title,
                                                style: TextStyle(
                                                    fontWeight: n.read
                                                        ? FontWeight.w600
                                                        : FontWeight.w800)),
                                            const SizedBox(height: 2),
                                            Text(n.body,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall),
                                          ]),
                                    ),
                                    Text(n.timeAgo,
                                        style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textSecondary)),
                                  ]),
                            ),
                          ),
                        );
                      },
                    ),
            );
          },
        ),
      ),
    );
  }
}
