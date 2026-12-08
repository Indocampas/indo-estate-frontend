import '../ai_json.dart';

class AiChatSession {
  const AiChatSession({
    required this.id,
    required this.title,
    required this.activeMode,
    required this.preferredLanguage,
    required this.status,
    required this.messageCount,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String activeMode;
  final String preferredLanguage;
  final String status;
  final int messageCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory AiChatSession.fromJson(Map<String, dynamic> json) => AiChatSession(
        id: aiStr(json['id']),
        title: aiStr(json['title'], 'New conversation'),
        activeMode: aiStr(json['activeMode']).toUpperCase(),
        preferredLanguage: aiStr(json['preferredLanguage'], 'en'),
        status: aiStr(json['status'], 'ACTIVE'),
        messageCount: aiInt(json['messageCount']),
        createdAt: aiDate(json['createdAt']),
        updatedAt: aiDate(json['updatedAt']),
      );
}
