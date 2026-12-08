import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/login_guard.dart';

class AiAskFab extends ConsumerWidget {
  const AiAskFab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FloatingActionButton.extended(
      heroTag: 'indo_estate_ai_ask_fab',
      backgroundColor: AppColors.royalBlue,
      foregroundColor: Colors.white,
      tooltip: 'Ask the Indo Estate AI Assistant',
      icon: const Icon(Icons.support_agent_rounded),
      label:
          const Text('Ask AI', style: TextStyle(fontWeight: FontWeight.w700)),
      onPressed: () {
        if (!ensureLoggedIn(context, ref, action: 'use the AI Assistant')) {
          return;
        }
        context.push(AppRoutes.aiAssistant);
      },
    );
  }
}
