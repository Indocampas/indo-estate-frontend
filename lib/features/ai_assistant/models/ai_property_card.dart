// import '../ai_json.dart';
//
// class AiPropertyCard {
//   const AiPropertyCard({
//     required this.id,
//     required this.title,
//     required this.category,
//     required this.locality,
//     required this.areaSqFt,
//     required this.askingPrice,
//     this.imageUrl,
//     this.imageCount = 0,
//     this.latitude,
//     this.longitude,
//     this.verified = false,
//     this.distanceKm,
//     this.aiEstimatedMarketValue,
//   });
//
//   final String id;
//   final String title;
//   final String category;
//   final String locality;
//   final double areaSqFt;
//   final int askingPrice;
//   final String? imageUrl;
//   final int imageCount;
//   final double? latitude;
//   final double? longitude;
//   final bool verified;
//   final double? distanceKm;
//   final int? aiEstimatedMarketValue;
//
//   bool get hasLocation => latitude != null && longitude != null;
//
//   factory AiPropertyCard.fromJson(Map<String, dynamic> json) {
//     double? d(Object? v) => v is num ? v.toDouble() : null;
//     int? i(Object? v) => v is num ? v.toInt() : null;
//     final image = json['imageUrl'];
//     return AiPropertyCard(
//       id: aiStr(json['id']),
//       title: aiStr(json['title'], 'Property'),
//       category: aiStr(json['category']),
//       locality: aiStr(json['locality']),
//       areaSqFt: d(json['areaSqFt']) ?? 0,
//       askingPrice: i(json['askingPrice']) ?? 0,
//       imageUrl: image is String && image.trim().isNotEmpty ? image : null,
//       imageCount: i(json['imageCount']) ?? 0,
//       latitude: d(json['latitude']),
//       longitude: d(json['longitude']),
//       verified: aiBool(json['verified']),
//       distanceKm: d(json['distanceKm']),
//       aiEstimatedMarketValue: i(json['aiEstimatedMarketValue']),
//     );
//   }
//
//   static List<AiPropertyCard> listFrom(Object? raw) => raw is List
//       ? raw
//           .whereType<Map>()
//           .map((m) => AiPropertyCard.fromJson(Map<String, dynamic>.from(m)))
//           .where((c) => c.id.isNotEmpty)
//           .toList()
//       : <AiPropertyCard>[];
// }

import '../ai_json.dart';

class AiPropertyCard {
  const AiPropertyCard({
    required this.id,
    required this.title,
    required this.category,
    required this.locality,
    required this.areaSqFt,
    required this.askingPrice,
    this.imageUrl,
    this.imageCount = 0,
    this.latitude,
    this.longitude,
    this.verified = false,
    this.distanceKm,
    this.aiEstimatedMarketValue,
    this.listingType = 'SALE',
  });

  final String listingType;

  bool get isRent => listingType == 'RENT';

  final String id;
  final String title;
  final String category;
  final String locality;
  final double areaSqFt;
  final int askingPrice;
  final String? imageUrl;
  final int imageCount;
  final double? latitude;
  final double? longitude;
  final bool verified;
  final double? distanceKm;
  final int? aiEstimatedMarketValue;

  bool get hasLocation => latitude != null && longitude != null;

  factory AiPropertyCard.fromJson(Map<String, dynamic> json) {
    double? d(Object? v) => v is num ? v.toDouble() : null;
    int? i(Object? v) => v is num ? v.toInt() : null;
    final image = json['imageUrl'];
    return AiPropertyCard(
      id: aiStr(json['id']),
      title: aiStr(json['title'], 'Property'),
      category: aiStr(json['category']),
      locality: aiStr(json['locality']),
      areaSqFt: d(json['areaSqFt']) ?? 0,
      askingPrice: i(json['askingPrice']) ?? 0,
      imageUrl: image is String && image.trim().isNotEmpty ? image : null,
      imageCount: i(json['imageCount']) ?? 0,
      latitude: d(json['latitude']),
      longitude: d(json['longitude']),
      verified: aiBool(json['verified']),
      distanceKm: d(json['distanceKm']),
      aiEstimatedMarketValue: i(json['aiEstimatedMarketValue']),
      listingType: aiStr(json['listingType'], 'SALE').toUpperCase(),
    );
  }

  static List<AiPropertyCard> listFrom(Object? raw) => raw is List
      ? raw
          .whereType<Map>()
          .map((m) => AiPropertyCard.fromJson(Map<String, dynamic>.from(m)))
          .where((c) => c.id.isNotEmpty)
          .toList()
      : <AiPropertyCard>[];
}
