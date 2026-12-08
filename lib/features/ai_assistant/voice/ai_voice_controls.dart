import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

class AiMicButton extends StatelessWidget {
  const AiMicButton({
    super.key,
    required this.listening,
    required this.onPressed,
  });

  final bool listening;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      tooltip: listening ? 'Stop listening' : 'Speak your message',
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: listening
            ? AppColors.error.withValues(alpha: .15)
            : AppColors.greenLight,
        foregroundColor: listening ? AppColors.error : AppColors.royalBlueDark,
      ),
      icon: Icon(listening ? Icons.stop_rounded : Icons.mic_rounded),
    );
  }
}

class AiSpeakButton extends StatelessWidget {
  const AiSpeakButton({
    super.key,
    required this.speaking,
    required this.onPressed,
  });

  final bool speaking;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onPressed,
      child: Tooltip(
        message: speaking ? 'Stop reading' : 'Read aloud',
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                speaking
                    ? Icons.stop_circle_outlined
                    : Icons.volume_up_outlined,
                size: 17,
                color: AppColors.royalBlueDark,
              ),
              const SizedBox(width: 3),
              Text(
                speaking ? 'Stop' : 'Listen',
                style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.royalBlueDark),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AiVoiceStatusBar extends StatelessWidget {
  const AiVoiceStatusBar({
    super.key,
    required this.listening,
    required this.transcript,
    required this.reviewPending,
    required this.lowConfidence,
    required this.onStop,
  });

  final bool listening;
  final String transcript;
  final bool reviewPending;
  final bool lowConfidence;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    if (listening) {
      return Container(
        width: double.infinity,
        color: AppColors.greenLight,
        padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
        child: Row(
          children: [
            const Icon(Icons.graphic_eq_rounded,
                color: AppColors.royalBlueDark, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                transcript.isEmpty ? 'Listening… speak now' : transcript,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13.5),
              ),
            ),
            TextButton(onPressed: onStop, child: const Text('Done')),
          ],
        ),
      );
    }
    if (reviewPending) {
      return Container(
        width: double.infinity,
        color: AppColors.copperLight,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          children: [
            const Icon(Icons.edit_note_rounded,
                color: AppColors.copper, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                lowConfidence
                    ? 'I may not have heard that correctly. Please check and '
                        'edit the text before sending.'
                    : 'Voice text added. Please check it before sending.',
                style: const TextStyle(fontSize: 13),
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
