import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _prefKey = 'ai_stt_language';

class AiSpeechLanguageNotifier extends StateNotifier<String?> {
  AiSpeechLanguageNotifier() : super(null) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    if (saved != null && saved.isNotEmpty && mounted) state = saved;
  }

  Future<void> set(String? code) async {
    state = code;
    final prefs = await SharedPreferences.getInstance();
    if (code == null) {
      await prefs.remove(_prefKey);
    } else {
      await prefs.setString(_prefKey, code);
    }
  }
}

final aiSpeechLanguageProvider =
    StateNotifierProvider<AiSpeechLanguageNotifier, String?>(
  (ref) => AiSpeechLanguageNotifier(),
);
