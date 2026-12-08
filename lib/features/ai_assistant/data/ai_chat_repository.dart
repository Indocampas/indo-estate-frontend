import 'package:indo_estate/features/ai_assistant/data/ai_chat_remote_data_source.dart';
import 'package:indo_estate/features/ai_assistant/models/ai_chat_message.dart';
import 'package:indo_estate/features/ai_assistant/models/ai_chat_response.dart';
import 'package:indo_estate/features/ai_assistant/models/ai_chat_session.dart';
import 'package:indo_estate/features/ai_assistant/models/ai_language.dart';
import 'package:indo_estate/features/ai_assistant/models/ai_page.dart';
import 'package:indo_estate/features/ai_assistant/models/ai_support_ticket.dart';

class AiChatRepository {
  AiChatRepository(this._remote);

  final AiChatRemoteDataSource _remote;

  Future<List<AiLanguage>> languages() async {
    final raw = await _remote.languages();
    final list = raw.map(AiLanguage.fromJson).where((l) => l.code.isNotEmpty);
    final result = list.toList();
    return result.isEmpty ? [AiLanguage.english] : result;
  }

  Future<AiChatResponse> sendMessage({
    required String message,
    String? sessionId,
    String? preferredLanguage,
  }) async {
    final json = await _remote.chat(
      message: message,
      sessionId: sessionId,
      preferredLanguage: preferredLanguage,
    );
    return AiChatResponse.fromJson(json);
  }

  Future<AiChatSession> createSession({
    String? title,
    String? preferredLanguage,
  }) async =>
      AiChatSession.fromJson(await _remote.createSession(
        title: title,
        preferredLanguage: preferredLanguage,
      ));

  Future<AiPage<AiChatSession>> sessions({int page = 0, int size = 20}) async =>
      AiPage.fromJson(
        await _remote.sessions(page: page, size: size),
        AiChatSession.fromJson,
      );

  Future<AiPage<AiChatMessage>> messages(
    String sessionId, {
    int page = 0,
    int size = 30,
  }) async {
    final result = AiPage.fromJson(
      await _remote.messages(sessionId, page: page, size: size),
      AiChatMessage.fromJson,
    );
    return result.withItems(result.items.reversed.toList());
  }

  Future<void> deleteSession(String sessionId) =>
      _remote.deleteSession(sessionId);

  Future<AiSupportTicket> createTicket({
    required String subject,
    required String description,
    String? sessionId,
    bool shareConversation = true,
  }) async =>
      AiSupportTicket.fromJson(await _remote.createTicket(
        subject: subject,
        description: description,
        sessionId: sessionId,
        shareConversation: shareConversation,
      ));

  Future<AiPage<AiSupportTicket>> myTickets(
          {int page = 0, int size = 20}) async =>
      AiPage.fromJson(
        await _remote.myTickets(page: page, size: size),
        AiSupportTicket.fromJson,
      );

  Future<AiSupportTicket> ticket(String ticketId) async =>
      AiSupportTicket.fromJson(await _remote.ticket(ticketId));
}
