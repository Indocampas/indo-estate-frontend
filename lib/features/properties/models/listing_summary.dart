// import 'package:latlong2/latlong.dart';
//
// import 'price_verdict.dart';
// import 'property_category.dart';
//
// class ListingSummary {
//   const ListingSummary({
//     required this.id,
//     required this.title,
//     required this.category,
//     required this.areaSqFt,
//     required this.askingPrice,
//     required this.locality,
//     required this.verified,
//     this.latitude = 0,
//     this.longitude = 0,
//     this.imageAsset,
//     this.imageUrls = const [],
//     this.boundaryPoints = const [],
//     this.description = '',
//     this.distanceKm,
//     this.marketPrice,
//     this.marketRatePerSqFt,
//     this.marketRangeLow,
//     this.marketRangeHigh,
//     this.marketComparables,
//     this.marketConfidence,
//   });
//
//   final List<LatLng> boundaryPoints;
//   final String id;
//   final String title;
//   final PropertyCategory category;
//   final double areaSqFt;
//   final int askingPrice;
//   final String locality;
//   final bool verified;
//
//   final double latitude;
//   final double longitude;
//
//   final String? imageAsset;
//
//   final List<String> imageUrls;
//
//   final String description;
//
//   final double? distanceKm;
//   final int? marketPrice;
//   final int? marketRatePerSqFt;
//   final int? marketRangeLow;
//   final int? marketRangeHigh;
//   final int? marketComparables;
//   final String? marketConfidence;
//
//   int get ratePerSqFt => areaSqFt > 0 ? (askingPrice / areaSqFt).round() : 0;
//
//   bool get hasMarketPrice => marketPrice != null && marketPrice! > 0;
//
//   double? get priceVsMarketPercent => priceGapPercent(askingPrice, marketPrice);
//
//   PriceVerdict get priceVerdict => verdictForGap(priceVsMarketPercent);
//
//   ListingSummary copyWith({
//     double? distanceKm,
//     List<LatLng>? boundaryPoints,
//   }) {
//     return ListingSummary(
//       id: id,
//       title: title,
//       category: category,
//       areaSqFt: areaSqFt,
//       askingPrice: askingPrice,
//       locality: locality,
//       verified: verified,
//       latitude: latitude,
//       longitude: longitude,
//       imageAsset: imageAsset,
//       imageUrls: imageUrls,
//       boundaryPoints: boundaryPoints ?? this.boundaryPoints,
//       description: description,
//       distanceKm: distanceKm ?? this.distanceKm,
//       marketPrice: marketPrice,
//       marketRatePerSqFt: marketRatePerSqFt,
//       marketRangeLow: marketRangeLow,
//       marketRangeHigh: marketRangeHigh,
//       marketComparables: marketComparables,
//       marketConfidence: marketConfidence,
//     );
//   }
// }

import 'package:indo_estate/core/utils/number_format.dart';
import 'package:latlong2/latlong.dart';

import 'listing_type.dart';
import 'price_verdict.dart';
import 'property_category.dart';

class ListingSummary {
  const ListingSummary({
    required this.id,
    required this.title,
    required this.category,
    required this.areaSqFt,
    required this.askingPrice,
    required this.locality,
    required this.verified,
    this.latitude = 0,
    this.longitude = 0,
    this.imageAsset,
    this.imageUrls = const [],
    this.boundaryPoints = const [],
    this.description = '',
    this.distanceKm,
    this.marketPrice,
    this.marketRatePerSqFt,
    this.marketRangeLow,
    this.marketRangeHigh,
    this.marketComparables,
    this.marketConfidence,
    this.listingType = ListingType.sale,
  });

  final ListingType listingType;
  final List<LatLng> boundaryPoints;
  final String id;
  final String title;
  final PropertyCategory category;
  final double areaSqFt;
  final int askingPrice;
  final String locality;
  final bool verified;

  final double latitude;
  final double longitude;

  final String? imageAsset;

  final List<String> imageUrls;

  final String description;

  final double? distanceKm;
  final int? marketPrice;
  final int? marketRatePerSqFt;
  final int? marketRangeLow;
  final int? marketRangeHigh;
  final int? marketComparables;
  final String? marketConfidence;

  bool get isRent => listingType.isRent;

  String get priceText => formatListingPriceShort(askingPrice, listingType);

  String get priceTextFull => isRent
      ? formatListingPrice(askingPrice, listingType)
      : formatRupees(askingPrice);

  int get ratePerSqFt => areaSqFt > 0 ? (askingPrice / areaSqFt).round() : 0;

  bool get hasMarketPrice => marketPrice != null && marketPrice! > 0;

  double? get priceVsMarketPercent => priceGapPercent(askingPrice, marketPrice);

  PriceVerdict get priceVerdict => verdictForGap(priceVsMarketPercent);

  ListingSummary copyWith({
    double? distanceKm,
    List<LatLng>? boundaryPoints,
  }) {
    return ListingSummary(
      id: id,
      title: title,
      category: category,
      areaSqFt: areaSqFt,
      askingPrice: askingPrice,
      locality: locality,
      verified: verified,
      latitude: latitude,
      longitude: longitude,
      imageAsset: imageAsset,
      imageUrls: imageUrls,
      boundaryPoints: boundaryPoints ?? this.boundaryPoints,
      description: description,
      distanceKm: distanceKm ?? this.distanceKm,
      marketPrice: marketPrice,
      marketRatePerSqFt: marketRatePerSqFt,
      marketRangeLow: marketRangeLow,
      marketRangeHigh: marketRangeHigh,
      marketComparables: marketComparables,
      marketConfidence: marketConfidence,
      listingType: listingType,
    );
  }
}
