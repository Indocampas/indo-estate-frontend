import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/auth/auth_provider.dart';
import '../../../core/network/api_client.dart';
import '../../authentication/data/auth_repository.dart' show apiClientProvider;
import '../../role_switcher/data/app_mode_provider.dart';
import '../../settings/data/language_provider.dart';

import '../data/ai_chat_remote_data_source.dart';
import '../data/ai_chat_repository.dart';
import '../models/ai_chat_message.dart';
import '../models/ai_chat_session.dart';
import '../models/ai_language.dart';
import '../models/ai_page.dart';
import '../models/ai_support_ticket.dart';

final aiRemoteDataSourceProvider = Provider<AiChatRemoteDataSource>(
  (ref) => AiChatRemoteDataSource(ref.watch(apiClientProvider)),
);

final aiChatRepositoryProvider = Provider<AiChatRepository>(
  (ref) => AiChatRepository(ref.watch(aiRemoteDataSourceProvider)),
);

final aiActiveModeProvider = Provider<AppMode>((ref) {
  final mode = ref.watch(appModeProvider);
  if (mode != null) return mode;
  return ref.watch(authProvider).role.toUpperCase() == 'SELLER'
      ? AppMode.seller
      : AppMode.buyer;
});

final aiLanguagesProvider = FutureProvider<List<AiLanguage>>((ref) async {
  try {
    return await ref.watch(aiChatRepositoryProvider).languages();
  } catch (_) {
    return [AiLanguage.english];
  }
});

class AiLanguagePreferenceNotifier extends Notifier<String> {
  static const storageKey = 'ai_preferred_language';
  bool _touched = false;

  @override
  String build() {
    _load();
    return ref.read(languageProvider).locale.languageCode;
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(storageKey) ??
          prefs.getString(AppLanguage.storageKey) ?? 'en';
      if (!_touched && saved != null && saved.isNotEmpty && saved != state) {
        state = saved;
      }
    } catch (_) {}
  }

  Future<void> select(String code) async {
    _touched = true;
    state = code;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(storageKey, code);
    } catch (_) {}
  }
}

final aiLanguagePreferenceProvider =
    NotifierProvider<AiLanguagePreferenceNotifier, String>(
  AiLanguagePreferenceNotifier.new,
);

class AiChatState {
  const AiChatState({
    this.messages = const [],
    this.sessionId,
    this.title,
    this.isSending = false,
    this.isLoadingHistory = false,
    this.isLoadingOlder = false,
    this.hasMoreOlder = false,
    this.nextOlderPage = 1,
    this.error,
    this.errorStatus,
    this.failedText,
  });

  final List<AiChatMessage> messages;
  final String? sessionId;
  final String? title;
  final bool isSending;
  final bool isLoadingHistory;
  final bool isLoadingOlder;
  final bool hasMoreOlder;
  final int nextOlderPage;
  final String? error;
  final int? errorStatus;
  final String? failedText;

  bool get isEmpty => messages.isEmpty;

  bool get needsLogin => errorStatus == 401;

  AiChatState copyWith({
    List<AiChatMessage>? messages,
    String? sessionId,
    String? title,
    bool? isSending,
    bool? isLoadingHistory,
    bool? isLoadingOlder,
    bool? hasMoreOlder,
    int? nextOlderPage,
    String? error,
    int? errorStatus,
    String? failedText,
    bool clearError = false,
  }) =>
      AiChatState(
        messages: messages ?? this.messages,
        sessionId: sessionId ?? this.sessionId,
        title: title ?? this.title,
        isSending: isSending ?? this.isSending,
        isLoadingHistory: isLoadingHistory ?? this.isLoadingHistory,
        isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
        hasMoreOlder: hasMoreOlder ?? this.hasMoreOlder,
        nextOlderPage: nextOlderPage ?? this.nextOlderPage,
        error: clearError ? null : (error ?? this.error),
        errorStatus: clearError ? null : (errorStatus ?? this.errorStatus),
        failedText: clearError ? null : (failedText ?? this.failedText),
      );
}

class AiChatNotifier extends Notifier<AiChatState> {
  @override
  AiChatState build() {
    ref.watch(authProvider.select((a) => a.email));
    ref.watch(aiActiveModeProvider);
    return const AiChatState();
  }

  AiChatRepository get _repo => ref.read(aiChatRepositoryProvider);

  String _friendly(Object error, {int? status}) {
    if (status == 401) {
      return 'Your session has expired. Please sign in again to use the assistant.';
    }
    if (error is ApiException) return error.message;
    return 'Something went wrong. Please try again.';
  }

  Future<void> send(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || state.isSending) return;

    final user = ref.read(authProvider).email;
    final language = ref.read(aiLanguagePreferenceProvider);
    final pending = AiChatMessage.localUser(
      text: text,
      sessionId: state.sessionId,
      language: language,
    );
    state = state.copyWith(
      messages: [...state.messages, pending],
      isSending: true,
      clearError: true,
    );

    try {
      final reply = await _repo.sendMessage(
        message: text,
        sessionId: state.sessionId,
        preferredLanguage: language,
      );
      if (ref.read(authProvider).email != user) return;
      state = state.copyWith(
        messages: [
          for (final m in state.messages)
            if (m.id == pending.id)
              m.copyWith(
                  status: AiMessageStatus.sent, sessionId: reply.sessionId)
            else
              m,
          reply.message,
        ],
        sessionId: reply.sessionId,
        title: reply.title,
        isSending: false,
      );
      ref.invalidate(aiSessionsProvider);
    } catch (e) {
      if (ref.read(authProvider).email != user) return;
      final status = e is ApiException ? e.statusCode : null;
      state = state.copyWith(
        messages: [
          for (final m in state.messages)
            if (m.id == pending.id)
              m.copyWith(status: AiMessageStatus.failed)
            else
              m,
        ],
        isSending: false,
        error: _friendly(e, status: status),
        errorStatus: status ?? 0,
        failedText: text,
      );
    }
  }

  Future<void> retry() async {
    final text = state.failedText;
    if (text == null || state.isSending) return;
    final remaining = List<AiChatMessage>.of(state.messages);
    for (var i = remaining.length - 1; i >= 0; i--) {
      if (remaining[i].status == AiMessageStatus.failed) {
        remaining.removeAt(i);
        break;
      }
    }
    state = state.copyWith(messages: remaining, clearError: true);
    await send(text);
  }

  void clearError() => state = state.copyWith(clearError: true);

  void newConversation() => state = const AiChatState();

  void markSupportHandled(String messageId) {
    state = state.copyWith(messages: [
      for (final m in state.messages)
        if (m.id == messageId) m.copyWith(needsAdminSupport: false) else m,
    ]);
  }

  Future<void> openSession(AiChatSession session) async {
    final user = ref.read(authProvider).email;
    state = AiChatState(
      sessionId: session.id,
      title: session.title,
      isLoadingHistory: true,
    );
    try {
      final page = await _repo.messages(session.id);
      if (ref.read(authProvider).email != user) return;
      state = AiChatState(
        sessionId: session.id,
        title: session.title,
        messages: page.items,
        hasMoreOlder: page.hasNext,
        nextOlderPage: 1,
      );
    } catch (e) {
      if (ref.read(authProvider).email != user) return;
      final status = e is ApiException ? e.statusCode : null;
      state = AiChatState(
        sessionId: session.id,
        title: session.title,
        error: _friendly(e, status: status),
        errorStatus: status ?? 0,
      );
    }
  }

  Future<void> loadOlder() async {
    final id = state.sessionId;
    if (id == null || !state.hasMoreOlder || state.isLoadingOlder) return;
    state = state.copyWith(isLoadingOlder: true);
    try {
      final page = await _repo.messages(id, page: state.nextOlderPage);
      if (state.sessionId != id) return;
      state = state.copyWith(
        messages: [...page.items, ...state.messages],
        hasMoreOlder: page.hasNext,
        nextOlderPage: state.nextOlderPage + 1,
        isLoadingOlder: false,
      );
    } catch (e) {
      if (state.sessionId != id) return;
      state = state.copyWith(
        isLoadingOlder: false,
        error: _friendly(e, status: e is ApiException ? e.statusCode : null),
      );
    }
  }

  Future<void> deleteSession(String sessionId) async {
    await _repo.deleteSession(sessionId);
    if (state.sessionId == sessionId) newConversation();
    ref.invalidate(aiSessionsProvider);
  }
}

final aiChatProvider =
    NotifierProvider<AiChatNotifier, AiChatState>(AiChatNotifier.new);

final aiSessionsProvider =
    FutureProvider.autoDispose<AiPage<AiChatSession>>((ref) {
  ref.watch(authProvider.select((a) => a.email));
  return ref.watch(aiChatRepositoryProvider).sessions(page: 0, size: 50);
});

final aiMyTicketsProvider =
    FutureProvider.autoDispose<AiPage<AiSupportTicket>>((ref) {
  ref.watch(authProvider.select((a) => a.email));
  return ref.watch(aiChatRepositoryProvider).myTickets(page: 0, size: 50);
});
