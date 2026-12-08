import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indo_estate/app/theme/app_colors.dart';
import 'package:indo_estate/features/ai_assistant/models/ai_language.dart';
import 'package:indo_estate/features/ai_assistant/providers/ai_chat_provider.dart';
import 'package:indo_estate/features/ai_assistant/providers/ai_speech_language_provider.dart';

class AiSpeechLanguageChip extends ConsumerWidget {
  const AiSpeechLanguageChip({super.key, required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final languages = ref.watch(aiLanguagesProvider).valueOrNull ??
        const [AiLanguage.english];
    final code = ref.watch(aiSpeechLanguageProvider) ??
        ref.watch(aiLanguagePreferenceProvider);
    final lang = languages.firstWhere(
      (l) => l.code == code,
      orElse: () => AiLanguage.english,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: ActionChip(
          avatar: const Icon(Icons.mic_none_rounded, size: 16),
          label: Text('Speak in: ${lang.nativeName}'),
          onPressed:
              enabled ? () => showAiSpeechLanguageSheet(context, ref) : null,
          visualDensity: VisualDensity.compact,
        ),
      ),
    );
  }
}

Future<void> showAiSpeechLanguageSheet(BuildContext context, WidgetRef ref) {
  final languages =
      ref.read(aiLanguagesProvider).valueOrNull ?? const [AiLanguage.english];

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => Consumer(builder: (ctx, ref, _) {
      final selected = ref.watch(aiSpeechLanguageProvider);
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        maxChildSize: 0.9,
        builder: (ctx, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 4),
              child: Text('Which language will you speak?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Text(
                'Voice typing understands one language at a time. Pick the '
                'language you are speaking so the words are converted to text '
                'correctly. Place names are best typed.',
                style:
                    TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
              ),
            ),
            ListTile(
              leading: Icon(
                  selected == null
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: AppColors.royalBlue),
              title: const Text('Same as assistant language'),
              onTap: () {
                ref.read(aiSpeechLanguageProvider.notifier).set(null);
                Navigator.of(ctx).pop();
              },
            ),
            for (final l in languages)
              ListTile(
                leading: Icon(
                    selected == l.code
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: AppColors.royalBlue),
                title: Text(l.nativeName),
                subtitle: l.nativeName == l.name ? null : Text(l.name),
                onTap: () {
                  ref.read(aiSpeechLanguageProvider.notifier).set(l.code);
                  Navigator.of(ctx).pop();
                },
              ),
          ],
        ),
      );
    }),
  );
}
