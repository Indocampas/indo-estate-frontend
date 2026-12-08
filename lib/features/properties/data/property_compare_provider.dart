import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indo_estate/features/properties/models/listing_summary.dart';

final propertyCompareProvider =
    StateNotifierProvider<PropertyCompareNotifier, List<ListingSummary>>(
  (ref) => PropertyCompareNotifier(),
);

class PropertyCompareNotifier extends StateNotifier<List<ListingSummary>> {
  PropertyCompareNotifier() : super(const []);

  String? add(ListingSummary property) {
    if (state.any((item) => item.id == property.id)) {
      return 'This property is already in your comparison.';
    }
    if (state.length >= 4) return 'You can compare up to four properties.';
    if (state.isNotEmpty && state.first.listingType != property.listingType) {
      return 'Buy and rent listings cannot be compared together.';
    }
    state = [...state, property];
    return null;
  }

  void remove(String id) =>
      state = state.where((item) => item.id != id).toList();

  void clear() => state = const [];
}
