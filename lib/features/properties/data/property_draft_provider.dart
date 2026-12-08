// import 'dart:typed_data';
//
// import 'package:latlong2/latlong.dart';
//
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import '../models/property_category.dart';
//
// const int kMaxPropertyPhotos = 10;
//
// enum MeasurementSource {
//   manualDimensions('Manual dimensions'),
//   mapPolygon('Map polygon'),
//   surveyDocument('Survey document');
//
//   const MeasurementSource(this.label);
//
//   final String label;
// }
//
// class CapturedPhoto {
//   CapturedPhoto({required this.name, required this.bytes})
//       : signature = _signatureOf(bytes);
//
//   final String name;
//   final Uint8List bytes;
//
//   final String signature;
//
//   static String _signatureOf(Uint8List b) {
//     var head = 0;
//     var tail = 0;
//     final n = b.length;
//     for (var i = 0; i < 64 && i < n; i++) {
//       head = (head * 31 + b[i]) & 0x7fffffff;
//       tail = (tail * 31 + b[n - 1 - i]) & 0x7fffffff;
//     }
//     return '$n-$head-$tail';
//   }
// }
//
// class PropertyDraft {
//   const PropertyDraft({
//     this.category,
//     this.lengthFt,
//     this.widthFt,
//     this.areaSqFt,
//     this.measurementSource,
//     this.boundaryPoints = const [],
//     this.pin,
//     this.askingPrice,
//     this.photos = const [],
//     this.submittedPropertyId,
//   });
//
//   final PropertyCategory? category;
//   final double? lengthFt;
//   final double? widthFt;
//   final double? areaSqFt;
//   final MeasurementSource? measurementSource;
//   final List<LatLng> boundaryPoints;
//
//   final LatLng? pin;
//   final int? askingPrice;
//   final List<CapturedPhoto> photos;
//   final String? submittedPropertyId;
//
//   LatLng? get locationCenter {
//     if (pin != null) return pin;
//     if (boundaryPoints.length < 3) return null;
//     var twiceArea = 0.0;
//     var centerLat = 0.0;
//     var centerLng = 0.0;
//     for (var i = 0; i < boundaryPoints.length; i++) {
//       final a = boundaryPoints[i];
//       final b = boundaryPoints[(i + 1) % boundaryPoints.length];
//       final cross = a.longitude * b.latitude - b.longitude * a.latitude;
//       twiceArea += cross;
//       centerLng += (a.longitude + b.longitude) * cross;
//       centerLat += (a.latitude + b.latitude) * cross;
//     }
//     if (twiceArea.abs() < 1e-12) {
//       final lat = boundaryPoints.fold<double>(0, (sum, p) => sum + p.latitude) /
//           boundaryPoints.length;
//       final lng =
//           boundaryPoints.fold<double>(0, (sum, p) => sum + p.longitude) /
//               boundaryPoints.length;
//       return LatLng(lat, lng);
//     }
//     return LatLng(centerLat / (3 * twiceArea), centerLng / (3 * twiceArea));
//   }
//
//   PropertyDraft copyWith({
//     PropertyCategory? category,
//     double? lengthFt,
//     double? widthFt,
//     double? areaSqFt,
//     MeasurementSource? measurementSource,
//     List<LatLng>? boundaryPoints,
//     LatLng? pin,
//     bool clearPin = false,
//     bool clearDimensions = false,
//     int? askingPrice,
//     List<CapturedPhoto>? photos,
//     String? submittedPropertyId,
//   }) {
//     return PropertyDraft(
//       category: category ?? this.category,
//       lengthFt: clearDimensions ? null : (lengthFt ?? this.lengthFt),
//       widthFt: clearDimensions ? null : (widthFt ?? this.widthFt),
//       areaSqFt: areaSqFt ?? this.areaSqFt,
//       measurementSource: measurementSource ?? this.measurementSource,
//       boundaryPoints: boundaryPoints ?? this.boundaryPoints,
//       pin: clearPin ? null : (pin ?? this.pin),
//       askingPrice: askingPrice ?? this.askingPrice,
//       photos: photos ?? this.photos,
//       submittedPropertyId: submittedPropertyId ?? this.submittedPropertyId,
//     );
//   }
// }
//
// class PropertyDraftNotifier extends Notifier<PropertyDraft> {
//   @override
//   PropertyDraft build() => const PropertyDraft();
//
//   void setCategory(PropertyCategory category) =>
//       state = state.copyWith(category: category);
//
//   void setMeasurement({
//     required double lengthFt,
//     required double widthFt,
//     required double areaSqFt,
//     required MeasurementSource source,
//   }) {
//     state = state.copyWith(
//       lengthFt: lengthFt,
//       widthFt: widthFt,
//       areaSqFt: areaSqFt,
//       measurementSource: source,
//       boundaryPoints: const [],
//       clearPin: true,
//     );
//   }
//
//   void setMapMeasurement({
//     required double areaSqFt,
//     required List<LatLng> boundaryPoints,
//     LatLng? pin,
//   }) {
//     state = state.copyWith(
//       clearDimensions: true,
//       clearPin: pin == null,
//       pin: pin,
//       areaSqFt: areaSqFt,
//       measurementSource: MeasurementSource.mapPolygon,
//       boundaryPoints: List<LatLng>.unmodifiable(boundaryPoints),
//     );
//   }
//
//   void setPinOnlyMeasurement({required double areaSqFt, required LatLng pin}) {
//     state = state.copyWith(
//       clearDimensions: true,
//       pin: pin,
//       areaSqFt: areaSqFt,
//       measurementSource: MeasurementSource.mapPolygon,
//       boundaryPoints: const <LatLng>[],
//     );
//   }
//
//   int addPhotos(List<CapturedPhoto> incoming) {
//     final seen = state.photos.map((p) => p.signature).toSet();
//     final fresh = <CapturedPhoto>[];
//     for (final photo in incoming) {
//       if (state.photos.length + fresh.length >= kMaxPropertyPhotos) break;
//       if (seen.add(photo.signature)) fresh.add(photo);
//     }
//     if (fresh.isNotEmpty) {
//       state = state.copyWith(photos: [...state.photos, ...fresh]);
//     }
//     return fresh.length;
//   }
//
//   void removePhotoAt(int index) {
//     final next = [...state.photos]..removeAt(index);
//     state = state.copyWith(photos: next);
//   }
//
//   void setAskingPrice(int price) => state = state.copyWith(askingPrice: price);
//
//   void setSubmittedPropertyId(String id) =>
//       state = state.copyWith(submittedPropertyId: id);
//
//   void reset() => state = const PropertyDraft();
// }
//
// final propertyDraftProvider =
//     NotifierProvider<PropertyDraftNotifier, PropertyDraft>(
//   PropertyDraftNotifier.new,
// );

import 'dart:typed_data';

import 'package:latlong2/latlong.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/listing_type.dart';
import '../models/property_category.dart';

const int kMaxPropertyPhotos = 10;

enum MeasurementSource {
  manualDimensions('Manual dimensions'),
  mapPolygon('Map polygon'),
  surveyDocument('Survey document');

  const MeasurementSource(this.label);

  final String label;
}

class CapturedPhoto {
  CapturedPhoto({required this.name, required this.bytes})
      : signature = _signatureOf(bytes);

  final String name;
  final Uint8List bytes;

  final String signature;

  static String _signatureOf(Uint8List b) {
    var head = 0;
    var tail = 0;
    final n = b.length;
    for (var i = 0; i < 64 && i < n; i++) {
      head = (head * 31 + b[i]) & 0x7fffffff;
      tail = (tail * 31 + b[n - 1 - i]) & 0x7fffffff;
    }
    return '$n-$head-$tail';
  }
}

class PropertyDraft {
  const PropertyDraft({
    this.category,
    this.lengthFt,
    this.widthFt,
    this.areaSqFt,
    this.measurementSource,
    this.boundaryPoints = const [],
    this.pin,
    this.askingPrice,
    this.photos = const [],
    this.submittedPropertyId,
    this.listingType = ListingType.sale,
  });

  final ListingType listingType;
  final PropertyCategory? category;
  final double? lengthFt;
  final double? widthFt;
  final double? areaSqFt;
  final MeasurementSource? measurementSource;
  final List<LatLng> boundaryPoints;

  final LatLng? pin;
  final int? askingPrice;
  final List<CapturedPhoto> photos;
  final String? submittedPropertyId;

  LatLng? get locationCenter {
    if (pin != null) return pin;
    if (boundaryPoints.length < 3) return null;
    var twiceArea = 0.0;
    var centerLat = 0.0;
    var centerLng = 0.0;
    for (var i = 0; i < boundaryPoints.length; i++) {
      final a = boundaryPoints[i];
      final b = boundaryPoints[(i + 1) % boundaryPoints.length];
      final cross = a.longitude * b.latitude - b.longitude * a.latitude;
      twiceArea += cross;
      centerLng += (a.longitude + b.longitude) * cross;
      centerLat += (a.latitude + b.latitude) * cross;
    }
    if (twiceArea.abs() < 1e-12) {
      final lat = boundaryPoints.fold<double>(0, (sum, p) => sum + p.latitude) /
          boundaryPoints.length;
      final lng =
          boundaryPoints.fold<double>(0, (sum, p) => sum + p.longitude) /
              boundaryPoints.length;
      return LatLng(lat, lng);
    }
    return LatLng(centerLat / (3 * twiceArea), centerLng / (3 * twiceArea));
  }

  PropertyDraft copyWith({
    PropertyCategory? category,
    double? lengthFt,
    double? widthFt,
    double? areaSqFt,
    MeasurementSource? measurementSource,
    List<LatLng>? boundaryPoints,
    LatLng? pin,
    bool clearPin = false,
    bool clearDimensions = false,
    int? askingPrice,
    List<CapturedPhoto>? photos,
    String? submittedPropertyId,
    ListingType? listingType,
  }) {
    return PropertyDraft(
      listingType: listingType ?? this.listingType,
      category: category ?? this.category,
      lengthFt: clearDimensions ? null : (lengthFt ?? this.lengthFt),
      widthFt: clearDimensions ? null : (widthFt ?? this.widthFt),
      areaSqFt: areaSqFt ?? this.areaSqFt,
      measurementSource: measurementSource ?? this.measurementSource,
      boundaryPoints: boundaryPoints ?? this.boundaryPoints,
      pin: clearPin ? null : (pin ?? this.pin),
      askingPrice: askingPrice ?? this.askingPrice,
      photos: photos ?? this.photos,
      submittedPropertyId: submittedPropertyId ?? this.submittedPropertyId,
    );
  }
}

class PropertyDraftNotifier extends Notifier<PropertyDraft> {
  @override
  PropertyDraft build() => const PropertyDraft();

  void setCategory(PropertyCategory category) =>
      state = state.copyWith(category: category);

  void setListingType(ListingType type) =>
      state = state.copyWith(listingType: type);

  void setMeasurement({
    required double lengthFt,
    required double widthFt,
    required double areaSqFt,
    required MeasurementSource source,
  }) {
    state = state.copyWith(
      lengthFt: lengthFt,
      widthFt: widthFt,
      areaSqFt: areaSqFt,
      measurementSource: source,
      boundaryPoints: const [],
      clearPin: true,
    );
  }

  void setMapMeasurement({
    required double areaSqFt,
    required List<LatLng> boundaryPoints,
    LatLng? pin,
  }) {
    state = state.copyWith(
      clearDimensions: true,
      clearPin: pin == null,
      pin: pin,
      areaSqFt: areaSqFt,
      measurementSource: MeasurementSource.mapPolygon,
      boundaryPoints: List<LatLng>.unmodifiable(boundaryPoints),
    );
  }

  void setPinOnlyMeasurement({required double areaSqFt, required LatLng pin}) {
    state = state.copyWith(
      clearDimensions: true,
      pin: pin,
      areaSqFt: areaSqFt,
      measurementSource: MeasurementSource.mapPolygon,
      boundaryPoints: const <LatLng>[],
    );
  }

  int addPhotos(List<CapturedPhoto> incoming) {
    final seen = state.photos.map((p) => p.signature).toSet();
    final fresh = <CapturedPhoto>[];
    for (final photo in incoming) {
      if (state.photos.length + fresh.length >= kMaxPropertyPhotos) break;
      if (seen.add(photo.signature)) fresh.add(photo);
    }
    if (fresh.isNotEmpty) {
      state = state.copyWith(photos: [...state.photos, ...fresh]);
    }
    return fresh.length;
  }

  void removePhotoAt(int index) {
    final next = [...state.photos]..removeAt(index);
    state = state.copyWith(photos: next);
  }

  void setAskingPrice(int price) => state = state.copyWith(askingPrice: price);

  void setSubmittedPropertyId(String id) =>
      state = state.copyWith(submittedPropertyId: id);

  void reset() => state = const PropertyDraft();
}

final propertyDraftProvider =
NotifierProvider<PropertyDraftNotifier, PropertyDraft>(
  PropertyDraftNotifier.new,
);

