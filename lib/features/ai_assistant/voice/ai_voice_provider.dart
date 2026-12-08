import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indo_estate/features/ai_assistant/voice/ai_speech_locale.dart';
import 'package:indo_estate/features/ai_assistant/voice/ai_voice_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../voice/ai_voice_text.dart';

class AiVoiceState {
  const AiVoiceState({
    this.listening = false,
    this.transcript = '',
    this.reviewPending = false,
    this.lowConfidence = false,
    this.speakingMessageId,
    this.error,
  });

  final bool listening;

  final String transcript;

  final bool reviewPending;
  final bool lowConfidence;
  final String? speakingMessageId;
  final String? error;

  AiVoiceState copyWith({
    bool? listening,
    String? transcript,
    bool? reviewPending,
    bool? lowConfidence,
    String? speakingMessageId,
    String? error,
    bool clearSpeaking = false,
    bool clearError = false,
  }) =>
      AiVoiceState(
        listening: listening ?? this.listening,
        transcript: transcript ?? this.transcript,
        reviewPending: reviewPending ?? this.reviewPending,
        lowConfidence: lowConfidence ?? this.lowConfidence,
        speakingMessageId: clearSpeaking
            ? null
            : (speakingMessageId ?? this.speakingMessageId),
        error: clearError ? null : (error ?? this.error),
      );
}

class AiReadAloudInfo {
  const AiReadAloudInfo({
    required this.supported,
    required this.voices,
    this.selectedName,
  });

  final bool supported;
  final List<AiTtsVoice> voices;
  final String? selectedName;
}

class AiVoiceNotifier extends AutoDisposeNotifier<AiVoiceState> {
  static const _voicePrefPrefix = 'ai_tts_voice_';

  AiSttEngine? _sttEngine;
  AiTtsEngine? _ttsEngine;
  bool _sttInitialized = false;
  bool _alive = true;
  int _speakGeneration = 0;
  String _languageName = 'This';
  void Function(String text)? _onTranscript;

  AiSttEngine get _stt {
    final existing = _sttEngine;
    if (existing != null) return existing;
    final engine = ref.read(aiSttEngineProvider);
    _sttEngine = engine;
    return engine;
  }

  AiTtsEngine get _tts {
    final existing = _ttsEngine;
    if (existing != null) return existing;
    final engine = ref.read(aiTtsEngineProvider);
    engine.onError = _onTtsError;
    _ttsEngine = engine;
    return engine;
  }

  @override
  AiVoiceState build() {
    ref.onDispose(() {
      _alive = false;
      _speakGeneration++;
      _onTranscript = null;
      _sttEngine?.cancel().catchError((_) {});
      _ttsEngine?.stop().catchError((_) {});
    });
    return const AiVoiceState();
  }

  void _emit(AiVoiceState next) {
    if (_alive) state = next;
  }

  Future<void> startListening({
    required String languageCode,
    required String languageName,
    required void Function(String text) onTranscript,
  }) async {
    if (state.listening) return;
    _languageName = languageName;
    await stopSpeaking();
    _emit(state.copyWith(
      clearError: true,
      reviewPending: false,
      lowConfidence: false,
      transcript: '',
    ));

    final stt = _stt;
    if (!_sttInitialized) {
      var ok = false;
      try {
        ok = await stt.initialize(onError: _onSttError, onStatus: _onSttStatus);
      } catch (_) {
        ok = false;
      }
      if (!ok) {
        var granted = false;
        try {
          granted = await stt.hasPermission;
        } catch (_) {}
        _emit(state.copyWith(
          error: aiSpeechErrorMessage(
            granted ? 'unavailable' : 'error_permission',
            languageName,
          ),
        ));
        return;
      }
      _sttInitialized = true;
    }

    List<String> locales;
    try {
      locales = await stt.localeIds();
    } catch (_) {
      locales = const [];
    }
    final String? localeId;
    if (locales.isEmpty) {
      localeId = aiSpeechPreferredRegions[languageCode]?.first ?? languageCode;
    } else {
      localeId = resolveSpeechLocale(languageCode, locales);
    }
    if (localeId == null) {
      _emit(state.copyWith(
        error:
            aiSpeechErrorMessage('error_language_not_supported', languageName),
      ));
      return;
    }

    _onTranscript = onTranscript;
    _emit(state.copyWith(listening: true));
    try {
      await stt.listen(localeId: localeId, onResult: _onSttResult);
    } catch (_) {
      _onTranscript = null;
      _emit(state.copyWith(
        listening: false,
        error: aiSpeechErrorMessage('default', languageName),
      ));
    }
  }

  void _onSttResult(String words, bool isFinal, double confidence) {
    final callback = _onTranscript;
    if (callback == null) return;
    final text = words.trim();
    if (text.isNotEmpty) callback(text);

    if (!isFinal) {
      _emit(state.copyWith(transcript: text));
      return;
    }
    _onTranscript = null;
    if (text.isEmpty) {
      _emit(state.copyWith(
        listening: false,
        transcript: '',
        error: aiSpeechErrorMessage('error_no_match', _languageName),
      ));
      return;
    }
    _emit(state.copyWith(
      listening: false,
      transcript: text,
      reviewPending: true,
      lowConfidence: confidence > 0 && confidence < 0.6,
      clearError: true,
    ));
  }

  void _onSttStatus(String status) {
    if ((status == 'done' || status == 'notListening') && state.listening) {
      _emit(state.copyWith(
        listening: false,
        reviewPending: state.transcript.isNotEmpty,
      ));
    }
  }

  void _onSttError(String code) {
    _onTranscript = null;
    final hasPartial = state.transcript.trim().isNotEmpty;
    if (hasPartial &&
        (code == 'error_no_match' || code == 'error_speech_timeout')) {
      _emit(state.copyWith(listening: false, reviewPending: true));
      return;
    }
    _emit(state.copyWith(
      listening: false,
      error: aiSpeechErrorMessage(code, _languageName),
    ));
  }

  Future<void> stopListening() async {
    try {
      await _stt.stop();
    } catch (_) {}
    _emit(state.copyWith(
      listening: false,
      reviewPending: state.transcript.trim().isNotEmpty,
    ));
  }

  Future<void> cancelListening() async {
    _onTranscript = null;
    if (_sttEngine != null) {
      try {
        await _sttEngine!.cancel();
      } catch (_) {}
    }
    _emit(state.copyWith(
      listening: false,
      reviewPending: false,
      lowConfidence: false,
      transcript: '',
    ));
  }

  void clearReview() {
    if (state.reviewPending || state.lowConfidence) {
      _emit(state.copyWith(reviewPending: false, lowConfidence: false));
    }
  }

  void clearError() => _emit(state.copyWith(clearError: true));

  Future<void> speak({
    required String messageId,
    required String text,
    required String languageCode,
    required String languageName,
  }) async {
    if (state.speakingMessageId == messageId) {
      await stopSpeaking();
      return;
    }
    if (state.listening) await cancelListening();
    await stopSpeaking();

    final spoken = prepareForSpeech(text);
    if (spoken.isEmpty) return;
    final speechCode = isMostlyLatin(spoken) ? 'en' : languageCode;

    final generation = ++_speakGeneration;
    try {
      final tts = _tts;
      final tag = resolveSpeechLocale(speechCode, await tts.languages());
      if (tag == null) {
        _emit(state.copyWith(
          clearSpeaking: true,
          error: 'Read aloud is not available for $languageName on this '
              'device. Install the voice in your phone\'s text-to-speech '
              'settings to enable it.',
        ));
        return;
      }
      await tts.setLanguage(tag);
      await _applySavedVoice(speechCode);

      _emit(state.copyWith(speakingMessageId: messageId, clearError: true));
      for (final chunk in splitForSpeech(spoken)) {
        if (generation != _speakGeneration) return;
        await tts.speak(chunk);
      }
    } catch (_) {
      if (generation == _speakGeneration) {
        _emit(state.copyWith(
          clearSpeaking: true,
          error: 'Could not read this aloud. Please try again.',
        ));
      }
      return;
    }
    if (generation == _speakGeneration) {
      _emit(state.copyWith(clearSpeaking: true));
    }
  }

  Future<void> stopSpeaking() async {
    _speakGeneration++;
    if (_ttsEngine != null) {
      try {
        await _ttsEngine!.stop();
      } catch (_) {}
    }
    if (state.speakingMessageId != null) {
      _emit(state.copyWith(clearSpeaking: true));
    }
  }

  void _onTtsError(String message) {
    _speakGeneration++;
    _emit(state.copyWith(
      clearSpeaking: true,
      error: 'Could not read this aloud. Please try again.',
    ));
  }

  Future<void> stopAll() async {
    await cancelListening();
    await stopSpeaking();
  }

  Future<void> _applySavedVoice(String languageCode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('$_voicePrefPrefix$languageCode');
      if (saved == null || saved.isEmpty) return;
      final voices = await _tts.voices();
      for (final v in voices) {
        if (v.name == saved && localeMatchesLanguage(v.locale, languageCode)) {
          await _tts.setVoice(v);
          return;
        }
      }
    } catch (_) {}
  }

  Future<AiReadAloudInfo> readAloudInfo(String languageCode) async {
    try {
      final tag = resolveSpeechLocale(languageCode, await _tts.languages());
      if (tag == null) {
        return const AiReadAloudInfo(supported: false, voices: []);
      }
      final voices = (await _tts.voices())
          .where((v) => localeMatchesLanguage(v.locale, languageCode))
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      final prefs = await SharedPreferences.getInstance();
      return AiReadAloudInfo(
        supported: true,
        voices: voices,
        selectedName: prefs.getString('$_voicePrefPrefix$languageCode'),
      );
    } catch (_) {
      return const AiReadAloudInfo(supported: false, voices: []);
    }
  }

  Future<void> selectVoice(String languageCode, AiTtsVoice? voice) async {
    final prefs = await SharedPreferences.getInstance();
    if (voice == null) {
      await prefs.remove('$_voicePrefPrefix$languageCode');
    } else {
      await prefs.setString('$_voicePrefPrefix$languageCode', voice.name);
    }
  }

  Future<void> previewVoice(String languageCode, AiTtsVoice? voice) async {
    await stopSpeaking();
    try {
      final tts = _tts;
      final tag = voice?.locale ??
          resolveSpeechLocale(languageCode, await tts.languages());
      if (tag == null) return;
      await tts.setLanguage(tag);
      if (voice != null) await tts.setVoice(voice);
      final generation = ++_speakGeneration;
      await tts.speak('Indo Estate');
      if (generation != _speakGeneration) return;
    } catch (_) {}
  }
}

final aiVoiceProvider =
    NotifierProvider.autoDispose<AiVoiceNotifier, AiVoiceState>(
  AiVoiceNotifier.new,
);
