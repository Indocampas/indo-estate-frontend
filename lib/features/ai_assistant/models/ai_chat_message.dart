// import '../ai_action.dart';
// import '../ai_json.dart';
//
// enum AiMessageStatus { sent, sending, failed }
//
// class AiChatMessage {
//   const AiChatMessage({
//     required this.id,
//     required this.sessionId,
//     required this.sender,
//     required this.message,
//     required this.language,
//     required this.createdAt,
//     this.messageType = 'TEXT',
//     this.status = AiMessageStatus.sent,
//     this.actions = const [],
//     this.needsAdminSupport = false,
//     this.supportReason,
//   });
//
//   final String id;
//   final String? sessionId;
//   final String sender;
//   final String message;
//   final String language;
//   final String messageType;
//   final DateTime createdAt;
//
//   final AiMessageStatus status;
//   final List<AiAction> actions;
//   final bool needsAdminSupport;
//   final String? supportReason;
//
//   bool get isUser => sender == 'USER';
//
//   bool get isAssistant => !isUser;
//
//   factory AiChatMessage.fromJson(Map<String, dynamic> json) => AiChatMessage(
//         id: aiStr(json['id']),
//         sessionId: json['sessionId'] == null ? null : aiStr(json['sessionId']),
//         sender: aiStr(json['sender'], 'ASSISTANT').toUpperCase(),
//         message: aiStr(json['message']),
//         language: aiStr(json['language'], 'en'),
//         messageType: aiStr(json['messageType'], 'TEXT'),
//         createdAt: aiDate(json['createdAt']),
//       );
//
//   factory AiChatMessage.localUser({
//     required String text,
//     String? sessionId,
//     String language = 'en',
//   }) =>
//       AiChatMessage(
//         id: 'local-${DateTime.now().microsecondsSinceEpoch}',
//         sessionId: sessionId,
//         sender: 'USER',
//         message: text,
//         language: language,
//         createdAt: DateTime.now(),
//         status: AiMessageStatus.sending,
//       );
//
//   AiChatMessage copyWith({
//     String? sessionId,
//     AiMessageStatus? status,
//     List<AiAction>? actions,
//     bool? needsAdminSupport,
//     String? supportReason,
//   }) =>
//       AiChatMessage(
//         id: id,
//         sessionId: sessionId ?? this.sessionId,
//         sender: sender,
//         message: message,
//         language: language,
//         createdAt: createdAt,
//         messageType: messageType,
//         status: status ?? this.status,
//         actions: actions ?? this.actions,
//         needsAdminSupport: needsAdminSupport ?? this.needsAdminSupport,
//         supportReason: supportReason ?? this.supportReason,
//       );
// }
import '../ai_action.dart';
import '../ai_json.dart';
import 'ai_property_card.dart';

enum AiMessageStatus { sent, sending, failed }

class AiChatMessage {
  const AiChatMessage({
    required this.id,
    required this.sessionId,
    required this.sender,
    required this.message,
    required this.language,
    required this.createdAt,
    this.messageType = 'TEXT',
    this.status = AiMessageStatus.sent,
    this.actions = const [],
    this.needsAdminSupport = false,
    this.supportReason,
    this.properties = const [],
  });

  final String id;
  final String? sessionId;
  final String sender;
  final String message;
  final String language;
  final String messageType;
  final DateTime createdAt;

  final AiMessageStatus status;
  final List<AiAction> actions;
  final bool needsAdminSupport;
  final String? supportReason;
  final List<AiPropertyCard> properties;

  bool get isUser => sender == 'USER';

  bool get isAssistant => !isUser;

  factory AiChatMessage.fromJson(Map<String, dynamic> json) => AiChatMessage(
        id: aiStr(json['id']),
        sessionId: json['sessionId'] == null ? null : aiStr(json['sessionId']),
        sender: aiStr(json['sender'], 'ASSISTANT').toUpperCase(),
        message: aiStr(json['message']),
        language: aiStr(json['language'], 'en'),
        messageType: aiStr(json['messageType'], 'TEXT'),
        createdAt: aiDate(json['createdAt']),
        properties: AiPropertyCard.listFrom(json['properties']),
        actions: json['actions'] is List
            ? (json['actions'] as List)
                .whereType<Map>()
                .map((a) => AiAction.fromJson(Map<String, dynamic>.from(a)))
                .toList()
            : const [],
      );

  factory AiChatMessage.localUser({
    required String text,
    String? sessionId,
    String language = 'en',
  }) =>
      AiChatMessage(
        id: 'local-${DateTime.now().microsecondsSinceEpoch}',
        sessionId: sessionId,
        sender: 'USER',
        message: text,
        language: language,
        createdAt: DateTime.now(),
        status: AiMessageStatus.sending,
      );

  AiChatMessage copyWith({
    String? sessionId,
    AiMessageStatus? status,
    List<AiAction>? actions,
    bool? needsAdminSupport,
    String? supportReason,
    List<AiPropertyCard>? properties,
  }) =>
      AiChatMessage(
        id: id,
        sessionId: sessionId ?? this.sessionId,
        sender: sender,
        message: message,
        language: language,
        createdAt: createdAt,
        messageType: messageType,
        status: status ?? this.status,
        actions: actions ?? this.actions,
        needsAdminSupport: needsAdminSupport ?? this.needsAdminSupport,
        supportReason: supportReason ?? this.supportReason,
        properties: properties ?? this.properties,
      );
}
