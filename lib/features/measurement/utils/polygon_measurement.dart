//
// import 'dart:math' as math;
//
// import 'package:latlong2/latlong.dart';
//
// class PolygonMeasurement {
//   PolygonMeasurement._();
//
//   static const double _earthRadiusMetres = 6378137.0;
//   static const double _squareMetresToSquareFeet = 10.7639104167;
//
//   static double areaSquareFeet(List<LatLng> points) {
//     if (points.length < 3) return 0;
//
//     var sum = 0.0;
//     for (var i = 0; i < points.length; i++) {
//       final a = points[i];
//       final b = points[(i + 1) % points.length];
//       final lonA = a.longitude * math.pi / 180;
//       final lonB = b.longitude * math.pi / 180;
//       final latA = a.latitude * math.pi / 180;
//       final latB = b.latitude * math.pi / 180;
//       sum += (lonB - lonA) * (2 + math.sin(latA) + math.sin(latB));
//     }
//
//     final squareMetres =
//         (sum * _earthRadiusMetres * _earthRadiusMetres / 2).abs();
//     return squareMetres * _squareMetresToSquareFeet;
//   }
//
//   static double edgeLengthFeet(LatLng start, LatLng end) =>
//       const Distance().as(LengthUnit.Meter, start, end);
// }

import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

class PolygonMeasurement {
  PolygonMeasurement._();

  static const double _earthRadiusMetres = 6378137.0;
  static const double _squareMetresToSquareFeet = 10.763910416709722;
  static const double _metresToFeet = 3.280839895013123;

  static double areaSquareFeet(List<LatLng> points) {
    if (points.length < 3) return 0;

    for (final point in points) {
      if (!point.latitude.isFinite ||
          !point.longitude.isFinite ||
          point.latitude < -90 ||
          point.latitude > 90 ||
          point.longitude < -180 ||
          point.longitude > 180) {
        return 0;
      }
    }

    final originLat = points.first.latitude * math.pi / 180;
    final originLon = points.first.longitude * math.pi / 180;

    final cosLat = math.cos(originLat);

    if (cosLat.abs() < 0.000001) return 0;

    final localPoints = points.map((point) {
      final lat = point.latitude * math.pi / 180;
      final lon = point.longitude * math.pi / 180;

      final x = _earthRadiusMetres * (lon - originLon) * cosLat;

      final y = _earthRadiusMetres * (lat - originLat);

      return (x: x, y: y);
    }).toList();

    var sum = 0.0;

    for (var i = 0; i < localPoints.length; i++) {
      final current = localPoints[i];
      final next = localPoints[(i + 1) % localPoints.length];

      sum += current.x * next.y - next.x * current.y;
    }

    final squareMetres = sum.abs() / 2;

    if (!squareMetres.isFinite || squareMetres <= 0) {
      return 0;
    }

    return squareMetres * _squareMetresToSquareFeet;
  }

  static double edgeLengthFeet(LatLng start, LatLng end) {
    final distanceMetres = const Distance().as(
      LengthUnit.Meter,
      start,
      end,
    );

    return distanceMetres * _metresToFeet;
  }
}
