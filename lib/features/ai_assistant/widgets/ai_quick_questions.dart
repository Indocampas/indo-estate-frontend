import 'package:flutter/material.dart';
import 'package:indo_estate/features/role_switcher/data/app_mode_provider.dart';

import '../../../../app/theme/app_colors.dart';

class AiQuickQuestions extends StatelessWidget {
  const AiQuickQuestions({
    super.key,
    required this.mode,
    required this.onSelected,
    this.enabled = true,
  });

  final AppMode mode;
  final ValueChanged<String> onSelected;
  final bool enabled;

  static const buyerQuestions = [
    'Find land near my location.',
    'Show properties within my budget.',
    'How can I book a site visit?',
    'What is government guideline value?',
  ];

  static const sellerQuestions = [
    'How do I add my property?',
    'How do I mark my land boundary?',
    'How does AI valuation work?',
    'How can I check my property approval status?',
  ];

  static List<String> forMode(AppMode mode) =>
      mode == AppMode.seller ? sellerQuestions : buyerQuestions;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final q in forMode(mode))
          ActionChip(
            avatar: const Icon(Icons.chat_bubble_outline_rounded,
                size: 16, color: AppColors.royalBlue),
            label: Text(q, style: const TextStyle(fontSize: 13)),
            backgroundColor: Colors.white,
            side: const BorderSide(color: AppColors.border),
            onPressed: enabled ? () => onSelected(q) : null,
          ),
      ],
    );
  }
}
