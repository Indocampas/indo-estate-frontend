import 'ai_json.dart';

class AiAction {
  const AiAction({required this.type, this.propertyId, this.propertyTitle});

  final String type;
  final String? propertyId;
  final String? propertyTitle;

  factory AiAction.fromJson(Map<String, dynamic> json) => AiAction(
        type: aiStr(json['type']).toUpperCase(),
        propertyId:
            json['propertyId'] == null ? null : aiStr(json['propertyId']),
        propertyTitle:
            json['propertyTitle'] == null ? null : aiStr(json['propertyTitle']),
      );
}
