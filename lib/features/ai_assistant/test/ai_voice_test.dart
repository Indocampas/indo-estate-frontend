import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indo_estate/features/ai_assistant/voice/ai_speech_locale.dart';
import 'package:indo_estate/features/ai_assistant/voice/ai_voice_engine.dart';
import 'package:indo_estate/features/ai_assistant/voice/ai_voice_provider.dart';
import 'package:indo_estate/features/ai_assistant/voice/ai_voice_text.dart';
import 'package:indo_estate/features/ai_assistant/voice/fake_voice_engines.dart';
import 'package:shared_preferences/shared_preferences.dart';

({ProviderContainer container, FakeStt stt, FakeTts tts}) _setup() {
  final stt = FakeStt();
  final tts = FakeTts();
  final container = ProviderContainer(
    overrides: [
      aiSttEngineProvider.overrideWithValue(stt),
      aiTtsEngineProvider.overrideWithValue(tts),
    ],
  );
  container.listen(aiVoiceProvider, (_, __) {});
  return (container: container, stt: stt, tts: tts);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('locale resolution', () {
    test('picks the device locale for the language and keeps its format', () {
      expect(resolveSpeechLocale('ta', ['en_US', 'ta_IN']), 'ta_IN');
      expect(resolveSpeechLocale('en', ['en-US', 'en-IN']), 'en-IN');
    });

    test('falls back to any region of the same language', () {
      expect(resolveSpeechLocale('ta', ['ta_LK']), 'ta_LK');
    });

    test('returns null when the device has nothing for the language', () {
      expect(resolveSpeechLocale('ml', ['en_US', 'hi_IN']), isNull);
    });

    test('handles the legacy Odia code and unknown server languages', () {
      expect(resolveSpeechLocale('or', ['od-IN']), 'od-IN');
      expect(resolveSpeechLocale('xx', ['xx_YY']), 'xx_YY');
    });
  });

  group('speech text helpers', () {
    test('Latin-script text is detected, including Tanglish', () {
      expect(isMostlyLatin('Namaste, intha land evlo price?'), isTrue);
      expect(isMostlyLatin('இந்த நிலத்தின் விலை என்ன?'), isFalse);
    });

    test('prepareForSpeech removes bullets and speaks the rupee sign', () {
      final out = prepareForSpeech('Options:\n- Plot A \u20B95 lakh\n- Plot B');
      expect(out, contains('rupees'));
      expect(out, isNot(contains('- ')));
      expect(out, isNot(contains('\u20B9')));
    });

    test('splitForSpeech keeps every piece under the limit', () {
      final text = List.filled(200, 'This is a sentence.').join(' ');
      final parts = splitForSpeech(text, maxChars: 500);
      expect(parts.length, greaterThan(1));
      expect(parts.every((p) => p.length <= 500), isTrue);
      expect(
        parts.join(' ').replaceAll(' ', '').length,
        text.replaceAll(' ', '').length,
      );
    });

    test('error messages are specific', () {
      expect(
        aiSpeechErrorMessage('error_permission', 'Tamil'),
        contains('Microphone access'),
      );
      expect(
        aiSpeechErrorMessage('error_language_not_supported', 'Tamil'),
        startsWith('Tamil voice input'),
      );
      expect(
        aiSpeechErrorMessage('error_network', 'Tamil'),
        contains('internet'),
      );
    });
  });

  group('voice input', () {
    test(
      'partial text fills the box, final text asks for review, never sends',
      () async {
        final s = _setup();
        addTearDown(s.container.dispose);
        final notifier = s.container.read(aiVoiceProvider.notifier);
        final heard = <String>[];

        await notifier.startListening(
          languageCode: 'ta',
          languageName: 'Tamil',
          onTranscript: heard.add,
        );
        expect(s.stt.listenedLocale, 'ta_IN');
        expect(s.container.read(aiVoiceProvider).listening, isTrue);

        s.stt.resultCb!('நிலம்', false, -1);
        s.stt.resultCb!('நிலம் வேண்டும்', true, 0.4);

        final state = s.container.read(aiVoiceProvider);
        expect(heard, ['நிலம்', 'நிலம் வேண்டும்']);
        expect(state.listening, isFalse);
        expect(state.reviewPending, isTrue);
        expect(state.lowConfidence, isTrue);
        expect(state.error, isNull);
      },
    );

    test('permission denied gives a clear message', () async {
      final s = _setup();
      addTearDown(s.container.dispose);
      s.stt
        ..initResult = false
        ..permission = false;

      await s.container.read(aiVoiceProvider.notifier).startListening(
            languageCode: 'en',
            languageName: 'English',
            onTranscript: (_) {},
          );
      final state = s.container.read(aiVoiceProvider);
      expect(state.listening, isFalse);
      expect(state.error, contains('Microphone access'));
    });

    test('unsupported language is reported, not silently switched', () async {
      final s = _setup();
      addTearDown(s.container.dispose);
      s.stt.locales = ['en_US'];

      await s.container.read(aiVoiceProvider.notifier).startListening(
            languageCode: 'ta',
            languageName: 'Tamil',
            onTranscript: (_) {},
          );
      final state = s.container.read(aiVoiceProvider);
      expect(state.listening, isFalse);
      expect(state.error, startsWith('Tamil voice input'));
      expect(s.stt.listenedLocale, isNull);
    });

    test('an empty final result is treated as not heard', () async {
      final s = _setup();
      addTearDown(s.container.dispose);
      final notifier = s.container.read(aiVoiceProvider.notifier);
      await notifier.startListening(
        languageCode: 'en',
        languageName: 'English',
        onTranscript: (_) {},
      );
      s.stt.resultCb!('', true, 0);
      final state = s.container.read(aiVoiceProvider);
      expect(state.reviewPending, isFalse);
      expect(state.error, contains("didn't catch"));
    });

    test('cancelListening discards late results', () async {
      final s = _setup();
      addTearDown(s.container.dispose);
      final notifier = s.container.read(aiVoiceProvider.notifier);
      final heard = <String>[];
      await notifier.startListening(
        languageCode: 'en',
        languageName: 'English',
        onTranscript: heard.add,
      );
      await notifier.cancelListening();
      s.stt.resultCb!('late words', true, 0.9);
      expect(heard, isEmpty);
      expect(s.stt.cancelled, isTrue);
    });
  });

  group('read aloud', () {
    test(
      'speaks with the reply language and toggles off when tapped again',
      () async {
        final s = _setup();
        addTearDown(s.container.dispose);
        final notifier = s.container.read(aiVoiceProvider.notifier);
        s.tts.gate = Completer<void>();

        final first = notifier.speak(
          messageId: 'm1',
          text: 'இந்த நிலம் நல்ல இடத்தில் உள்ளது.',
          languageCode: 'ta',
          languageName: 'Tamil',
        );
        await pumpEventQueue();
        expect(s.container.read(aiVoiceProvider).speakingMessageId, 'm1');
        expect(s.tts.lastLanguage, 'ta_IN');

        await notifier.speak(
          messageId: 'm1',
          text: 'x',
          languageCode: 'ta',
          languageName: 'Tamil',
        );
        expect(s.container.read(aiVoiceProvider).speakingMessageId, isNull);
        expect(s.tts.stopCalled, isTrue);

        s.tts.gate!.complete();
        await first;
        expect(s.container.read(aiVoiceProvider).speakingMessageId, isNull);
      },
    );

    test('Tanglish (Latin letters) is read with an English voice', () async {
      final s = _setup();
      addTearDown(s.container.dispose);
      await s.container.read(aiVoiceProvider.notifier).speak(
            messageId: 'm2',
            text: 'Intha land romba nalla location la irukku.',
            languageCode: 'ta',
            languageName: 'Tamil',
          );
      expect(s.tts.lastLanguage, 'en_IN');
      expect(s.tts.spoken, isNotEmpty);
    });

    test('missing voice gives a clear message and nothing is spoken', () async {
      final s = _setup();
      addTearDown(s.container.dispose);
      s.tts.langs = ['en_IN'];
      await s.container.read(aiVoiceProvider.notifier).speak(
            messageId: 'm3',
            text: 'இந்த நிலம்',
            languageCode: 'ta',
            languageName: 'Tamil',
          );
      final state = s.container.read(aiVoiceProvider);
      expect(state.speakingMessageId, isNull);
      expect(state.error, contains('Read aloud is not available for Tamil'));
      expect(s.tts.spoken, isEmpty);
    });

    test('a saved voice is applied and listed for its language', () async {
      final s = _setup();
      addTearDown(s.container.dispose);
      final notifier = s.container.read(aiVoiceProvider.notifier);
      final taVoice = s.tts.voiceList.first;

      await notifier.selectVoice('ta', taVoice);
      final info = await notifier.readAloudInfo('ta');
      expect(info.supported, isTrue);
      expect(info.voices.map((v) => v.name), ['ta-in-x-tae-network']);
      expect(info.selectedName, 'ta-in-x-tae-network');

      await notifier.speak(
        messageId: 'm4',
        text: 'இந்த நிலம்',
        languageCode: 'ta',
        languageName: 'Tamil',
      );
      expect(s.tts.lastVoice?.name, 'ta-in-x-tae-network');
    });
  });
}
