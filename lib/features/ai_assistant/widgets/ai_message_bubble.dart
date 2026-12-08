// import 'package:flutter/material.dart';
// import 'package:indo_estate/features/ai_assistant/ai_action.dart';
// import 'package:indo_estate/features/ai_assistant/models/ai_chat_message.dart';
// import 'package:indo_estate/features/ai_assistant/widgets/ai_actions_labels.dart';
// import 'package:indo_estate/features/ai_assistant/widgets/ai_format.dart';
//
// import '../../../../app/theme/app_colors.dart';
//
// class AiAvatar extends StatelessWidget {
//   const AiAvatar({super.key, this.size = 36});
//
//   final double size;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: size,
//       height: size,
//       decoration: const BoxDecoration(
//         shape: BoxShape.circle,
//         gradient: AppColors.brandGradient,
//       ),
//       child: Icon(Icons.auto_awesome_rounded,
//           color: Colors.white, size: size * 0.55),
//     );
//   }
// }
//
// double _maxBubbleWidth(BuildContext context) =>
//     (MediaQuery.sizeOf(context).width * 0.8).clamp(0.0, 560.0);
//
// class AiMessageBubble extends StatelessWidget {
//   const AiMessageBubble({
//     super.key,
//     required this.message,
//     required this.onAction,
//     required this.onCreateSupport,
//     this.voiceControls,
//   });
//
//   final AiChatMessage message;
//   final void Function(AiAction action) onAction;
//   final VoidCallback onCreateSupport;
//   final Widget? voiceControls;
//
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 14),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const AiAvatar(size: 30),
//           const SizedBox(width: 8),
//           Flexible(
//             child: ConstrainedBox(
//               constraints: BoxConstraints(maxWidth: _maxBubbleWidth(context)),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                         horizontal: 14, vertical: 11),
//                     decoration: BoxDecoration(
//                       color: AppColors.surfaceSoft,
//                       border: Border.all(color: AppColors.border),
//                       borderRadius: const BorderRadius.only(
//                         topLeft: Radius.circular(4),
//                         topRight: Radius.circular(16),
//                         bottomLeft: Radius.circular(16),
//                         bottomRight: Radius.circular(16),
//                       ),
//                     ),
//                     child: SelectableText(
//                       message.message,
//                       style: const TextStyle(
//                         fontSize: 14.5,
//                         height: 1.4,
//                         color: AppColors.textPrimary,
//                       ),
//                     ),
//                   ),
//                   if (message.actions.isNotEmpty) ...[
//                     const SizedBox(height: 8),
//                     Wrap(
//                       spacing: 8,
//                       runSpacing: 6,
//                       children: [
//                         for (final a in message.actions)
//                           ActionChip(
//                             avatar: Icon(aiActionIcon(a.type),
//                                 size: 17, color: AppColors.royalBlueDark),
//                             label: Text(aiActionLabel(a),
//                                 style: const TextStyle(
//                                     fontWeight: FontWeight.w600,
//                                     fontSize: 12.5)),
//                             backgroundColor: Colors.white,
//                             side: const BorderSide(color: AppColors.royalBlue),
//                             onPressed: () => onAction(a),
//                           ),
//                       ],
//                     ),
//                   ],
//                   if (message.needsAdminSupport) ...[
//                     const SizedBox(height: 8),
//                     _SupportCard(
//                       reason: message.supportReason,
//                       onCreate: onCreateSupport,
//                     ),
//                   ],
//                   const SizedBox(height: 4),
//                   Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Text(aiTime(message.createdAt),
//                           style: const TextStyle(
//                               fontSize: 11, color: AppColors.textSecondary)),
//                       if (voiceControls != null) ...[
//                         const SizedBox(width: 6),
//                         voiceControls!,
//                       ],
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _SupportCard extends StatelessWidget {
//   const _SupportCard({required this.reason, required this.onCreate});
//
//   final String? reason;
//   final VoidCallback onCreate;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: AppColors.copperLight,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: AppColors.copper.withValues(alpha: .5)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Row(
//             children: [
//               Icon(Icons.support_agent_rounded, color: AppColors.copper),
//               SizedBox(width: 8),
//               Expanded(
//                 child: Text('Admin assistance is needed',
//                     style: TextStyle(fontWeight: FontWeight.w800)),
//               ),
//             ],
//           ),
//           if (reason != null && reason!.trim().isNotEmpty) ...[
//             const SizedBox(height: 4),
//             Text(reason!,
//                 style: const TextStyle(
//                     fontSize: 12.5, color: AppColors.textSecondary)),
//           ],
//           const SizedBox(height: 4),
//           const Text(
//             'A request is only created if you choose to send it.',
//             style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
//           ),
//           const SizedBox(height: 8),
//           FilledButton.icon(
//             onPressed: onCreate,
//             icon: const Icon(Icons.send_rounded, size: 18),
//             label: const Text('Create support request'),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:indo_estate/features/ai_assistant/ai_action.dart';
import 'package:indo_estate/features/ai_assistant/models/ai_chat_message.dart';
import 'package:indo_estate/features/ai_assistant/widgets/ai_actions_labels.dart';
import 'package:indo_estate/features/ai_assistant/widgets/ai_format.dart';
import 'package:indo_estate/features/ai_assistant/models/ai_property_card.dart';
import 'package:indo_estate/features/ai_assistant/widgets/ai_property_cards.dart';

import '../../../../app/theme/app_colors.dart';

class AiAvatar extends StatelessWidget {
  const AiAvatar({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.brandGradient,
      ),
      child: Icon(Icons.auto_awesome_rounded,
          color: Colors.white, size: size * 0.55),
    );
  }
}

double _maxBubbleWidth(BuildContext context) =>
    (MediaQuery.sizeOf(context).width * 0.8).clamp(0.0, 560.0);

class AiMessageBubble extends StatelessWidget {
  const AiMessageBubble({
    super.key,
    required this.message,
    required this.onAction,
    required this.onCreateSupport,
    this.onOpenProperty,
    this.voiceControls,
  });

  final AiChatMessage message;
  final void Function(AiAction action) onAction;
  final VoidCallback onCreateSupport;
  final void Function(AiPropertyCard card)? onOpenProperty;
  final Widget? voiceControls;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AiAvatar(size: 30),
          const SizedBox(width: 8),
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: _maxBubbleWidth(context)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 11),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSoft,
                      border: Border.all(color: AppColors.border),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(4),
                        topRight: Radius.circular(16),
                        bottomLeft: Radius.circular(16),
                        bottomRight: Radius.circular(16),
                      ),
                    ),
                    child: SelectableText(
                      message.message,
                      style: const TextStyle(
                        fontSize: 14.5,
                        height: 1.4,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  if (message.properties.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    AiPropertyCards(
                      cards: message.properties,
                      onOpen: (c) => onOpenProperty?.call(c),
                    ),
                  ],
                  if (message.actions.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final a in message.actions)
                          ActionChip(
                            avatar: Icon(aiActionIcon(a.type),
                                size: 17, color: AppColors.royalBlueDark),
                            label: Text(aiActionLabel(a),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12.5)),
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: AppColors.royalBlue),
                            onPressed: () => onAction(a),
                          ),
                      ],
                    ),
                  ],
                  if (message.needsAdminSupport) ...[
                    const SizedBox(height: 8),
                    _SupportCard(
                      reason: message.supportReason,
                      onCreate: onCreateSupport,
                    ),
                  ],
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(aiTime(message.createdAt),
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.textSecondary)),
                      if (voiceControls != null) ...[
                        const SizedBox(width: 6),
                        voiceControls!,
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SupportCard extends StatelessWidget {
  const _SupportCard({required this.reason, required this.onCreate});

  final String? reason;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.copperLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.copper.withValues(alpha: .5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.support_agent_rounded, color: AppColors.copper),
              SizedBox(width: 8),
              Expanded(
                child: Text('Admin assistance is needed',
                    style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          if (reason != null && reason!.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(reason!,
                style: const TextStyle(
                    fontSize: 12.5, color: AppColors.textSecondary)),
          ],
          const SizedBox(height: 4),
          const Text(
            'A request is only created if you choose to send it.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.send_rounded, size: 18),
            label: const Text('Create support request'),
          ),
        ],
      ),
    );
  }
}
