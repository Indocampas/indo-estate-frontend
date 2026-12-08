// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../../properties/models/property_category.dart';
//
// final exploreCategoryProvider = StateProvider<PropertyCategory?>((ref) => null);

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../properties/models/listing_type.dart';
import '../../properties/models/property_category.dart';

final exploreCategoryProvider = StateProvider<PropertyCategory?>((ref) => null);

final exploreListingTypeProvider =
    StateProvider<ListingType>((ref) => ListingType.sale);
