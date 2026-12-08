// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:indo_estate/features/authentication/data/auth_repository.dart';
//
// import 'property_draft_provider.dart';
//
// import '../../../core/network/api_client.dart';
// import '../models/listing_summary.dart';
// import '../models/property_category.dart';
// import '../models/seller_listing.dart';
// import 'package:latlong2/latlong.dart';
//
// class PropertyApiRepository {
//   PropertyApiRepository(this._api);
//
//   final ApiClient _api;
//
//   Future<List<ListingSummary>> fetchPublicListings() async {
//     final rows = await _api.getListJson('/api/v1/properties');
//     return rows.map(_toListing).toList(growable: false);
//   }
//
//   Future<List<ListingSummary>> fetchNearbyListings({
//     required double latitude,
//     required double longitude,
//     double radiusKm = 25,
//   }) async {
//     final query = Uri(queryParameters: {
//       'latitude': latitude.toStringAsFixed(7),
//       'longitude': longitude.toStringAsFixed(7),
//       'radiusKm': radiusKm.toString(),
//     }).query;
//     final rows = await _api.getListJson('/api/v1/properties/nearby?$query');
//     return rows.map(_toListing).toList(growable: false);
//   }
//
//   Future<Map<String, dynamic>> publishListing({
//     required String title,
//     required String category,
//     required String description,
//     required String locality,
//     required double areaSqFt,
//     required int askingPrice,
//     required double latitude,
//     required double longitude,
//     required List<CapturedPhoto> photos,
//     required List<LatLng> boundaryPoints,
//   }) async {
//     final imageUrls = <String>[];
//     for (final photo in photos) {
//       final uploaded = await _api.uploadFile(
//         '/api/v1/files',
//         bytes: photo.bytes,
//         fileName: photo.name,
//       );
//       final url = uploaded['url']?.toString();
//       if (url == null || url.isEmpty) {
//         throw StateError('The server did not return a saved photo URL.');
//       }
//       imageUrls.add(url);
//     }
//
//     return _api.postJson('/api/v1/properties', {
//       'title': title.trim(),
//       'category': category,
//       'description': description.trim(),
//       'locality': locality.trim(),
//       'areaSqFt': areaSqFt,
//       'askingPrice': askingPrice,
//       'latitude': latitude,
//       'longitude': longitude,
//       'imageUrls': imageUrls,
//       'boundaryPoints': boundaryPoints
//           .map((point) => {
//                 'latitude': point.latitude,
//                 'longitude': point.longitude,
//               })
//           .toList(),
//     });
//   }
//
//   Future<List<ListingSummary>> fetchMyListings() async {
//     final rows = await _api.getListJson('/api/v1/properties/mine');
//     return rows.map(_toListing).toList(growable: false);
//   }
//
//   Future<List<SellerListing>> fetchMySellerListings() async {
//     final rows = await _api.getListJson('/api/v1/properties/mine');
//     return rows.map((json) {
//       final categoryName = (json['category'] ?? '').toString();
//       final category = PropertyCategory.values.firstWhere(
//           (item) => item.name.toLowerCase() == categoryName.toLowerCase(),
//           orElse: () => PropertyCategory.residentialPlots);
//       final raw = (json['status'] ?? 'DRAFT').toString().toUpperCase();
//       final status = switch (raw) {
//         'PENDING_VERIFICATION' => ListingStatus.underReview,
//         'NEEDS_INFORMATION' => ListingStatus.additionalInfoRequired,
//         'REJECTED' => ListingStatus.rejected,
//         'VERIFIED' => ListingStatus.verified,
//         'PUBLISHED' => ListingStatus.published,
//         _ => ListingStatus.draft,
//       };
//       final urls = json['imageUrls'];
//       final images = urls is List
//           ? urls.map((e) => e.toString()).toList(growable: false)
//           : const <String>[];
//       final remarks = (json['adminRemarks'] ?? '').toString().trim();
//       return SellerListing(
//         id: (json['id'] ?? '').toString(),
//         title: (json['title'] ?? 'Property').toString(),
//         category: category,
//         status: status,
//         askingPrice: (json['askingPrice'] as num?)?.toInt(),
//         imageAsset: images.isNotEmpty ? images.first : null,
//         imageUrls: images,
//         description: (json['description'] ?? '').toString(),
//         locality: (json['locality'] ?? '').toString(),
//         areaSqFt: (json['areaSqFt'] as num?)?.toDouble() ?? 0,
//         latitude: (json['latitude'] as num?)?.toDouble(),
//         longitude: (json['longitude'] as num?)?.toDouble(),
//         adminRemarks: remarks.isEmpty ? null : remarks,
//         views: (json['views'] as num?)?.toInt() ?? 0,
//         marketPrice: (json['marketPrice'] as num?)?.toInt(),
//         marketRatePerSqFt: (json['marketRatePerSqFt'] as num?)?.toInt(),
//         marketRangeLow: (json['marketRangeLow'] as num?)?.toInt(),
//         marketRangeHigh: (json['marketRangeHigh'] as num?)?.toInt(),
//         marketComparables: (json['marketComparables'] as num?)?.toInt(),
//         marketConfidence: json['marketConfidence']?.toString(),
//       );
//     }).toList(growable: false);
//   }
//
//   Future<ListingSummary> fetchProperty(String id) async {
//     final row =
//         await _api.getJson('/api/v1/properties/${Uri.encodeComponent(id)}');
//     return _toListing(row);
//   }
//
//   Future<Map<String, dynamic>> createProperty(Map<String, dynamic> payload) =>
//       _api.postJson('/api/v1/properties', payload);
//
//   Future<Map<String, dynamic>> updateProperty(
//           String id, Map<String, dynamic> payload) =>
//       _api.putJson('/api/v1/properties/${Uri.encodeComponent(id)}', payload);
//
//   Future<void> deleteProperty(String id) =>
//       _api.delete('/api/v1/properties/${Uri.encodeComponent(id)}');
//
//   ListingSummary _toListing(Map<String, dynamic> json) {
//     final categoryName = (json['category'] ?? '').toString();
//
//     final category = PropertyCategory.values.firstWhere(
//       (item) => item.name.toLowerCase() == categoryName.toLowerCase(),
//       orElse: () => PropertyCategory.residentialPlots,
//     );
//
//     final status = (json['status'] ?? '').toString().toUpperCase();
//
//     final rawImages = json['imageUrls'];
//
//     final images = rawImages is List
//         ? rawImages
//             .map((image) => image.toString().trim())
//             .where((image) => image.isNotEmpty)
//             .toList(growable: false)
//         : const <String>[];
//     final rawBoundary = json['boundaryPoints'];
//
//     final boundaryPoints = rawBoundary is List
//         ? rawBoundary
//             .whereType<Map>()
//             .where((point) =>
//                 point['latitude'] is num && point['longitude'] is num)
//             .map((point) => LatLng(
//                   (point['latitude'] as num).toDouble(),
//                   (point['longitude'] as num).toDouble(),
//                 ))
//             .where((point) =>
//                 point.latitude >= -90 &&
//                 point.latitude <= 90 &&
//                 point.longitude >= -180 &&
//                 point.longitude <= 180)
//             .toList(growable: false)
//         : const <LatLng>[];
//
//     return ListingSummary(
//       id: (json['id'] ?? '').toString(),
//       title: (json['title'] ?? 'Property').toString(),
//       category: category,
//       areaSqFt: (json['areaSqFt'] as num?)?.toDouble() ?? 0,
//       askingPrice: (json['askingPrice'] as num?)?.toInt() ?? 0,
//       locality: (json['locality'] ?? '').toString(),
//       verified: status == 'VERIFIED' || status == 'PUBLISHED',
//       latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
//       longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
//       imageAsset: images.isNotEmpty ? images.first : null,
//       imageUrls: images,
//       description: (json['description'] ?? '').toString(),
//       boundaryPoints: boundaryPoints,
//       marketPrice: (json['marketPrice'] as num?)?.toInt(),
//       marketRatePerSqFt: (json['marketRatePerSqFt'] as num?)?.toInt(),
//       marketRangeLow: (json['marketRangeLow'] as num?)?.toInt(),
//       marketRangeHigh: (json['marketRangeHigh'] as num?)?.toInt(),
//       marketComparables: (json['marketComparables'] as num?)?.toInt(),
//       marketConfidence: json['marketConfidence']?.toString(),
//     );
//   }
// }
//
// final propertyApiRepositoryProvider = Provider<PropertyApiRepository>(
//   (ref) => PropertyApiRepository(ref.watch(apiClientProvider)),
// );
// final publicListingsProvider = FutureProvider<List<ListingSummary>>(
//   (ref) => ref.watch(propertyApiRepositoryProvider).fetchPublicListings(),
// );
// final myListingsProvider = FutureProvider<List<ListingSummary>>(
//   (ref) => ref.watch(propertyApiRepositoryProvider).fetchMyListings(),
// );
// final mySellerListingsProvider = FutureProvider<List<SellerListing>>(
//   (ref) => ref.watch(propertyApiRepositoryProvider).fetchMySellerListings(),
// );
// final propertyDetailsProvider = FutureProvider.family<ListingSummary, String>(
//   (ref, id) => ref.watch(propertyApiRepositoryProvider).fetchProperty(id),
// );

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indo_estate/features/authentication/data/auth_repository.dart';

import 'property_draft_provider.dart';

import '../../../core/network/api_client.dart';
import '../models/listing_summary.dart';
import '../models/listing_type.dart';
import '../models/property_category.dart';
import '../models/seller_listing.dart';
import 'package:latlong2/latlong.dart';

class PropertyApiRepository {
  PropertyApiRepository(this._api);

  final ApiClient _api;

  Future<List<ListingSummary>> fetchPublicListings() async {
    final rows = await _api.getListJson('/api/v1/properties');
    return rows.map(_toListing).toList(growable: false);
  }

  Future<List<ListingSummary>> fetchNearbyListings({
    required double latitude,
    required double longitude,
    double radiusKm = 25,
  }) async {
    final query = Uri(queryParameters: {
      'latitude': latitude.toStringAsFixed(7),
      'longitude': longitude.toStringAsFixed(7),
      'radiusKm': radiusKm.toString(),
    }).query;
    final rows = await _api.getListJson('/api/v1/properties/nearby?$query');
    return rows.map(_toListing).toList(growable: false);
  }

  Future<Map<String, dynamic>> publishListing({
    required String title,
    required String category,
    required String description,
    required String locality,
    required double areaSqFt,
    required int askingPrice,
    required double latitude,
    required double longitude,
    required List<CapturedPhoto> photos,
    required List<LatLng> boundaryPoints,
    ListingType listingType = ListingType.sale,
  }) async {
    final imageUrls = <String>[];
    for (final photo in photos) {
      final uploaded = await _api.uploadFile(
        '/api/v1/files',
        bytes: photo.bytes,
        fileName: photo.name,
      );
      final url = uploaded['url']?.toString();
      if (url == null || url.isEmpty) {
        throw StateError('The server did not return a saved photo URL.');
      }
      imageUrls.add(url);
    }

    return _api.postJson('/api/v1/properties', {
      'title': title.trim(),
      'category': category,
      'listingType': listingType.api,
      'description': description.trim(),
      'locality': locality.trim(),
      'areaSqFt': areaSqFt,
      'askingPrice': askingPrice,
      'latitude': latitude,
      'longitude': longitude,
      'imageUrls': imageUrls,
      'boundaryPoints': boundaryPoints
          .map((point) => {
                'latitude': point.latitude,
                'longitude': point.longitude,
              })
          .toList(),
    });
  }

  Future<List<ListingSummary>> fetchMyListings() async {
    final rows = await _api.getListJson('/api/v1/properties/mine');
    return rows.map(_toListing).toList(growable: false);
  }

  Future<List<SellerListing>> fetchMySellerListings() async {
    final rows = await _api.getListJson('/api/v1/properties/mine');
    return rows.map((json) {
      final categoryName = (json['category'] ?? '').toString();
      final category = PropertyCategory.values.firstWhere(
          (item) => item.name.toLowerCase() == categoryName.toLowerCase(),
          orElse: () => PropertyCategory.residentialPlots);
      final raw = (json['status'] ?? 'DRAFT').toString().toUpperCase();
      final status = switch (raw) {
        'PENDING_VERIFICATION' => ListingStatus.underReview,
        'NEEDS_INFORMATION' => ListingStatus.additionalInfoRequired,
        'REJECTED' => ListingStatus.rejected,
        'VERIFIED' => ListingStatus.verified,
        'PUBLISHED' => ListingStatus.published,
        _ => ListingStatus.draft,
      };
      final urls = json['imageUrls'];
      final images = urls is List
          ? urls.map((e) => e.toString()).toList(growable: false)
          : const <String>[];
      final remarks = (json['adminRemarks'] ?? '').toString().trim();
      return SellerListing(
        id: (json['id'] ?? '').toString(),
        title: (json['title'] ?? 'Property').toString(),
        category: category,
        status: status,
        askingPrice: (json['askingPrice'] as num?)?.toInt(),
        imageAsset: images.isNotEmpty ? images.first : null,
        imageUrls: images,
        description: (json['description'] ?? '').toString(),
        locality: (json['locality'] ?? '').toString(),
        areaSqFt: (json['areaSqFt'] as num?)?.toDouble() ?? 0,
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
        adminRemarks: remarks.isEmpty ? null : remarks,
        views: (json['views'] as num?)?.toInt() ?? 0,
        marketPrice: (json['marketPrice'] as num?)?.toInt(),
        marketRatePerSqFt: (json['marketRatePerSqFt'] as num?)?.toInt(),
        marketRangeLow: (json['marketRangeLow'] as num?)?.toInt(),
        marketRangeHigh: (json['marketRangeHigh'] as num?)?.toInt(),
        marketComparables: (json['marketComparables'] as num?)?.toInt(),
        marketConfidence: json['marketConfidence']?.toString(),
        listingType: ListingType.fromApi(json['listingType']),
      );
    }).toList(growable: false);
  }

  Future<ListingSummary> fetchProperty(String id) async {
    final row =
        await _api.getJson('/api/v1/properties/${Uri.encodeComponent(id)}');
    return _toListing(row);
  }

  Future<Map<String, dynamic>> createProperty(Map<String, dynamic> payload) =>
      _api.postJson('/api/v1/properties', payload);

  Future<Map<String, dynamic>> updateProperty(
          String id, Map<String, dynamic> payload) =>
      _api.putJson('/api/v1/properties/${Uri.encodeComponent(id)}', payload);

  Future<void> deleteProperty(String id) =>
      _api.delete('/api/v1/properties/${Uri.encodeComponent(id)}');

  ListingSummary _toListing(Map<String, dynamic> json) {
    final categoryName = (json['category'] ?? '').toString();

    final category = PropertyCategory.values.firstWhere(
      (item) => item.name.toLowerCase() == categoryName.toLowerCase(),
      orElse: () => PropertyCategory.residentialPlots,
    );

    final status = (json['status'] ?? '').toString().toUpperCase();

    final rawImages = json['imageUrls'];

    final images = rawImages is List
        ? rawImages
            .map((image) => image.toString().trim())
            .where((image) => image.isNotEmpty)
            .toList(growable: false)
        : const <String>[];
    final rawBoundary = json['boundaryPoints'];

    final boundaryPoints = rawBoundary is List
        ? rawBoundary
            .whereType<Map>()
            .where((point) =>
                point['latitude'] is num && point['longitude'] is num)
            .map((point) => LatLng(
                  (point['latitude'] as num).toDouble(),
                  (point['longitude'] as num).toDouble(),
                ))
            .where((point) =>
                point.latitude >= -90 &&
                point.latitude <= 90 &&
                point.longitude >= -180 &&
                point.longitude <= 180)
            .toList(growable: false)
        : const <LatLng>[];

    return ListingSummary(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Property').toString(),
      category: category,
      areaSqFt: (json['areaSqFt'] as num?)?.toDouble() ?? 0,
      askingPrice: (json['askingPrice'] as num?)?.toInt() ?? 0,
      locality: (json['locality'] ?? '').toString(),
      verified: status == 'VERIFIED',
      listingType: ListingType.fromApi(json['listingType']),
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      imageAsset: images.isNotEmpty ? images.first : null,
      imageUrls: images,
      description: (json['description'] ?? '').toString(),
      boundaryPoints: boundaryPoints,
      marketPrice: (json['marketPrice'] as num?)?.toInt(),
      marketRatePerSqFt: (json['marketRatePerSqFt'] as num?)?.toInt(),
      marketRangeLow: (json['marketRangeLow'] as num?)?.toInt(),
      marketRangeHigh: (json['marketRangeHigh'] as num?)?.toInt(),
      marketComparables: (json['marketComparables'] as num?)?.toInt(),
      marketConfidence: json['marketConfidence']?.toString(),
    );
  }
}

final propertyApiRepositoryProvider = Provider<PropertyApiRepository>(
  (ref) => PropertyApiRepository(ref.watch(apiClientProvider)),
);
final publicListingsProvider = FutureProvider<List<ListingSummary>>(
  (ref) => ref.watch(propertyApiRepositoryProvider).fetchPublicListings(),
);
final myListingsProvider = FutureProvider<List<ListingSummary>>(
  (ref) => ref.watch(propertyApiRepositoryProvider).fetchMyListings(),
);
final mySellerListingsProvider = FutureProvider<List<SellerListing>>(
  (ref) => ref.watch(propertyApiRepositoryProvider).fetchMySellerListings(),
);
final propertyDetailsProvider = FutureProvider.family<ListingSummary, String>(
  (ref, id) => ref.watch(propertyApiRepositoryProvider).fetchProperty(id),
);
