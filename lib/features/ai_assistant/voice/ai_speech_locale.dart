const Map<String, List<String>> aiSpeechPreferredRegions = {
  'en': ['en-IN', 'en-US', 'en-GB'],
  'ta': ['ta-IN'],
  'hi': ['hi-IN'],
  'te': ['te-IN'],
  'ml': ['ml-IN'],
  'kn': ['kn-IN'],
  'bn': ['bn-IN', 'bn-BD'],
  'mr': ['mr-IN'],
  'gu': ['gu-IN'],
  'pa': ['pa-IN'],
  'or': ['or-IN', 'od-IN'],
  'ur': ['ur-IN', 'ur-PK'],
};

const Map<String, String> aiSpeechLanguageAliases = {'or': 'od'};

String normalizeLocaleTag(String id) =>
    id.trim().replaceAll('_', '-').toLowerCase();

String _languagePart(String id) => normalizeLocaleTag(id).split('-').first;

bool localeMatchesLanguage(String localeId, String languageCode) {
  final lang = languageCode.toLowerCase();
  final part = _languagePart(localeId);
  return part == lang || part == aiSpeechLanguageAliases[lang];
}

String? resolveSpeechLocale(
  String languageCode,
  Iterable<String> available, {
  Map<String, List<String>> preferred = aiSpeechPreferredRegions,
}) {
  final byNormalized = <String, String>{
    for (final a in available) normalizeLocaleTag(a): a,
  };
  for (final tag in preferred[languageCode.toLowerCase()] ?? const <String>[]) {
    final hit = byNormalized[normalizeLocaleTag(tag)];
    if (hit != null) return hit;
  }
  for (final entry in byNormalized.entries) {
    if (localeMatchesLanguage(entry.key, languageCode)) return entry.value;
  }
  return null;
}
