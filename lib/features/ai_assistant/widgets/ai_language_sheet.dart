import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../providers/ai_chat_provider.dart';

Future<void> showAiLanguageSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => const _LanguageSheet(),
  );
}

class _LanguageSheet extends ConsumerWidget {
  const _LanguageSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final languages = ref.watch(aiLanguagesProvider);
    final selected = ref.watch(aiLanguagePreferenceProvider);

    return SafeArea(
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Text('Assistant language',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                'The assistant replies in this language. If you write in '
                'another language, it will usually follow you.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
            ),
            Flexible(
              child: languages.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, __) => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Could not load languages.'),
                ),
                data: (list) => ListView(
                  shrinkWrap: true,
                  children: [
                    for (final l in list)
                      ListTile(
                        title: Text(l.nativeName,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: l.nativeName == l.name ? null : Text(l.name),
                        trailing: l.code == selected
                            ? const Icon(Icons.check_circle_rounded,
                                color: AppColors.royalBlue)
                            : null,
                        onTap: () {
                          ref
                              .read(aiLanguagePreferenceProvider.notifier)
                              .select(l.code);
                          Navigator.of(context).pop();
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
