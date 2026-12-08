import 'package:indo_estate/core/network/api_client.dart';

class AiChatRemoteDataSource {
  AiChatRemoteDataSource(this._api);

  final ApiClient _api;

  static const Duration chatTimeout = Duration(seconds: 90);

  static const _base = '/api/v1/ai';

  Future<List<Map<String, dynamic>>> languages() =>
      _api.getListJson('$_base/languages');

  Future<Map<String, dynamic>> chat({
    required String message,
    String? sessionId,
    String? preferredLanguage,
  }) =>
      _api.postJson(
        '$_base/chat',
        {
          'message': message,
          if (sessionId != null && sessionId.isNotEmpty) 'sessionId': sessionId,
          if (preferredLanguage != null && preferredLanguage.isNotEmpty)
            'preferredLanguage': preferredLanguage,
        },
        timeout: chatTimeout,
      );

  Future<Map<String, dynamic>> createSession({
    String? title,
    String? preferredLanguage,
  }) =>
      _api.postJson('$_base/sessions', {
        if (title != null && title.isNotEmpty) 'title': title,
        if (preferredLanguage != null && preferredLanguage.isNotEmpty)
          'preferredLanguage': preferredLanguage,
      });

  Future<Map<String, dynamic>> sessions({int page = 0, int size = 20}) =>
      _api.getJson('$_base/sessions?page=$page&size=$size');

  Future<Map<String, dynamic>> messages(
    String sessionId, {
    int page = 0,
    int size = 30,
  }) =>
      _api.getJson(
        '$_base/sessions/${Uri.encodeComponent(sessionId)}/messages'
        '?page=$page&size=$size',
      );

  Future<void> deleteSession(String sessionId) =>
      _api.delete('$_base/sessions/${Uri.encodeComponent(sessionId)}');

  Future<Map<String, dynamic>> createTicket({
    required String subject,
    required String description,
    String? sessionId,
    bool shareConversation = true,
  }) =>
      _api.postJson('$_base/support', {
        'subject': subject,
        'description': description,
        if (sessionId != null && sessionId.isNotEmpty) 'sessionId': sessionId,
        'shareConversation': shareConversation,
      });

  Future<Map<String, dynamic>> myTickets({int page = 0, int size = 20}) =>
      _api.getJson('$_base/support?page=$page&size=$size');

  Future<Map<String, dynamic>> ticket(String ticketId) =>
      _api.getJson('$_base/support/${Uri.encodeComponent(ticketId)}');
}
