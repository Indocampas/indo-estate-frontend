import 'package:flutter/material.dart';
import 'package:indo_estate/features/ai_assistant/models/ai_chat_message.dart';
import 'package:indo_estate/features/ai_assistant/widgets/ai_format.dart';

import '../../../../app/theme/app_colors.dart';

class UserMessageBubble extends StatelessWidget {
  const UserMessageBubble({super.key, required this.message});

  final AiChatMessage message;

  @override
  Widget build(BuildContext context) {
    final maxWidth = (MediaQuery.sizeOf(context).width * 0.8).clamp(0.0, 560.0);
    final failed = message.status == AiMessageStatus.failed;
    final sending = message.status == AiMessageStatus.sending;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Align(
        alignment: Alignment.centerRight,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                decoration: BoxDecoration(
                  color: failed ? AppColors.error : AppColors.royalBlue,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(4),
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                ),
                child: SelectableText(
                  message.message,
                  style: const TextStyle(
                      fontSize: 14.5, height: 1.4, color: Colors.white),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (failed) ...[
                    const Icon(Icons.error_outline_rounded,
                        size: 14, color: AppColors.error),
                    const SizedBox(width: 4),
                    const Text('Not sent',
                        style: TextStyle(fontSize: 11, color: AppColors.error)),
                  ] else if (sending) ...[
                    const Icon(Icons.schedule_rounded,
                        size: 13, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    const Text('Sending…',
                        style: TextStyle(
                            fontSize: 11, color: AppColors.textSecondary)),
                  ] else
                    Text(aiTime(message.createdAt),
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
