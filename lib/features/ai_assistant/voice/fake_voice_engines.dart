import 'dart:async';

import 'package:indo_estate/features/ai_assistant/voice/ai_voice_engine.dart';

class FakeStt implements AiSttEngine {
  bool initResult = true;
  bool permission = true;

  @override
  Future<bool> get hasPermission async => permission;
  List<String> locales = ['en_US', 'ta_IN'];

  void Function(String)? errorCb;
  void Function(String)? statusCb;
  void Function(String, bool, double)? resultCb;
  String? listenedLocale;
  bool cancelled = false;
  bool stopped = false;

  @override
  Future<bool> initialize({
    required void Function(String errorCode) onError,
    required void Function(String status) onStatus,
  }) async {
    errorCb = onError;
    statusCb = onStatus;
    return initResult;
  }

  @override
  Future<List<String>> localeIds() async => locales;

  @override
  Future<void> listen({
    required String localeId,
    required void Function(String words, bool isFinal, double confidence)
        onResult,
  }) async {
    listenedLocale = localeId;
    resultCb = onResult;
  }

  @override
  Future<void> stop() async => stopped = true;

  @override
  Future<void> cancel() async => cancelled = true;
}

class FakeTts implements AiTtsEngine {
  @override
  void Function(String message)? onError;

  List<String> langs = ['en_IN', 'ta_IN'];
  List<AiTtsVoice> voiceList = const [
    AiTtsVoice(name: 'ta-in-x-tae-network', locale: 'ta-IN'),
    AiTtsVoice(name: 'en-in-x-ene-local', locale: 'en-IN'),
  ];
  final List<String> spoken = [];
  String? lastLanguage;
  AiTtsVoice? lastVoice;
  bool stopCalled = false;

  Completer<void>? gate;

  @override
  Future<List<String>> languages() async => langs;

  @override
  Future<List<AiTtsVoice>> voices() async => voiceList;

  @override
  Future<void> setLanguage(String localeTag) async => lastLanguage = localeTag;

  @override
  Future<void> setVoice(AiTtsVoice voice) async => lastVoice = voice;

  @override
  Future<void> speak(String text) async {
    spoken.add(text);
    if (gate != null) await gate!.future;
  }

  @override
  Future<void> stop() async => stopCalled = true;
}
