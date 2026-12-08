import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gm;
import 'package:latlong2/latlong.dart' show LatLng;
import 'package:url_launcher/url_launcher.dart';

extension LatLngToGoogle on LatLng {
  gm.LatLng toGoogle() => gm.LatLng(latitude, longitude);
}

extension GoogleToLatLng on gm.LatLng {
  LatLng toLatLng() => LatLng(latitude, longitude);
}

enum PropertyMapType {
  hybrid('Hybrid', 'Satellite photo + roads & names', Icons.layers_outlined,
      gm.MapType.hybrid, Color(0xFF4F6B4B)),
  satellite('Satellite', 'Real photo, best for farm land', Icons.satellite_alt,
      gm.MapType.satellite, Color(0xFF3E5B3A)),
  street('Street', 'Roads & place names', Icons.map_outlined, gm.MapType.normal,
      Color(0xFFE8E0D0)),
  terrain('Terrain', 'Hills, rivers, contours', Icons.terrain,
      gm.MapType.terrain, Color(0xFFCBD9B0));

  const PropertyMapType(
      this.label, this.subtitle, this.icon, this.googleType, this.swatch);

  final String label;
  final String subtitle;
  final IconData icon;
  final gm.MapType googleType;
  final Color swatch;

  bool get darkSwatch =>
      this == PropertyMapType.hybrid || this == PropertyMapType.satellite;
}

bool isValidCoordinate(double? lat, double? lng) =>
    lat != null &&
    lng != null &&
    !(lat == 0 && lng == 0) &&
    lat >= -90 &&
    lat <= 90 &&
    lng >= -180 &&
    lng <= 180;

Future<void> fitCameraTo(
  gm.GoogleMapController? controller,
  List<LatLng> points, {
  double padding = 60,
  double singleZoom = 16,
}) async {
  if (controller == null || points.isEmpty) return;
  var minLat = points.first.latitude, maxLat = minLat;
  var minLng = points.first.longitude, maxLng = minLng;
  for (final p in points) {
    minLat = math.min(minLat, p.latitude);
    maxLat = math.max(maxLat, p.latitude);
    minLng = math.min(minLng, p.longitude);
    maxLng = math.max(maxLng, p.longitude);
  }
  try {
    if (minLat == maxLat && minLng == maxLng) {
      await controller.animateCamera(
          gm.CameraUpdate.newLatLngZoom(gm.LatLng(minLat, minLng), singleZoom));
    } else {
      await controller.animateCamera(gm.CameraUpdate.newLatLngBounds(
        gm.LatLngBounds(
          southwest: gm.LatLng(minLat, minLng),
          northeast: gm.LatLng(maxLat, maxLng),
        ),
        padding,
      ));
    }
  } catch (_) {}
}

LatLng centreOf(List<LatLng> points) {
  var lat = 0.0, lng = 0.0;
  for (final p in points) {
    lat += p.latitude;
    lng += p.longitude;
  }
  return LatLng(lat / points.length, lng / points.length);
}

Future<bool> openInGoogleMaps(LatLng point) => launchUrl(
      Uri.parse('https://www.google.com/maps/search/?api=1'
          '&query=${point.latitude},${point.longitude}'),
      mode: LaunchMode.externalApplication,
    );

Future<bool> openDirections(LatLng point) => launchUrl(
      Uri.parse('https://www.google.com/maps/dir/?api=1'
          '&destination=${point.latitude},${point.longitude}'),
      mode: LaunchMode.externalApplication,
    );

double hueOf(Color c) => HSVColor.fromColor(c).hue;

class MapMarkers {
  MapMarkers._();

  static final Map<String, gm.BitmapDescriptor> _cache = {};

  static gm.BitmapDescriptor? peek(String key) => _cache[key];

  static Future<gm.BitmapDescriptor> pricePill({
    required String text,
    required Color color,
    required bool selected,
  }) async {
    final key = 'pill|$text|${color.toARGB32()}|$selected';
    final hit = _cache[key];
    if (hit != null) return hit;

    const ratio = 3.0;
    const tail = 8.0;
    const shadow = 4.0;
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: selected ? 14 : 12,
          fontWeight: FontWeight.w900,
          color: selected ? Colors.white : color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final padH = selected ? 12.0 : 9.0;
    final padV = selected ? 7.0 : 5.0;
    final pillW = tp.width + padH * 2;
    final pillH = tp.height + padV * 2;
    final w = pillW + shadow * 2;
    final h = shadow + pillH + tail;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(ratio);

    final pill = RRect.fromRectAndRadius(
      Rect.fromLTWH(shadow, shadow, pillW, pillH),
      Radius.circular(pillH / 2),
    );
    canvas.drawRRect(
      pill.shift(const Offset(0, 1.5)),
      Paint()
        ..color = Colors.black45
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
    );
    final pointer = Path()
      ..moveTo(w / 2 - 6, shadow + pillH - 1)
      ..lineTo(w / 2, shadow + pillH + tail)
      ..lineTo(w / 2 + 6, shadow + pillH - 1)
      ..close();
    canvas.drawPath(pointer, Paint()..color = color);
    canvas.drawRRect(pill, Paint()..color = selected ? color : Colors.white);
    canvas.drawRRect(
      pill,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color,
    );
    tp.paint(canvas, Offset(shadow + padH, shadow + padV));

    final icon = await _toDescriptor(recorder, w, h, ratio);
    return _cache[key] = icon;
  }

  static Future<gm.BitmapDescriptor> numbered({
    required int number,
    required Color color,
  }) async {
    final key = 'num|$number|${color.toARGB32()}';
    final hit = _cache[key];
    if (hit != null) return hit;

    const ratio = 3.0;
    const size = 30.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(ratio);
    const centre = Offset(size / 2, size / 2);
    canvas.drawCircle(centre, size / 2 - 1, Paint()..color = Colors.white);
    canvas.drawCircle(centre, size / 2 - 4, Paint()..color = color);
    final tp = TextPainter(
      text: TextSpan(
        text: '$number',
        style: const TextStyle(
            fontSize: 12, fontWeight: FontWeight.w900, color: Colors.white),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, centre - Offset(tp.width / 2, tp.height / 2));

    final icon = await _toDescriptor(recorder, size, size, ratio);
    return _cache[key] = icon;
  }

  static Future<gm.BitmapDescriptor> _toDescriptor(
      ui.PictureRecorder recorder, double w, double h, double ratio) async {
    final image = await recorder
        .endRecording()
        .toImage((w * ratio).ceil(), (h * ratio).ceil());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return gm.BitmapDescriptor.bytes(
      bytes!.buffer.asUint8List(),
      imagePixelRatio: ratio,
    );
  }
}

Future<PropertyMapType?> pickMapType(
    BuildContext context, PropertyMapType current) {
  return showModalBottomSheet<PropertyMapType>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Map type',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            const Text(
                'Hybrid or Satellite is best for agricultural land and village plots.',
                style: TextStyle(fontSize: 12, color: Colors.black54)),
            const SizedBox(height: 14),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.9,
              children: [
                for (final t in PropertyMapType.values)
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => Navigator.pop(ctx, t),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: t.swatch,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: current == t
                              ? const Color(0xFF1E5BFF)
                              : Colors.black12,
                          width: current == t ? 3 : 1,
                        ),
                      ),
                      child: Row(children: [
                        Icon(t.icon,
                            size: 26,
                            color:
                                t.darkSwatch ? Colors.white : Colors.black87),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t.label,
                                  style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: t.darkSwatch
                                          ? Colors.white
                                          : Colors.black87)),
                              Text(t.subtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: 9.5,
                                      color: t.darkSwatch
                                          ? Colors.white70
                                          : Colors.black54)),
                            ],
                          ),
                        ),
                      ]),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
