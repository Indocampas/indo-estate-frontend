import '../ai_json.dart';

class AiPage<T> {
  const AiPage({
    required this.items,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.hasNext,
  });

  final List<T> items;
  final int page;
  final int size;
  final int totalElements;
  final bool hasNext;

  factory AiPage.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) mapper,
  ) {
    final raw = json['items'];
    return AiPage<T>(
      items: raw is List
          ? raw
              .whereType<Map>()
              .map((m) => mapper(Map<String, dynamic>.from(m)))
              .toList()
          : <T>[],
      page: aiInt(json['page']),
      size: aiInt(json['size']),
      totalElements: aiInt(json['totalElements']),
      hasNext: aiBool(json['hasNext']),
    );
  }

  AiPage<T> withItems(List<T> newItems) => AiPage<T>(
        items: newItems,
        page: page,
        size: size,
        totalElements: totalElements,
        hasNext: hasNext,
      );
}
