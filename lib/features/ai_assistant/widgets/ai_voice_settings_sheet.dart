import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indo_estate/features/ai_assistant/voice/ai_voice_engine.dart';
import 'package:indo_estate/features/ai_assistant/voice/ai_voice_provider.dart';

import '../../../app/theme/app_colors.dart';
import '../providers/ai_chat_provider.dart';

Future<void> showAiVoiceSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => const _VoiceSettingsSheet(),
  );
}

class _VoiceSettingsSheet extends ConsumerStatefulWidget {
  const _VoiceSettingsSheet();

  @override
  ConsumerState<_VoiceSettingsSheet> createState() =>
      _VoiceSettingsSheetState();
}

class _VoiceSettingsSheetState extends ConsumerState<_VoiceSettingsSheet> {
  late Future<AiReadAloudInfo> _info;
  String? _selected;
  late final String _code = ref.read(aiLanguagePreferenceProvider);

  @override
  void initState() {
    super.initState();
    _info = ref.read(aiVoiceProvider.notifier).readAloudInfo(_code);
  }

  String get _languageName {
    final list = ref.read(aiLanguagesProvider).valueOrNull ?? const [];
    return list.where((l) => l.code == _code).map((l) => l.name).firstOrNull ??
        _code;
  }

  Future<void> _choose(AiTtsVoice? voice) async {
    final notifier = ref.read(aiVoiceProvider.notifier);
    await notifier.selectVoice(_code, voice);
    if (mounted) setState(() => _selected = voice?.name ?? '');
    await notifier.previewVoice(_code, voice);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Text('Voice for $_languageName',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800)),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                'Voice input uses your phone\'s speech recognition and may '
                'need an internet connection. Read-aloud uses the voices '
                'installed on your phone.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
            ),
            Flexible(
              child: FutureBuilder<AiReadAloudInfo>(
                future: _info,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final info = snap.data;
                  if (info == null || !info.supported) {
                    return Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        'Read-aloud is not available for $_languageName on '
                        'this phone. You can install the voice from your '
                        'phone\'s text-to-speech settings.',
                      ),
                    );
                  }
                  final selected = _selected ?? info.selectedName ?? '';
                  return ListView(
                    shrinkWrap: true,
                    children: [
                      RadioListTile<String>(
                        value: '',
                        groupValue: selected,
                        title: const Text('Phone default'),
                        onChanged: (_) => _choose(null),
                      ),
                      for (final v in info.voices)
                        RadioListTile<String>(
                          value: v.name,
                          groupValue: selected,
                          title: Text(v.name),
                          subtitle: Text(v.locale),
                          onChanged: (_) => _choose(v),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
