// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:indo_estate/features/ai_assistant/widgets/ai_format.dart';
//
// import '../../../app/theme/app_colors.dart';
// import '../../../core/network/api_client.dart';
// import '../models/ai_support_ticket.dart';
// import '../providers/ai_chat_provider.dart';
//
// class AiSupportTicketsScreen extends ConsumerWidget {
//   const AiSupportTicketsScreen({super.key});
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final tickets = ref.watch(aiMyTicketsProvider);
//
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       appBar: AppBar(
//         title: const Text('My support requests'),
//         actions: [
//           IconButton(
//             tooltip: 'Refresh',
//             icon: const Icon(Icons.refresh_rounded),
//             onPressed: () => ref.invalidate(aiMyTicketsProvider),
//           ),
//         ],
//       ),
//       body: tickets.when(
//         loading: () => const Center(child: CircularProgressIndicator()),
//         error: (e, _) => Center(
//           child: Padding(
//             padding: const EdgeInsets.all(24),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   e is ApiException
//                       ? e.message
//                       : 'Could not load your support requests.',
//                   textAlign: TextAlign.center,
//                 ),
//                 const SizedBox(height: 8),
//                 FilledButton(
//                   onPressed: () => ref.invalidate(aiMyTicketsProvider),
//                   child: const Text('Retry'),
//                 ),
//               ],
//             ),
//           ),
//         ),
//         data: (page) {
//           if (page.items.isEmpty) {
//             return const Center(
//               child: Padding(
//                 padding: EdgeInsets.all(24),
//                 child: Text(
//                   'You have not sent any support requests yet.',
//                   textAlign: TextAlign.center,
//                   style: TextStyle(color: AppColors.textSecondary),
//                 ),
//               ),
//             );
//           }
//           return RefreshIndicator(
//             onRefresh: () async {
//               ref.invalidate(aiMyTicketsProvider);
//               await ref.read(aiMyTicketsProvider.future);
//             },
//             child: ListView.separated(
//               physics: const AlwaysScrollableScrollPhysics(),
//               padding: const EdgeInsets.all(16),
//               itemCount: page.items.length,
//               separatorBuilder: (_, __) => const SizedBox(height: 12),
//               itemBuilder: (_, i) => _TicketCard(ticket: page.items[i]),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
//
// class _TicketCard extends StatelessWidget {
//   const _TicketCard({required this.ticket});
//
//   final AiSupportTicket ticket;
//
//   Color get _statusColor {
//     switch (ticket.status) {
//       case 'IN_PROGRESS':
//         return AppColors.warning;
//       case 'RESOLVED':
//         return AppColors.success;
//       case 'CLOSED':
//         return AppColors.textSecondary;
//       default:
//         return AppColors.copper;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: AppColors.surface,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: AppColors.border),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Expanded(
//                 child: Text(ticket.subject,
//                     style: const TextStyle(
//                         fontWeight: FontWeight.w800, fontSize: 15)),
//               ),
//               const SizedBox(width: 8),
//               Container(
//                 padding:
//                     const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//                 decoration: BoxDecoration(
//                   color: _statusColor.withValues(alpha: .14),
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Text(ticket.statusLabel,
//                     style: TextStyle(
//                         color: _statusColor,
//                         fontWeight: FontWeight.w700,
//                         fontSize: 12)),
//               ),
//             ],
//           ),
//           const SizedBox(height: 2),
//           Text('${aiDay(ticket.createdAt)}, ${aiTime(ticket.createdAt)}',
//               style: const TextStyle(
//                   fontSize: 12, color: AppColors.textSecondary)),
//           const SizedBox(height: 8),
//           Text(ticket.description, style: const TextStyle(height: 1.35)),
//           if (ticket.hasAdminResponse) ...[
//             const SizedBox(height: 10),
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.all(10),
//               decoration: BoxDecoration(
//                 color: AppColors.greenLight,
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text('Reply from the Indo Estate team',
//                       style: TextStyle(
//                           fontWeight: FontWeight.w700, fontSize: 12.5)),
//                   const SizedBox(height: 4),
//                   Text(ticket.adminResponse!,
//                       style: const TextStyle(height: 1.35)),
//                 ],
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:indo_estate/features/ai_assistant/widgets/ai_format.dart';

import '../../../app/router/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../models/ai_support_ticket.dart';
import '../providers/ai_chat_provider.dart';

class AiSupportTicketsScreen extends ConsumerWidget {
  const AiSupportTicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tickets = ref.watch(aiMyTicketsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My support requests'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.invalidate(aiMyTicketsProvider),
          ),
        ],
      ),
      body: tickets.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  e is ApiException
                      ? e.message
                      : 'Could not load your support requests.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: () => ref.invalidate(aiMyTicketsProvider),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (page) {
          if (page.items.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'You have not sent any support requests yet.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(aiMyTicketsProvider);
              await ref.read(aiMyTicketsProvider.future);
            },
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: page.items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) => _TicketCard(
                ticket: page.items[i],
                onOpen: () async {
                  await context
                      .push(AppRoutes.supportThreadPath(page.items[i].id));
                  ref.invalidate(aiMyTicketsProvider);
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.ticket, required this.onOpen});

  final AiSupportTicket ticket;
  final VoidCallback onOpen;

  Color get _statusColor {
    switch (ticket.status) {
      case 'IN_PROGRESS':
        return AppColors.warning;
      case 'RESOLVED':
        return AppColors.success;
      case 'CLOSED':
        return AppColors.textSecondary;
      default:
        return AppColors.copper;
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(ticket.subject,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 15)),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(ticket.statusLabel,
                      style: TextStyle(
                          color: _statusColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text('${aiDay(ticket.createdAt)}, ${aiTime(ticket.createdAt)}',
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Text(ticket.description, style: const TextStyle(height: 1.35)),
            if (ticket.hasAdminResponse) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.greenLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Reply from the Indo Estate team',
                        style: TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 12.5)),
                    const SizedBox(height: 4),
                    Text(ticket.adminResponse!,
                        style: const TextStyle(height: 1.35)),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
            const Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(Icons.chat_bubble_outline_rounded,
                    size: 16, color: AppColors.royalBlueDark),
                SizedBox(width: 6),
                Text('Open conversation / reply',
                    style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.royalBlueDark)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
