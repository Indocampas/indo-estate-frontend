// import 'dart:math' as math;
//
// import 'package:latlong2/latlong.dart';
//
// import '../models/listing_summary.dart';
//
// List<ListingSummary> similarListingsFor(
//   ListingSummary base,
//   List<ListingSummary> all, {
//   int limit = 6,
//   bool includeOtherTypes = false,
// }) {
//   final others = all
//       .where((l) =>
//           l.id != base.id &&
//           (includeOtherTypes || l.category == base.category) &&
//           l.askingPrice > 0)
//       .toList();
//   if (others.isEmpty) return const [];
//
//   const distance = Distance();
//   final baseLocality = base.locality.trim().toLowerCase();
//
//   double score(ListingSummary l) {
//     final sameLocality = baseLocality.isNotEmpty &&
//         l.locality.trim().toLowerCase() == baseLocality;
//
//     final areaGap = base.areaSqFt > 0 && l.areaSqFt > 0
//         ? math.min((l.areaSqFt - base.areaSqFt).abs() / base.areaSqFt, 3.0)
//         : 1.5;
//
//     final hasBoth = base.latitude != 0 &&
//         base.longitude != 0 &&
//         l.latitude != 0 &&
//         l.longitude != 0;
//     final distScore = hasBoth
//         ? math.min(
//             distance.as(
//                   LengthUnit.Kilometer,
//                   LatLng(base.latitude, base.longitude),
//                   LatLng(l.latitude, l.longitude),
//                 ) /
//                 50,
//             2.0,
//           )
//         : 1.0;
//
//     final typePenalty = l.category == base.category ? 0.0 : 10.0;
//     return typePenalty + (sameLocality ? 0.0 : 2.0) + areaGap + distScore;
//   }
//
//   others.sort((a, b) => score(a).compareTo(score(b)));
//   return others.take(limit).toList(growable: false);
// }

import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

import '../models/listing_summary.dart';

List<ListingSummary> similarListingsFor(
    ListingSummary base,
    List<ListingSummary> all, {
      int limit = 6,
      bool includeOtherTypes = false,
    }) {
  final others = all
      .where((l) =>
  l.id != base.id &&
      l.listingType == base.listingType &&
      (includeOtherTypes || l.category == base.category) &&
      l.askingPrice > 0)
      .toList();
  if (others.isEmpty) return const [];

  const distance = Distance();
  final baseLocality = base.locality.trim().toLowerCase();

  double score(ListingSummary l) {
    final sameLocality = baseLocality.isNotEmpty &&
        l.locality.trim().toLowerCase() == baseLocality;

    final areaGap = base.areaSqFt > 0 && l.areaSqFt > 0
        ? math.min((l.areaSqFt - base.areaSqFt).abs() / base.areaSqFt, 3.0)
        : 1.5;

    final hasBoth = base.latitude != 0 &&
        base.longitude != 0 &&
        l.latitude != 0 &&
        l.longitude != 0;
    final distScore = hasBoth
        ? math.min(
      distance.as(
        LengthUnit.Kilometer,
        LatLng(base.latitude, base.longitude),
        LatLng(l.latitude, l.longitude),
      ) /
          50,
      2.0,
    )
        : 1.0;

    final typePenalty = l.category == base.category ? 0.0 : 10.0;
    return typePenalty + (sameLocality ? 0.0 : 2.0) + areaGap + distScore;
  }

  others.sort((a, b) => score(a).compareTo(score(b)));
  return others.take(limit).toList(growable: false);
}

