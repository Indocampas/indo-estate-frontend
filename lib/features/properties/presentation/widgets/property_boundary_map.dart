// import 'package:flutter/foundation.dart';
// import 'package:flutter/gestures.dart';
// import 'package:flutter/material.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart' as gm;
// import 'package:indo_estate/features/maps/data/map_helpers.dart';
// import 'package:indo_estate/features/properties/models/listing_summary.dart';
// import 'package:latlong2/latlong.dart';
//
// class PropertyBoundaryMap extends StatefulWidget {
//   const PropertyBoundaryMap({super.key, required this.listing});
//
//   final ListingSummary listing;
//
//   @override
//   State<PropertyBoundaryMap> createState() => _PropertyBoundaryMapState();
// }
//
// class _PropertyBoundaryMapState extends State<PropertyBoundaryMap> {
//   static const _blue = Colors.blue;
//
//   gm.GoogleMapController? _map;
//   PropertyMapType _type = PropertyMapType.hybrid;
//   bool _tilted = false;
//   final Map<int, gm.BitmapDescriptor> _corners = {};
//
//   List<LatLng> get _points => widget.listing.boundaryPoints;
//
//   bool get _hasBoundary => _points.length >= 3;
//
//   bool get _hasLocation =>
//       isValidCoordinate(widget.listing.latitude, widget.listing.longitude);
//
//   LatLng get _pin => _hasLocation
//       ? LatLng(widget.listing.latitude, widget.listing.longitude)
//       : centreOf(_points);
//
//   @override
//   void initState() {
//     super.initState();
//     _loadCornerIcons();
//   }
//
//   @override
//   void dispose() {
//     _map?.dispose();
//     super.dispose();
//   }
//
//   Future<void> _loadCornerIcons() async {
//     for (var i = 0; i < _points.length; i++) {
//       final icon = await MapMarkers.numbered(number: i + 1, color: _blue);
//       if (!mounted) return;
//       _corners[i] = icon;
//     }
//     if (mounted) setState(() {});
//   }
//
//   Set<gm.Marker> get _markers => {
//         if (_hasLocation || _hasBoundary)
//           gm.Marker(
//             markerId: const gm.MarkerId('property-pin'),
//             position: _pin.toGoogle(),
//             icon: gm.BitmapDescriptor.defaultMarkerWithHue(
//                 gm.BitmapDescriptor.hueRed),
//             infoWindow: gm.InfoWindow(
//               title: widget.listing.title,
//               snippet: widget.listing.locality,
//             ),
//           ),
//         if (_hasBoundary)
//           for (var i = 0; i < _points.length; i++)
//             gm.Marker(
//               markerId: gm.MarkerId('corner-$i'),
//               position: _points[i].toGoogle(),
//               anchor: const Offset(.5, .5),
//               icon: _corners[i] ??
//                   gm.BitmapDescriptor.defaultMarkerWithHue(
//                       gm.BitmapDescriptor.hueAzure),
//             ),
//       };
//
//   Set<gm.Polygon> get _polygons => {
//         if (_hasBoundary)
//           gm.Polygon(
//             polygonId: const gm.PolygonId('boundary'),
//             points: [for (final p in _points) p.toGoogle()],
//             fillColor: _blue.withValues(alpha: .22),
//             strokeColor: _blue,
//             strokeWidth: 3,
//           ),
//       };
//
//   void _onCreated(gm.GoogleMapController c) {
//     _map = c;
//     if (_hasBoundary) {
//       WidgetsBinding.instance.addPostFrameCallback(
//           (_) => fitCameraTo(_map, _points, padding: 40, singleZoom: 18));
//     }
//   }
//
//   void _toggleTilt() {
//     setState(() => _tilted = !_tilted);
//     _map?.animateCamera(gm.CameraUpdate.newCameraPosition(gm.CameraPosition(
//       target: _pin.toGoogle(),
//       zoom: _tilted ? 19 : 17,
//       tilt: _tilted ? 60 : 0,
//       bearing: _tilted ? 30 : 0,
//     )));
//   }
//
//   Future<void> _pickType() async {
//     final t = await pickMapType(context, _type);
//     if (t != null && mounted) setState(() => _type = t);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (!_hasBoundary && !_hasLocation) return const SizedBox.shrink();
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text('Property Location & Boundary',
//             style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
//         const SizedBox(height: 6),
//         Text(
//           _hasBoundary
//               ? 'The outlined area shows the boundary marked by the seller.'
//               : 'The exact property location is shown below. A saved boundary is not available.',
//           style: const TextStyle(fontSize: 12, color: Colors.black54),
//         ),
//         const SizedBox(height: 12),
//         ClipRRect(
//           borderRadius: BorderRadius.circular(16),
//           child: SizedBox(
//             height: 310,
//             child: Stack(children: [
//               gm.GoogleMap(
//                 initialCameraPosition: gm.CameraPosition(
//                   target: _pin.toGoogle(),
//                   zoom: _hasBoundary ? 17 : 16,
//                 ),
//                 mapType: _type.googleType,
//                 markers: _markers,
//                 polygons: _polygons,
//                 onMapCreated: _onCreated,
//                 zoomControlsEnabled: true,
//                 mapToolbarEnabled: false,
//                 myLocationButtonEnabled: false,
//                 compassEnabled: true,
//                 buildingsEnabled: true,
//                 tiltGesturesEnabled: true,
//                 gestureRecognizers: {
//                   Factory<OneSequenceGestureRecognizer>(
//                       () => EagerGestureRecognizer()),
//                 },
//               ),
//               Positioned(
//                 top: 10,
//                 left: 10,
//                 child: Row(children: [
//                   _Chip(icon: _type.icon, label: _type.label, onTap: _pickType),
//                   const SizedBox(width: 8),
//                   _Chip(
//                     icon: Icons.threed_rotation_rounded,
//                     label: _tilted ? '2D' : '3D',
//                     onTap: _toggleTilt,
//                   ),
//                 ]),
//               ),
//             ]),
//           ),
//         ),
//         const SizedBox(height: 10),
//         Row(children: [
//           Expanded(
//             child: OutlinedButton.icon(
//               onPressed: () => openInGoogleMaps(_pin),
//               icon: const Icon(Icons.map_outlined, size: 18),
//               label: const Text('Open in Google Maps'),
//             ),
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: FilledButton.icon(
//               onPressed: () => openDirections(_pin),
//               icon: const Icon(Icons.directions_rounded, size: 18),
//               label: const Text('Directions'),
//             ),
//           ),
//         ]),
//         if (_hasBoundary) ...[
//           const SizedBox(height: 8),
//           Row(children: [
//             const Icon(Icons.crop_square, size: 17, color: Colors.blue),
//             const SizedBox(width: 5),
//             Text('${_points.length} boundary points marked',
//                 style: const TextStyle(fontSize: 12, color: Colors.black54)),
//           ]),
//         ],
//       ],
//     );
//   }
// }
//
// class _Chip extends StatelessWidget {
//   const _Chip({required this.icon, required this.label, required this.onTap});
//
//   final IconData icon;
//   final String label;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) => Material(
//         color: Colors.white,
//         elevation: 3,
//         borderRadius: BorderRadius.circular(20),
//         child: InkWell(
//           borderRadius: BorderRadius.circular(20),
//           onTap: onTap,
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
//             child: Row(mainAxisSize: MainAxisSize.min, children: [
//               Icon(icon, size: 16, color: Colors.blue),
//               const SizedBox(width: 5),
//               Text(label,
//                   style: const TextStyle(
//                       fontSize: 12, fontWeight: FontWeight.w800)),
//             ]),
//           ),
//         ),
//       );
// }
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gm;
import 'package:indo_estate/features/maps/data/map_helpers.dart';
import 'package:indo_estate/features/properties/models/listing_summary.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

class PropertyBoundaryMap extends StatefulWidget {
  const PropertyBoundaryMap({super.key, required this.listing});

  final ListingSummary listing;

  @override
  State<PropertyBoundaryMap> createState() => _PropertyBoundaryMapState();
}

class _PropertyBoundaryMapState extends State<PropertyBoundaryMap> {
  static const _blue = Colors.blue;

  gm.GoogleMapController? _map;
  PropertyMapType _type = PropertyMapType.hybrid;
  bool _tilted = false;
  final Map<int, gm.BitmapDescriptor> _corners = {};

  List<LatLng> get _points => widget.listing.boundaryPoints;

  bool get _hasBoundary => _points.length >= 3;

  bool get _hasLocation =>
      isValidCoordinate(widget.listing.latitude, widget.listing.longitude);

  LatLng get _pin => _hasLocation
      ? LatLng(widget.listing.latitude, widget.listing.longitude)
      : centreOf(_points);

  @override
  void initState() {
    super.initState();
    _loadCornerIcons();
  }

  @override
  void dispose() {
    _map?.dispose();
    super.dispose();
  }

  Future<void> _loadCornerIcons() async {
    for (var i = 0; i < _points.length; i++) {
      final icon = await MapMarkers.numbered(number: i + 1, color: _blue);
      if (!mounted) return;
      _corners[i] = icon;
    }
    if (mounted) setState(() {});
  }

  Set<gm.Marker> get _markers => {
        if (_hasLocation || _hasBoundary)
          gm.Marker(
            markerId: const gm.MarkerId('property-pin'),
            position: _pin.toGoogle(),
            icon: gm.BitmapDescriptor.defaultMarkerWithHue(
                gm.BitmapDescriptor.hueRed),
            infoWindow: gm.InfoWindow(
              title: widget.listing.title,
              snippet: widget.listing.locality,
            ),
          ),
        if (_hasBoundary)
          for (var i = 0; i < _points.length; i++)
            gm.Marker(
              markerId: gm.MarkerId('corner-$i'),
              position: _points[i].toGoogle(),
              anchor: const Offset(.5, .5),
              icon: _corners[i] ??
                  gm.BitmapDescriptor.defaultMarkerWithHue(
                      gm.BitmapDescriptor.hueAzure),
            ),
      };

  Set<gm.Polygon> get _polygons => {
        if (_hasBoundary)
          gm.Polygon(
            polygonId: const gm.PolygonId('boundary'),
            points: [for (final p in _points) p.toGoogle()],
            fillColor: _blue.withValues(alpha: .22),
            strokeColor: _blue,
            strokeWidth: 3,
          ),
      };

  void _onCreated(gm.GoogleMapController c) {
    _map = c;
    if (_hasBoundary) {
      WidgetsBinding.instance.addPostFrameCallback(
          (_) => fitCameraTo(_map, _points, padding: 40, singleZoom: 18));
    }
  }

  void _toggleTilt() {
    setState(() => _tilted = !_tilted);
    _map?.animateCamera(gm.CameraUpdate.newCameraPosition(gm.CameraPosition(
      target: _pin.toGoogle(),
      zoom: _tilted ? 19 : 17,
      tilt: _tilted ? 60 : 0,
      bearing: _tilted ? 30 : 0,
    )));
  }

  Future<void> _pickType() async {
    final t = await pickMapType(context, _type);
    if (t != null && mounted) setState(() => _type = t);
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasBoundary && !_hasLocation) {
      return _LocationFallback(listing: widget.listing);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Property Location & Boundary',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        Text(
          _hasBoundary
              ? 'The outlined area shows the boundary marked by the seller.'
              : 'The exact property location is shown below. A saved boundary is not available.',
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 310,
            child: Stack(children: [
              gm.GoogleMap(
                initialCameraPosition: gm.CameraPosition(
                  target: _pin.toGoogle(),
                  zoom: _hasBoundary ? 17 : 16,
                ),
                mapType: _type.googleType,
                markers: _markers,
                polygons: _polygons,
                onMapCreated: _onCreated,
                zoomControlsEnabled: true,
                mapToolbarEnabled: false,
                myLocationButtonEnabled: false,
                compassEnabled: true,
                buildingsEnabled: true,
                tiltGesturesEnabled: true,
                gestureRecognizers: {
                  Factory<OneSequenceGestureRecognizer>(
                      () => EagerGestureRecognizer()),
                },
              ),
              Positioned(
                top: 10,
                left: 10,
                child: Row(children: [
                  _Chip(icon: _type.icon, label: _type.label, onTap: _pickType),
                  const SizedBox(width: 8),
                  _Chip(
                    icon: Icons.threed_rotation_rounded,
                    label: _tilted ? '2D' : '3D',
                    onTap: _toggleTilt,
                  ),
                ]),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => openInGoogleMaps(_pin),
              icon: const Icon(Icons.map_outlined, size: 18),
              label: const Text('Open in Google Maps'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.icon(
              onPressed: () => openDirections(_pin),
              icon: const Icon(Icons.directions_rounded, size: 18),
              label: const Text('Directions'),
            ),
          ),
        ]),
        if (_hasBoundary) ...[
          const SizedBox(height: 8),
          Row(children: [
            const Icon(Icons.crop_square, size: 17, color: Colors.blue),
            const SizedBox(width: 5),
            Text('${_points.length} boundary points marked',
                style: const TextStyle(fontSize: 12, color: Colors.black54)),
          ]),
        ],
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        elevation: 3,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 16, color: Colors.blue),
              const SizedBox(width: 5),
              Text(label,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w800)),
            ]),
          ),
        ),
      );
}

class _LocationFallback extends StatelessWidget {
  const _LocationFallback({required this.listing});

  final ListingSummary listing;

  Future<void> _open(BuildContext context) async {
    final query = listing.locality.trim().isNotEmpty
        ? listing.locality.trim()
        : listing.title.trim();
    final uri = Uri.https(
        'www.google.com', '/maps/search/', {'api': '1', 'query': query});
    final messenger = ScaffoldMessenger.of(context);
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) {
        messenger.showSnackBar(
            const SnackBar(content: Text('Could not open Google Maps.')));
      }
    } catch (_) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Could not open Google Maps.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final area = listing.locality.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Property Location',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.black12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.location_on_rounded, color: Colors.blue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      area.isEmpty
                          ? 'Location not provided by the seller'
                          : area,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'The seller has not marked the exact spot on the map for this property.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              if (area.isNotEmpty) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _open(context),
                    icon: const Icon(Icons.map_outlined, size: 18),
                    label: const Text('View area on Google Maps'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
