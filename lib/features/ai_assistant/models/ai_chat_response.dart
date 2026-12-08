// import '../ai_action.dart';
// import 'ai_chat_message.dart';
// import '../ai_json.dart';
//
// class AiChatResponse {
//   const AiChatResponse({
//     required this.sessionId,
//     required this.title,
//     required this.message,
//     required this.language,
//     required this.needsAdminSupport,
//     this.supportReason,
//     this.actions = const [],
//   });
//
//   final String sessionId;
//   final String title;
//   final AiChatMessage message;
//   final String language;
//   final bool needsAdminSupport;
//   final String? supportReason;
//   final List<AiAction> actions;
//
//   factory AiChatResponse.fromJson(Map<String, dynamic> json) {
//     final actions = (json['actions'] is List)
//         ? (json['actions'] as List)
//             .whereType<Map>()
//             .map((a) => AiAction.fromJson(Map<String, dynamic>.from(a)))
//             .toList()
//         : <AiAction>[];
//     final needs = aiBool(json['needsAdminSupport']);
//     final reason =
//         json['supportReason'] == null ? null : aiStr(json['supportReason']);
//     final base = AiChatMessage.fromJson(aiMap(json['message']));
//     return AiChatResponse(
//       sessionId: aiStr(json['sessionId']),
//       title: aiStr(json['title'], 'New conversation'),
//       language: aiStr(json['language'], 'en'),
//       needsAdminSupport: needs,
//       supportReason: reason,
//       actions: actions,
//       message: base.copyWith(
//         actions: actions,
//         needsAdminSupport: needs,
//         supportReason: reason,
//       ),
//     );
//   }
// }
import '../ai_action.dart';
import 'ai_chat_message.dart';
import 'ai_property_card.dart';
import '../ai_json.dart';

class AiChatResponse {
  const AiChatResponse({
    required this.sessionId,
    required this.title,
    required this.message,
    required this.language,
    required this.needsAdminSupport,
    this.supportReason,
    this.actions = const [],
  });

  final String sessionId;
  final String title;
  final AiChatMessage message;
  final String language;
  final bool needsAdminSupport;
  final String? supportReason;
  final List<AiAction> actions;

  factory AiChatResponse.fromJson(Map<String, dynamic> json) {
    final actions = (json['actions'] is List)
        ? (json['actions'] as List)
        .whereType<Map>()
        .map((a) => AiAction.fromJson(Map<String, dynamic>.from(a)))
        .toList()
        : <AiAction>[];
    final needs = aiBool(json['needsAdminSupport']);
    final reason =
    json['supportReason'] == null ? null : aiStr(json['supportReason']);
    final base = AiChatMessage.fromJson(aiMap(json['message']));
    final cards = AiPropertyCard.listFrom(json['properties']);
    return AiChatResponse(
      sessionId: aiStr(json['sessionId']),
      title: aiStr(json['title'], 'New conversation'),
      language: aiStr(json['language'], 'en'),
      needsAdminSupport: needs,
      supportReason: reason,
      actions: actions,
      message: base.copyWith(
        actions: actions.isNotEmpty ? actions : base.actions,
        properties: cards.isNotEmpty ? cards : base.properties,
        needsAdminSupport: needs,
        supportReason: reason,
      ),
    );
  }
}

