import '../ai_json.dart';

class AiLanguage {
  const AiLanguage({
    required this.code,
    required this.name,
    required this.nativeName,
  });

  final String code;
  final String name;
  final String nativeName;

  factory AiLanguage.fromJson(Map<String, dynamic> json) => AiLanguage(
        code: aiStr(json['code']),
        name: aiStr(json['name']),
        nativeName: aiStr(json['nativeName'], aiStr(json['name'])),
      );

  static const english =
      AiLanguage(code: 'en', name: 'English', nativeName: 'English');
}
