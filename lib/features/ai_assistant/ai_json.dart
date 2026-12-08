String aiStr(Object? v, [String fallback = '']) =>
    v is String ? v : (v == null ? fallback : v.toString());

int aiInt(Object? v, [int fallback = 0]) => v is num ? v.toInt() : fallback;

bool aiBool(Object? v) => v == true;

DateTime aiDate(Object? v) {
  if (v is String) {
    final parsed = DateTime.tryParse(v);
    if (parsed != null) return parsed.toLocal();
  }
  if (v is num) {
    return DateTime.fromMillisecondsSinceEpoch((v * 1000).round()).toLocal();
  }
  return DateTime.now();
}

Map<String, dynamic> aiMap(Object? v) =>
    v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};
