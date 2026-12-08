import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

abstract class AiSttEngine {
  Future<bool> initialize({
    required void Function(String errorCode) onError,
    required void Function(String status) onStatus,
  });

  Future<bool> get hasPermission;

  Future<List<String>> localeIds();

  Future<void> listen({
    required String localeId,
    required void Function(String words, bool isFinal, double confidence)
        onResult,
  });

  Future<void> stop();

  Future<void> cancel();
}

class AiTtsVoice {
  const AiTtsVoice({required this.name, required this.locale});

  final String name;
  final String locale;
}

abstract class AiTtsEngine {
  set onError(void Function(String message)? handler);

  Future<List<String>> languages();

  Future<List<AiTtsVoice>> voices();

  Future<void> setLanguage(String localeTag);

  Future<void> setVoice(AiTtsVoice voice);

  Future<void> speak(String text);

  Future<void> stop();
}

class PluginSttEngine implements AiSttEngine {
  final SpeechToText _stt = SpeechToText();

  @override
  Future<bool> initialize({
    required void Function(String errorCode) onError,
    required void Function(String status) onStatus,
  }) =>
      _stt.initialize(
        onError: (e) => onError(e.errorMsg),
        onStatus: onStatus,
      );

  @override
  Future<bool> get hasPermission async {
    final dynamic value = _stt.hasPermission;
    if (value is Future) return (await value) == true;
    return value == true;
  }

  @override
  Future<List<String>> localeIds() async =>
      (await _stt.locales()).map((l) => l.localeId).toList();

  @override
  Future<void> listen({
    required String localeId,
    required void Function(String words, bool isFinal, double confidence)
        onResult,
  }) =>
      _stt.listen(
        onResult: (r) => onResult(
          r.recognizedWords,
          r.finalResult,
          r.hasConfidenceRating ? r.confidence : -1,
        ),
        localeId: localeId,
        listenFor: const Duration(seconds: 60),
        pauseFor: const Duration(seconds: 4),
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.dictation,
        ),
      );

  @override
  Future<void> stop() => _stt.stop();

  @override
  Future<void> cancel() => _stt.cancel();
}

class PluginTtsEngine implements AiTtsEngine {
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;
  void Function(String message)? _onError;

  @override
  set onError(void Function(String message)? handler) => _onError = handler;

  Future<void> _ensureReady() async {
    if (_ready) return;
    _ready = true;
    _tts.setErrorHandler((message) => _onError?.call(message.toString()));
    await _tts.awaitSpeakCompletion(true);
    await _tts.setSpeechRate(0.45);
  }

  @override
  Future<List<String>> languages() async {
    await _ensureReady();
    final result = await _tts.getLanguages;
    return result is List ? result.map((e) => e.toString()).toList() : [];
  }

  @override
  Future<List<AiTtsVoice>> voices() async {
    await _ensureReady();
    final result = await _tts.getVoices;
    if (result is! List) return [];
    return [
      for (final v in result)
        if (v is Map && v['name'] != null && v['locale'] != null)
          AiTtsVoice(
              name: v['name'].toString(), locale: v['locale'].toString()),
    ];
  }

  @override
  Future<void> setLanguage(String localeTag) async {
    await _ensureReady();
    await _tts.setLanguage(localeTag);
  }

  @override
  Future<void> setVoice(AiTtsVoice voice) async {
    await _ensureReady();
    await _tts.setVoice({'name': voice.name, 'locale': voice.locale});
  }

  @override
  Future<void> speak(String text) async {
    await _ensureReady();
    await _tts.speak(text);
  }

  @override
  Future<void> stop() async {
    await _ensureReady();
    await _tts.stop();
  }
}

final aiSttEngineProvider = Provider<AiSttEngine>((ref) => PluginSttEngine());
final aiTtsEngineProvider = Provider<AiTtsEngine>((ref) => PluginTtsEngine());
