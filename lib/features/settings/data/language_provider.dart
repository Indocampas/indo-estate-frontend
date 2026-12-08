import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage {
  english('English', Locale('en')),
  tamil('தமிழ்', Locale('ta')),
  hindi('हिन्दी', Locale('hi'));

  const AppLanguage(this.label, this.locale);
  final String label;
  final Locale locale;
  static const storageKey = 'app_language';

  static AppLanguage fromCode(String? code) => AppLanguage.values.firstWhere(
    (item) => item.locale.languageCode == code,
    orElse: () => AppLanguage.english,
  );
}

class LanguageNotifier extends Notifier<AppLanguage> {
  bool _loading = false;
  bool _selected = false;

  @override
  AppLanguage build() {
    if (!_loading) { _loading = true; _load(); }
    return AppLanguage.english;
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!_selected) state = AppLanguage.fromCode(prefs.getString(AppLanguage.storageKey));
    } catch (_) {}
  }

  Future<void> select(AppLanguage language) async {
    _selected = true;
    state = language;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppLanguage.storageKey, language.locale.languageCode);
    } catch (_) {}
  }
}

final languageProvider = NotifierProvider<LanguageNotifier, AppLanguage>(
  LanguageNotifier.new,
);
