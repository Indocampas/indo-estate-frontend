//
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import '../../properties/data/property_draft_provider.dart';
// import '../models/valuation_result.dart';
//
// abstract class ValuationRepository {
//   Future<ValuationResult?> estimate(PropertyDraft draft);
// }
//
// class MockValuationRepository implements ValuationRepository {
//   static const int _sampleRatePerSqFt = 800;
//
//   @override
//   Future<ValuationResult?> estimate(PropertyDraft draft) async {
//     await Future<void>.delayed(const Duration(milliseconds: 700));
//
//     final area = draft.areaSqFt;
//     if (area == null || area <= 0) return null;
//
//     final value = (area * _sampleRatePerSqFt).round();
//     return ValuationResult(
//       estimatedMarketValue: value,
//       rangeLow: (value * 0.9).round(),
//       rangeHigh: (value * 1.1).round(),
//       ratePerSqFt: _sampleRatePerSqFt,
//       guidelineValue: null,
//       dataQuality: 'Low (sample data only)',
//       methodology:
//           'Confirmed area × a flat sample rate per sq.ft. A real estimate '
//           'will use verified comparable sales, the property category, '
//           'location and official guideline data once those sources are connected.',
//       valuedOn: DateTime.now(),
//       isSample: true,
//     );
//   }
// }
//
// final valuationRepositoryProvider = Provider<ValuationRepository>(
//   (ref) => MockValuationRepository(),
// );
//
// final valuationResultProvider = FutureProvider.autoDispose<ValuationResult?>((
//   ref,
// ) {
//   final draft = ref.read(propertyDraftProvider);
//   return ref.read(valuationRepositoryProvider).estimate(draft);
// });

import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../properties/data/property_api_repository.dart';
import '../../properties/data/property_draft_provider.dart';
import '../../properties/models/listing_summary.dart';
import '../../properties/models/property_category.dart';
import '../models/valuation_result.dart';

abstract class ValuationRepository {
  Future<ValuationResult?> estimate(PropertyDraft draft);
}

class ComparableValuationRepository implements ValuationRepository {
  ComparableValuationRepository(this._properties);

  final PropertyApiRepository _properties;

  static const int _fallbackRatePerSqFt = 800;
  static const List<double> _radiiKm = [10, 25, 100];

  @override
  Future<ValuationResult?> estimate(PropertyDraft draft) async {
    final area = draft.areaSqFt;
    if (area == null || area <= 0) return null;

    final center = draft.locationCenter;
    final category = draft.category;

    List<ListingSummary> comps = const [];
    double usedRadius = 0;

    try {
      if (center != null) {
        for (final radius in _radiiKm) {
          final nearby = await _properties.fetchNearbyListings(
            latitude: center.latitude,
            longitude: center.longitude,
            radiusKm: radius,
          );
          comps = _usable(nearby, category);
          usedRadius = radius;
          if (comps.length >= 3) break;
        }
      }
      if (comps.isEmpty) {
        final all = await _properties.fetchPublicListings();
        comps = _usable(all, category);
        usedRadius = 0;
      }
    } catch (_) {
      comps = const [];
    }

    if (comps.isEmpty) return _fallback(area);

    final rates = comps.map((c) => c.askingPrice / c.areaSqFt).toList()..sort();
    final trimmed = _dropOutliers(rates);
    final median = _percentile(trimmed, 0.5);
    final low = trimmed.length >= 4 ? _percentile(trimmed, 0.25) : median * 0.9;
    final high =
        trimmed.length >= 4 ? _percentile(trimmed, 0.75) : median * 1.1;

    final value = (median * area).round();
    final where = usedRadius > 0
        ? 'within ${usedRadius.toStringAsFixed(0)} km'
        : 'across the platform';

    return ValuationResult(
      estimatedMarketValue: value,
      rangeLow: (low * area).round(),
      rangeHigh: (high * area).round(),
      ratePerSqFt: median.round(),
      guidelineValue: null,
      dataQuality: trimmed.length >= 5
          ? 'Good (${trimmed.length} comparable listings)'
          : trimmed.length >= 3
              ? 'Fair (${trimmed.length} comparable listings)'
              : 'Low (${trimmed.length} comparable listing${trimmed.length == 1 ? '' : 's'})',
      methodology:
          'Median asking price per sq.ft of ${trimmed.length} verified '
          '${category?.label.replaceAll('\n', ' ') ?? 'property'} listing(s) '
          '$where, multiplied by your confirmed area. Asking prices are not '
          'registered sale prices, so treat this as a guide, not a valuation.',
      valuedOn: DateTime.now(),
      isSample: false,
    );
  }

  List<ListingSummary> _usable(
      List<ListingSummary> listings, PropertyCategory? category) {
    return listings
        .where((l) =>
            l.verified &&
            l.askingPrice > 0 &&
            l.areaSqFt > 0 &&
            (category == null || l.category == category))
        .toList(growable: false);
  }

  List<double> _dropOutliers(List<double> sorted) {
    if (sorted.length < 5) return sorted;
    final q1 = _percentile(sorted, 0.25);
    final q3 = _percentile(sorted, 0.75);
    final iqr = q3 - q1;
    final lo = q1 - 1.5 * iqr;
    final hi = q3 + 1.5 * iqr;
    final kept = sorted.where((r) => r >= lo && r <= hi).toList();
    return kept.isEmpty ? sorted : kept;
  }

  double _percentile(List<double> sorted, double p) {
    if (sorted.length == 1) return sorted.first;
    final pos = (sorted.length - 1) * p;
    final lower = pos.floor();
    final upper = math.min(lower + 1, sorted.length - 1);
    return sorted[lower] + (sorted[upper] - sorted[lower]) * (pos - lower);
  }

  ValuationResult _fallback(double area) {
    final value = (area * _fallbackRatePerSqFt).round();
    return ValuationResult(
      estimatedMarketValue: value,
      rangeLow: (value * 0.9).round(),
      rangeHigh: (value * 1.1).round(),
      ratePerSqFt: _fallbackRatePerSqFt,
      guidelineValue: null,
      dataQuality: 'Low (sample rate, no comparable listings yet)',
      methodology:
          'No verified listings of this category were found nearby, so this '
          'uses a flat sample rate per sq.ft. It will improve automatically as '
          'more verified listings are added.',
      valuedOn: DateTime.now(),
      isSample: true,
    );
  }
}

final valuationRepositoryProvider = Provider<ValuationRepository>(
  (ref) =>
      ComparableValuationRepository(ref.watch(propertyApiRepositoryProvider)),
);

final valuationResultProvider =
    FutureProvider.autoDispose<ValuationResult?>((ref) {
  final draft = ref.read(propertyDraftProvider);
  return ref.read(valuationRepositoryProvider).estimate(draft);
});
