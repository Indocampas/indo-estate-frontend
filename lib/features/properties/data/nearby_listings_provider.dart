// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:geolocator/geolocator.dart';
//
// import 'property_api_repository.dart';
// import '../models/listing_summary.dart';
//
// class LocationAccessException implements Exception {
//   const LocationAccessException(this.message);
//
//   final String message;
//
//   @override
//   String toString() => message;
// }
//
// Future<Position> _getBuyerPosition() async {
//   var permission = await Geolocator.checkPermission();
//
//   if (permission == LocationPermission.denied ||
//       permission == LocationPermission.unableToDetermine) {
//     permission = await Geolocator.requestPermission();
//   }
//
//   if (permission == LocationPermission.denied) {
//     throw const LocationAccessException(
//       'Location permission is needed to show properties near you. Tap Retry location and choose Allow while using the app.',
//     );
//   }
//
//   if (permission == LocationPermission.deniedForever) {
//     throw const LocationAccessException(
//       'Location permission is blocked for Indo Estate. Open app settings and allow Location while using the app.',
//     );
//   }
//
//   final enabled = await Geolocator.isLocationServiceEnabled();
//   if (!enabled) {
//     throw const LocationAccessException(
//       'Turn on your device Location/GPS to find properties near you.',
//     );
//   }
//
//   try {
//     return await Geolocator.getCurrentPosition(
//       locationSettings: const LocationSettings(
//         accuracy: LocationAccuracy.high,
//         timeLimit: Duration(seconds: 20),
//       ),
//     );
//   } catch (error) {
//     throw LocationAccessException(
//       'Could not determine your current location. Check GPS and location permission, then retry. ($error)',
//     );
//   }
// }
//
// final nearbyListingsProvider =
//     FutureProvider.family<List<ListingSummary>, double>((ref, radiusKm) async {
//   final position = await _getBuyerPosition();
//   final rows =
//       await ref.read(propertyApiRepositoryProvider).fetchNearbyListings(
//             latitude: position.latitude,
//             longitude: position.longitude,
//             radiusKm: radiusKm,
//           );
//
//   final withDistances = rows.map((listing) {
//     final distance = Geolocator.distanceBetween(
//           position.latitude,
//           position.longitude,
//           listing.latitude,
//           listing.longitude,
//         ) /
//         1000.0;
//     return listing.copyWith(distanceKm: distance);
//   }).toList();
//   withDistances.sort((a, b) => (a.distanceKm ?? double.infinity)
//       .compareTo(b.distanceKm ?? double.infinity));
//   return withDistances;
// });
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import 'property_api_repository.dart';
import '../models/listing_summary.dart';

class LocationAccessException implements Exception {
  const LocationAccessException(this.message);

  final String message;

  @override
  String toString() => message;
}

Position? _lastGoodPosition;

Future<Position> _getBuyerPosition() async {
  final enabled = await Geolocator.isLocationServiceEnabled();
  if (!enabled) {
    throw const LocationAccessException(
      'Turn on your device Location/GPS to find properties near you.',
    );
  }

  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.unableToDetermine) {
    permission = await Geolocator.requestPermission();
  }

  if (permission == LocationPermission.denied) {
    throw const LocationAccessException(
      'Location permission is needed to show properties near you. Tap Retry location and choose Allow while using the app.',
    );
  }

  if (permission == LocationPermission.deniedForever) {
    throw const LocationAccessException(
      'Location permission is blocked for Indo Estate. Open app settings and allow Location while using the app.',
    );
  }

  try {
    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 12),
      ),
    );
    _lastGoodPosition = pos;
    return pos;
  } catch (_) {
    Position? last;
    try {
      last = await Geolocator.getLastKnownPosition();
    } catch (_) {}
    last ??= _lastGoodPosition;
    if (last != null) return last;
    throw const LocationAccessException(
      'Could not determine your location. Move to an open area, check that GPS is on, then tap Retry location.',
    );
  }
}

final buyerPositionProvider = FutureProvider<Position>((ref) async {
  return _getBuyerPosition();
});

class NearbyResult {
  const NearbyResult(this.listings, this.radiusKm, this.position);

  final List<ListingSummary> listings;
  final double radiusKm;
  final Position position;
}

Future<List<ListingSummary>> _fetch(
    Ref ref, Position position, double radiusKm) async {
  final rows =
      await ref.read(propertyApiRepositoryProvider).fetchNearbyListings(
            latitude: position.latitude,
            longitude: position.longitude,
            radiusKm: radiusKm,
          );
  final withDistances = rows.map((listing) {
    final distance = Geolocator.distanceBetween(
          position.latitude,
          position.longitude,
          listing.latitude,
          listing.longitude,
        ) /
        1000.0;
    return listing.copyWith(distanceKm: distance);
  }).toList();
  withDistances.sort((a, b) => (a.distanceKm ?? double.infinity)
      .compareTo(b.distanceKm ?? double.infinity));
  return withDistances;
}

final nearbyListingsProvider =
    FutureProvider.family<List<ListingSummary>, double>((ref, radiusKm) async {
  final position = await ref.watch(buyerPositionProvider.future);
  return _fetch(ref, position, radiusKm);
});

final nearbyAutoProvider = FutureProvider<NearbyResult>((ref) async {
  final position = await ref.watch(buyerPositionProvider.future);
  const steps = [25.0, 50.0, 100.0, 250.0];
  var last = const <ListingSummary>[];
  for (final radius in steps) {
    last = await _fetch(ref, position, radius);
    if (last.isNotEmpty) return NearbyResult(last, radius, position);
  }
  return NearbyResult(last, steps.last, position);
});
