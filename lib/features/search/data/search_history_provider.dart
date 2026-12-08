import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SearchHistoryNotifier extends Notifier<List<String>> {
  static const _key = 'indo_estate_recent_searches';
  static const _max = 8;

  @override
  List<String> build() {
    Future.microtask(_load);
    return const <String>[];
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      state = prefs.getStringList(_key) ?? const <String>[];
    } catch (_) {}
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_key, state);
    } catch (_) {}
  }

  Future<void> add(String term) async {
    final t = term.trim();
    if (t.length < 2) return;
    final next = [
      t,
      ...state.where((e) => e.toLowerCase() != t.toLowerCase()),
    ].take(_max).toList(growable: false);
    state = next;
    await _save();
  }

  Future<void> remove(String term) async {
    state = state.where((e) => e != term).toList(growable: false);
    await _save();
  }

  Future<void> clear() async {
    state = const <String>[];
    await _save();
  }
}

final searchHistoryProvider =
    NotifierProvider<SearchHistoryNotifier, List<String>>(
        SearchHistoryNotifier.new);
